-- «Spill sammen»: når den ene tar imot en utfordring og venter, får den andre beskjed, og begge
-- starter på samme tid. Kjøres i SQL Editor etter friends.sql. Kan kjøres flere ganger.
--
-- Appen i ventesalen kaller duel_ready med få sekunders mellomrom. Er den andre også der (siste
-- 15 sekunder), får begge samme start 5 sekunder frem i tid. Å spille alene virker som før.

alter table public.duels add column if not exists p1_ready timestamptz;
alter table public.duels add column if not exists p2_ready timestamptz;
alter table public.duels add column if not exists ready_pushed_at timestamptz;
alter table public.duels add column if not exists ready_ping boolean not null default false;

create or replace function public.duel_ready(p_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare d duels; me uuid := auth.uid(); mine boolean; other_ready timestamptz; st timestamptz;
begin
  select * into d from duels where id = p_id and (p1 = me or p2 = me) for update;
  if not found then raise exception 'not_found'; end if;
  if d.mode <> 'challenge' or d.status <> 'active' or d.expires_at < now() then raise exception 'not_active'; end if;
  mine := (d.p1 = me);
  -- allerede startet (felles start, eller min egen runde)
  if (case when mine then d.p1_last else d.p2_last end) is not null then return duel_summary(d); end if;
  if (case when mine then d.p2_last else d.p1_last end) is not null then raise exception 'opp_started'; end if;
  other_ready := case when mine then d.p2_ready else d.p1_ready end;
  if other_ready > now() - interval '15 seconds' then
    st := now() + interval '5 seconds';
    update duels set p1_last = st, p2_last = st, p1_ready = null, p2_ready = null, ready_ping = false
      where id = p_id;
  else
    if mine then update duels set p1_ready = now() where id = p_id;
    else update duels set p2_ready = now() where id = p_id; end if;
    -- varsel til den andre, høyst hvert andre minutt; feil i varslingen stopper ikke ventesalen
    if d.ready_pushed_at is null or d.ready_pushed_at < now() - interval '2 minutes' then
      update duels set ready_pushed_at = now(), ready_ping = true where id = p_id;
      begin
        perform public.notify_send(jsonb_build_object('duel_id', p_id, 'event', 'ready'));
      exception when others then null;
      end;
    end if;
  end if;
  select * into d from duels where id = p_id;
  return duel_summary(d);
end $$;

-- Går ut av ventesalen.
create or replace function public.duel_unready(p_id uuid)
returns void language sql security definer set search_path = public as $$
  update duels set
    p1_ready = case when p1 = auth.uid() then null else p1_ready end,
    p2_ready = case when p2 = auth.uid() then null else p2_ready end
  where id = p_id and (p1 = auth.uid() or p2 = auth.uid());
$$;

-- Som i challenges.sql, med to nye felter: can_together (ingen har startet) og opp_ready
-- (den andre venter på meg akkurat nå).
create or replace function public.my_duels()
returns jsonb language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  perform duel_housekeeping();
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'id', d.id, 'mode', d.mode, 'status', d.status,
      'incoming', (d.p2 = me and d.mode = 'challenge'),
      'opponent', coalesce(o.username, '?'), 'country', o.country_code,
      'opponent_id', case when d.p1 = me then d.p2 else d.p1 end,
      'finished_ms', case when d.finished_at is null then null else (extract(epoch from d.finished_at) * 1000)::bigint end,
      'my_score', case when d.p1 = me then d.p1_score else d.p2_score end,
      'their_score', case when d.p1 = me then d.p2_score else d.p1_score end,
      'my_answered', case when d.p1 = me then d.p1_answered else d.p2_answered end,
      'my_done', (case when d.p1 = me then d.p1_done_at else d.p2_done_at end) is not null,
      'their_done', (case when d.p1 = me then d.p2_done_at else d.p1_done_at end) is not null,
      'can_together', d.mode = 'challenge' and d.status = 'active' and d.p1_last is null and d.p2_last is null,
      'opp_ready', d.mode = 'challenge' and d.status = 'active' and d.p1_last is null and d.p2_last is null
        and coalesce((case when d.p1 = me then d.p2_ready else d.p1_ready end) > now() - interval '15 seconds', false),
      'total', coalesce(array_length(d.question_keys, 1), 0),
      'result', case when d.status <> 'finished' then null when d.winner is null then 'draw'
                     when d.winner = me then 'win' else 'loss' end,
      'created_at', d.created_at,
      'expires_ms', case when d.expires_at is null then null else (extract(epoch from d.expires_at) * 1000)::bigint end
    ) order by d.created_at desc), '[]'::jsonb)
    from duels d left join profiles o on o.id = case when d.p1 = me then d.p2 else d.p1 end
    where (d.p1 = me or d.p2 = me)
      and not (case when d.p1 = me then d.p1_hidden else d.p2_hidden end)
      and d.created_at > now() - interval '14 days'
      and (d.mode = 'challenge' or d.status = 'finished')
      and (d.status in ('active', 'finished') or (d.status = 'declined' and d.p1 = me))
  );
end $$;

revoke execute on function public.duel_ready(uuid), public.duel_unready(uuid), public.my_duels()
  from public, anon;
grant execute on function public.duel_ready(uuid), public.duel_unready(uuid), public.my_duels()
  to authenticated;

select 'Spill sammen er på plass' as resultat;
