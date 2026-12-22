#!/usr/bin/env python3
"""Brings this Amazon repo up to date with a checkout of the main Ruach repo.

  python3 tools/amazon/sync.py /path/to/ruach-checkout

Everything tracked upstream is copied here, except the protected paths below,
which belong to this repo. Then the Amazon changes are applied:
  1. app/pubspec.yaml loses in_app_purchase and in_app_review.
  2. AndroidManifest.xml gets the Amazon Appstore queries and the Amazon
     AdMob app id (tools/amazon/admob_app_id.txt).
  3. Files in tools/amazon/delete.txt are removed.
  4. Files under tools/amazon/overlay/ are copied over the result.
  5. Files tracked here that upstream no longer has are removed.
Run it on a clean checkout, then review `git diff` and let CI judge it.
"""
import os, re, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
PROTECTED = ('README.md', 'tools/amazon/', 'store_submission/amazon/', 'docs/amazon.md',
             '.github/workflows/amazon_build.yml', '.github/workflows/amazon_emulator.yml', '.github/workflows/amazon_signing_check.yml')
SKIP_UPSTREAM = ('.github/workflows/three_d.yml', '.github/workflows/build_and_deploy.yml',
                 '.github/workflows/emulator.yml', '.github/workflows/smoke_apk.yml',
                 '.github/workflows/bootstrap.yml', '.github/workflows/pub_api.yml',
                 '.github/workflows/pub_deps.yml', '.github/workflows/signing_check.yml')


def protected(p):
    return any(p == q or (q.endswith('/') and p.startswith(q)) for q in PROTECTED)


def git(cwd, *a):
    return subprocess.check_output(('git', '-C', cwd) + a, text=True)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    up = os.path.abspath(sys.argv[1])
    files = [f for f in git(up, 'ls-files').splitlines() if not protected(f) and f not in SKIP_UPSTREAM]
    for f in files:
        dst = os.path.join(ROOT, f)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(os.path.join(up, f), dst)

    p = os.path.join(ROOT, 'app/pubspec.yaml')
    s = open(p).read()
    s = re.sub(r'^  (in_app_purchase|in_app_review):.*\n', '', s, flags=re.M)
    s = re.sub(r'^version: .*$', 'version: ' + open(os.path.join(HERE, 'version.txt')).read().strip(), s, count=1, flags=re.M)
    open(p, 'w').write(s)

    p = os.path.join(ROOT, 'app/android/app/src/main/AndroidManifest.xml')
    s = open(p).read()
    app_id = open(os.path.join(HERE, 'admob_app_id.txt')).read().strip()
    s = re.sub(r'(com\.google\.android\.gms\.ads\.APPLICATION_ID"\s*android:value=")[^"]*', r'\g<1>' + app_id, s)
    extra = ('        <intent>\n            <action android:name="android.intent.action.VIEW"/>\n'
             '            <data android:scheme="amzn"/>\n        </intent>\n'
             '        <package android:name="com.amazon.venezia"/>\n')
    if 'com.amazon.venezia' not in s:
        s = s.replace('    </queries>', extra + '    </queries>')
    open(p, 'w').write(s)

    for f in open(os.path.join(HERE, 'delete.txt')).read().split():
        if os.path.exists(os.path.join(ROOT, f)):
            os.remove(os.path.join(ROOT, f))

    overlay = os.path.join(HERE, 'overlay')
    keep = set(files)
    for d, _, names in os.walk(overlay):
        for n in names:
            rel = os.path.relpath(os.path.join(d, n), overlay)
            os.makedirs(os.path.dirname(os.path.join(ROOT, rel)), exist_ok=True)
            shutil.copy2(os.path.join(d, n), os.path.join(ROOT, rel))
            keep.add(rel)

    for f in git(ROOT, 'ls-files').splitlines():
        if f not in keep and not protected(f) and f != '.gitignore' and not f.startswith('.github/workflows/'):
            if os.path.exists(os.path.join(ROOT, f)):
                os.remove(os.path.join(ROOT, f))
    open(os.path.join(HERE, 'UPSTREAM'), 'w').write(git(up, 'rev-parse', 'HEAD'))
    print('synced from', git(up, 'rev-parse', '--short', 'HEAD').strip())


main()
