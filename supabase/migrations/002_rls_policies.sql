-- ChittorTech Police Legal Assistant — Phase 1
-- Row Level Security (RLS) Policies
-- Public mobile clients have READ-ONLY access to verified legal reference tables.
-- No INSERT, UPDATE, or DELETE is permitted for anon/authenticated public roles.

ALTER TABLE legal_assistant.legal_sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.legal_acts ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.legal_sections ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.section_correspondences ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.legal_comparisons ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.incident_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.incident_section_references ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.legal_dataset_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE legal_assistant.legal_update_manifests ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public read legal_sources"
    ON legal_assistant.legal_sources FOR SELECT TO anon USING (true);

CREATE POLICY "Public read legal_acts"
    ON legal_assistant.legal_acts FOR SELECT TO anon USING (true);

CREATE POLICY "Public read legal_sections"
    ON legal_assistant.legal_sections FOR SELECT TO anon USING (true);

CREATE POLICY "Public read section_correspondences"
    ON legal_assistant.section_correspondences FOR SELECT TO anon USING (true);

CREATE POLICY "Public read legal_comparisons"
    ON legal_assistant.legal_comparisons FOR SELECT TO anon USING (true);

CREATE POLICY "Public read incident_categories"
    ON legal_assistant.incident_categories FOR SELECT TO anon USING (true);

CREATE POLICY "Public read incident_section_references"
    ON legal_assistant.incident_section_references FOR SELECT TO anon USING (true);

CREATE POLICY "Public read legal_dataset_versions"
    ON legal_assistant.legal_dataset_versions FOR SELECT TO anon USING (true);

CREATE POLICY "Public read legal_update_manifests"
    ON legal_assistant.legal_update_manifests FOR SELECT TO anon USING (is_latest = true);

REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA legal_assistant FROM anon, authenticated;
GRANT USAGE ON SCHEMA legal_assistant TO anon;
GRANT SELECT ON ALL TABLES IN SCHEMA legal_assistant TO anon;

