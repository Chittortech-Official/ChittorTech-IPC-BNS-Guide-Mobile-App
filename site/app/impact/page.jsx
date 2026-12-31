import ImpactClient from './impact-client'
import { SITE_URL } from '../seo-data'

const url = `${SITE_URL}impact/`
const title = 'National Impact & Recognition — Nyaya Setu by ChittorTech'
const description =
  'From the historic city of Chittorgarh, Rajasthan: Nyaya Setu by ChittorTech makes Indian statutory legal knowledge accessible in Hindi and English across 6 laws and 1,294 section mappings.'

export const metadata = {
  metadataBase: new URL(SITE_URL),
  title,
  description,
  keywords: [
    'Nyaya Setu',
    'ChittorTech',
    'Chittorgarh Rajasthan legal technology',
    'Indian legal awareness initiative',
    'Bilingual legal reference India',
    'IPC BNS CrPC BNSS IEA BSA',
    'चित्तौड़गढ़ न्याय सेतु',
    'भारतीय विधिक जागरूकता',
  ],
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
        url: '/fort.webp',
        width: 1729,
        height: 910,
        alt: 'Chittorgarh Fort and Vijay Stambh illustration — Nyaya Setu by ChittorTech',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title,
    description,
    images: ['/fort.webp'],
  },
}

const impactSchema = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'BreadcrumbList',
      '@id': `${url}#breadcrumb`,
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: 'Home', item: SITE_URL },
        { '@type': 'ListItem', position: 2, name: 'National Impact & Recognition', item: url },
      ],
    },
    {
      '@type': 'WebPage',
      '@id': `${url}#webpage`,
      url,
      name: title,
      description,
      inLanguage: ['en', 'hi'],
      dateModified: '2026-12-31',
      isPartOf: { '@id': `${SITE_URL}#website` },
      publisher: { '@id': `${SITE_URL}#organization` },
      about: { '@id': `${SITE_URL}#app` },
      spatialCoverage: {
        '@type': 'Place',
        name: 'Chittorgarh, Rajasthan, India',
      },
      breadcrumb: { '@id': `${url}#breadcrumb` },
    },
  ],
}

export default function ImpactPage() {
  return (
    <>
      <ImpactClient />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(impactSchema) }} />
    </>
  )
}
