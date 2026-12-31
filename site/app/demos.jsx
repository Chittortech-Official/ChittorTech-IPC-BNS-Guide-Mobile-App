'use client'
import {useState,useRef,useEffect} from 'react'
import {ArrowLeftRight,Search,WifiOff,UserRoundCheck,Copy,Mail,Flag,ExternalLink,Check} from 'lucide-react'
import gsap from 'gsap'
import {useGSAP} from '@gsap/react'
import {ScrollTrigger} from 'gsap/ScrollTrigger'
gsap.registerPlugin(ScrollTrigger,useGSAP)
const rows=[
 [[378,303,'Theft','चोरी'],[415,318,'Cheating','छल'],[503,351,'Criminal intimidation','आपराधिक धमकी']],
 [[154,173,'Information in cognizable cases','संज्ञेय मामलों में सूचना'],[161,180,'Examination of witnesses by police','पुलिस द्वारा साक्षियों की परीक्षा']],
 [[17,15,'Admission defined','स्वीकृति की परिभाषा'],[101,104,'Burden of proof','सबूत का भार']]
]
const samples=[
 ['My phone was stolen','मेरा मोबाइल चोरी हो गया','theft|stolen|chori|चोरी|चुरा'],
 ['I was cheated online','मेरे साथ ऑनलाइन धोखाधड़ी हुई','cheat|fraud|scam|dhok|धोखा|ठगी|छल'],
 ['Someone threatened me','मुझे धमकी मिली','threat|dhamki|धमक']
]
function Reference({t}){
 return <small className="caution">{t('Topic links only. Wording and scope may differ. Check the text on ','ये विषय के आधार पर दिए गए संदर्भ हैं। शब्द और दायरा अलग हो सकते हैं। मूल पाठ देखें — ')}<a target="_blank" rel="noopener noreferrer" href="https://www.indiacode.nic.in/">{t('India Code','इंडिया कोड')} <ExternalLink size={13}/></a></small>
}
export function Converter({t,pair,current}){
 const [reversed,reverse]=useState(false),[index,pick]=useState(0)
 const list=rows[pair], item=list[index],a=Number(reversed),b=1-a
 const node=useRef(null)
 useGSAP(()=>{if(!matchMedia('(prefers-reduced-motion: reduce)').matches)gsap.from('.conversion strong',{y:8,opacity:.3,duration:.32,stagger:.06})},{scope:node,dependencies:[index,reversed],revertOnUpdate:true})
 return <div className="wrap converter" ref={node}>
 <div className="eyebrow">{t('Try a section comparison','धारा मिलान आज़माएँ')}</div>
 <div className="conversion">
 <label><small>{t('From','से')} · {current[a+1]}</small>
 <select value={index} onChange={e=>pick(+e.target.value)}>{list.map((r,i)=><option key={i} value={i}>{current[a+1]} {r[a]} · {t(r[2],r[3])}</option>)}</select></label>
 <button type="button" onClick={()=>reverse(!reversed)} aria-label={t('Reverse direction','दिशा बदलें')}><ArrowLeftRight/></button>
 <div aria-live="polite"><small>{t('Corresponding','संबंधित')} · {current[b+1]}</small><strong>{current[b+1]} {item[b]} · {t(item[2],item[3])}</strong></div>
 </div>
 <Reference t={t}/></div>
}
export function Stats({t}){
 const node=useRef(null)
 useGSAP(()=>{
 if(matchMedia('(prefers-reduced-motion: reduce)').matches)return
 node.current.querySelectorAll('b').forEach(el=>{
 const n=+el.dataset.n, obj={v:0}
 gsap.to(obj,{v:n,duration:1.35,ease:'power2.out',scrollTrigger:{trigger:node.current,start:'top 93%',once:true},onUpdate(){el.textContent=Math.round(obj.v).toLocaleString('en-IN')}})
 })
 },{scope:node})
 return <section ref={node} className="stats"><div className="wrap">
 {[[2364,'Section entries','धारा प्रविष्टियाँ'],[1294,'Mapping records','धारा मिलान रिकॉर्ड'],[6,'Acts','कानून'],[2,'Languages','भाषाएँ']].map(([n,en,hi])=><div key={n}><b data-n={n}>{n.toLocaleString('en-IN')}</b>{t(en,hi)}</div>)}
 <small>{t('Bundled offline database · 18 Dec 2026 · Six Acts (IPC, BNS, CrPC, BNSS, IEA, BSA) · Cross-check official Gazette & India Code','ऑफ़लाइन डेटाबेस · 18 दिसंबर 2026 · छह कानून (IPC, BNS, CrPC, BNSS, IEA, BSA) · आधिकारिक राजपत्र व इंडिया कोड से मिलान करें')}</small>
 </div></section>
}
export function Finder({t,hi}){
 const [text,setText]=useState(''),[result,setResult]=useState(0)
 const node=useRef(null)
 useEffect(()=>{
  if(result!==null&&result>=0&&samples[result]){
   const [en,h]=samples[result]
   setText(prev=>{
    if(!prev||prev===en||prev===h)return hi?h:en
    return prev
   })
  }
 },[hi,result])
 useGSAP(()=>{if(!matchMedia('(prefers-reduced-motion: reduce)').matches)gsap.from('.answer',{x:-10,opacity:.5,duration:.35})},{scope:node,dependencies:[result]})
 const r=rows[0][result]
 function find(e){
 e.preventDefault()
 const hits=samples.map((s,i)=>new RegExp(s[2],'i').test(text)?i:-1).filter(i=>i>=0)
 setResult(hits.length===1?hits[0]:-1)
 }
 return <section ref={node} id="incident" className="wrap finder"><div className="book"><img src="/book.webp" alt="" loading="lazy" width="1050" height="700"/></div>
 <div><div className="eyebrow">{t('Incident search · Demo','घटना खोज · डेमो')}</div>
 <h2>{t('What happened?','क्या हुआ था?')}</h2>
 <p>{t('Try one of three sample topics. Avoid personal details. Your search stays in this browser.','तीन नमूना विषयों में से चुनें या लिखें। निजी जानकारी न डालें। खोज इसी ब्राउज़र में होती है।')}</p>
 <form onSubmit={find}><input aria-label={t('Example incident','घटना का उदाहरण')} maxLength={140} value={text} onChange={e=>{setText(e.target.value);setResult(null)}} placeholder={t('Try “phone theft”','जैसे “मोबाइल चोरी”')} autoComplete="off"/><button type="submit" aria-label={t('Search','खोजें')}><Search size={21}/></button></form>
 <div className="topics">{samples.map(([en,h],i)=><button type="button" key={i} aria-pressed={result===i} onClick={()=>{setText(t(en,h));setResult(i)}}>{t(['Theft','Fraud','Threats'][i],['चोरी','धोखाधड़ी','धमकी'][i])}</button>)}</div>
 <div className="answer" aria-live="polite">{r?<><span>{t('Example','उदाहरण')} · {t(...samples[result].slice(0,2))}</span><strong>BNS {r[1]} · {t(r[2],r[3])}</strong><span>{t('Related reference','संबंधित संदर्भ')} · IPC {r[0]}</span></>:result===null?t('Select search or a sample.','खोज बटन दबाएँ या उदाहरण चुनें।'):t('No single example matched. Choose a topic above.','एक स्पष्ट मिलान नहीं मिला। ऊपर कोई एक विषय चुनें।')}</div>
 <small className="caution">{t('This keyword demo cannot determine which law applies.','यह सीमित शब्द खोज है। इससे किसी मामले में लागू धारा तय नहीं होती।')}</small></div></section>
}
export function Trust({t,open}){
 const [visible,setVisible]=useState(false)
 const animRef=useRef(null)
 useEffect(()=>{
  const el=animRef.current
  if(!el)return
  if(typeof IntersectionObserver==='undefined'){setVisible(true);return}
  const io=new IntersectionObserver(entries=>{
   if(entries[0])setVisible(entries[0].isIntersecting)
  },{threshold:0.15})
  io.observe(el)
  return ()=>io.disconnect()
 },[])
  return <section id="privacy" className="trust"><div className="wrap"><div>
  <div ref={animRef} className={`privacy-animation${visible?' is-visible':''}`}>
   <svg width="240" height="175" viewBox="0 0 240 175" aria-hidden="true">
    <g fill="none" stroke="#b28a51" strokeWidth="0.7" opacity="0.55">
     <circle cx="120" cy="84" r="76"/>
     <circle cx="120" cy="84" r="67" strokeDasharray="2 5"/>
    </g>
    <path className="privacy-shield-outline" d="M120 18 L173 38 V81 Q173 125 120 151 Q67 125 67 81 V38 Z" fill="#efb97914" stroke="#efb979" strokeWidth="2.2" strokeDasharray="400"/>
    <path d="M120 27 L164 44 V81 Q164 119 120 140 Q76 119 76 81 V44 Z" fill="none" stroke="#b28a51" strokeWidth="1" opacity="0.85"/>
    <g className="privacy-shield-lock" stroke="#fcf7ed" strokeWidth="2.5" fill="none">
     <rect x="101" y="75" width="38" height="32" rx="5"/>
     <path d="M108 75 V63 A12 12 0 0 1 132 63 V75"/>
     <circle cx="120" cy="87" r="3"/>
     <path d="M120 90 V98"/>
    </g>
   </svg>
  </div>
  <h2>{t('Your privacy,','आपकी गोपनीयता,')}<br/><em>{t('in your hands.','आपके हाथ में।')}</em></h2><button type="button" onClick={open}>{t('Read the app privacy policy','ऐप की गोपनीयता नीति पढ़ें')} ↗</button></div><div>
 {[[WifiOff,'Read and search offline','बिना इंटरनेट पढ़ें और खोजें','Use the built-in library even without a signal.','नेटवर्क न हो तब भी ऐप में कानून और धाराएँ खोजें।'],[UserRoundCheck,'No account or ads','न खाता, न विज्ञापन','Open the app and start reading without signing in.','बिना पंजीकरण के सीधे पढ़ना शुरू करें।']].map(([Icon,en,hi,a,b])=><article key={en}><Icon/><div><strong>{t(en,hi)}</strong><p>{t(a,b)}</p></div></article>)}</div></div></section>
}
const url='https://nyayasetu.chittortech.in/'
const play='https://play.google.com/store/apps/details?id=com.chittortech.police_legal_assistant'
export function Outreach({t}){
 const [status,setStatus]=useState(0)
 const [share,setShare]=useState(play)
 useEffect(()=>{if(location.hostname===new URL(url).hostname)setShare(url)},[])
 return <div className="outreach"><strong>{t('Made in Chittorgarh. Built for India.','चित्तौड़गढ़ में निर्मित। भारत को समर्पित।')}</strong>
 <div>
 <button type="button" onClick={async()=>{try{await navigator.clipboard.writeText(share);setStatus(1)}catch{setStatus(2)}}}>{status===1?<Check/>:<Copy/>}{status===1?t('Copied','कॉपी हो गया'):t('Copy link','लिंक कॉपी करें')}</button>
 <a href="mailto:contact@chittortech.in"><Mail/>{t('Contact','संपर्क')}</a><a href={'mailto:contact@chittortech.in?subject='+encodeURIComponent(t('Nyaya Setu correction','न्याय सेतु में सुधार'))+'&body='+encodeURIComponent(t('Act and section number: \nSuggested correction: \nSource: ','कानून और धारा संख्या: \nसुझाया गया सुधार: \nस्रोत: '))}><Flag/>{t('Report an error','त्रुटि बताएँ')}</a></div>
 {status===2&&<input aria-label={t('Link','लिंक')} value={share} readOnly onFocus={e=>e.target.select()}/>}</div>
}
