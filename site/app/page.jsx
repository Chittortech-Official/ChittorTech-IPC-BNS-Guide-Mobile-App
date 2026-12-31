import HomeClient from './home-client'
import { SITE_URL } from './seo-data'

const homeSchema = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'ImageObject',
      '@id': `${SITE_URL}#hero-image`,
      url: `${SITE_URL}court.webp`,
      contentUrl: `${SITE_URL}court.webp`,
      width: 1705,
      height: 922,
      caption: 'AI-assisted architectural illustration of the Supreme Court of India by ChittorTech AI & Creative Team',
      creator: { '@type': 'Organization', name: 'ChittorTech AI & Creative Team' },
    },
    {
      '@type': 'BreadcrumbList',
      '@id': `${SITE_URL}#breadcrumb`,
      itemListElement: [
        {
          '@type': 'ListItem',
          position: 1,
          name: 'Home',
          item: SITE_URL,
        },
      ],
    },
    {
      '@type': 'WebPage',
      '@id': `${SITE_URL}#webpage`,
      url: SITE_URL,
      name: 'Nyaya Setu by ChittorTech — IPC, BNS, CrPC, BNSS, IEA & BSA Guide',
      description:
        'Free, ad-free, offline Android legal reference by ChittorTech for Bharatiya Nyaya Sanhita (BNS), BNSS, BSA, IPC, CrPC & Indian Evidence Act in English and Hindi.',
      inLanguage: 'en',
      dateModified: '2026-12-31',
      isPartOf: { '@id': `${SITE_URL}#website` },
      about: { '@id': `${SITE_URL}#app` },
      primaryImageOfPage: { '@id': `${SITE_URL}#hero-image` },
      breadcrumb: { '@id': `${SITE_URL}#breadcrumb` },
    },
  ],
}

export default function HomePage() {
  return (
    <>
      <HomeClient />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(homeSchema) }} />
    </>
  )
}
