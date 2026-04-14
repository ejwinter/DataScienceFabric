# Default QC Process

Used by `/qc-review` when no process is specified in the study or command invocation. Teams can create additional process files in `.claude/qc-processes/` and reference them in `study.md` (`**QC Process:** <name>`) or pass them directly (`/qc-review <name>`).

## Required checks

These run for every field of the applicable type.

### Identifier fields (MRN, patient ID, encounter ID)
- Uniqueness: total count vs. count distinct. Fail if any duplicates found at the expected grain.
- Null rate: fail if any identifier field has >0% nulls.

### Date / temporal fields
- Coverage: % of records with dates within the study period. Warn if <95%; fail if <80%.
- Null rate: warn if >5% null.
- Gap detection: flag any calendar month with zero records when adjacent months have records.

### Numeric / continuous fields
- Null rate: warn if >5% null for non-optional fields.
- Outlier detection (IQR): flag values below Q1 − 1.5×IQR or above Q3 + 1.5×IQR.
- Range validation: warn if values outside the clinically plausible bounds defined below.

### Categorical fields (string values with low cardinality)
- Null / blank rate: warn if >5% null or blank.
- Unexpected values: flag any value not in an expected set if one is inferable from the extraction script.
- Minimum frequency: warn if any category accounts for <1% of non-null records.

### Free text / other fields
- Null rate: report only (no threshold).
- Length distribution: report min / max / median character length.

## Recommended checks (run when applicable)

- Distribution drift: chi-square test against a prior extraction if a baseline exists in `results/`.
- Cross-reference counts: verify patient counts match across related tables or files.
- Temporal trend: record counts by month to detect unexpected drops or spikes.

## Warning thresholds

| Check | Warn | Fail |
|-------|------|------|
| Identifier null rate | — | >0% |
| Identifier duplicate rate | — | >0% |
| Date coverage (within study period) | <95% | <80% |
| Null rate — required field | >5% | >20% |
| Null rate — optional field | >20% | — |
| Categorical null/blank rate | >5% | >30% |

## Clinical range defaults

These are conservative defaults. Override per study as needed.

| Field pattern | Plausible range |
|---------------|----------------|
| Age in years | 0–120 |
| Date fields | Within study period ± 1 year |
| Lab values | Validate against component reference ranges if available |
