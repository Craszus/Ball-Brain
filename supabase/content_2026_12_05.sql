-- 2026-12-05: presisering av to dommerspørsmål. Trygg å kjøre flere ganger.
begin;
insert into public.questions (key, type, era, prompt, options, correct, difficulty, active) values
  ('e757e693b275', 'rules_quiz', 'Dommer og VAR', 'Dommeren ser en takling til gult kort, men det angrepne laget har en stor sjanse. Hva er riktig?', '["Se bort fra taklingen", "Fordel, og gult kort ved neste stans", "Alltid blåse med en gang", "Dommerball"]'::jsonb, '1'::jsonb, 2, true),
  ('f68b269f4dae', 'rules_quiz', 'Dommer og VAR', 'En dommerball går i mål uten å ha berørt minst to spillere. Blir det mål?', '["Ja", "Nei"]'::jsonb, '1'::jsonb, 4, true)
on conflict (key) do nothing;
update public.questions set active = false where key in ('babbb43a3b48', '7fb41b943a87');
commit;
