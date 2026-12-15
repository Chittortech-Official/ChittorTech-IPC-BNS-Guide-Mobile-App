-- ChittorTech IPC BNS Guide - Phase 2 Staging SQLite Schema (with FTS5 & Subsections)
-- Staging-only schema: preserves full compatibility with Phase 1 legal_sections / section_correspondences.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS dataset_meta (
  meta_key TEXT PRIMARY KEY,
  meta_value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS legal_sources (
  id TEXT PRIMARY KEY,
  source_name TEXT NOT NULL,
  source_type TEXT NOT NULL,
  url TEXT,
  document_reference TEXT,
  published_date TEXT,
  retrieved_at TEXT,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS legal_acts (
  act_code TEXT PRIMARY KEY,
  act_name_en TEXT NOT NULL,
  act_name_hi TEXT NOT NULL,
  short_name_en TEXT NOT NULL,
  short_name_hi TEXT NOT NULL,
  enactment_year INTEGER NOT NULL,
  effective_date TEXT,
  is_repealed INTEGER NOT NULL DEFAULT 0,
  source_id TEXT NOT NULL REFERENCES legal_sources(id)
);

CREATE TABLE IF NOT EXISTS legal_sections (
  id TEXT PRIMARY KEY,
  act_code TEXT NOT NULL REFERENCES legal_acts(act_code),
  section_number TEXT NOT NULL,
  section_sort_key TEXT NOT NULL,
  chapter_number TEXT,
  chapter_title_en TEXT,
  chapter_title_hi TEXT,
  section_title_en TEXT NOT NULL,
  section_title_hi TEXT,
  legal_text_en TEXT NOT NULL,
  legal_text_hi TEXT,
  short_explanation_en TEXT,
  short_explanation_hi TEXT,
  keywords_en TEXT,
  keywords_hi TEXT,
  effective_date TEXT,
  source_id TEXT NOT NULL REFERENCES legal_sources(id),
  source_url TEXT,
  source_document_id TEXT,
  verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'pending_verification', 'needs_review')),
  english_verification_status TEXT,
  hindi_verification_status TEXT,
  mapping_verification_status TEXT,
  human_review_status TEXT DEFAULT 'pending_human_review',
  repeal_status TEXT DEFAULT 'active' CHECK (repeal_status IN ('active', 'repealed', 'omitted', 'not_yet_commenced', 'historical_replaced')),
  gap_classification TEXT,
  amendment_act TEXT,
  effective_from TEXT,
  effective_to TEXT,
  verification_notes TEXT,
  punishment_summary TEXT,
  cognizable TEXT,
  bailable TEXT,
  triable_by TEXT,
  last_verified_at TEXT,
  UNIQUE (act_code, section_number)
);

CREATE TABLE IF NOT EXISTS amendment_history (
  id TEXT PRIMARY KEY,
  act_code TEXT NOT NULL REFERENCES legal_acts(act_code),
  amending_act_title TEXT NOT NULL,
  amending_act_number TEXT NOT NULL,
  enactment_date TEXT,
  commencement_date TEXT,
  affected_sections TEXT NOT NULL,
  change_type TEXT NOT NULL CHECK (change_type IN ('insertion', 'substitution', 'omission', 'repeal', 'modification', 'commencement_exception')),
  summary_en TEXT NOT NULL,
  source_citation TEXT NOT NULL,
  verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'needs_review', 'source_unavailable'))
);

CREATE TABLE IF NOT EXISTS legal_subsections (
  id TEXT PRIMARY KEY,
  section_id TEXT NOT NULL REFERENCES legal_sections(id) ON DELETE CASCADE,
  act_code TEXT NOT NULL,
  section_number TEXT NOT NULL,
  subsection_label TEXT NOT NULL,
  subsection_text_en TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS section_correspondences (
  id TEXT PRIMARY KEY,
  source_section_id TEXT REFERENCES legal_sections(id),
  target_section_id TEXT REFERENCES legal_sections(id),
  source_act_code TEXT,
  target_act_code TEXT,
  mapping_type TEXT NOT NULL CHECK (mapping_type IN (
    'one_to_one', 'one_to_many', 'many_to_one', 'new_provision', 'partial', 'repealed',
    'exact', 'modified', 'merged', 'split', 'new_in_bns', 'repealed_or_omitted'
  )),
  mapping_explanation_en TEXT NOT NULL,
  mapping_explanation_hi TEXT,
  source_evidence TEXT,
  source_id TEXT NOT NULL REFERENCES legal_sources(id),
  review_status TEXT NOT NULL CHECK (review_status IN ('verified', 'pending_verification', 'needs_review')),
  mapping_confidence TEXT DEFAULT 'source_table_only',
  source_text_verification_status TEXT DEFAULT 'pending_clause_check',
  clause_comparison_status TEXT DEFAULT 'pending_clause_review',
  procedural_verification_status TEXT DEFAULT 'pending_bnss_check',
  source_cross_check_status TEXT DEFAULT 'pending_clause_check',
  automated_verification_status TEXT DEFAULT 'source_insufficient' CHECK (automated_verification_status IN (
    'verified_official_exact', 'verified_official_with_changes', 'verified_official_partial',
    'verified_official_structural', 'conflicting_evidence', 'source_insufficient', 'incorrect_mapping'
  )),
  verification_notes TEXT,
  human_approval_status TEXT DEFAULT 'pending_human_review',
  last_verified_at TEXT
);

CREATE TABLE IF NOT EXISTS legal_comparisons (
  id TEXT PRIMARY KEY,
  correspondence_id TEXT NOT NULL REFERENCES section_correspondences(id),
  previous_provision_summary_en TEXT NOT NULL,
  previous_provision_summary_hi TEXT,
  new_provision_summary_en TEXT NOT NULL,
  new_provision_summary_hi TEXT,
  wording_changes_en TEXT,
  punishment_changes_en TEXT,
  important_exceptions_en TEXT,
  scope_changes_en TEXT,
  completeness_status TEXT,
  verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'pending_verification', 'needs_review')),
  source_id TEXT NOT NULL REFERENCES legal_sources(id),
  last_verified_at TEXT
);

CREATE TABLE IF NOT EXISTS incident_categories (
  id TEXT PRIMARY KEY,
  slug TEXT,
  title_en TEXT NOT NULL,
  title_hi TEXT NOT NULL,
  plain_description_en TEXT NOT NULL,
  plain_description_hi TEXT NOT NULL,
  key_elements_to_review_en TEXT,
  key_elements_to_review_hi TEXT,
  important_cautions_en TEXT,
  important_cautions_hi TEXT,
  display_order INTEGER NOT NULL DEFAULT 0,
  verification_status TEXT,
  last_verified_at TEXT
);

CREATE TABLE IF NOT EXISTS incident_section_references (
  id TEXT PRIMARY KEY,
  incident_id TEXT NOT NULL REFERENCES incident_categories(id),
  section_id TEXT NOT NULL REFERENCES legal_sections(id),
  relevance_note_en TEXT NOT NULL,
  relevance_note_hi TEXT NOT NULL,
  is_primary INTEGER NOT NULL DEFAULT 0,
  display_order INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_legal_sections_act_num ON legal_sections(act_code, section_number);
CREATE INDEX IF NOT EXISTS idx_legal_sections_sort ON legal_sections(act_code, section_sort_key);
CREATE INDEX IF NOT EXISTS idx_legal_subsections_section ON legal_subsections(section_id);
CREATE INDEX IF NOT EXISTS idx_corr_source ON section_correspondences(source_section_id);
CREATE INDEX IF NOT EXISTS idx_corr_target ON section_correspondences(target_section_id);
CREATE INDEX IF NOT EXISTS idx_incident_ref_cat ON incident_section_references(incident_id, display_order);

-- External-content FTS5 virtual table for fast offline full-text search
CREATE VIRTUAL TABLE IF NOT EXISTS legal_sections_fts USING fts5(
  section_number,
  section_title_en,
  section_title_hi,
  legal_text_en,
  short_explanation_en,
  keywords_en,
  content='legal_sections',
  content_rowid='rowid',
  tokenize='unicode61'
);

CREATE TRIGGER IF NOT EXISTS legal_sections_ai AFTER INSERT ON legal_sections BEGIN
  INSERT INTO legal_sections_fts(
    rowid, section_number, section_title_en, section_title_hi,
    legal_text_en, short_explanation_en, keywords_en
  ) VALUES (
    new.rowid, new.section_number, new.section_title_en, new.section_title_hi,
    new.legal_text_en, new.short_explanation_en, new.keywords_en
  );
END;

CREATE TRIGGER IF NOT EXISTS legal_sections_ad AFTER DELETE ON legal_sections BEGIN
  INSERT INTO legal_sections_fts(
    legal_sections_fts, rowid, section_number, section_title_en, section_title_hi,
    legal_text_en, short_explanation_en, keywords_en
  ) VALUES (
    'delete', old.rowid, old.section_number, old.section_title_en, old.section_title_hi,
    old.legal_text_en, old.short_explanation_en, old.keywords_en
  );
END;

CREATE TRIGGER IF NOT EXISTS legal_sections_au AFTER UPDATE ON legal_sections BEGIN
  INSERT INTO legal_sections_fts(
    legal_sections_fts, rowid, section_number, section_title_en, section_title_hi,
    legal_text_en, short_explanation_en, keywords_en
  ) VALUES (
    'delete', old.rowid, old.section_number, old.section_title_en, old.section_title_hi,
    old.legal_text_en, old.short_explanation_en, old.keywords_en
  );
  INSERT INTO legal_sections_fts(
    rowid, section_number, section_title_en, section_title_hi,
    legal_text_en, short_explanation_en, keywords_en
  ) VALUES (
    new.rowid, new.section_number, new.section_title_en, new.section_title_hi,
    new.legal_text_en, new.short_explanation_en, new.keywords_en
  );
END;
