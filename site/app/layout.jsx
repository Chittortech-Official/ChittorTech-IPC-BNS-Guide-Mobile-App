import { preload } from 'react-dom'
import './base.css'
import './globals.css'
import { LanguageProvider } from './lang-context'
import { PLAY_URL, SITE_URL } from './seo-data'

const title = 'Nyaya Setu by ChittorTech — IPC, BNS, CrPC, BNSS, IEA & BSA Guide'
const description =
  'Free, ad-free, offline Android legal reference by ChittorTech for BNS, BNSS, BSA, IPC, CrPC & Indian Evidence Act in English and Hindi. Compare old-to-new sections and explore India’s legal heritage.'

export const metadata = {
  metadataBase: new URL(SITE_URL),
  title,
  description,
  keywords: [
    'Nyaya Setu',
    'ChittorTech Nyaya Setu',
    'Bharatiya Nyaya Sanhita 2023',
    'IPC to BNS section mapping',
    'CrPC to BNSS comparison',
    'Indian Evidence Act to BSA comparison',
    'New criminal laws of India',
    'Indian legal reference app',
    'भारतीय न्याय संहिता',
    'आईपीसी और बीएनएस में अंतर',
  ],
  alternates: { canonical: SITE_URL },
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      'max-image-preview': 'large',
      'max-snippet': -1,
      'max-video-preview': -1,
    },
  },
  openGraph: {
    type: 'website',
    siteName: 'Nyaya Setu by ChittorTech',
    locale: 'en_IN',
    alternateLocale: ['hi_IN'],
    title,
    description,
    url: SITE_URL,
    images: [
      {
        url: '/court.webp',
        width: 1705,
        height: 922,
        alt: 'Illustration of the Supreme Court of India — Nyaya Setu by ChittorTech',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title,
    description,
    images: ['/court.webp'],
  },
  icons: {
    icon: [16, 32, 48].map((n) => ({ url: '/ct-tab-' + n + '.png', sizes: n + 'x' + n, type: 'image/png' })),
    apple: '/ct-tab-192.png',
  },
  other: { google: 'notranslate' },
}

const siteSchema = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'Organization',
      '@id': `${SITE_URL}#organization`,
      name: 'ChittorTech',
      url: 'https://chittortech.in/',
      email: 'contact@chittortech.in',
      logo: {
        '@type': 'ImageObject',
        url: `${SITE_URL}ct-tab-192.png`,
        width: 192,
        height: 192,
      },
      address: {
        '@type': 'PostalAddress',
        addressLocality: 'Chittorgarh',
        addressRegion: 'Rajasthan',
        addressCountry: 'IN',
      },
    },
    {
      '@type': 'WebSite',
      '@id': `${SITE_URL}#website`,
      url: SITE_URL,
      name: 'Nyaya Setu by ChittorTech',
      alternateName: ['ChittorTech Nyaya Setu', 'न्याय सेतु | चित्तौड़टेक'],
      inLanguage: ['en', 'hi'],
      publisher: { '@id': `${SITE_URL}#organization` },
    },
    {
      '@type': ['SoftwareApplication', 'MobileApplication'],
      '@id': `${SITE_URL}#app`,
      name: 'Nyaya Setu',
      alternateName: ['ChittorTech Nyaya Setu', 'NyayaSetu by ChittorTech', 'चित्तौड़टेक न्याय सेतु'],
      description,
      url: SITE_URL,
      operatingSystem: 'Android',
      applicationCategory: 'ReferenceApplication',
      inLanguage: ['en', 'hi'],
      isAccessibleForFree: true,
      downloadUrl: PLAY_URL,
      installUrl: PLAY_URL,
      screenshot: `${SITE_URL}court.webp`,
      offers: {
        '@type': 'Offer',
        price: '0',
        priceCurrency: 'INR',
      },
      author: { '@id': `${SITE_URL}#organization` },
      publisher: { '@id': `${SITE_URL}#organization` },
    },
  ],
}

export default function Layout({ children }) {
  preload('/manrope-latin-wght-normal.woff2', { as: 'font', type: 'font/woff2', crossOrigin: 'anonymous' })
  preload('/newsreader-latin-wght-normal.woff2', { as: 'font', type: 'font/woff2', crossOrigin: 'anonymous' })
  return (
    <html lang="en" translate="no" className="notranslate">
      <head>
        <script
          dangerouslySetInnerHTML={{
            __html:
              "try{if(localStorage.getItem('nyaya-v2-lang')==='hi'){if(typeof CSSStyleSheet==='function'&&'adoptedStyleSheets'in document){var s=new CSSStyleSheet();s.replaceSync('.bi-en{display:none!important}.bi-hi{display:revert!important}:is(h1,h2,h3,.brand,.eyebrow){letter-spacing:0;line-height:1.3}:is(h1,h2,h3){font-family:KalamSerif,var(--serif);font-weight:630}em{font-style:normal}');window.__nyayaPrePaintSheet=s;document.adoptedStyleSheets=[].concat(Array.prototype.slice.call(document.adoptedStyleSheets||[]),[s])}var p=location.pathname.replace(/\\/+$/,'')||'/';var t={'/':'\\u0928\\u094d\\u092f\\u093e\\u092f \\u0938\\u0947\\u0924\\u0941 | \\u091a\\u093f\\u0924\\u094d\\u0924\\u094c\\u0921\\u093c\\u091f\\u0947\\u0915 \\u2014 BNS, BNSS, BSA, IPC, CrPC \\u0935 IEA \\u0917\\u093e\\u0907\\u0921','/impact':'\\u0930\\u093e\\u0937\\u094d\\u091f\\u094d\\u0930\\u0940\\u092f \\u092a\\u094d\\u0930\\u092d\\u093e\\u0935 \\u090f\\u0935\\u0902 \\u092a\\u0939\\u091a\\u093e\\u0928 \\u2014 \\u0928\\u094d\\u092f\\u093e\\u092f \\u0938\\u0947\\u0924\\u0941 | \\u091a\\u093f\\u0924\\u094d\\u0924\\u094c\\u0921\\u093c\\u091f\\u0947\\u0915','/gallery':'\\u092d\\u093e\\u0930\\u0924\\u0940\\u092f \\u0935\\u093f\\u0927\\u093f\\u0915 \\u090f\\u0935\\u0902 \\u0938\\u0902\\u0935\\u0948\\u0927\\u093e\\u0928\\u093f\\u0915 \\u0935\\u093f\\u0930\\u093e\\u0938\\u0924 \\u0926\\u0940\\u0930\\u094d\\u0918\\u093e \\u2014 \\u0928\\u094d\\u092f\\u093e\\u092f \\u0938\\u0947\\u0924\\u0941 | \\u091a\\u093f\\u0924\\u094d\\u0924\\u094c\\u0921\\u093c\\u091f\\u0947\\u0915','/faq':'\\u0905\\u0915\\u094d\\u0938\\u0930 \\u092a\\u0942\\u091b\\u0947 \\u0917\\u090f \\u0938\\u0935\\u093e\\u0932 | \\u0928\\u094d\\u092f\\u093e\\u092f \\u0938\\u0947\\u0924\\u0941 \\u2014 \\u091a\\u093f\\u0924\\u094d\\u0924\\u094c\\u0921\\u093c\\u091f\\u0947\\u0915','/acknowledgements':'\\u091a\\u093f\\u0924\\u094d\\u0924\\u094c\\u0921\\u093c\\u0917\\u0922\\u093c \\u092a\\u0941\\u0932\\u093f\\u0938 \\u0915\\u093e \\u0935\\u093f\\u0936\\u0947\\u0937 \\u0906\\u092d\\u093e\\u0930 | \\u0928\\u094d\\u092f\\u093e\\u092f \\u0938\\u0947\\u0924\\u0941 | \\u091a\\u093f\\u0924\\u094d\\u0924\\u094c\\u0921\\u093c\\u091f\\u0947\\u0915'};if(t[p])document.title=t[p]}}catch{}",
          }}
        />
      </head>
      <body>
        <LanguageProvider>{children}</LanguageProvider>
        <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(siteSchema) }} />
      </body>
    </html>
  )
}
