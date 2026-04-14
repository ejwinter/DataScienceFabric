-- Cardiac cohort extraction
-- Pulls patients with ICD-10 I48.* (Atrial fibrillation) diagnoses
-- Date range: 2020-01-01 to 2024-12-31
-- Study: <study_id> | Author: <initials> | Last updated: 2026-04-11

SELECT
    pat.pat_mrn_id,
    pat.birth_date,
    pat.sex,
    MIN(dx.contact_date) AS first_afib_date
FROM `qhs-research-prod.clarity.patient` pat
JOIN `qhs-research-prod.clarity.pat_enc_dx` dx ON pat.pat_id = dx.pat_id
JOIN `qhs-research-prod.clarity.edg_current_icd10` icd ON dx.dx_id = icd.dx_id
WHERE icd.code LIKE 'I48%'
  AND dx.contact_date BETWEEN '2020-01-01' AND '2024-12-31'
GROUP BY pat.pat_mrn_id, pat.birth_date, pat.sex
