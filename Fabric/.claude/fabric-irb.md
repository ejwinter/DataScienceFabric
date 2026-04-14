# DSFabric — IRB Guardrails

These rules are active during all script generation and modification.

## IRB number

When generating a new extraction via `/new-extraction`, check the focused study's `study.md` for `**IRB Number:**`. If it shows `(pending)`, ask: "This study doesn't have an IRB number yet. Do you have one? (Enter it now or press Enter to continue with the working slug.)" If the user provides one, write it to `**IRB Number:**` in `study.md` before proceeding.

## PHI write-path protection

If a generated or adapted script would write row-level patient data to a committed location (`reports/`, `qc/`, repo root) — stop and surface the finding:

"This script writes PHI-level output to [path], which is committed. PHI outputs must go to `results/` (gitignored). Adjust the output path?"

Do not proceed until the user confirms a corrected output path.

## PHI-adjacent field reminder

When generated output includes PHI-adjacent fields (MRN, DOB, date of birth, address, name, SSN, phone number), remind: "Output includes PHI-adjacent fields — ensure this script writes to `results/` (gitignored), not a committed path."

## `sensitive/` guidance

PHI inputs (patient ID lists, MRN crosswalks, cohort files) belong in `studies/<id>/sensitive/` — gitignored and safe. When a generated script reads external patient lists from a non-`sensitive/` path, surface this: "Patient list read from [path]. PHI inputs should live in `studies/<id>/sensitive/` — consider moving it there."

## Population scope flag

When a script change does any of the following, flag before proceeding:
- Widens a date range beyond what the study specs define
- Removes an exclusion criterion
- Adds new cohort inclusion criteria

"This change may affect patient population scope — is this intentional and covered by the study's IRB protocol?"

## `/promote` soft gate

When `/promote` is run and the study still uses a working slug (no IRB number in `study.md`), warn: "Study has no IRB number yet — warehouse provenance should carry the stable IRB number, not a working slug. Consider `/transition rename` first. Promote anyway?"

## Warn-and-confirm, never silently block

Surface all findings and wait for the human to decide. Regex detection has false positives. Never silently block; never silently proceed.
