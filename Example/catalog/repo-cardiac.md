# repo-cardiac

**Path:** ../../tests/fixtures/repo-cardiac
**Last indexed:** 2026-04-12T00:00:00

## Scripts

extract_cohort.sql — ICD-10 I48.* AFib cohort 2020-2024; clarity.patient/pat_enc_dx/edg_current_icd10; out: MRN,DOB,sex,first_afib_date
extract_labs.py — BMP+CBC panels for cohort; src: BigQuery qhs-research-prod; in: sensitive/cohort_ids.csv; out: results/labs_extract.csv
