-- Source: ../../tests/fixtures/repo-cardiac/extract_cohort.sql
-- Adapted: 2026-03-16
-- Study: IRB-2024-0112
-- Changes: Adapted ICD-10 filter from I48.* (AFib) to specific AFib subcodes per protocol v1.2;
--          added 30-day readmission outcome join; added admit_source exclusion for transfers;
--          restricted to Hartwell Medical Center (facility_id = 'HMC')

SELECT DISTINCT
    pat.pat_mrn_id,
    pat.birth_date,
    pat.sex,
    enc.hosp_disch_time                         AS index_discharge_date,
    CASE
        WHEN readmit.pat_id IS NOT NULL THEN 1
        ELSE 0
    END                                          AS readmitted_30d,
    readmit.hosp_admsn_time                      AS readmit_date
FROM clarity.patient           pat
JOIN clarity.pat_enc            enc     ON pat.pat_id = enc.pat_id
JOIN clarity.pat_enc_dx         dx      ON enc.pat_enc_csn_id = dx.pat_enc_csn_id
JOIN clarity.edg_current_icd10  icd     ON dx.dx_id = icd.dx_id
LEFT JOIN clarity.pat_enc       readmit ON pat.pat_id = readmit.pat_id
    AND readmit.hosp_admsn_time > enc.hosp_disch_time
    AND readmit.hosp_admsn_time <= TIMESTAMP_ADD(enc.hosp_disch_time, INTERVAL 30 DAY)
    AND readmit.facility_id = 'HMC'
WHERE icd.icd10_code IN ('I48.0','I48.1','I48.11','I48.19','I48.2','I48.20','I48.21')
  AND enc.hosp_disch_time BETWEEN '2021-01-01' AND '2023-12-31'
  AND enc.facility_id = 'HMC'
  AND enc.admit_source != 'Transfer'
  AND DATE_DIFF(enc.hosp_disch_time, pat.birth_date, YEAR) >= 18
  AND enc.hosp_disch_time IS NOT NULL
ORDER BY pat.pat_mrn_id, enc.hosp_disch_time
