import { preload } from 'react-dom'
import './base.css'
import './globals.css'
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
      <body>
        {children}
        <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(siteSchema) }} />
      </body>
    </html>
  )
}
