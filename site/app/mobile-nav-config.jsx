'use client'

import {
  ArrowLeftRight,
  CircleHelp,
  HeartHandshake,
  House,
  Images,
  Landmark,
  Layers,
  Scale,
  Search,
  ShieldCheck,
} from 'lucide-react'

export const MOBILE_NAV_ITEMS = {
  home: { Icon: House, fg: '#A45330', bg: '#F1E5D7' },
  laws: { Icon: Scale, fg: '#24578D', bg: '#E6EDF7' },
  incident: { Icon: Search, fg: '#147C80', bg: '#E0EFEC' },
  compare: { Icon: ArrowLeftRight, fg: '#7950A0', bg: '#EEE6F5' },
  features: { Icon: Layers, fg: '#A36A19', bg: '#F5EAD3' },
  privacy: { Icon: ShieldCheck, fg: '#33794B', bg: '#E3EFE2' },
  sources: { Icon: Landmark, fg: '#345576', bg: '#E4EBF1' },
  faq: { Icon: CircleHelp, fg: '#4261A1', bg: '#E7EAF7' },
  gallery: { Icon: Images, fg: '#8A5794', bg: '#F1E6F0' },
  gratitude: { Icon: HeartHandshake, fg: '#B35C44', bg: '#F6E4DC' },
}

export function MobileNavIcon({ id }) {
  const cfg = MOBILE_NAV_ITEMS[id]
  if (!cfg) return null
  const { Icon, fg, bg } = cfg
  return (
    <span className="mobile-nav-icon" style={{ '--nav-fg': fg, '--nav-bg': bg }} aria-hidden="true">
      <Icon size={19} strokeWidth={1.85} />
    </span>
  )
}

