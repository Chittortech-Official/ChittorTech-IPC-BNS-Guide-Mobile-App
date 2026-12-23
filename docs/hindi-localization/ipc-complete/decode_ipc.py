"""IPC Hindi PDF glyph-level decoder. Needs: pip install pymupdf
The glyph table is specific to the Arial Unicode MS subset in this IPC PDF.
Output is a first draft: compare every page with the rendered original."""
import pymupdf,re,pickle,collections,sys

H='\u094d'
M={7277:'ीं',6979:'क्ष',6980:'ज्ञ',7023:'क्ष'+H,7215:'ट्रू',7263:'हु',7264:'हू',7265:'हृ',7271:'रु',7272:'रू',
7275:'त्त',7276:'त्त'+H,7286:'ें',7289:'ैं',7298:'ों',7301:'ौं',7312:'ओं',7334:'क्त',7349:'ट्ट',7350:'ट्ठ',7352:'ठ्ठ',
7354:'ड्ढ',7367:'द्व',7373:'द्ध',7374:'द्द',7377:'द्म',7378:'द्य',7385:'प्त',7390:'व्य',7397:'ष्ट',7398:'ष्ट्र',7405:'ह्य'}
for g,c in {7059:'क',7061:'ग',7062:'घ',7069:'ट',7071:'ड',7074:'त',7076:'द',7079:'प',7081:'ब',7082:'भ',7083:'म',7087:'व',7088:'श',7090:'स',7091:'ह'}.items(): M[g]=c+H+'र'
REPH={6981:'',7287:'े',7278:'ी',7299:'ो',7300:'ों',7304:'ं'}
PRE={1439:'',7407:'',7408:'',7410:'ं',7412:'ं'}; PREREPH={7414:'',7416:''}
CONS='[\u0915-\u0939\u0958-\u095f]'
SYL=re.compile(f'(?:{CONS}\u093c?{H})*{CONS}\u093c?[\u093e-\u094c\u0901-\u0903]*$')

def decode(chars):
    out='';pend=None;unk=[]
    for u,g,t in chars:  # t: ToUnicode text
        if g in PRE or g in PREREPH:
            pend=(g in PREREPH, PRE.get(g,'')); continue
        if g in REPH:
            out=re.sub(' (?=[\u093e-\u094c\u0901-\u0903])','',out)
            m=SYL.search(out)
            if m: out=out[:m.start()]+'र'+H+out[m.start():]+REPH[g]
            else: out+='⁇'
            continue
        s=M.get(g,t)
        if '\ufffd' in s: s='⁇'
        out+=s
        if pend and re.search(f'{CONS}\u093c?$',s):
            reph,an=pend
            if reph:
                m=SYL.search(out); out=out[:m.start()]+'र'+H+out[m.start():]
            out+='ि'+an; pend=None
    if pend: out+='⁇'
    return re.sub(' (?=[\u093e-\u094d\u0901-\u0903])','',out)

def lines(pno,page):
    sep=[d['rect'].y0 for d in page.get_drawings() if d['rect'].height<1.5 and 100<d['rect'].width<200 and d['rect'].x0<90]
    sep=min(sep) if sep else 9999
    G={};n=0
    for s in page.get_texttrace():
        for i,c in enumerate(s['chars']):
            if c[1]<0: continue
            t=chr(c[0]) if c[0]>0 else '';j=i+1
            while j<len(s['chars']) and s['chars'][j][1]==-1: t+=chr(s['chars'][j][0]);j+=1
            key=(round(c[2][0],1),round(c[2][1],1),c[1])
            if key in G: G[key]['bold']=True; continue
            G[key]=dict(t=t,g=c[1],x=c[2][0],y=c[2][1],w=c[3][2]-c[3][0],r=c[3][2],size=s['size'],ar='Arial' in s['font'],bold='Bold' in s['font'],n=n);n+=1
    big=[g for g in G.values() if g['size']>7]
    L=[]
    for g in sorted(big,key=lambda g:g['y']):
        if L and g['y']-L[-1]['y']<4: L[-1]['g'].append(g)
        else: L.append(dict(y=g['y'],g=[g]))
    for g in G.values():
        if g['size']<=7:
            cand=[l for l in L if -1<l['y']-g['y']<8]
            if cand: min(cand,key=lambda l:abs(l['y']-g['y']))['g'].append(g)
    res=[]
    for l in L:
        key=lambda g:(g['x']-(1.0 if g['w']<0.1 else 0.4 if g['size']<=7 else 0),g['n'])
        it=sorted(l['g'],key=key)
        raw=''.join(g['t'] for g in it)
        if l['y']<60 and re.fullmatch(r'\s*\d*\s*',raw): continue
        keep=[]
        for i,g in enumerate(it):
            if g['t'] in (' ','\xa0'):
                prev=next((j for j in reversed(keep) if j['t'].strip() and j['w']>=0.1),None)
                nx=next((j for j in it[i+1:] if j['t'].strip() and j['w']>=0.1),None)
                if prev and nx and nx['x']-prev['r']<1.2: continue
            keep.append(g)
        text='';buf=[];px=None;i=0
        while i<len(keep):
            g=keep[i]
            if g['size']<=7:
                m=''
                while i<len(keep) and keep[i]['size']<=7: m+=keep[i]['t'];px=keep[i]['r'];i+=1
                text+=decode(buf);buf=[]
                if m.strip(): text+=f'⟦{m.strip()}⟧'
                continue
            if px is not None and g['w']>=0.1 and g['x']-px>2.2 and g['t']!=' ' and (not buf or buf[-1][0]!=' '): buf.append((' ',-2,' '))
            buf.append((g['t'],g['g'] if g['ar'] else -2,g['t']))
            if g['w']>=0.1: px=g['r']
            i+=1
        text+=decode(buf)
        text=re.sub(r'[ \xa0]+',' ',text).strip()
        if not text: continue
        ink=[g for g in keep if g['size']>7 and g['t'].strip()]
        if not ink: continue
        res.append(dict(p=pno,y=l['y'],x0=min(g['x'] for g in keep if g['t'].strip()),x1=max(g['r'] for g in keep if g['t'].strip()),text=text,
          bold=sum(g['bold'] for g in ink)/len(ink),size=max(g['size'] for g in ink),foot=l['y']>sep))
    return res

if __name__=='__main__':
    d=pymupdf.open(sys.argv[1] if len(sys.argv)>1 else 'IPC.pdf')
    A=[l for i,p in enumerate(d,1) for l in lines(i,p)]
    pickle.dump(A,open('lines.pkl','wb'))
    print(f'Decoded {len(A)} lines from {len(d)} pages into lines.pkl')

