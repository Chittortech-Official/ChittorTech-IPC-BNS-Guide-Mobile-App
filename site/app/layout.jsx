import { preload } from 'react-dom'
import './base.css'
import './globals.css'

const url = 'https://nyayasetu.chittortech.in/'
const playUrl = 'https://play.google.com/store/apps/details?id=com.chittortech.police_legal_assistant'
const title = 'Nyaya Setu by ChittorTech — IPC, BNS, CrPC, BNSS, IEA & BSA App'
const description = 'Free, offline Android legal reference by ChittorTech for IPC, BNS, CrPC, BNSS, IEA & BSA in English and Hindi. Compare sections and search by incident.'

export const metadata = {
  metadataBase: new URL(url),
  title,
  description,
  alternates: { canonical: url },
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
    url,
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

const structuredData = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'Organization',
      '@id': `${url}#organization`,
      name: 'ChittorTech',
      url: 'https://chittortech.in/',
      email: 'contact@chittortech.in',
      logo: {
        '@type': 'ImageObject',
        url: `${url}ct-tab-192.png`,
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
      '@id': `${url}#website`,
      url,
      name: 'Nyaya Setu by ChittorTech',
      alternateName: 'न्याय सेतु | चित्तौड़टेक',
      inLanguage: ['en', 'hi'],
      publisher: { '@id': `${url}#organization` },
    },
    {
      '@type': 'ImageObject',
      '@id': `${url}#hero-image`,
      url: `${url}court.webp`,
      contentUrl: `${url}court.webp`,
      width: 1705,
      height: 922,
      caption: 'Illustration of the Supreme Court of India',
    },
    {
      '@type': 'BreadcrumbList',
      '@id': `${url}#breadcrumb`,
      itemListElement: [
        {
          '@type': 'ListItem',
          position: 1,
          name: 'Home',
          item: url,
        },
      ],
    },
    {
      '@type': 'WebPage',
      '@id': `${url}#webpage`,
      url,
      name: title,
      description,
      inLanguage: 'en',
      dateModified: '2026-12-31',
      isPartOf: { '@id': `${url}#website` },
      about: { '@id': `${url}#app` },
      primaryImageOfPage: { '@id': `${url}#hero-image` },
      breadcrumb: { '@id': `${url}#breadcrumb` },
    },
    {
      '@type': ['SoftwareApplication', 'MobileApplication'],
      '@id': `${url}#app`,
      name: 'Nyaya Setu',
      alternateName: ['ChittorTech Nyaya Setu', 'NyayaSetu by ChittorTech', 'चित्तौड़टेक न्याय सेतु'],
      description,
      url,
      operatingSystem: 'Android',
      applicationCategory: 'ReferenceApplication',
      inLanguage: ['en', 'hi'],
      isAccessibleForFree: true,
      downloadUrl: playUrl,
      installUrl: playUrl,
      screenshot: `${url}court.webp`,
      offers: {
        '@type': 'Offer',
        price: '0',
        priceCurrency: 'INR',
      },
      author: { '@id': `${url}#organization` },
      publisher: { '@id': `${url}#organization` },
    },
    {
      '@type': 'FAQPage',
      '@id': `${url}#faq`,
      mainEntity: [
        {
          '@type': 'Question',
          name: 'What is Nyaya Setu?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'Nyaya Setu is an independent Android reference app by ChittorTech covering IPC, BNS, CrPC, BNSS, IEA and BSA.',
          },
        },
        {
          '@type': 'Question',
          name: 'Is the app free?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'Yes. The app is free to download and use, with no advertising.',
          },
        },
        {
          '@type': 'Question',
          name: 'Can I use it on an iPhone?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'Nyaya Setu is currently available on Android. An iOS version is coming soon.',
          },
        },
        {
          '@type': 'Question',
          name: 'Is this an official government app?',
          acceptedAnswer: {
            '@type': 'Answer',
            text: 'No. ChittorTech is independent and has no government affiliation or endorsement. For authoritative texts, consult official publications.',
          },
        },
      ],
    },
  ],
}

export default function Layout({ children }) {
  preload('/court.webp', { as: 'image', fetchPriority: 'high' })
  preload('/manrope-latin-wght-normal.woff2', { as: 'font', type: 'font/woff2', crossOrigin: 'anonymous' })
  preload('/newsreader-latin-wght-normal.woff2', { as: 'font', type: 'font/woff2', crossOrigin: 'anonymous' })
  return (
    <html lang="en" translate="no" className="notranslate">
      <body>
        {children}
        <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(structuredData) }} />
      </body>
    </html>
  )
}
