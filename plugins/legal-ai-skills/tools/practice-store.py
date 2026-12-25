#!/usr/bin/env python3
"""Local practice registers. Amounts are integer minor units; no network actions."""
import argparse
import datetime
import json
from pathlib import Path
import sqlite3

TYPES = set('enquiry client matter deadline time expense invoice payment library tool record campaign content onboarding proposal update review'.split())

def amount(value):
    if type(value) is not int or value < 0:
        raise ValueError('amounts and quantities must be nonnegative integers')
    return value

def validate(kind, data):
    if not isinstance(data, dict):
        raise ValueError('record must be a JSON object')
    if kind == 'deadline':
        if datetime.date.fromisoformat(data['due']).isoformat() != data['due']:
            raise ValueError('due must use YYYY-MM-DD')
        if not data.get('owner') or not data.get('source') or data.get('status') not in ('open', 'completed', 'cancelled'):
            raise ValueError('deadline requires owner, source and valid status')
    if kind in ('invoice', 'payment'):
        if not isinstance(data.get('currency'), str) or len(data['currency']) != 3 or not data['currency'].isascii() or not data['currency'].isalpha() or data['currency'] != data['currency'].upper():
            raise ValueError('currency must be a three-letter uppercase code')
    if kind == 'invoice':
        if not isinstance(data.get('lines'), list) or not data['lines']:
            raise ValueError('invoice requires lines')
        for line in data['lines']:
            if not isinstance(line, dict) or not isinstance(line.get('description'), str) or not line['description'].strip():
                raise ValueError('line description required')
            amount(line['quantity']); amount(line['unit_minor'])
        amount(data.get('tax_minor', 0))
    if kind == 'payment':
        amount(data['amount_minor'])
        if not data.get('invoice_id') or not data.get('reference'):
            raise ValueError('payment requires invoice_id and evidence reference')

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', required=True)
    parser.add_argument('command', choices=['init', 'put', 'list', 'history', 'due', 'invoice'])
    parser.add_argument('args', nargs='*')
    a = parser.parse_args()
    root = Path(a.root).expanduser().resolve()
    if a.command == 'init':
        root.mkdir(parents=True, exist_ok=True)
    dbpath = root / 'practice.sqlite3'
    if a.command != 'init' and not dbpath.is_file():
        parser.error('store not initialized')
    try:
        with sqlite3.connect(dbpath) as db:
            db.execute('CREATE TABLE IF NOT EXISTS revisions (seq INTEGER PRIMARY KEY, kind TEXT NOT NULL, id TEXT NOT NULL, data TEXT NOT NULL, changed TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)')
            def latest(kind):
                return {row[0]: json.loads(row[1]) for row in db.execute('SELECT id,data FROM revisions WHERE seq IN (SELECT MAX(seq) FROM revisions WHERE kind=? GROUP BY id)', (kind,))}
            result = {'initialized': str(dbpath)}
            if a.command == 'put':
                kind, ident, raw = a.args
                if kind not in TYPES or not ident.strip():
                    raise ValueError('invalid type or empty ID')
                data = json.loads(raw); validate(kind, data)
                if kind == 'payment':
                    inv = latest('invoice').get(data['invoice_id'])
                    if not inv or inv['currency'] != data['currency']:
                        raise ValueError('invoice missing or currency mismatch')
                if kind == 'invoice':
                    if any(p['invoice_id'] == ident and p['currency'] != data['currency'] for p in latest('payment').values()):
                        raise ValueError('currency conflicts with recorded payments')
                db.execute('INSERT INTO revisions(kind,id,data) VALUES(?,?,?)', (kind, ident, json.dumps(data)))
                result = {'saved': ident, 'kind': kind}
            elif a.command == 'list':
                kind, = a.args
                if kind not in TYPES: raise ValueError('invalid type')
                result = latest(kind)
            elif a.command == 'history':
                kind, ident = a.args
                if kind not in TYPES: raise ValueError('invalid type')
                result = [{'revision': r[0], 'data': json.loads(r[1]), 'changed': r[2]} for r in db.execute('SELECT seq,data,changed FROM revisions WHERE kind=? AND id=? ORDER BY seq', (kind, ident))]
            elif a.command == 'due':
                cutoff, = a.args; datetime.date.fromisoformat(cutoff)
                result = {i: d for i, d in sorted(latest('deadline').items(), key=lambda x: x[1]['due']) if d['status'] == 'open' and datetime.date.fromisoformat(d['due']) <= datetime.date.fromisoformat(cutoff)}
            elif a.command == 'invoice':
                ident, = a.args
                inv = latest('invoice')[ident]
                total = sum(amount(l['quantity']) * amount(l['unit_minor']) for l in inv['lines']) + amount(inv.get('tax_minor', 0))
                paid = sum(p['amount_minor'] for p in latest('payment').values() if p['invoice_id'] == ident)
                result = {'id': ident, 'currency': inv['currency'], 'total_minor': total, 'paid_minor': paid, 'balance_minor': total-paid, 'payment_status': 'paid' if paid >= total else 'partially_paid' if paid else 'unpaid'}
            print(json.dumps(result, indent=2))
    except (ValueError, KeyError, TypeError, sqlite3.Error) as error:
        parser.exit(2, f'Error: {error}\n')

if __name__ == '__main__':
    main()
