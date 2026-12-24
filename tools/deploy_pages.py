#!/usr/bin/env python3
"""Put chosen pages from the repo into the live app, with a backup to go back to.

Usage (VW_SQL_URL set as for tools/apex_app.py):
  python3 -I tools/deploy_pages.py test     60,10     # install a TEST COPY (app 901) with these pages changed
  python3 -I tools/deploy_pages.py live     60,10     # the same change, in the live app (100)
  python3 -I tools/deploy_pages.py rollback DIR       # put a saved version of the live app back
  python3 -I tools/deploy_pages.py drop-test          # remove the test copy

"test" and "live" first export the live app to backups/<time>/f100 (or $VW_BACKUP_DIR) and change only the named
pages in it, so everything else stays as it is in the live app. "live" refuses to run when a
named page was edited in the live app since the export on origin/main (--force skips that check).
Only the app is replaced. Squads, games and rules are in tables, which this does not touch.
"""
import os
import re
import shutil
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import apex_app  # noqa: E402

LIVE, TEST, TEST_ALIAS = 100, 901, 'voidwatch-test'
PAGES = 'f100/application/pages'


def page_file(p):
    return f'{PAGES}/page_{p:05d}.sql'


def drifted(backup, pages):
    """Pages whose live version differs from the last export on origin/main."""
    out = []
    for p in pages:
        old = subprocess.run(['git', 'show', f'origin/main:apex/f100/{page_file(p)}'], capture_output=True, check=True).stdout
        if old != open(os.path.join(backup, page_file(p)), 'rb').read():
            out.append(p)
    return out


def region_types(app_id):
    body = apex_app.post(f"""select page_id, source_type_code || ' ' || count(*) n
  from apex_application_page_regions where application_id = {app_id}
 group by page_id, source_type_code order by 1, 2""", 'application/sql')
    rows = [i for i in body['items'] if 'resultSet' in i][0]['resultSet']['items']
    return [(r['page_id'], r['n']) for r in rows]


def deploy(target, pages, force):
    base = os.path.join(os.environ.get('VW_BACKUP_DIR', 'backups'), time.strftime('%Y%m%d-%H%M%S'))
    backup, build = os.path.join(base, 'f100'), os.path.join(base, 'build')
    apex_app.export(LIVE, backup)
    changed = drifted(backup, pages)
    if changed:
        print('Edited in the live app since the last export on main:', changed)
        if target == LIVE and not force:
            sys.exit('Stopped: nothing was changed. Compare those pages first, then use --force.')
    shutil.copytree(backup, build)
    for p in pages:
        shutil.copyfile(os.path.join('apex/f100', page_file(p)), os.path.join(build, page_file(p)))
    if target == LIVE:
        print(f'To go back:  python3 -I tools/deploy_pages.py rollback {backup}')
    apex_app.import_(target, build, copy_alias=TEST_ALIAS if target == TEST else None)
    for page, n in region_types(target):
        if page in pages:
            print(f'  page {page}: {n}')


def main():
    args = [a for a in sys.argv[1:] if a != '--force']
    cmd = args[0] if args else ''
    if cmd in ('test', 'live') and len(args) == 2 and re.fullmatch(r'\d+(,\d+)*', args[1]):
        deploy(TEST if cmd == 'test' else LIVE, [int(p) for p in args[1].split(',')], '--force' in sys.argv)
    elif cmd == 'rollback' and len(args) == 2 and os.path.exists(os.path.join(args[1], 'f100/install.sql')):
        apex_app.import_(LIVE, args[1])
    elif cmd == 'drop-test':
        apex_app.post(f"""begin
  apex_util.set_workspace('{apex_app.WORKSPACE}');
  apex_application_install.remove_application(p_application_id => {TEST});
  commit;
end;
/""", 'application/sql')
        print('removed test copy', TEST)
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main()
