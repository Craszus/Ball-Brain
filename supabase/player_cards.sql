-- Spillerkort: avatar, XP og troféer som andre kan se når de trykker på et navn.
-- Kjøres i SQL Editor etter friends.sql. Kan kjøres flere ganger.

-- Appen skriver kortet til sin egen profil (profiler er allerede lesbare for innloggede,
-- og bare eieren kan endre sin egen).
alter table public.profiles add column if not exists card jsonb;
alter table public.profiles drop constraint if exists profiles_card_check;
alter table public.profiles add constraint profiles_card_check
  check (card is null or (jsonb_typeof(card) = 'object' and pg_column_size(card) < 4000));

create or replace function public.player_card(p_user uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); club boolean; played boolean;
begin
  if me is null then raise exception 'not_signed_in'; end if;
  club := exists (select 1 from group_members a join group_members b on a.group_id = b.group_id
                  where a.user_id = me and b.user_id = p_user);
  played := exists (select 1 from duels d
                    where (d.p1 = me and d.p2 = p_user) or (d.p2 = me and d.p1 = p_user));
  return (
    select jsonb_build_object(
      'id', p.id, 'name', p.username, 'country', p.country_code, 'card', p.card,
      'me', p.id = me,
      'points', (select coalesce(sum(s.points), 0) from scores s where s.user_id = p.id),
      'duels', (select count(*) from duels d where d.status = 'finished' and p.id in (d.p1, d.p2)),
      'wins', (select count(*) from duels d where d.status = 'finished' and d.winner = p.id),
      'accepts', p.accepts_challenges,
      'can_challenge', p.id <> me and p.accepts_challenges and (
        club or exists (select 1 from friends f where f.user_id = p.id and f.friend_id = me)),
      'can_add', p.id <> me and (club or played))
    from profiles p where p.id = p_user);
end $$;

revoke execute on function public.player_card(uuid) from public, anon;
grant execute on function public.player_card(uuid) to authenticated;

select 'Spillerkortet er på plass' as resultat;
