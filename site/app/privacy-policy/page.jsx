import PrivacyPolicyClient from './privacy-policy-client'
import { SITE_URL } from '../seo-data'

const url = `${SITE_URL}privacy-policy`
const title = 'Privacy Policy | Nyaya Setu by ChittorTech'
const description =
  'Official Privacy Policy for NyayaSetu by ChittorTech (com.chittortech.police_legal_assistant). Offline-first Indian criminal law reference covering IPC, BNS, CrPC, BNSS, IEA, and BSA with no ads, no accounts, and on-device SQLite storage.'

export const metadata = {
  metadataBase: new URL(SITE_URL),
  title,
  description,
  keywords: [
    'Nyaya Setu privacy policy',
    'NyayaSetu by ChittorTech privacy policy',
    'com.chittortech.police_legal_assistant privacy policy',
    'ChittorTech privacy policy',
    'न्याय सेतु गोपनीयता नीति',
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
        alt: 'Nyaya Setu by ChittorTech — Official Privacy Policy',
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

const privacySchema = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'BreadcrumbList',
      '@id': `${url}#breadcrumb`,
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: 'Home', item: SITE_URL },
        { '@type': 'ListItem', position: 2, name: 'Privacy Policy', item: url },
      ],
    },
    {
      '@type': 'WebPage',
      '@id': `${url}#webpage`,
      url,
      name: title,
      description,
      inLanguage: 'en',
      dateModified: '2027-01-01',
      isPartOf: { '@id': `${SITE_URL}#website` },
      publisher: { '@id': `${SITE_URL}#organization` },
      breadcrumb: { '@id': `${url}#breadcrumb` },
    },
  ],
}

export default function PrivacyPolicyPage() {
  return (
    <>
      <PrivacyPolicyClient />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(privacySchema) }} />
    </>
  )
}

