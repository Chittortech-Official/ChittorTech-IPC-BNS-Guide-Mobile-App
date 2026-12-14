-- ChittorTech Police Legal Assistant — Phase 1
-- Offline SQLite Legal Reference Database Schema (chittortech_legal.db)
-- Bundled in assets/db/chittortech_legal.db

PRAGMA journal_mode = WAL;
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS legal_sources (
    id TEXT PRIMARY KEY,
    authority_name TEXT NOT NULL,
    document_title TEXT NOT NULL,
    source_url TEXT NOT NULL,
    document_identifier TEXT,
    publication_date TEXT,
    retrieved_at TEXT NOT NULL,
    notes TEXT
);

CREATE TABLE IF NOT EXISTS legal_acts (
    id TEXT PRIMARY KEY,
    act_code TEXT NOT NULL UNIQUE,
    short_name TEXT NOT NULL,
    act_name_en TEXT NOT NULL,
    act_name_hi TEXT,
    act_number TEXT,
    enactment_date TEXT,
    effective_date TEXT,
    repealed_by_act_code TEXT,
    transitional_note_en TEXT,
    transitional_note_hi TEXT,
    source_id TEXT REFERENCES legal_sources(id),
    is_active_in_phase1 INTEGER NOT NULL DEFAULT 1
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
    amendment_version TEXT NOT NULL DEFAULT 'original_2023',
    source_id TEXT REFERENCES legal_sources(id),
    source_url TEXT NOT NULL,
    source_document_id TEXT,
    verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'pending_verification', 'needs_review')),
    last_verified_at TEXT,
    UNIQUE (act_code, section_number)
);

CREATE INDEX IF NOT EXISTS idx_sections_act_num ON legal_sections(act_code, section_number);
CREATE INDEX IF NOT EXISTS idx_sections_sort ON legal_sections(act_code, section_sort_key);
CREATE INDEX IF NOT EXISTS idx_sections_title_en ON legal_sections(section_title_en);
CREATE INDEX IF NOT EXISTS idx_sections_keywords_en ON legal_sections(keywords_en);
CREATE INDEX IF NOT EXISTS idx_sections_keywords_hi ON legal_sections(keywords_hi);

CREATE TABLE IF NOT EXISTS section_correspondences (
    id TEXT PRIMARY KEY,
    source_section_id TEXT REFERENCES legal_sections(id),
    target_section_id TEXT REFERENCES legal_sections(id),
    source_act_code TEXT NOT NULL,
    target_act_code TEXT NOT NULL,
    mapping_type TEXT NOT NULL CHECK (
        mapping_type IN ('one_to_one', 'one_to_many', 'many_to_one', 'partial', 'no_direct_equivalent', 'new_provision')
    ),
    mapping_explanation_en TEXT NOT NULL,
    mapping_explanation_hi TEXT,
    source_evidence TEXT NOT NULL,
    source_id TEXT REFERENCES legal_sources(id),
    review_status TEXT NOT NULL CHECK (review_status IN ('verified', 'pending_verification', 'needs_review')),
    last_verified_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_corr_source ON section_correspondences(source_section_id);
CREATE INDEX IF NOT EXISTS idx_corr_target ON section_correspondences(target_section_id);

CREATE TABLE IF NOT EXISTS legal_comparisons (
    id TEXT PRIMARY KEY,
    correspondence_id TEXT NOT NULL REFERENCES section_correspondences(id) ON DELETE CASCADE,
    previous_provision_summary_en TEXT,
    previous_provision_summary_hi TEXT,
    new_provision_summary_en TEXT,
    new_provision_summary_hi TEXT,
    wording_changes_en TEXT,
    wording_changes_hi TEXT,
    punishment_changes_en TEXT,
    punishment_changes_hi TEXT,
    important_exceptions_en TEXT,
    important_exceptions_hi TEXT,
    scope_changes_en TEXT,
    scope_changes_hi TEXT,
    completeness_status TEXT NOT NULL CHECK (completeness_status IN ('complete', 'partial', 'pending_verification')),
    verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'pending_verification', 'needs_review')),
    source_id TEXT REFERENCES legal_sources(id),
    last_verified_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_comp_corr ON legal_comparisons(correspondence_id);

CREATE TABLE IF NOT EXISTS incident_categories (
    id TEXT PRIMARY KEY,
    slug TEXT NOT NULL UNIQUE,
    title_en TEXT NOT NULL,
    title_hi TEXT,
    plain_description_en TEXT NOT NULL,
    plain_description_hi TEXT,
    key_elements_to_review_en TEXT NOT NULL,
    key_elements_to_review_hi TEXT,
    important_cautions_en TEXT NOT NULL,
    important_cautions_hi TEXT,
    display_order INTEGER NOT NULL DEFAULT 0,
    verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'pending_verification')),
    last_verified_at TEXT
);

CREATE TABLE IF NOT EXISTS incident_section_references (
    id TEXT PRIMARY KEY,
    incident_id TEXT NOT NULL REFERENCES incident_categories(id) ON DELETE CASCADE,
    section_id TEXT NOT NULL REFERENCES legal_sections(id) ON DELETE CASCADE,
    relevance_note_en TEXT NOT NULL,
    relevance_note_hi TEXT,
    is_primary INTEGER NOT NULL DEFAULT 0,
    display_order INTEGER NOT NULL DEFAULT 0,
    UNIQUE (incident_id, section_id)
);

CREATE INDEX IF NOT EXISTS idx_inc_ref_incident ON incident_section_references(incident_id);

CREATE TABLE IF NOT EXISTS dataset_metadata (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

