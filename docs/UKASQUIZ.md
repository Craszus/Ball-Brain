# Ukas quiz

Spørsmål fra fotballuka som var. Ett forsøk pr. bruker pr. uke. Spørsmålene hentes fra serveren,
så brukerne trenger **ingen ny apputgave** hver uke (bare én oppdatering for å få funksjonen).

## Slå av og på

Supabase → Table Editor → `weekly_settings` → sett `enabled` til `true` eller `false`.
Eller i SQL Editor:

```sql
update public.weekly_settings set enabled = false;
```

Av: «Ukas quiz» forsvinner fra hovedmenyen neste gang appen åpnes, og ingen kan starte den.
Resultatene beholdes. Er den på, men ingen quiz er åpen, vises den heller ikke.

Skjule bare én uke: `update public.weekly_quizzes set published = false where week = '2026-11-23';`

## Hver mandag

1. Claude søker opp forrige ukes fotball og foreslår 12–15 spørsmål med kilde.
2. Du godkjenner og velger ti.
3. De lagres i `ukasquiz/<mandagen i forrige uke>.json` (utelatt fra GitHub).
4. `python tools/make_weekly.py ukasquiz/2026-11-23.json` lager en `.sql`-fil.
5. SQL-fila kjøres i Supabase SQL Editor.

Quizen åpner mandag kl. 12.00 og stenger søndag kl. 23.59. Har noen spilt, kan ukas spørsmål
ikke byttes ut.

## Format

Det **riktige svaret står først** i `options` og `options_en`; verktøyet stokker rekkefølgen.

```json
{
  "week": "2026-11-23",
  "questions": [
    {
      "prompt": "Spørsmålet på norsk?",
      "prompt_en": "The question in English?",
      "options": ["Riktig", "Feil 1", "Feil 2", "Feil 3"],
      "options_en": ["Right", "Wrong 1", "Wrong 2", "Wrong 3"],
      "source": "https://lenke-til-kilden"
    }
  ]
}
```

## Godt å vite

- Brukere med norsk, svensk eller dansk får spørsmålene på norsk, resten på engelsk.
- Serveren retter svarene; telefonen får aldri fasiten før man har svart.
- «Ett forsøk» gjelder pr. bruker. Innloggingen er anonym, så en ny installasjon er en ny bruker.
- Bare fakta, ingen klubblogoer eller kampbilder.
