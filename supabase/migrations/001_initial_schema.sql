-- ChittorTech Police Legal Assistant — Phase 1
-- Supabase PostgreSQL Initial Schema
-- Designed for IPC <-> BNS now, and extensible to CrPC <-> BNSS & Evidence Act <-> BSA without restructuring.
-- Isolated schema: legal_assistant (or dedicated Supabase project).

CREATE SCHEMA IF NOT EXISTS legal_assistant;

-- 1. Official Legal Sources
CREATE TABLE legal_assistant.legal_sources (
    id TEXT PRIMARY KEY,
    authority_name TEXT NOT NULL,
    document_title TEXT NOT NULL,
    source_url TEXT NOT NULL,
    document_identifier TEXT,
    publication_date DATE,
    retrieved_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    notes TEXT
);

-- 2. Legal Acts (IPC, BNS, CrPC, BNSS, IEA, BSA)
CREATE TABLE legal_assistant.legal_acts (
    id TEXT PRIMARY KEY,
    act_code TEXT NOT NULL UNIQUE, -- e.g. 'IPC_1860', 'BNS_2023', 'CRPC_1973', 'BNSS_2023'
    short_name TEXT NOT NULL,       -- e.g. 'IPC', 'BNS'
    act_name_en TEXT NOT NULL,
    act_name_hi TEXT,
    act_number TEXT,                -- e.g. 'Act No. 45 of 1860', 'Act No. 45 of 2023'
    enactment_date DATE,
    effective_date DATE,            -- e.g. '2024-07-01' for BNS
    repealed_by_act_code TEXT,
    transitional_note_en TEXT,
    transitional_note_hi TEXT,
    source_id TEXT REFERENCES legal_assistant.legal_sources(id),
    is_active_in_phase1 BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Legal Sections
CREATE TABLE legal_assistant.legal_sections (
    id TEXT PRIMARY KEY,            -- e.g. 'IPC_1860_302', 'BNS_2023_103_1'
    act_code TEXT NOT NULL REFERENCES legal_assistant.legal_acts(act_code),
    section_number TEXT NOT NULL,   -- e.g. '302', '103(1)', '3(5)'
    section_sort_key TEXT NOT NULL, -- zero-padded for natural ordering e.g. '0302', '0103.01'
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
    effective_date DATE,
    amendment_version TEXT NOT NULL DEFAULT 'original_2023',
    source_id TEXT REFERENCES legal_assistant.legal_sources(id),
    source_url TEXT NOT NULL,
    source_document_id TEXT,
    verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'pending_verification', 'needs_review')),
    last_verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (act_code, section_number)
);

CREATE INDEX idx_legal_sections_act_num ON legal_assistant.legal_sections(act_code, section_number);
CREATE INDEX idx_legal_sections_sort ON legal_assistant.legal_sections(act_code, section_sort_key);
CREATE INDEX idx_legal_sections_title_en ON legal_assistant.legal_sections USING GIN (to_tsvector('english', section_title_en || ' ' || COALESCE(keywords_en, '')));

-- 4. Section Correspondences (Supports 1:1, 1:N, N:1, partial, no_direct_equivalent, new_provision)
CREATE TABLE legal_assistant.section_correspondences (
    id TEXT PRIMARY KEY,
    source_section_id TEXT REFERENCES legal_assistant.legal_sections(id),
    target_section_id TEXT REFERENCES legal_assistant.legal_sections(id),
    source_act_code TEXT NOT NULL,
    target_act_code TEXT NOT NULL,
    mapping_type TEXT NOT NULL CHECK (
        mapping_type IN ('one_to_one', 'one_to_many', 'many_to_one', 'partial', 'no_direct_equivalent', 'new_provision')
    ),
    mapping_explanation_en TEXT NOT NULL,
    mapping_explanation_hi TEXT,
    source_evidence TEXT NOT NULL,
    source_id TEXT REFERENCES legal_assistant.legal_sources(id),
    review_status TEXT NOT NULL CHECK (review_status IN ('verified', 'pending_verification', 'needs_review')),
    last_verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_corr_source ON legal_assistant.section_correspondences(source_section_id);
CREATE INDEX idx_corr_target ON legal_assistant.section_correspondences(target_section_id);

-- 5. Legal Comparisons ("What Actually Changed?")
CREATE TABLE legal_assistant.legal_comparisons (
    id TEXT PRIMARY KEY,
    correspondence_id TEXT NOT NULL REFERENCES legal_assistant.section_correspondences(id) ON DELETE CASCADE,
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
    source_id TEXT REFERENCES legal_assistant.legal_sources(id),
    last_verified_at TIMESTAMPTZ
);

CREATE INDEX idx_comp_corr ON legal_assistant.legal_comparisons(correspondence_id);

-- 6. Incident Categories (Real-Life Situation Finder — Deterministic Curated Reference)
CREATE TABLE legal_assistant.incident_categories (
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
    display_order INT NOT NULL DEFAULT 0,
    verification_status TEXT NOT NULL CHECK (verification_status IN ('verified', 'pending_verification')),
    last_verified_at TIMESTAMPTZ
);

-- 7. Incident to Section References
CREATE TABLE legal_assistant.incident_section_references (
    id TEXT PRIMARY KEY,
    incident_id TEXT NOT NULL REFERENCES legal_assistant.incident_categories(id) ON DELETE CASCADE,
    section_id TEXT NOT NULL REFERENCES legal_assistant.legal_sections(id) ON DELETE CASCADE,
    relevance_note_en TEXT NOT NULL,
    relevance_note_hi TEXT,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    display_order INT NOT NULL DEFAULT 0,
    UNIQUE (incident_id, section_id)
);

CREATE INDEX idx_inc_ref_incident ON legal_assistant.incident_section_references(incident_id);

-- 8. Dataset Versions & Update Manifests (Offline-First Sync)
CREATE TABLE legal_assistant.legal_dataset_versions (
    version_code TEXT PRIMARY KEY,
    schema_version INT NOT NULL DEFAULT 1,
    release_notes_en TEXT NOT NULL,
    release_notes_hi TEXT,
    total_sections INT NOT NULL,
    total_correspondences INT NOT NULL,
    published_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE legal_assistant.legal_update_manifests (
    id TEXT PRIMARY KEY,
    version_code TEXT NOT NULL REFERENCES legal_assistant.legal_dataset_versions(version_code),
    min_app_version TEXT NOT NULL,
    sqlite_bundle_url TEXT,
    sha256_checksum TEXT NOT NULL,
    byte_size BIGINT NOT NULL,
    signature TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    is_latest BOOLEAN NOT NULL DEFAULT FALSE
);

