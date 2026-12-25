#!/usr/bin/env python3
"""Put chosen pages from the repo into the live app, with a backup to go back to.

Usage (VW_SQL_URL set as for tools/apex_app.py):
  python3 -I tools/deploy_pages.py only     87,88     # install ONLY these pages in the live app; nothing else is replaced
  python3 -I tools/deploy_pages.py only-test 87,88    # the same, in the test copy (make it first with "test")
  python3 -I tools/deploy_pages.py undo DIR 87,88     # put these pages back as they were in the backup DIR
                                                      # (a page that is not in the backup is removed)

These replace the whole app (someone else's change made at the same moment would be lost):
  python3 -I tools/deploy_pages.py test     60,10     # install a TEST COPY (app 901) with these pages changed
  python3 -I tools/deploy_pages.py live     60,10     # the same change, in the live app (100)
  python3 -I tools/deploy_pages.py rollback DIR       # put a saved version of the live app back
  python3 -I tools/deploy_pages.py drop-test          # remove the test copy

"test" and "live" first export the live app to backups/<time>/f100 (or $VW_BACKUP_DIR) and change only the named
pages in it, so everything else stays as it is in the live app. "live" refuses to run when a
named page was edited in the live app since the export on origin/main (--force skips that check).
"only" makes the same backup and the same check first.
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
COMPONENT_MAP = re.compile(rb"^,p_page_component_map=>'\d+'$", re.M)   # APEX works this out again by itself


def page_file(p):
    return f'{PAGES}/page_{p:05d}.sql'


def drifted(backup, pages):
    """Pages whose live version differs from the last export on origin/main."""
    out = []
    for p in pages:
        old = subprocess.run(['git', 'show', f'origin/main:apex/f100/{page_file(p)}'], capture_output=True).stdout  # '' = no such page
        live = os.path.join(backup, page_file(p))
        now = open(live, 'rb').read() if os.path.exists(live) else b''
        if COMPONENT_MAP.sub(b'', old) != COMPONENT_MAP.sub(b'', now):
            out.append(p)
    return out


def add_new_pages(install, pages):
    """List pages that are new to the app in install.sql, or they would not be installed."""
    text = open(install, encoding='utf-8').read()
    for p in pages:
        line = f'@@application/pages/page_{p:05d}.sql\n'
        if line not in text:
            text = text.replace('@@application/pages/page_09999.sql\n', line + '@@application/pages/page_09999.sql\n', 1)
            assert line in text, 'page list not found in install.sql'
    with open(install, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)


def region_types(app_id):
    body = apex_app.post(f"""select page_id, source_type_code || ' ' || count(*) n
  from apex_application_page_regions where application_id = {app_id}
 group by page_id, source_type_code order by 1, 2""", 'application/sql')
    rows = [i for i in body['items'] if 'resultSet' in i][0]['resultSet']['items']
    return [(r['page_id'], r['n']) for r in rows]


def page_offset(app_id):
    """How far the component ids of the test copy are from the live app's (0 for the live app)."""
    if app_id == LIVE:
        return 0
    body = apex_app.post(f"""select to_char(t.region_id - l.region_id) o
  from apex_application_page_regions l join apex_application_page_regions t
    on t.page_id = l.page_id and t.region_name = l.region_name
 where l.application_id = {LIVE} and t.application_id = {app_id} and l.page_id = 80 and l.region_name = 'Your Games'""", 'application/sql')
    rows = [i for i in body['items'] if 'resultSet' in i][0]['resultSet']['items']
    return int(rows[0]['o']) if rows else sys.exit(f'App {app_id} is not there. Make it first: deploy_pages.py test <pages>')


def install_only(app_id, src_dir, pages):
    """Replace single pages. One call for each: given several pages at once, APEX 26.2 installs only the first."""
    for p in pages:
        install_page(app_id, src_dir, p)
    print(f'app {app_id}: installed only pages {pages}')


def install_page(app_id, src_dir, p):
    """Replace one page, the way an APEX page export does. A page with no file in src_dir is only removed."""
    env = [open(os.path.join('apex/f100/f100/application', n), encoding='utf-8').read()
           for n in ('set_environment.sql', 'end_environment.sql')]
    # Lines that only fit a whole-app export
    env[1] = ''.join(l for l in env[1].splitlines(True) if not l.startswith((',p_master_app_ids', ',p_has_subscriptions')))
    start = 'begin\n  -- replace components\n  wwv_flow_imp.g_mode := \'REPLACE\';\nend;\n/\n'
    component = env[0][env[0].index('wwv_flow_imp.import_begin (') + len('wwv_flow_imp.import_begin ('):]
    component = component[:component.index(');') + 2]
    files, order = [('f100/application/set_environment.sql', env[0] + start)], ['set_environment.sql']
    files.append((f'f100/application/pages/delete_{p:05d}.sql',
                  f'prompt --application/pages/delete_{p:05d}\nbegin\nwwv_flow_imp.component_begin ({component}\n'
                  f'wwv_flow_imp_page.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>{p});\n'
                  'wwv_flow_imp.component_end;\nend;\n/\n'))
    order.append(f'pages/delete_{p:05d}.sql')
    path = os.path.join(src_dir, page_file(p))
    if os.path.exists(path):
        files.append((page_file(p), open(path, encoding='utf-8').read()))
        order.append(f'pages/page_{p:05d}.sql')
    files.append(('f100/application/end_environment.sql', env[1]))
    order.append('end_environment.sql')
    files.append(('f100/install_component.sql',
                  'prompt --install_component\n' + ''.join(f'@@application/{o}\n' for o in order)))
    adds = '\n'.join(f"  l_files.extend; l_files(l_files.count) := apex_t_export_file('{n}', :{i}, null, null, null, null, null);"
                     for i, (n, _) in enumerate(files, 1))
    apex_app.post({'statementText': f"""declare
  l_files apex_t_export_files := apex_t_export_files();
begin
{adds}
  apex_util.set_workspace('{apex_app.WORKSPACE}');
  apex_application_install.clear_all;
  apex_application_install.set_workspace('{apex_app.WORKSPACE}');
  apex_application_install.set_application_id({app_id});
  apex_application_install.set_offset({page_offset(app_id)});
  apex_application_install.install(p_source => l_files, p_overwrite_existing => true);
  commit;
end;""", 'binds': [{'index': i, 'data_type': 'CLOB', 'value': c} for i, (_, c) in enumerate(files, 1)]}, 'application/json')


def deploy(target, pages, force, only=False):
    base = os.path.join(os.environ.get('VW_BACKUP_DIR', 'backups'), time.strftime('%Y%m%d-%H%M%S'))
    backup, build = os.path.join(base, 'f100'), os.path.join(base, 'build')
    apex_app.export(LIVE, backup)
    changed = drifted(backup, pages)
    if changed:
        print('Edited in the live app since the last export on main:', changed)
        if target == LIVE and not force:
            sys.exit('Stopped: nothing was changed. Compare those pages first, then use --force.')
    if only:
        if target == LIVE:
            print(f'To go back:  python3 -I tools/deploy_pages.py undo {backup} {",".join(map(str, pages))}')
        install_only(target, 'apex/f100', pages)
        for page, n in region_types(target):
            if page in pages:
                print(f'  page {page}: {n}')
        return
    shutil.copytree(backup, build)
    for p in pages:
        shutil.copyfile(os.path.join('apex/f100', page_file(p)), os.path.join(build, page_file(p)))
    add_new_pages(os.path.join(build, 'f100/install.sql'), pages)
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
    elif cmd in ('only', 'only-test') and len(args) == 2 and re.fullmatch(r'\d+(,\d+)*', args[1]):
        deploy(LIVE if cmd == 'only' else TEST, [int(p) for p in args[1].split(',')], '--force' in sys.argv, only=True)
    elif cmd == 'undo' and len(args) == 3 and re.fullmatch(r'\d+(,\d+)*', args[2]) \
            and os.path.exists(os.path.join(args[1], 'f100/install.sql')):
        install_only(LIVE, args[1], [int(p) for p in args[2].split(',')])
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
