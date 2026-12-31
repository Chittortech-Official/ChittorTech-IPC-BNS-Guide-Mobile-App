import GalleryClient from './gallery-client'
import { GALLERY_ITEMS } from './gallery-items'
import { SITE_URL } from '../seo-data'

const url = `${SITE_URL}gallery`
const title = 'Indian Legal & Constitutional Heritage Gallery — Nyaya Setu by ChittorTech'
const description =
  'An artistic journey through India’s institutions of justice, democracy, and constitutional legacy — Supreme Court of India, Bombay, Allahabad & Rajasthan High Courts, Samvidhan Sadan, New Parliament Building, and the handwritten Constitution manuscript.'

export const metadata = {
  metadataBase: new URL(SITE_URL),
  title,
  description,
  keywords: [
    'Indian Legal Heritage Gallery',
    'Constitution of India manuscript',
    'Supreme Court of India architecture',
    'Samvidhan Sadan',
    'New Parliament Building India',
    'Bombay High Court',
    'Allahabad High Court',
    'Rajasthan High Court Jodhpur',
    'भारतीय संविधान',
    'सर्वोच्च न्यायालय',
    'संविधान सदन',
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
        url: '/heritage/06_constitution_of_india_manuscript.webp',
        width: 1344,
        height: 756,
        alt: 'Artistic illustration of the Constitution of India handwritten manuscript — Nyaya Setu Gallery',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title,
    description,
    images: ['/heritage/06_constitution_of_india_manuscript.webp'],
  },
}

const gallerySchema = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'BreadcrumbList',
      '@id': `${url}#breadcrumb`,
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: 'Home', item: SITE_URL },
        { '@type': 'ListItem', position: 2, name: 'Indian Legal & Constitutional Heritage Gallery', item: url },
      ],
    },
    {
      '@type': 'CollectionPage',
      '@id': `${url}#collection`,
      url,
      name: title,
      description,
      inLanguage: 'en',
      dateModified: '2026-12-31',
      isPartOf: { '@id': `${SITE_URL}#website` },
      publisher: { '@id': `${SITE_URL}#organization` },
      breadcrumb: { '@id': `${url}#breadcrumb` },
      mainEntity: {
        '@type': 'ItemList',
        numberOfItems: GALLERY_ITEMS.length,
        itemListElement: GALLERY_ITEMS.map((item, idx) => ({
          '@type': 'ListItem',
          position: idx + 1,
          item: {
            '@type': 'ImageObject',
            '@id': `${url}#${item.id}`,
            name: item.nameEn,
            caption: `${item.nameEn} (${item.placeEn}) — ${item.datesEn}. AI-assisted artistic interpretation crafted by ChittorTech AI & Creative Team.`,
            description: `${item.introEn} ${item.significanceEn}`,
            contentUrl: `${SITE_URL}${item.src.replace(/^\//, '')}`,
            url: `${SITE_URL}${item.src.replace(/^\//, '')}`,
            width: item.width,
            height: item.height,
            encodingFormat: 'image/webp',
            contentLocation: { '@type': 'Place', name: item.placeEn },
            creator: { '@type': 'Organization', name: 'ChittorTech AI & Creative Team' },
            copyrightHolder: { '@id': `${SITE_URL}#organization` },
            isBasedOn: item.sourceUrl,
          },
        })),
      },
    },
  ],
}

export default function GalleryPage() {
  return (
    <>
      <GalleryClient />
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(gallerySchema) }} />
    </>
  )
}
