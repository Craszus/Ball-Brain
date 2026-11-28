#!/usr/bin/env python3
"""Bygger nettversjonen (til iPhone) og legger den på GitHub Pages (grenen gh-pages).

Bruk (fra prosjektmappen):
    python tools/release_web.py --no-publish   # bare bygg til build/web
    python tools/release_web.py                # bygg og legg ut (offentlig)

Grenen gh-pages skrives på nytt hver gang, med bare de ferdig bygde filene.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'build' / 'web'
BASE = '/Ball-Brain/'


def main() -> int:
    if not (ROOT / 'supabase.env.json').exists():
        print('Mangler supabase.env.json.')
        return 1
    flutter = shutil.which('flutter')
    subprocess.run([flutter, 'build', 'web', '--release', '--no-wasm-dry-run',
                    '--dart-define-from-file=supabase.env.json', '--base-href', BASE],
                   cwd=ROOT, check=True)
    (OUT / '.nojekyll').write_text('')
    if '--no-publish' in sys.argv:
        print(f'Bygget: {OUT}')
        return 0

    def git(*args, cwd):
        return subprocess.run(['git', *args], cwd=cwd, check=True, capture_output=True, text=True).stdout.strip()

    remote = git('remote', 'get-url', 'origin', cwd=ROOT)
    name = git('config', 'user.name', cwd=ROOT)
    email = git('config', 'user.email', cwd=ROOT)
    if not email.endswith('users.noreply.github.com'):
        print('Avbryter: git-e-posten i prosjektet er ikke GitHubs noreply-adresse.')
        return 1
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        site = Path(tmp) / 'site'
        shutil.copytree(OUT, site)
        git('init', '-q', '-b', 'gh-pages', cwd=site)
        git('config', 'user.name', name, cwd=site)
        git('config', 'user.email', email, cwd=site)
        git('add', '-A', cwd=site)
        git('commit', '-q', '-m', 'Nettversjon', cwd=site)
        # bruk innloggingen i gh, så skriptet ikke blir stående og vente på et vindu
        git('-c', 'credential.helper=', '-c', 'credential.helper=!gh auth git-credential',
            'push', '-q', '-f', remote, 'gh-pages', cwd=site)
    print('Lagt ut på grenen gh-pages: https://craszus.github.io/Ball-Brain/')
    return 0


if __name__ == '__main__':
    sys.exit(main())
