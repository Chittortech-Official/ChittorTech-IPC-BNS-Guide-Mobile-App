import AcknowledgementsClient from './acknowledgements-client'
import { SITE_URL } from '../seo-data'

const url = `${SITE_URL}acknowledgements/`
const title = 'Acknowledgements — Chittorgarh Police | Nyaya Setu by ChittorTech'
const description =
  'Sincere gratitude from ChittorTech to the leadership, officers, and personnel of Chittorgarh Police for their practical insights and encouragement during the development of Nyaya Setu.'

export const metadata = {
  metadataBase: new URL(SITE_URL),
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
        url: '/fort.webp',
        width: 1400,
        height: 900,
        alt: 'Chittorgarh Fort and Vijay Stambh illustration — ChittorTech Acknowledgements',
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

const acknowledgementsSchema = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'BreadcrumbList',
      '@id': `${url}#breadcrumb`,
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: 'Home', item: SITE_URL },
        { '@type': 'ListItem', position: 2, name: 'Acknowledgements', item: url },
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
      isPartOf: { '@id': `${SITE_URL}#website` },
      publisher: { '@id': `${SITE_URL}#organization` },
      breadcrumb: { '@id': `${url}#breadcrumb` },
    },
  ],
}

export default function AcknowledgementsPage() {
  return (
    <>
      <AcknowledgementsClient />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(acknowledgementsSchema) }} />
    </>
  )
}

