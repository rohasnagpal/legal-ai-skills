import json
from pathlib import Path
import subprocess
import tempfile
import unittest
TOOL = Path(__file__).resolve().parents[1] / 'plugins/legal-ai-skills/tools/practice-store.py'

class PracticeStoreTests(unittest.TestCase):
    def test_lifecycle(self):
        with tempfile.TemporaryDirectory() as root:
            def run(*args, ok=True):
                p = subprocess.run(['python3',str(TOOL),'--root',root,*args],capture_output=True,text=True)
                self.assertEqual(p.returncode == 0, ok, p.stderr)
                return json.loads(p.stdout) if ok else p.stderr
            def put(kind, ident, data, ok=True):
                return run('put',kind,ident,json.dumps(data),ok=ok)
            run('init')
            for kind in ('enquiry','client','matter','time','expense','library','tool','record','campaign','content','onboarding','proposal','update','review'):
                put(kind,'one',{'status':'draft'})
                put(kind,'one',{'status':'reviewed'})
                self.assertEqual(len(run('history',kind,'one')),2)
                self.assertEqual(run('list',kind)['one']['status'],'reviewed')
            put('deadline','d',{'due':'2027-01-01','owner':'lawyer','source':'order p2','status':'open'})
            self.assertEqual(run('due','2026-12-31'),{})
            self.assertIn('d',run('due','2027-01-01'))
            put('deadline','bad',{'due':'2027-02-30'},ok=False)
            put('deadline','compact',{'due':'20270101','owner':'lawyer','source':'order','status':'open'},ok=False)
            run('history','unknown','one',ok=False)
            put('invoice','i',{'currency':'INR','lines':[{'description':'work','quantity':2,'unit_minor':5000}],'tax_minor':1000})
            put('payment','p',{'invoice_id':'i','currency':'USD','amount_minor':4000,'reference':'receipt'},ok=False)
            put('payment','p',{'invoice_id':'i','currency':'INR','amount_minor':4000,'reference':'receipt'})
            self.assertEqual(run('invoice','i')['balance_minor'],7000)
            self.assertEqual(run('invoice','i')['payment_status'],'partially_paid')
            put('invoice','bad',{'currency':'INR','lines':[{'description':'bad','quantity':1,'unit_minor':-1}]},ok=False)
            run('put','client','bad','[]',ok=False)
            put('invoice','null-line',{'currency':'GBP','lines':[None]},ok=False)
            self.assertEqual(run('history','invoice','null-line'),[])
            put('invoice','unicode',{'currency':'ÉUR','lines':[{'description':'work','quantity':1,'unit_minor':100}]},ok=False)
            put('invoice','currency-change',{'currency':'USD','lines':[{'description':'work','quantity':1,'unit_minor':100}]})
            put('invoice','i',{'currency':'USD','lines':[{'description':'work','quantity':1,'unit_minor':100}]},ok=False)
            self.assertEqual(run('invoice','i')['balance_minor'],7000)
            self.assertEqual(len(run('history','invoice','i')),1)

if __name__ == '__main__': unittest.main()
