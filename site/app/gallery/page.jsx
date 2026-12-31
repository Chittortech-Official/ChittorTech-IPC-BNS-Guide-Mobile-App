import GalleryClient from './gallery-client'

const url = 'https://nyayasetu.chittortech.in/gallery'
const title = 'Indian Legal & Constitutional Heritage Gallery — Nyaya Setu by ChittorTech'
const description =
  'An artistic journey through India’s institutions of justice, democracy, and constitutional legacy — Supreme Court, High Courts, Parliament, and the original Constitution manuscript.'

export const metadata = {
  metadataBase: new URL('https://nyayasetu.chittortech.in/'),
  title,
  description,
  alternates: { canonical: url },
  robots: { index: true, follow: true },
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

export default function GalleryPage() {
  return <GalleryClient />
}
