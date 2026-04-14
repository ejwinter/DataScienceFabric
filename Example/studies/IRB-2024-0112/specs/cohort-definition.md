# Cohort Definition — IRB-2024-0112

**Source:** Protocol v1.2, ingested 2026-03-15
**Study:** Atrial fibrillation readmission risk

## Population

Adult patients (≥18) with a primary discharge diagnosis of atrial fibrillation (ICD-10: I48.0, I48.1, I48.11, I48.19, I48.2, I48.20, I48.21) from Hartwell Medical Center, discharged between 2021-01-01 and 2023-12-31.

## Exclusions

- Patients who died during index hospitalization
- Patients with <6 months of prior encounter history in Clarity
- Patients transferred from another facility (admit_source = 'Transfer')

## Outcome

30-day all-cause readmission from index discharge date.

## Date Parameters

- **Enrollment window:** 2021-01-01 – 2023-12-31
- **Follow-up:** 30 days post-discharge per patient
- **Index date:** Discharge date of qualifying encounter

## Data Elements

| Element | Source Table | Notes |
|---------|-------------|-------|
| Cohort MRNs | clarity.patient | Via pat_enc_dx + ICD-10 filter |
| Discharge dates | clarity.pat_enc | hosp_disch_time |
| Readmission encounters | clarity.pat_enc | hosp_admsn_time within 30d |
| Admit source | clarity.pat_enc | admit_source |
| Birth date | clarity.patient | For age filter |
