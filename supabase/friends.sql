-- Venneliste for 1v1. Kjøres i SQL Editor etter challenges.sql. Kan kjøres flere ganger.
--
-- En venn legges til av seg selv når man spiller mot hverandre med kode, eller via en utfordring
-- (utfordreren får vennen med en gang, mottakeren når den spiller). Hurtigmatch mot fremmede
-- legger ikke til noen. Man kan utfordre en venn uten felles klubb, men bare når den andre har
-- deg på sin liste. «Fjern venn» fjerner begge veier.

create table if not exists public.friends (
  user_id uuid not null references public.profiles(id) on delete cascade,
  friend_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  check (user_id <> friend_id)
);
alter table public.friends enable row level security;
revoke all on public.friends from anon, authenticated;

create or replace function public.friend_link(p_user uuid, p_friend uuid)
returns void language sql security definer set search_path = public as $$
  insert into friends (user_id, friend_id)
  select p_user, p_friend where p_user is not null and p_friend is not null and p_user <> p_friend
  on conflict do nothing;
$$;
revoke execute on function public.friend_link(uuid, uuid) from public, anon, authenticated;

create or replace function public.duels_make_friends()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.p2 is null then return new; end if;
  if new.mode = 'challenge' then
    if tg_op = 'INSERT' then
      perform friend_link(new.p1, new.p2);
    elsif old.p2_last is null and new.p2_last is not null then
      perform friend_link(new.p2, new.p1);
      perform friend_link(new.p1, new.p2);
    end if;
  elsif not new.is_public and new.status = 'active' and (tg_op = 'INSERT' or old.status <> 'active') then
    perform friend_link(new.p1, new.p2);
    perform friend_link(new.p2, new.p1);
  end if;
  return new;
end $$;
revoke execute on function public.duels_make_friends() from public, anon, authenticated;

drop trigger if exists duels_friends on public.duels;
create trigger duels_friends after insert or update on public.duels
  for each row execute function public.duels_make_friends();

-- Vennene mine med stillingen mellom oss (alle ferdige kamper).
create or replace function public.my_friends()
returns jsonb language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in'; end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'id', p.id, 'name', p.username, 'country', p.country_code,
      'accepts', p.accepts_challenges,
      'can_challenge', p.accepts_challenges and (
        exists (select 1 from friends b where b.user_id = p.id and b.friend_id = me)
        or exists (select 1 from group_members a join group_members c on a.group_id = c.group_id
                   where a.user_id = me and c.user_id = p.id)),
      'wins', (select count(*) from duels d where d.status = 'finished' and d.winner = me
               and p.id in (d.p1, d.p2)),
      'draws', (select count(*) from duels d where d.status = 'finished' and d.winner is null
                and ((d.p1 = me and d.p2 = p.id) or (d.p2 = me and d.p1 = p.id))),
      'losses', (select count(*) from duels d where d.status = 'finished' and d.winner = p.id
                 and me in (d.p1, d.p2))
    ) order by lower(p.username)), '[]'::jsonb)
    from friends f join profiles p on p.id = f.friend_id
    where f.user_id = me);
end $$;

-- Legger til en venn jeg deler klubb med eller har spilt mot.
create or replace function public.friend_add(p_user uuid)
returns void language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in'; end if;
  if p_user = me then raise exception 'self'; end if;
  if not exists (select 1 from group_members a join group_members b on a.group_id = b.group_id
                 where a.user_id = me and b.user_id = p_user)
     and not exists (select 1 from duels d
                     where (d.p1 = me and d.p2 = p_user) or (d.p2 = me and d.p1 = p_user)) then
    raise exception 'not_shared'; end if;
  if (select count(*) from friends where user_id = me) >= 200 then raise exception 'too_many'; end if;
  perform friend_link(me, p_user);
end $$;

create or replace function public.friend_remove(p_user uuid)
returns void language sql security definer set search_path = public as $$
  delete from friends
  where (user_id = auth.uid() and friend_id = p_user) or (user_id = p_user and friend_id = auth.uid());
$$;

-- Som i challenges.sql, men en venn kan også utfordres uten felles klubb.
create or replace function public.create_challenge(p_user uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); d duels; keys text[];
begin
  perform duel_housekeeping();
  if p_user = me then raise exception 'self'; end if;
  if not exists (select 1 from profiles where id = p_user) then raise exception 'not_found'; end if;
  if not exists (select 1 from group_members a join group_members b on a.group_id = b.group_id
                 where a.user_id = me and b.user_id = p_user)
     and not exists (select 1 from friends f where f.user_id = p_user and f.friend_id = me) then
    raise exception 'not_shared'; end if;
  if not (select accepts_challenges from profiles where id = p_user) then raise exception 'not_accepting'; end if;
  if (select count(*) from duels where p1 = me and mode = 'challenge' and status = 'active') >= 5 then
    raise exception 'too_many'; end if;
  if exists (select 1 from duels where p1 = me and p2 = p_user and mode = 'challenge' and status = 'active') then
    raise exception 'already'; end if;
  if (select count(*) from duels where (p1 = me or p2 = me) and created_at > now() - interval '24 hours') >= 40 then
    raise exception 'daily_limit'; end if;
  select array_agg(key order by difficulty, random()) into keys from (
    select key, difficulty from questions where type = 'rules_quiz' and active order by random() limit 10) q;
  insert into duels (mode, status, p1, p2, question_keys, expires_at)
    values ('challenge', 'active', me, p_user, keys, now() + interval '48 hours') returning * into d;
  return duel_summary(d);
end $$;

-- Venner fra kamper som allerede er spilt.
insert into public.friends (user_id, friend_id)
select a, b from (
  select p1 as a, p2 as b from public.duels
   where p2 is not null and (mode = 'challenge' or (not is_public and started_at is not null))
  union
  select p2, p1 from public.duels
   where p2 is not null and ((mode = 'challenge' and p2_last is not null)
                             or (mode = 'live' and not is_public and started_at is not null))
) x where a <> b
on conflict do nothing;

revoke execute on function
  public.my_friends(), public.friend_add(uuid), public.friend_remove(uuid), public.create_challenge(uuid)
  from public, anon;
grant execute on function
  public.my_friends(), public.friend_add(uuid), public.friend_remove(uuid), public.create_challenge(uuid)
  to authenticated;

select 'Vennelisten er på plass' as resultat;
