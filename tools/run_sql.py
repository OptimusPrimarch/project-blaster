#!/usr/bin/env python3
"""Run SQL scripts on the ADB through ORDS REST-Enabled SQL (HTTPS, no wallet needed).

Usage:  VW_SQL_URL=https://<host>/ords/voidwatch_game/_/sql python3 -I tools/run_sql.py db/01_tables.sql [more.sql ...]
        python3 -I tools/run_sql.py -e "select count(*) from vw_unit"
        -v first prints DBMS_OUTPUT (scripts need "set serveroutput on")

Authentication (Basic, the schema login) is not handled here: in a Claude cloud session the
network proxy adds it from the environment's network secret. Exits 1 if any statement failed.
"""
import os
import json, sys, urllib.request
URL = os.environ.get('VW_SQL_URL') or sys.exit('Set VW_SQL_URL to the REST-Enabled SQL endpoint.')
def run(sql, label):
    req = urllib.request.Request(URL, data=sql.encode('utf-8'), method='POST',
                                 headers={'Content-Type': 'application/sql'})
    with urllib.request.urlopen(req, timeout=600) as r:
        body = json.load(r)
    errs = 0
    for it in body.get('items', []):
        if 'errorCode' in it or it.get('result', 0) not in (0, 1) and 'errorMessage' in it:
            errs += 1
            print(f"  ERROR line {it.get('statementPos',{}).get('startLine')}: {it.get('errorMessage','').strip()[:400]}")
            print('    ' + it.get('statementText','')[:200].replace('\n',' '))
        elif 'resultSet' in it:
            for row in it['resultSet']['items']:
                print('  ' + ' | '.join(str(v) for v in row.values()))
        for line in it.get('response', []):
            if line.strip() and ('rror' in line or 'ORA-' in line):
                errs += 1; print('  ' + line.strip()[:300])
            elif VERBOSE and line.strip() and 'successfully completed' not in line:
                print(line.rstrip())
    print(f">>> {label}: {len(body.get('items',[]))} statements, {errs} errors")
    return errs
args = sys.argv[1:]; total = 0; i = 0
VERBOSE = bool(args) and args[0] == '-v'
if VERBOSE: args = args[1:]
while i < len(args):
    if args[i] == '-e':
        total += run(args[i+1], 'inline'); i += 2
    else:
        total += run(open(args[i], encoding='utf-8').read(), args[i]); i += 1
sys.exit(1 if total else 0)
