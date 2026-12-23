"""Build Sections 1-100 from lines.pkl. Usage: python build_batch_001_100.py [outdir]
Run decode_ipc.py IPC.pdf first."""
import pickle,re,json,sys,collections,unicodedata
out=sys.argv[1] if len(sys.argv)>1 else '.'
A=[l for l in pickle.load(open('lines.pkl','rb')) if l['p']<=16]
# footnotes per page
F=collections.defaultdict(dict)
for p in range(1,17):
    cur=None
    for l in [x for x in A if x['p']==p and x['foot']]:
        m=re.match(r'⟦(\d+)⟧\s*(.*)',l['text'])
        if m: cur=int(m[1]);F[p][cur]=m[2]
        elif cur: F[p][cur]+=' '+l['text']
# paragraphs
P=[];prev=None
for l in [x for x in A if not x['foot']]:
    centred=l['x0']>150 and l['x1']<450 and l['bold']>0.7
    join=prev and not centred and not prev['centred'] and prev['x1']>=535 and (l['x0']<80 or not re.search(r'[।;:—*]\]?$',prev['t']))
    if join:
        q=P[-1];q['t']+=('' if q['t'].endswith('-') else ' ')+l['text'];q['pages'].append(l['p'])
        q['marks']+=[(l['p'],int(n)) for n in re.findall(r'⟦(\d+)⟧',l['text'])]
    else:
        P.append(dict(t=l['text'],pages=[l['p']],centred=centred,marks=[(l['p'],int(n)) for n in re.findall(r'⟦(\d+)⟧',l['text'])]))
    prev=dict(x1=l['x1'],centred=centred,t=l['text'])
CH={'1':('I','प्रस्तावना'),'2':('II','साधारण स्पष्टीकरण'),'3':('III','दण्डों के विषय में'),'4':('IV','साधारण अपवाद')}
S=[];chap=None;sub='';pending=[];i=0;cur=None
clean=lambda t:re.sub(r'  +',' ',re.sub(r'⟦\d+⟧','',t)).strip()
while i<len(P):
    q=P[i];t=clean(q['t'])
    m=re.fullmatch(r'अध्याय (\d)',t)
    if m: chap=CH[m[1]];sub='';cur=None;i+=2;continue
    if q['centred'] and 'के विषय में' in t: sub=t;cur=None;i+=1;continue
    m=re.match(r'\[?(\d{1,3})(क?)\. ',t)
    if m and chap:
        if int(m[1])>100: break
        cur=dict(n=int(m[1]),k=m[2],chap=chap,sub=sub,paras=[q]);S.append(cur)
    elif cur: cur['paras'].append(q)
    i+=1
REPEALED={'13','15','16','56','58','59','61','62'}
FLAGS={'1':['स्रोत में “जम्मू-कश्मीर राज्य के सिवाय” है; 31-10-2019 से पुराना (outdated).'],
'18':['स्रोत की परिभाषा में जम्मू-कश्मीर का अपवर्जन है; 31-10-2019 से पुराना (outdated).'],
'11':['Source prints “कपनी” (probably कंपनी). Preserved.'],
'37':['Source prints “मृत्य,” in illustration (ग). Preserved.'],
'40':['Source prints “223,,” and “एत्स्मिनपश्चात्”. Preserved.'],
'57':['Source prints “भिन्नों का गणना”. Preserved.'],
'61':['Source repeats words inside the repeal statement. Preserved.'],
'66':['Source prints “दण्डादिट”. Preserved.'],
'88':['IMPORTANT: source prints “अपहानि के कारण नहीं है”; the word “अपराध” appears to be missing. Preserved; check against an official text.'],
'90':['IMPORTANT: source prints “क्षति, भय के अधीन”; wording appears defective. Preserved; check against an official text.'],
'99':['Source prints “किसी लोक सेवा द्वारा” in Explanation 1 (possibly लोक सेवक). Preserved.'],
'100':['Source prints “आंशका” and “एत्स्मिनपश्चात्”. Preserved.']}
R=[]
for s in S:
    no=f"{s['n']}{'A' if s['k'] else ''}"
    paras=[clean(q['t']) for q in s['paras']]
    first=re.sub(r'^\[?\d{1,3}क?\. ','',paras[0]); openb=paras[0].startswith('[')
    if no=='43': title,body='“अवैध”—“करने के लिए वैध रूप से आबद्ध”',first.split('—',2)[2]
    else: title,body=first.split('—',1)
    title=title.strip()
    if no in REPEALED: title=title.strip('[]').rstrip(' ।')
    if openb: body='['+body   # keep the editorial bracket that opened before the section number
    paras[0]=body
    subs=[];clauses=[];expl=[];ill=[];prov=[];mode=None
    for j,t in enumerate(paras):
        bare=t.lstrip('[*')
        if bare.startswith('दृष्टांत'): mode='ill';continue
        if bare.startswith('स्पष्टीकरण'): mode='ex';expl.append(t);continue
        if bare.startswith('परन्तुक'): mode='pr';prov.append(t);continue
        if not t.strip('* '): continue
        if mode=='ill': ill.append(t)
        elif mode=='ex' and t.startswith('('): expl[-1]+='\n'+t
        elif mode=='pr': prov[-1]+='\n'+t
        else:
            mode=None
            m=re.match(r'\[*\((\d)\)',t)
            if m and no in('4','53A'): subs.append(dict(number=m[1],text_hi=t))
            elif j and re.match(r'\[?(\([क-घ]\)|\(\d\)|पहला|दूसरा|तीसरा|चौथा|पांचवां|छठा|सातवां|आठवां|नवां|दसवां|ग्यारहवां|बारहवां)',t): clauses.append(t)
    marks=[];pages=[]
    for q in s['paras']:
        marks+=[x for x in q['marks'] if x not in marks]
        pages+=q['pages']
    notes='\n'.join(f"पृष्ठ {p}, पाद-टिप्पण {n}: {F[p][n]}" for p,n in marks)
    text='\n'.join(paras)
    R.append(dict(section_id=f'IPC_1860_{no}',act_code='IPC_1860',section_number=no,section_number_hi=f"{s['n']}{s['k']}",
      chapter_number=s['chap'][0],chapter_title_hi=s['chap'][1],subheading_hi=s['sub'],title_hi=title,legal_text_hi=text,
      subsections=subs,clauses=clauses,explanations=expl,illustrations=ill,exceptions=[],provisos=prov,
      amendment_notes_hi=notes,repealed_info_hi=text if no in REPEALED else '',is_repealed_provision=no in REPEALED,
      review_flags=FLAGS.get(no,[]),law_status='IPC repealed by Bharatiya Nyaya Sanhita, 2023 w.e.f. 2024-07-01; savings apply',
      pdf_pages=sorted(set(pages)),verification_status='pending_legal_review'))
R=json.loads(unicodedata.normalize('NFC',json.dumps(R,ensure_ascii=False)))
json.dump(R,open(f'{out}/IPC_HINDI_SECTIONS_001_TO_100.json','w',encoding='utf-8'),ensure_ascii=False,indent=2)
print(f'Wrote {len(R)} records to {out}/IPC_HINDI_SECTIONS_001_TO_100.json')

