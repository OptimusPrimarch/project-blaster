#!/usr/bin/env python3
"""Export / import the APEX app as split SQL files, over ORDS REST-Enabled SQL.

Usage:
  VW_SQL_URL=https://<host>/ords/voidwatch_game/_/sql
  python3 -I tools/apex_app.py export [APP_ID] [DIR]     # default 100, apex/f100
  python3 -I tools/apex_app.py import [APP_ID] [DIR]     # replaces the app in the workspace
      add --with-workspace to also install workspace components (credentials): only on a
      new workspace, because it resets stored credential secrets.

The split SQL export has one file per page and per shared component, under
apex/f<id>/f<id>/. The repo copy is the backup and the place to review diffs.
(APEX 26 can also export APEXlang, but its install API does not accept APEXlang,
so the SQL format is the installable source.)

Authentication is not handled here: in a Claude cloud session the network proxy
adds the schema login from the environment's network secret.
"""
import base64
import json
import os
import re
import sys
import urllib.request

URL = os.environ.get('VW_SQL_URL') or sys.exit('Set VW_SQL_URL to the REST-Enabled SQL endpoint.')
WORKSPACE = 'VOIDWATCH_GAME'
WITH_WORKSPACE = False
STAGE = 'DEV_APP_FILE'
SALT_RE = re.compile(r"^,p_checksum_salt=>'([0-9A-F]+)'$", re.M)
SALT_PLACEHOLDER = '-- p_checksum_salt: kept out of git, see tools/apex_app.py'


def salt_file(app_id):
    return os.path.join('apex', '.local', f'f{app_id}_checksum_salt.txt')


def auth_headers():
    """Basic auth from VW_SQL_USER / VW_SQL_PASSWORD when set (GitHub Actions secrets).
    Left unset in a Claude cloud session, where the network proxy adds the login."""
    user, pw = os.environ.get('VW_SQL_USER'), os.environ.get('VW_SQL_PASSWORD')
    if not (user and pw):
        return {}
    import base64
    return {'Authorization': 'Basic ' + base64.b64encode(f'{user}:{pw}'.encode()).decode()}


def post(payload, content_type):
    data = payload.encode('utf-8') if isinstance(payload, str) else json.dumps(payload).encode('utf-8')
    req = urllib.request.Request(URL, data=data, method='POST', headers={'Content-Type': content_type, **auth_headers()})
    with urllib.request.urlopen(req, timeout=900) as r:
        body = json.load(r)
    for it in body.get('items', []):
        if 'errorMessage' in it:
            raise SystemExit(f"SQL error: {it['errorMessage'].strip()}\n  in: {it.get('statementText', '')[:300]}")
        for line in it.get('response', []):
            if 'ORA-' in line or 'rror' in line:
                raise SystemExit('SQL error: ' + ''.join(it.get('response', [])).strip()[:3000])
    return body


def export(app_id, out_dir):
    sql = f"""begin apex_util.set_workspace('{WORKSPACE}'); end;
/
select name, contents, contents_blob
  from table(apex_export.get_application(p_application_id => {app_id}, p_type => 'SQL', p_split => true, p_with_date => false))"""
    body = post(sql, 'application/sql')
    rs = [it for it in body['items'] if 'resultSet' in it][0]['resultSet']
    assert not rs.get('hasMore'), 'export truncated: raise the REST SQL row limit'
    written = set()
    for r in rs['items']:
        path = os.path.join(out_dir, r['name'])
        os.makedirs(os.path.dirname(path), exist_ok=True)
        if r.get('contents_blob'):
            with open(path, 'wb') as f:
                f.write(base64.b64decode(r['contents_blob']))
        else:
            text = r['contents'] or ''
            m = SALT_RE.search(text)
            if m:   # secret: keep it out of the (public) repo
                os.makedirs(os.path.dirname(salt_file(app_id)), exist_ok=True)
                open(salt_file(app_id), 'w').write(m.group(1))
                text = SALT_RE.sub(SALT_PLACEHOLDER, text)
            with open(path, 'w', encoding='utf-8', newline='\n') as f:
                f.write(text)
        written.add(os.path.normpath(path))
    # remove files of components that no longer exist
    for root, _, files in os.walk(out_dir):
        for fn in files:
            p = os.path.normpath(os.path.join(root, fn))
            if p not in written:
                os.remove(p)
                print('removed', p)
    print(f'exported app {app_id}: {len(written)} files -> {out_dir}')


def import_(app_id, src_dir, copy_alias=None):
    """copy_alias: install as a separate test copy (new component ids, own alias) next to the original."""
    post(f"""declare
  e_exists exception; pragma exception_init(e_exists, -955);
begin
  execute immediate 'create table {STAGE} (name varchar2(400) primary key, contents clob, contents_b64 clob)';
exception when e_exists then null;
end;
/
delete from {STAGE};
commit""", 'application/sql')
    files = []
    for root, _, fns in os.walk(src_dir):
        for fn in sorted(fns):
            full = os.path.join(root, fn)
            files.append((os.path.relpath(full, src_dir).replace(os.sep, '/'), full))
    for name, full in files:
        raw = open(full, 'rb').read()
        if name.endswith('/install.sql') and not WITH_WORKSPACE:
            # Re-installing a workspace credential would wipe its stored secret.
            raw = b'\n'.join(l for l in raw.split(b'\n') if not l.startswith(b'@@workspace/'))
        if SALT_PLACEHOLDER.encode() in raw and os.path.exists(salt_file(app_id)):
            salt = open(salt_file(app_id)).read().strip()
            raw = raw.replace(SALT_PLACEHOLDER.encode(), f",p_checksum_salt=>'{salt}'".encode())
        try:
            text, b64 = raw.decode('utf-8'), None
            if name.startswith('shared-components/static-files/') and not name.endswith(('.css', '.js', '.json', '.txt', '.svg', '.html')):
                text, b64 = None, base64.b64encode(raw).decode('ascii')
        except UnicodeDecodeError:
            text, b64 = None, base64.b64encode(raw).decode('ascii')
        post({'statementText': f'insert into {STAGE} (name, contents, contents_b64) values (:1, :2, :3)',
              'binds': [{'index': 1, 'data_type': 'VARCHAR2', 'value': name},
                        {'index': 2, 'data_type': 'CLOB', 'value': text},
                        {'index': 3, 'data_type': 'CLOB', 'value': b64}]}, 'application/json')
    copy_setup = '' if not copy_alias else (
        f"  apex_application_install.generate_offset;\n"
        f"  apex_application_install.set_application_alias('{copy_alias}');\n"
        f"  apex_application_install.set_application_name('TEST COPY - Voidwatch TacNET');\n")
    post(f"""set serveroutput on
declare
  l_files apex_t_export_files := apex_t_export_files();
begin
  for r in (select name, contents, contents_b64 from {STAGE} order by name) loop
    l_files.extend;
    l_files(l_files.count) := apex_t_export_file(
        r.name,
        case when r.contents_b64 is null then nvl(r.contents, ' ') end,
        case when r.contents_b64 is not null then apex_web_service.clobbase642blob(r.contents_b64) end,
        null, null, null, null);
  end loop;
  apex_util.set_workspace('{WORKSPACE}');
  apex_application_install.set_workspace('{WORKSPACE}');
  apex_application_install.set_application_id({app_id});
{copy_setup}  apex_application_install.install(p_source => l_files, p_overwrite_existing => true);
  commit;
end;
/""", 'application/sql')
    print(f'imported app {app_id} from {src_dir}: {len(files)} files')


if __name__ == '__main__':
    if len(sys.argv) < 2 or sys.argv[1] not in ('export', 'import'):
        sys.exit(__doc__)
    WITH_WORKSPACE = '--with-workspace' in sys.argv
    sys.argv = [a for a in sys.argv if a != '--with-workspace']
    app = int(sys.argv[2]) if len(sys.argv) > 2 else 100
    d = sys.argv[3] if len(sys.argv) > 3 else f'apex/f{app}'
    (export if sys.argv[1] == 'export' else import_)(app, d)
