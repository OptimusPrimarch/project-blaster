#!/usr/bin/env python3
"""Put chosen pages (and the navigation menu) into the app without replacing the rest of it.

Usage (VW_SQL_URL set as for tools/apex_app.py):
  python3 -I tools/deploy_components.py deploy 92,1 [--nav] [--app 902]   # from apex/f100; default app 100 (live)
  python3 -I tools/deploy_components.py rollback DIR [--app 902]          # put the saved components back

tools/deploy_pages.py replaces the whole app, so a change made by someone else between its export and its
import is lost. This installs only the named components, as an APEX component export does.

"deploy" first saves the current version of those components to backups/<time>-components (or $VW_BACKUP_DIR).
It stops when one of them was edited in the app since the export on origin/main (--force skips that check).
A page that is new to the app is removed again by "rollback".
"""
import os
import re
import subprocess
import sys
import tempfile
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import apex_app  # noqa: E402

apex_app.STAGE = 'DEV_COMP_FILE'   # own staging table: never mixes with a whole-app import
APP_DIR = 'f100/application'
NAV = 'shared_components/navigation/lists/navigation_menu.sql'
HEADER = re.compile(r'wwv_flow_imp\.component_begin \(.*?\);', re.S)


def query(sql):
    body = apex_app.post(sql, 'application/sql')
    return [i for i in body['items'] if 'resultSet' in i][0]['resultSet']['items']


def page_path(p):
    return f'pages/page_{p:05d}.sql'


def save_current(app, pages, nav, out):
    """Export the components as they are now. Returns the pages the app already has."""
    have = [r['page_id'] for r in query(
        f"select page_id from apex_application_pages where application_id = {app} and page_id in ({','.join(map(str, pages))})")]
    wanted = [f'PAGE:{p}' for p in have]
    if nav:
        wanted += ['LIST:%s' % r['list_id'] for r in query(
            f"select to_char(list_id) list_id from apex_application_lists where application_id = {app} and list_name = 'Navigation Menu'")]
    if not wanted:
        sys.exit('Name at least one page that is in the app already, or add --nav.')
    names = ', '.join(f"'{w}'" for w in wanted)
    for r in query(f"""begin apex_util.set_workspace('{apex_app.WORKSPACE}'); end;
/
select name, contents from table(apex_export.get_application(p_application_id => {app}, p_type => 'SQL', p_split => true,
  p_with_date => false, p_components => apex_t_varchar2({names})))"""):
        write(os.path.join(out, re.sub(r'^f\d+/', 'f100/', r['name'])), r['contents'] or '')
    return have


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)


def read(path):
    with open(path, encoding='utf-8') as f:
        return f.read()


def drop_page_script(page, header):
    return (f'prompt --{APP_DIR.split("/")[1]}/pages/delete_{page:05d}\nbegin\n{header}\n'
            f'wwv_flow_imp_page.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>{page});\n'
            'wwv_flow_imp.component_end;\nend;\n/\n')


def add_menu_entries(current, repo):
    """The menu as it is in the app now, plus the entries that only the repo has."""
    items = re.findall(r"^wwv_flow_imp_shared\.create_list_item\(\n.*?^\);\n", repo, re.S | re.M)
    static_id = re.compile(r",p_static_id=>'[^']*'")
    new = [i for i in items if static_id.search(i).group(0) not in current]
    return current.replace('wwv_flow_imp.component_end;', ''.join(new) + 'wwv_flow_imp.component_end;', 1)


def write_install(folder, paths):
    write(os.path.join(folder, 'f100/install_component.sql'), 'prompt --install_component\n' + ''.join(
        f'@@application/{p}\n' for p in ['set_environment.sql', *paths, 'end_environment.sql']))


def install(app, folder):
    """One call per page or menu: given several pages at once, APEX reports success but installs only the first."""
    listed = re.findall(r'^@@application/(.+)$', read(os.path.join(folder, 'f100/install_component.sql')), re.M)
    env = ('set_environment.sql', 'end_environment.sql')
    groups = {}
    for part in listed:
        if part not in env:
            groups.setdefault(re.sub(r'(delete|page)_(\d+)', r'\2', part), []).append(part)
    for parts in groups.values():
        with tempfile.TemporaryDirectory() as tmp:
            for part in (*env, *parts):
                write(os.path.join(tmp, APP_DIR, part), read(os.path.join(folder, APP_DIR, part)))
            write_install(tmp, parts)
            apex_app.import_(app, tmp)


def deploy(app, pages, nav, force):
    base = os.path.join(os.environ.get('VW_BACKUP_DIR', 'backups'), time.strftime('%Y%m%d-%H%M%S') + '-components')
    old, new = os.path.join(base, 'before'), os.path.join(base, 'build')
    have = save_current(app, pages, nav, old)
    parts = [page_path(p) for p in pages] + ([NAV] if nav else [])
    header = HEADER.search(read(os.path.join(old, APP_DIR, NAV if nav else page_path(have[0])))).group(0)

    offset = int(re.search(r'p_default_id_offset=>(\d+)', header).group(1))

    if app == 100 and not force:
        for part in parts:
            saved = os.path.join(old, APP_DIR, part)
            main = subprocess.run(['git', 'show', f'origin/main:apex/f100/{APP_DIR}/{part}'], capture_output=True)
            if os.path.exists(saved) and main.returncode == 0 and main.stdout.decode('utf-8') != read(saved):
                sys.exit(f'Stopped, nothing was changed: {part} was edited in the live app since the export on main. '
                         'Compare it first, then use --force.')

    for env in ('set_environment.sql', 'end_environment.sql'):
        write(os.path.join(new, APP_DIR, env), read(os.path.join(old, APP_DIR, env)))
    order = [NAV] if nav else []
    for p in pages:
        gone = f'pages/delete_{p:05d}.sql'
        write(os.path.join(new, APP_DIR, gone), drop_page_script(p, header))
        order += [gone, page_path(p)]
        if p not in have:   # rolling back means removing it
            write(os.path.join(old, APP_DIR, gone), drop_page_script(p, header))
    for part in parts:
        text = read(os.path.join('apex/f100', APP_DIR, part))
        # A test copy has the live component ids plus an offset; in the live app the offset is 0.
        text = re.sub(r'wwv_flow_imp\.id\((\d+)\)', lambda m: f'wwv_flow_imp.id({int(m.group(1)) + offset})', text)
        if part == NAV:
            text = add_menu_entries(read(os.path.join(old, APP_DIR, part)), text)
        write(os.path.join(new, APP_DIR, part), HEADER.sub(lambda m: header, text, count=1))
    write_install(new, order)
    write_install(old, ([NAV] if nav else []) + [x for p in pages for x in
                  [f'pages/delete_{p:05d}.sql'] + ([page_path(p)] if p in have else [])])
    print(f'To go back:  python3 -I tools/deploy_components.py rollback {old}' + (f' --app {app}' if app != 100 else ''))
    install(app, new)


def main():
    args = sys.argv[1:]
    app = 100
    if '--app' in args:
        i = args.index('--app')
        app = int(args[i + 1])
        del args[i:i + 2]
    flags = {a for a in args if a.startswith('--')}
    args = [a for a in args if not a.startswith('--')]
    if len(args) == 2 and args[0] == 'deploy' and re.fullmatch(r'\d+(,\d+)*', args[1]):
        deploy(app, [int(p) for p in args[1].split(',')], '--nav' in flags, '--force' in flags)
    elif len(args) == 2 and args[0] == 'rollback' and os.path.exists(os.path.join(args[1], 'f100/install_component.sql')):
        install(app, args[1])
    else:
        sys.exit(__doc__)
    apex_app.post(f'drop table {apex_app.STAGE} purge', 'application/sql')


if __name__ == '__main__':
    main()
