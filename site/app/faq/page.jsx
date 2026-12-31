import FaqClient from './faq-client'
import { FAQ_ITEMS, SITE_URL } from '../seo-data'

const url = `${SITE_URL}faq/`
const title = 'Frequently Asked Questions | Nyaya Setu by ChittorTech'
const description =
  "Find answers about Nyaya Setu, BNS, BNSS, BSA, IPC, CrPC, Indian Evidence Act, constitutional heritage and India's criminal law reforms. An independent educational initiative by ChittorTech."

export const metadata = {
  metadataBase: new URL(SITE_URL),
  title,
  description,
  keywords: [
    'Nyaya Setu FAQ',
    'What is Bharatiya Nyaya Sanhita',
    'Difference between IPC and BNS',
    'What is BNSS',
    'What is Bharatiya Sakshya Adhiniyam',
    'Supreme Court of India constitutional role',
    'Samvidhan Sadan history',
    'भारतीय न्याय संहिता सवाल जवाब',
    'आईपीसी और बीएनएस में अंतर',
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
        url: '/court.webp',
        width: 1705,
        height: 922,
        alt: 'Nyaya Setu by ChittorTech — Indian Legal Reference & Constitutional Heritage FAQs',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title,
    description,
    images: ['/court.webp'],
  },
}

const faqSchema = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'BreadcrumbList',
      '@id': `${url}#breadcrumb`,
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: 'Home', item: SITE_URL },
        { '@type': 'ListItem', position: 2, name: 'Frequently Asked Questions', item: url },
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
    {
      '@type': 'FAQPage',
      '@id': `${url}#faq`,
      mainEntity: FAQ_ITEMS.map((item) => ({
        '@type': 'Question',
        name: item.qEn,
        acceptedAnswer: {
          '@type': 'Answer',
          text: item.aEn,
        },
      })),
    },
  ],
}

export default function FaqPage() {
  return (
    <>
      <FaqClient />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(faqSchema) }} />
    </>
  )
}

