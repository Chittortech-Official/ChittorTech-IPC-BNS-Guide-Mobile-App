'use client'
import {useState,useRef,useEffect} from 'react'
import Link from 'next/link'
import {ArrowLeftRight,ArrowUp,Search,WifiOff,UserRoundCheck,Copy,Mail,Flag,ExternalLink,Check} from 'lucide-react'
import gsap from 'gsap'
import {useGSAP} from '@gsap/react'
import {ScrollTrigger} from 'gsap/ScrollTrigger'
gsap.registerPlugin(ScrollTrigger,useGSAP)
const rows=[
 [
  {
   nums:['378','303(1)'],
   titles:['Theft','चोरी'],
   descs:[
    ['Dishonest intention to move movable property out of any person’s possession without consent.','किसी व्यक्ति के कब्जे से उसकी सम्मति के बिना बेईमानी से चल संपत्ति हटाना।'],
    ['Defines theft under sub-section (1); Section 303 consolidates definition and punishments in BNS.','उपधारा (1) में चोरी की परिभाषा; BNS धारा 303 परिभाषा और दंड को एक साथ संकलित करती है।'],
   ],
   badge:['Many-to-One','अनेक-से-एक'],
   note:['NCRB Sankalan: BNS Section 303(1) corresponds to IPC Section 378 (marked Change in comparative tables).','NCRB संकलन: BNS धारा 303(1) का मिलान IPC धारा 378 से है (तुलना तालिका में परिवर्तन चिह्नित)।'],
  },
  {
   nums:['415','318(1)'],
   titles:['Cheating','छल'],
   descs:[
    ['Deceiving a person and fraudulently or dishonestly inducing delivery or retention of property, or harmful acts/omissions.','प्रवंचना द्वारा कपटपूर्वक या बेईमानी से संपत्ति परिदान या किसी कार्य-लोप के लिए उत्प्रेरित करना।'],
    ['Defines cheating under sub-section (1); Section 318 consolidates cheating and its penalties in BNS.','उपधारा (1) में छल की परिभाषा; धारा 318 छल और उसके दंड के उपबंधों को समेकित करती है।'],
   ],
   badge:['Many-to-One','अनेक-से-एक'],
   note:['NCRB Sankalan: BNS Section 318(1) corresponds to IPC Section 415 (marked Change in comparative tables).','NCRB संकलन: BNS धारा 318(1) का मिलान IPC धारा 415 से है (तुलना तालिका में परिवर्तन चिह्नित)।'],
  },
  {
   nums:['503','351(1)'],
   titles:['Criminal intimidation','आपराधिक अभित्रास'],
   descs:[
    ['Threatening injury to person, reputation, or property to cause alarm or compel any unlawful act or omission.','शरीर, ख्याति या संपत्ति को क्षति की धमकी देकर संत्रास कारित करना या अनुचित कार्य कराना।'],
    ['Defines criminal intimidation under sub-section (1), extending threats to "by any means" under Section 351.','धारा 351(1) में "किसी भी साधन द्वारा" क्षति की धमकी देने सहित आपराधिक अभित्रास की परिभाषा।'],
   ],
   badge:['Many-to-One','अनेक-से-एक'],
   note:['NCRB Sankalan: BNS Section 351(1) corresponds to IPC Section 503.','NCRB संकलन: BNS धारा 351(1) का मिलान IPC धारा 503 से है।'],
  },
 ],
 [
  {
   nums:['154','173'],
   titles:['Information in cognizable cases','संज्ञेय मामलों में इत्तिला'],
   descs:[
    ['Oral or written information of a cognizable offence reduced to writing by the police station officer-in-charge.','पुलिस थाने के भारसाधक अधिकारी द्वारा संज्ञेय अपराध की मौखिक या लिखित इत्तिला दर्ज करना।'],
    ['Adds jurisdiction-neutral FIR (Zero FIR), electronic communication (e-FIR signed in 3 days), and 14-day preliminary enquiry with DSP permission for 3 to <7 year offences.','अपराध क्षेत्र से निरपेक्ष Zero FIR, इलेक्ट्रॉनिक संसूचना (e-FIR, 3 दिन में हस्ताक्षर) एवं 3 से <7 वर्ष अपराधों में DSP अनुमति से 14-दिन प्रारंभिक जांच का उपबंध।'],
   ],
   badge:['Modified / Partial','आंशिक / संशोधित'],
   note:['BNSS Section 173 corresponds to CrPC Section 154 while introducing Zero FIR, e-FIR, and preliminary enquiry procedures.','BNSS धारा 173 का मिलान CrPC धारा 154 से है; इसमें Zero FIR, e-FIR और प्रारंभिक जांच के नए प्रावधान हैं।'],
  },
  {
   nums:['161','180'],
   titles:['Examination of witnesses by police','पुलिस द्वारा साक्षियों की परीक्षा'],
   descs:[
    ['Empowers investigating police officers to orally examine persons acquainted with the facts and circumstances of a case.','अन्वेषण करने वाले पुलिस अधिकारी को मामले के तथ्यों से परिचित व्यक्ति की मौखिक परीक्षा करने की शक्ति।'],
    ['Continues oral police examination of witnesses during investigation with updated BNSS procedural framework.','अन्वेषण के दौरान पुलिस द्वारा साक्षियों की मौखिक परीक्षा से संबंधित अद्यतन प्रक्रियात्मक प्रावधान।'],
   ],
   badge:['Modified / Partial','आंशिक / संशोधित'],
   note:['BNSS Section 180 corresponds to CrPC Section 161 with procedural modifications.','BNSS धारा 180 का मिलान प्रक्रियात्मक संशोधनों सहित CrPC धारा 161 से है।'],
  },
 ],
 [
  {
   nums:['17','15'],
   titles:['Admission defined','स्वीकृति की परिभाषा'],
   descs:[
    ['An oral or documentary statement suggesting any inference as to a fact in issue or relevant fact.','वह मौखिक या दस्तावेजी कथन जो किसी विवाद्यक या सुसंगत तथ्य के बारे में कोई अनुमान इंगित करता है।'],
    ['Defines admission as an oral, documentary, or "electronic form" statement suggesting an inference.','विवाद्यक या सुसंगत तथ्य के संदर्भ में मौखिक, दस्तावेजी या "इलेक्ट्रॉनिक रूप" में अन्तर्विष्ट कथन।'],
   ],
   badge:['One-to-One','एक-से-एक'],
   note:['NCRB Sankalan maps BSA Section 15 directly to IEA Section 17 (explicitly incorporating electronic form).','NCRB संकलन के अनुसार BSA धारा 15 का सीधा मिलान IEA धारा 17 से है (इलेक्ट्रॉनिक रूप के स्पष्ट उल्लेख सहित)।'],
  },
  {
   nums:['101','104'],
   titles:['Burden of proof','सबूत का भार'],
   descs:[
    ['Whoever desires a Court judgment on asserted legal rights or liabilities must prove those asserted facts exist.','जो व्यक्ति अभिकथित विधिक अधिकार या दायित्व पर न्यायालय का निर्णय चाहता है, उसे उन तथ्यों को साबित करना होगा।'],
    ['Retains the foundational rule placing the burden of proving asserted facts on the party seeking judgment.','विधिक अधिकार या दायित्व के लिए अभिकथित तथ्यों को साबित करने का भार पक्षकार पर निर्धारित करने का नियम।'],
   ],
   badge:['One-to-One','एक-से-एक'],
   note:['NCRB Sankalan maps BSA Section 104 directly to IEA Section 101.','NCRB संकलन के अनुसार BSA धारा 104 का सीधा मिलान IEA धारा 101 से है।'],
  },
 ],
]
const samples=[
 ['My phone was stolen','मेरा मोबाइल चोरी हो गया','theft|stolen|chori|चोरी|चुरा'],
 ['I was cheated online','मेरे साथ ऑनलाइन धोखाधड़ी हुई','cheat|fraud|scam|dhok|धोखा|ठगी|छल'],
 ['Someone threatened me','मुझे धमकी मिली','threat|dhamki|धमक']
]
function Reference({t}){
 return <small className="caution">{t('Topic links only. Wording and scope may differ. Check the text on ','ये विषय के आधार पर दिए गए संदर्भ हैं। शब्द और दायरा अलग हो सकते हैं। मूल पाठ देखें — ')}<a target="_blank" rel="noopener noreferrer" href="https://www.indiacode.nic.in/">{t('India Code','इंडिया कोड')} <ExternalLink size={13}/></a></small>
}
export function Converter({t,hi=false,pair,current}){
 const [reversed,reverse]=useState(false),[index,pick]=useState(0)
 const list=rows[pair], item=list[index],a=Number(reversed),b=1-a
 const node=useRef(null)
 useGSAP(()=>{if(!matchMedia('(prefers-reduced-motion: reduce)').matches)gsap.from('.conversion strong',{y:8,opacity:.3,duration:.32,stagger:.06})},{scope:node,dependencies:[index,reversed],revertOnUpdate:true})
 return <div className="wrap converter" ref={node}>
 <div className="eyebrow">{t('Try a section comparison','धारा मिलान आज़माएँ')}</div>
 <div className="conversion">
 <label><small>{t('From','से')} · {current[a+1]}</small>
 <select className="bi-en" value={index} onChange={e=>pick(+e.target.value)}>{list.map((r,i)=><option key={i} value={i}>{current[a+1]} {r.nums[a]} · {r.titles[0]}</option>)}</select>
 <select className="bi-hi" lang="hi" value={index} onChange={e=>pick(+e.target.value)}>{list.map((r,i)=><option key={i} value={i}>{current[a+1]} {r.nums[a]} · {r.titles[1]}</option>)}</select></label>
 <button type="button" onClick={()=>reverse(!reversed)} aria-label={hi?'दिशा बदलें':'Reverse direction'}><ArrowLeftRight/></button>
 <div aria-live="polite"><small>{t('Corresponding','संबंधित')} · {current[b+1]}</small><strong>{current[b+1]} {item.nums[b]} · {t(item.titles[0],item.titles[1])}</strong></div>
 </div>
 <div className="conversion-brief" aria-live="polite">
  <div className="conversion-brief-grid">
   <div className="conversion-brief-col">
    <small>{t('Selected Provision','चयनित प्रावधान')} · {current[a+1]} {item.nums[a]}</small>
    <p>{t(item.descs[a][0],item.descs[a][1])}</p>
   </div>
   <div className="conversion-brief-col">
    <small>{t('Related Provision','संबंधित प्रावधान')} · {current[b+1]} {item.nums[b]}</small>
    <p>{t(item.descs[b][0],item.descs[b][1])}</p>
   </div>
  </div>
  <div className="conversion-brief-foot">
   <span className="compare-badge">{t(item.badge[0],item.badge[1])}</span>
   <p>{t(item.note[0],item.note[1])}</p>
  </div>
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
 <form onSubmit={find}><input className="bi-en" aria-label={hi?'घटना का उदाहरण':'Example incident'} maxLength={140} value={text} onChange={e=>{setText(e.target.value);setResult(null)}} placeholder="Try “phone theft”" autoComplete="off"/><input className="bi-hi" lang="hi" aria-label={hi?'घटना का उदाहरण':'Example incident'} maxLength={140} value={text} onChange={e=>{setText(e.target.value);setResult(null)}} placeholder="जैसे “मोबाइल चोरी”" autoComplete="off"/><button type="submit" aria-label={hi?'खोजें':'Search'}><Search size={21}/></button></form>
 <div className="topics">{samples.map(([en,h],i)=><button type="button" key={i} aria-pressed={result===i} onClick={()=>{setText(hi?h:en);setResult(i)}}>{t(['Theft','Fraud','Threats'][i],['चोरी','धोखाधड़ी','धमकी'][i])}</button>)}</div>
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
export function IndiaFlag({ className = 'india-flag', width = 36, height = 24 }){
 return <svg className={className} width={width} height={height} viewBox="0 0 27 18" aria-hidden="true">
  <rect width="27" height="6" y="0" fill="#FF9933"/>
  <rect width="27" height="6" y="6" fill="#FFFFFF"/>
  <rect width="27" height="6" y="12" fill="#138808"/>
  <circle cx="13.5" cy="9" r="2.1" fill="none" stroke="#000080" strokeWidth="0.45"/>
  <circle cx="13.5" cy="9" r="0.35" fill="#000080"/>
  {Array.from({length:12},(_,i)=>{
   const deg=i*15
   return <line key={i} x1="13.5" y1="6.95" x2="13.5" y2="11.05" stroke="#000080" strokeWidth="0.24" transform={`rotate(${deg} 13.5 9)`}/>
  })}
  <rect x="0.2" y="0.2" width="26.6" height="17.6" rx="1.2" fill="none" stroke="#102840" strokeOpacity="0.22" strokeWidth="0.4"/>
 </svg>
}

export function Outreach({t}){
 return <div className="footer-identity">
  <IndiaFlag/>
  <strong className="footer-made-title">{t('Made in Chittorgarh. Built for India.','चित्तौड़गढ़ में निर्मित। भारत के लिए समर्पित।')}</strong>
  <p className="footer-tagline">{t('Indian Innovation · Legal Awareness · Digital Empowerment','भारतीय नवाचार · विधिक जागरूकता · डिजिटल सशक्तिकरण')}</p>
 </div>
}

export function SiteFooter({t,hi=false,openPolicy,topHref='#home',brandHref='https://chittortech.in/'}){
 const [year,setYear]=useState(2026)
 const [status,setStatus]=useState(0)
 const [share,setShare]=useState(play)
 useEffect(()=>{
  setYear(new Date().getFullYear())
  if(location.hostname===new URL(url).hostname)setShare(url)
 },[])
 return <footer className="site-footer"><div className="wrap">
 <Outreach t={t}/>
 <div className="bottom footer-main">
  <a className="brand" href={brandHref} aria-label={hi?'चित्तौड़टेक — न्याय सेतु':'ChittorTech — Nyaya Setu'}>
   <span className="logo"><img src="/ct-tab-192.png" alt="" width="52" height="52"/></span>
   <span>{t('ChittorTech','चित्तौड़टेक')}<small>{t('Nyaya Setu','न्याय सेतु')}</small></span>
  </a>
  <div className="footer-columns">
   <nav className="footer-links" aria-label={hi?'फ़ुटर लिंक':'Footer links'}>
    <a href="https://chittortech.in/" target="_blank" rel="noopener noreferrer">{t('chittortech.in','chittortech.in')}</a>
    <Link className="privacy" href="/privacy-policy">{t('Privacy policy','गोपनीयता नीति')}</Link>
    <a href={play} target="_blank" rel="noopener noreferrer">{t('Google Play','गूगल प्ले')}</a>
   </nav>
   <div className="outreach-actions">
    <button type="button" onClick={async()=>{try{await navigator.clipboard.writeText(share);setStatus(1)}catch{setStatus(2)}}}>{status===1?<Check size={15}/>:<Copy size={15}/>}{status===1?t('Copied','कॉपी हो गया'):t('Copy link','लिंक कॉपी करें')}</button>
    <a href="mailto:contact@chittortech.in"><Mail size={15}/>{t('Contact','संपर्क')}</a>
    <a href={'mailto:contact@chittortech.in?subject='+encodeURIComponent(hi?'न्याय सेतु में सुधार':'Nyaya Setu correction')+'&body='+encodeURIComponent(hi?'कानून और धारा संख्या: \nसुझाया गया सुधार: \nस्रोत: ':'Act and section number: \nSuggested correction: \nSource: ')}><Flag size={15}/>{t('Report an error','त्रुटि बताएँ')}</a>
    <a className="top" href={topHref} aria-label={hi?'ऊपर जाएँ':'Back to top'}><ArrowUp size={15}/><span>{t('Back to top','ऊपर जाएँ')}</span></a>
   </div>
   {status===2&&<input className="footer-copy-input" aria-label={hi?'लिंक':'Link'} value={share} readOnly onFocus={e=>e.target.select()}/>}
  </div>
 </div>
 <div className="footer-legal">
  <p>{t('Independent educational resource by ChittorTech. No government affiliation or endorsement. For general information only. Consult a qualified lawyer for legal advice.','चित्तौड़टेक का स्वतंत्र शैक्षिक संसाधन। कोई सरकारी संबद्धता या समर्थन नहीं है। केवल सामान्य जानकारी के लिए। कानूनी सलाह के लिए योग्य वकील से संपर्क करें।')}</p>
  <small className="footer-copy">© {year} {t('ChittorTech. All rights reserved.','चित्तौड़टेक। सर्वाधिकार सुरक्षित।')}</small>
 </div>
 </div></footer>
}
