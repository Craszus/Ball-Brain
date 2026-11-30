#!/usr/bin/env python3
"""Gjør ukas spørsmål om til SQL som limes inn i Supabase SQL Editor.

    python tools/make_weekly.py ukasquiz/2026-11-23.json

Filnavnet/«week» er mandagen i uka spørsmålene handler om. Quizen åpner mandagen etter kl. 12.00
og stenger søndag kl. 23.59 (norsk tid). Mappen ukasquiz/ er utelatt fra GitHub, så fasiten ikke
blir offentlig. Formatet står i docs/UKASQUIZ.md.
"""
import datetime as dt
import json
import random
import sys
from pathlib import Path


def lit(text: str) -> str:
    return "'" + text.replace("'", "''") + "'"


def check(data: dict) -> list[str]:
    errors = []
    try:
        if dt.date.fromisoformat(data.get('week', '')).weekday() != 0:
            errors.append('«week» må være en mandag')
    except ValueError:
        errors.append('«week» må være en dato (ÅÅÅÅ-MM-DD)')
    questions = data.get('questions') or []
    if not 5 <= len(questions) <= 15:
        errors.append(f'Trenger 5–15 spørsmål, fant {len(questions)}')
    for n, q in enumerate(questions, 1):
        for key in ('prompt', 'prompt_en', 'source'):
            if not str(q.get(key, '')).strip():
                errors.append(f'Spørsmål {n}: mangler «{key}»')
        for key in ('options', 'options_en'):
            opts = q.get(key) or []
            if len(opts) != 4 or len(set(opts)) != 4:
                errors.append(f'Spørsmål {n}: «{key}» må ha fire ulike svar')
    return errors


def to_sql(data: dict) -> str:
    """Det riktige svaret står først i fila; her stokkes rekkefølgen (lik for norsk og engelsk)."""
    week = data['week']
    monday = dt.date.fromisoformat(week) + dt.timedelta(days=7)
    sunday = monday + dt.timedelta(days=6)
    rng = random.Random(week)
    rows = []
    for idx, q in enumerate(data['questions']):
        order = [0, 1, 2, 3]
        rng.shuffle(order)
        options = json.dumps([q['options'][i] for i in order], ensure_ascii=False)
        options_en = json.dumps([q['options_en'][i] for i in order], ensure_ascii=False)
        rows.append(f"  ({lit(week)}, {idx}, {lit(q['prompt'])}, {lit(q['prompt_en'])}, "
                    f"{lit(options)}::jsonb, {lit(options_en)}::jsonb, {order.index(0)}, "
                    f"{lit(q['source'])})")
    values = ',\n'.join(rows)
    return f"""-- Ukas quiz for uka som begynte {week}. Laget av tools/make_weekly.py.
do $$ begin
  -- har noen alt spilt, skal spørsmålene ikke byttes ut under dem
  if exists (select 1 from public.weekly_attempts where week = {lit(week)}) then
    raise exception 'Noen har allerede spilt denne uka. Ingenting er endret.';
  end if;
end $$;

insert into public.weekly_quizzes (week, opens_at, closes_at, published) values
  ({lit(week)}, timestamp '{monday} 12:00' at time zone 'Europe/Oslo',
   timestamp '{sunday} 23:59' at time zone 'Europe/Oslo', true)
on conflict (week) do update set opens_at = excluded.opens_at, closes_at = excluded.closes_at,
  published = true;

delete from public.weekly_questions where week = {lit(week)};
insert into public.weekly_questions
  (week, idx, prompt, prompt_en, options, options_en, correct, source) values
{values};

select count(*) as sporsmal from public.weekly_questions where week = {lit(week)};
"""


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 1
    path = Path(sys.argv[1])
    data = json.loads(path.read_text(encoding='utf-8'))
    errors = check(data)
    if errors:
        print('\n'.join(errors))
        return 1
    out = path.with_suffix('.sql')
    out.write_text(to_sql(data), encoding='utf-8', newline='\n')
    print(f'{len(data["questions"])} spørsmål -> {out}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
