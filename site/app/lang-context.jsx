'use client'

import { createContext, useCallback, useContext, useEffect, useState } from 'react'

const STORAGE_KEY = 'nyaya-v2-lang'
const LanguageContext = createContext(null)

function readStoredLang() {
  try {
    return typeof window !== 'undefined' && window.localStorage.getItem(STORAGE_KEY) === 'hi'
  } catch {
    return false
  }
}

function clearPrePaintSheet() {
  try {
    if (typeof window !== 'undefined' && window.__nyayaPrePaintSheet && 'adoptedStyleSheets' in document) {
      const sheet = window.__nyayaPrePaintSheet
      document.adoptedStyleSheets = document.adoptedStyleSheets.filter((s) => s !== sheet)
      window.__nyayaPrePaintSheet = null
    }
  } catch {}
}

export function Bi({ en, hi }) {
  return (
    <>
      <span className="bi-en">{en}</span>
      <span className="bi-hi" lang="hi">
        {hi}
      </span>
    </>
  )
}

export const bi = (en, hi) => <Bi en={en} hi={hi} />

export function LanguageProvider({ children }) {
  const [hi, setHi] = useState(false)

  useEffect(() => {
    const sync = () => {
      const next = readStoredLang()
      document.documentElement.dataset.lang = next ? 'hi' : 'en'
      document.documentElement.lang = next ? 'hi' : 'en'
      clearPrePaintSheet()
      setHi((prev) => (prev === next ? prev : next))
    }

    sync()
    window.addEventListener('pageshow', sync)
    window.addEventListener('storage', sync)
    return () => {
      window.removeEventListener('pageshow', sync)
      window.removeEventListener('storage', sync)
    }
  }, [])

  const toggleLanguage = useCallback(() => {
    setHi((prev) => {
      const next = !prev
      try {
        window.localStorage.setItem(STORAGE_KEY, next ? 'hi' : 'en')
      } catch {}
      if (typeof document !== 'undefined') {
        document.documentElement.dataset.lang = next ? 'hi' : 'en'
        document.documentElement.lang = next ? 'hi' : 'en'
        clearPrePaintSheet()
      }
      return next
    })
  }, [])

  return (
    <LanguageContext.Provider value={{ hi, toggleLanguage }}>
      {children}
    </LanguageContext.Provider>
  )
}

export function useLanguage() {
  const ctx = useContext(LanguageContext)
  if (!ctx) {
    throw new Error('useLanguage must be used within LanguageProvider')
  }
  return ctx
}
