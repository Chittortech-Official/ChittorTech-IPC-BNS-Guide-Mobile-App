
import './base.css'
import './globals.css'
const url='https://nyayasetu.chittortech.in/'
const title='न्याय सेतु | चित्तौड़टेक'
const description='IPC, BNS, CrPC, BNSS, IEA और BSA की धाराएँ हिंदी और अंग्रेज़ी में खोजें। ChittorTech न्याय सेतु Android पर निःशुल्क उपलब्ध है।'
export const metadata={
  metadataBase:new URL(url),title,description,alternates:{canonical:url},
  openGraph:{title,description,url,images:[{url:'/court.webp',width:1705,height:922,alt:'Illustration of the Supreme Court of India'}]},
  twitter:{card:'summary_large_image',title,description,images:['/court.webp']},
  icons:{icon:[16,32,48].map(n=>({url:'/ct-tab-'+n+'.png',sizes:n+'x'+n,type:'image/png'})),apple:'/ct-tab-192.png'},
  other:{google:'notranslate'}
}
const app={'@context':'https://schema.org','@type':'MobileApplication',name:'ChittorTech Nyaya Setu',alternateName:'चित्तौड़टेक न्याय सेतु',description,url,operatingSystem:'Android',applicationCategory:'ReferenceApplication',inLanguage:['en','hi'],downloadUrl:'https://play.google.com/store/apps/details?id=com.chittortech.police_legal_assistant',offers:{'@type':'Offer',price:0,priceCurrency:'INR'},publisher:{'@type':'Organization',name:'ChittorTech',url:'https://chittortech.in'}}
export default function Layout({children}){
 return <html lang="hi" translate="no" className="notranslate"><body>{children}<script type="application/ld+json" dangerouslySetInnerHTML={{__html:JSON.stringify(app)}}/></body></html>
}
