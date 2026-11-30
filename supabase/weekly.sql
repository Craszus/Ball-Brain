-- Ukas quiz: spørsmål fra fotballuka som var. Ett forsøk pr. uke, rettes på serveren.
-- Kjøres i SQL Editor etter schema.sql. Kan kjøres flere ganger. Starter AVSLÅTT.
--
-- Av og på: Table Editor -> weekly_settings -> «enabled». (Eller:
--   update weekly_settings set enabled = true;   /   ... = false;)
-- Nye spørsmål hver uke legges inn med SQL fra tools/make_weekly.py. Appen trenger ingen oppdatering.

create table if not exists public.weekly_settings (
  id boolean primary key default true check (id),
  enabled boolean not null default false
);
insert into public.weekly_settings (id) values (true) on conflict do nothing;

create table if not exists public.weekly_quizzes (
  week date primary key,               -- mandagen i uka spørsmålene handler om
  opens_at timestamptz not null,
  closes_at timestamptz not null,
  published boolean not null default true,
  check (closes_at > opens_at)
);
create table if not exists public.weekly_questions (
  week date not null references public.weekly_quizzes(week) on delete cascade,
  idx int not null,
  prompt text not null,
  prompt_en text not null,
  options jsonb not null,
  options_en jsonb not null,
  correct int not null,                -- plassen i options (0 = først)
  source text,
  primary key (week, idx)
);
create table if not exists public.weekly_attempts (
  user_id uuid not null references public.profiles(id) on delete cascade,
  week date not null references public.weekly_quizzes(week) on delete cascade,
  answered int not null default 0,
  correct int not null default 0,
  ms int not null default 0,
  started_at timestamptz not null default clock_timestamp(),
  last_at timestamptz not null default clock_timestamp(),
  finished_at timestamptz,
  primary key (user_id, week)
);
create index if not exists weekly_attempts_board_idx on public.weekly_attempts (week, correct desc, ms);

-- Ingen policyer og ingen rettigheter: fasiten kan bare nås gjennom funksjonene under.
alter table public.weekly_settings enable row level security;
alter table public.weekly_quizzes enable row level security;
alter table public.weekly_questions enable row level security;
alter table public.weekly_attempts enable row level security;
revoke all on public.weekly_settings, public.weekly_quizzes, public.weekly_questions,
  public.weekly_attempts from anon, authenticated;

-- Quizen som er åpen akkurat nå (null hvis avslått eller ingen er åpen). Intern.
create or replace function public.weekly_open()
returns public.weekly_quizzes language sql stable security definer set search_path = public as $$
  select q.* from weekly_quizzes q, weekly_settings s
  where s.enabled and q.published and now() >= q.opens_at and now() < q.closes_at
  order by q.week desc limit 1
$$;
revoke execute on function public.weekly_open() from public, anon, authenticated;

-- Det forsiden trenger å vite. {enabled:false} skjuler hele funksjonen i appen.
create or replace function public.weekly_status()
returns jsonb language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); q weekly_quizzes; a weekly_attempts;
begin
  if me is null then raise exception 'not_signed_in'; end if;
  if not (select enabled from weekly_settings) then return jsonb_build_object('enabled', false); end if;
  q := weekly_open();
  if q.week is null then return jsonb_build_object('enabled', true, 'open', false); end if;
  select * into a from weekly_attempts where user_id = me and week = q.week;
  return jsonb_build_object('enabled', true, 'open', true, 'week', q.week,
    'closes_ms', (extract(epoch from q.closes_at) * 1000)::bigint,
    'total', (select count(*) from weekly_questions w where w.week = q.week),
    'started', a.user_id is not null, 'answered', coalesce(a.answered, 0),
    'correct', coalesce(a.correct, 0), 'finished', a.finished_at is not null);
end $$;

-- Starter (eller fortsetter) mitt ene forsøk. Spørsmålene sendes uten fasit.
-- Tiden på neste spørsmål går fra forrige svar, også om man går ut av appen.
create or replace function public.weekly_start()
returns jsonb language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); q weekly_quizzes; a weekly_attempts;
begin
  if not exists (select 1 from profiles where id = me) then raise exception 'no_profile'; end if;
  q := weekly_open();
  if q.week is null then raise exception 'closed'; end if;
  if not exists (select 1 from weekly_questions w where w.week = q.week) then raise exception 'closed'; end if;
  insert into weekly_attempts (user_id, week) values (me, q.week) on conflict do nothing;
  select * into a from weekly_attempts where user_id = me and week = q.week;
  return jsonb_build_object('week', q.week, 'answered', a.answered, 'correct', a.correct,
    'finished', a.finished_at is not null,
    'questions', (select jsonb_agg(jsonb_build_object('idx', w.idx, 'prompt', w.prompt,
        'prompt_en', w.prompt_en, 'options', w.options, 'options_en', w.options_en) order by w.idx)
      from weekly_questions w where w.week = q.week));
end $$;

-- Svar på neste spørsmål. p_choice = plassen i svaralternativene, eller null når tiden gikk ut.
-- Appen gir 20 sekunder; serveren godtar 25 (nett og pause mellom spørsmålene).
create or replace function public.weekly_answer(p_idx int, p_choice int)
returns jsonb language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); q weekly_quizzes; a weekly_attempts; v_right int; v_total int;
  v_ms int; v_ok boolean;
begin
  q := weekly_open();
  if q.week is null then raise exception 'closed'; end if;
  select * into a from weekly_attempts where user_id = me and week = q.week for update;
  if not found or a.finished_at is not null then raise exception 'not_active'; end if;
  if p_idx <> a.answered then raise exception 'bad_index'; end if;
  select count(*) into v_total from weekly_questions where week = q.week;
  select correct into v_right from weekly_questions where week = q.week and idx = p_idx;
  if v_right is null then raise exception 'bad_index'; end if;
  v_ms := least(25000, greatest(0, (extract(epoch from clock_timestamp() - a.last_at) * 1000)::int));
  v_ok := p_choice is not null and p_choice = v_right and v_ms < 25000;
  update weekly_attempts set answered = answered + 1,
      correct = correct + (case when v_ok then 1 else 0 end), ms = ms + v_ms,
      last_at = clock_timestamp(),
      finished_at = case when answered + 1 >= v_total then clock_timestamp() else null end
    where user_id = me and week = q.week;
  return jsonb_build_object('correct', v_ok, 'right', v_right);
end $$;

-- Rangering for nyeste quiz. p_scope: 'country' | 'world' | 'friends' (alle i klubbene mine).
-- Topp 50, pluss min egen rad. Bare ferdige forsøk.
create or replace function public.weekly_board(p_scope text)
returns table (rank bigint, user_id uuid, username text, country_code text, correct bigint, ms bigint)
language plpgsql security definer set search_path = public as $$
#variable_conflict use_column
declare me uuid := auth.uid(); v_week date; v_country text;
begin
  if me is null or not (select enabled from weekly_settings) then return; end if;
  select max(q.week) into v_week from weekly_quizzes q where q.published and q.opens_at <= now();
  select p.country_code into v_country from profiles p where p.id = me;
  return query
    with ranked as (
      select rank() over (order by a.correct desc, a.ms) as rank, a.user_id, p.username,
             p.country_code::text as country_code, a.correct::bigint as correct, a.ms::bigint as ms
      from weekly_attempts a join profiles p on p.id = a.user_id
      where a.week = v_week and a.finished_at is not null
        and (p_scope = 'world'
          or (p_scope = 'country' and p.country_code = v_country)
          or (p_scope = 'friends' and (a.user_id = me or exists (
                select 1 from group_members x join group_members y on x.group_id = y.group_id
                where x.user_id = me and y.user_id = a.user_id)))))
    select r.rank, r.user_id, r.username, r.country_code, r.correct, r.ms
    from ranked r where r.rank <= 50 or r.user_id = me
    order by r.rank, r.username limit 60;
end $$;

revoke execute on function public.weekly_status(), public.weekly_start(),
  public.weekly_answer(int, int), public.weekly_board(text) from public, anon;
grant execute on function public.weekly_status(), public.weekly_start(),
  public.weekly_answer(int, int), public.weekly_board(text) to authenticated;

select 'Ukas quiz er på plass (avslått til weekly_settings.enabled settes til true)' as resultat;
