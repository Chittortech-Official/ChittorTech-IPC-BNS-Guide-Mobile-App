import csv
from collections import defaultdict

rows = list(csv.DictReader(open('docs/hindi-localization/incident_search_benchmark/HINDI_INCIDENT_SEARCH_BASELINE_RESULTS.csv', encoding='utf-8')))
by_cat = defaultdict(lambda: {'total': 0, 'PASS': 0, 'PARTIAL': 0, 'FAIL': 0, 'samples': []})
for r in rows:
    c = r['category']
    by_cat[c]['total'] += 1
    by_cat[c][r['status']] += 1
    if r['status'] != 'PASS' and len(by_cat[c]['samples']) < 6:
        by_cat[c]['samples'].append((r['test_id'], r['query'], r['expected_provisions'].split('|')[:3], r['actual_top3'], r['status']))

for c, st in by_cat.items():
    print(f"\n=== {c}: total={st['total']} PASS={st['PASS']} PARTIAL={st['PARTIAL']} FAIL={st['FAIL']} ===")
    for s in st['samples']:
        print('  ', s)

