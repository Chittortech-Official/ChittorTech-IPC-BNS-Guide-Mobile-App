"""Build complete IPC Hindi dataset (Sections 1-511) from lines.pkl.
Usage: python build_complete_ipc_dataset.py [outdir]
Run decode_ipc.py IPC.pdf first."""
import pickle, re, json, sys, collections, unicodedata

out = sys.argv[1] if len(sys.argv) > 1 else '.'
A = pickle.load(open('lines.pkl', 'rb'))
max_p = max(l['p'] for l in A)

# Footnotes per page
F = collections.defaultdict(dict)
for p in range(1, max_p + 1):
    cur = None
    for l in [x for x in A if x['p'] == p and x['foot']]:
        m = re.match(r'⟦(\d+)⟧\s*(.*)', l['text'])
        if m:
            cur = int(m[1])
            F[p][cur] = m[2]
        elif cur:
            F[p][cur] += ' ' + l['text']

# Paragraphs
P = []
prev = None
for l in [x for x in A if not x['foot']]:
    centred = l['x0'] > 150 and l['x1'] < 450 and l['bold'] > 0.7
    join = prev and not centred and not prev['centred'] and prev['x1'] >= 535 and (
        l['x0'] < 80 or not re.search(r'[।;:—*]\]?$', prev['t'])
    )
    if join:
        q = P[-1]
        q['t'] += ('' if q['t'].endswith('-') else ' ') + l['text']
        q['pages'].append(l['p'])
        q['marks'] += [(l['p'], int(n)) for n in re.findall(r'⟦(\d+)⟧', l['text'])]
    else:
        P.append(dict(
            t=l['text'],
            pages=[l['p']],
            centred=centred,
            marks=[(l['p'], int(n)) for n in re.findall(r'⟦(\d+)⟧', l['text'])],
        ))
    prev = dict(x1=l['x1'], centred=centred, t=l['text'])

ROMAN = {
    '1': 'I', '2': 'II', '3': 'III', '4': 'IV', '5': 'V', '5क': 'VA',
    '6': 'VI', '7': 'VII', '8': 'VIII', '9': 'IX', '9क': 'IXA',
    '10': 'X', '11': 'XI', '12': 'XII', '13': 'XIII', '14': 'XIV',
    '15': 'XV', '16': 'XVI', '17': 'XVII', '18': 'XVIII', '19': 'XIX',
    '20': 'XX', '20क': 'XXA', '21': 'XXI', '22': 'XXII', '23': 'XXIII',
}

HI_TO_EN_SUFFIX = {'': '', 'क': 'A', 'ख': 'B', 'ग': 'C', 'घ': 'D', 'ङ': 'E',
                    'च': 'F', 'छ': 'G', 'ज': 'H', 'झ': 'I', 'कक': 'AA'}

S = []
chap = None
sub = ''
i = 0
cur = None
clean = lambda t: re.sub(r'  +', ' ', re.sub(r'⟦\d+⟧', '', t)).strip()

while i < len(P):
    q = P[i]
    t = clean(q['t'])
    m = re.fullmatch(r'\[?अध्याय (\d{1,2}क?)\]?', t)
    if m and i + 1 < len(P):
        ch_key = m[1]
        ch_title = clean(P[i + 1]['t']).strip('[]')
        chap = (ROMAN.get(ch_key, ch_key), ch_title)
        sub = ''
        cur = None
        i += 2
        continue
    if q['centred'] and ('के विषय में' in t or 'के विषयों में' in t):
        sub = t.strip('[]')
        cur = None
        i += 1
        continue
    m = re.match(r'^\[?(\d{1,3})([क-झ]{0,2})(?:\.| )', t)
    if m and chap and ('—' in t or 'से' in t[:20] or 'निरसित' in t):
        num = int(m[1])
        suf = m[2]
        if 1 <= num <= 511:
            cur = dict(n=num, k=suf, chap=chap, sub=sub, paras=[q])
            S.append(cur)
            i += 1
            continue
    if cur:
        cur['paras'].append(q)
    i += 1

print(f'Parsed {len(S)} raw section blocks')
R = []
for s in S:
    no = f"{s['n']}{HI_TO_EN_SUFFIX.get(s['k'], s['k'])}"
    paras = [clean(q['t']) for q in s['paras']]
    first = re.sub(r'^\[?\d{1,3}[क-झ]{0,2}\.?\s*', '', paras[0])
    openb = paras[0].startswith('[')
    if no == '43':
        title, body = '“अवैध”—“करने के लिए वैध रूप से आबद्ध”', first.split('—', 2)[2]
    elif '—' in first:
        title, body = first.split('—', 1)
    else:
        title, body = first, first
    title = title.strip()
    is_rep = ('निरसित' in body and len(body) < 180) or no in {'13', '15', '16', '56', '58', '59', '61', '62'}
    if is_rep:
        title = title.strip('[]').rstrip(' ।')
    if openb and not body.startswith('['):
        body = '[' + body
    paras[0] = body

    subs, clauses, expl, ill, prov = [], [], [], [], []
    mode = None
    for j, t in enumerate(paras):
        bare = t.lstrip('[*')
        if bare.startswith('दृष्टांत'):
            mode = 'ill'
            continue
        if bare.startswith('स्पष्टीकरण'):
            mode = 'ex'
            expl.append(t)
            continue
        if bare.startswith('परन्तुक') or bare.startswith('परंतु'):
            mode = 'pr'
            prov.append(t)
            continue
        if not t.strip('* '):
            continue
        if mode == 'ill':
            ill.append(t)
        elif mode == 'ex' and t.startswith('('):
            expl[-1] += '\n' + t
        elif mode == 'pr':
            prov[-1] += '\n' + t
        else:
            mode = None
            m = re.match(r'\[*\((\d+)\)', t)
            if m:
                subs.append(dict(number=m[1], text_hi=t))
            elif j and re.match(r'\[?(\([क-घ]\)|\(\d+\)|पहला|दूसरा|तीसरा|चौथा|पांचवां|छठा|सातवां|आठवां|नवां|दसवां|ग्यारहवां|बारहवां)', t):
                clauses.append(t)

    marks, pages = [], []
    for q in s['paras']:
        marks += [x for x in q['marks'] if x not in marks]
        pages += q['pages']
    notes = '\n'.join(f"पृष्ठ {p}, पाद-टिप्पण {n}: {F[p].get(n, '')}" for p, n in marks if F[p].get(n, ''))
    text = '\n'.join(paras)
    R.append(dict(
        section_id=f'IPC_1860_{no}',
        act_code='IPC_1860',
        section_number=no,
        section_number_hi=f"{s['n']}{s['k']}",
        chapter_number=s['chap'][0],
        chapter_title_hi=s['chap'][1],
        subheading_hi=s['sub'],
        title_hi=title,
        legal_text_hi=text,
        subsections=subs,
        clauses=clauses,
        explanations=expl,
        illustrations=ill,
        exceptions=[],
        provisos=prov,
        amendment_notes_hi=notes,
        repealed_info_hi=text if is_rep else '',
        is_repealed_provision=is_rep,
        law_status='IPC repealed by Bharatiya Nyaya Sanhita, 2023 w.e.f. 2024-07-01; savings apply',
        pdf_pages=sorted(set(pages)),
        verification_status='pending_legal_review',
    ))

R = json.loads(unicodedata.normalize('NFC', json.dumps(R, ensure_ascii=False)))
out_path = f'{out}/IPC_COMPLETE_HINDI_SECTIONS_001_TO_511.json'
json.dump(R, open(out_path, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)

q_marks = sum(1 for r in R if '⁇' in r['legal_text_hi'] or '⁇' in r['title_hi'])
print(f'Wrote {len(R)} records to {out_path}; records_with_unknown_glyphs={q_marks}')

