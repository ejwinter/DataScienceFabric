-- Source: ../../fixtures/repo-cardiac/extract_cohort.sql
-- Adapted: 2026-04-12
-- Study: IRB-2025-0047
-- Changes: Added age >= 18 exclusion at index date; restricted to study period 2020-2024 per IRB specs

SELECT DISTINCT
    pat.pat_mrn_id,
    pat.birth_date,
    pat.sex,
    MIN(dx.contact_date) AS first_afib_date
FROM clarity.patient pat
JOIN clarity.pat_enc_dx dx ON pat.pat_id = dx.pat_id
JOIN clarity.edg_current_icd10 icd ON dx.dx_id = icd.dx_id
WHERE icd.code LIKE 'I48%'
  AND dx.contact_date BETWEEN '2020-01-01' AND '2024-12-31'
  AND DATE_DIFF(dx.contact_date, pat.birth_date, YEAR) >= 18
GROUP BY pat.pat_mrn_id, pat.birth_date, pat.sex
