# Exemplars

Team-curated patterns and anti-patterns. Used by `pattern-library` to guide code generation.
Add entries with `/exemplar <path>` (good pattern) or `/exemplar --poor <path>` (anti-pattern).

## extract_cohort.sql
path: ../../fixtures/repo-cardiac/extract_cohort.sql
label: good
teaches: ICD joins go through edg_current_icd10 — pat_enc_dx.dx_id is not the ICD code directly
prevents: Joining on the wrong key causes silent patient loss
added: 2026-04-12
