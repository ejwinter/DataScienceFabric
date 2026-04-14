# /promote

Promotes a script from a study's `scripts/` or `qc/` directory into the warehouse as a reusable institutional asset. Conversational — nothing is written until the final confirmation in step 6.

## Usage

```
/promote <script-path>
```

## Behavior

### Preflight checks (steps 1–4)

Run in order. For each finding, surface it and wait for the user to confirm or override before continuing. The user can override any finding but must do so explicitly. If a step finds no issues, proceed to the next step without prompting.

**Step 1: Style check**

Determine the script's language from file extension (`.sql` → sql, `.py` → python, `.r`/`.R` → r, `.sas` → sas). Look up `standards/style-guides/<language>.md`. If the file exists, read it and check the script against the style rules. Report violations:

```
Style check (sql.md):
- [warning] Column aliases use snake_case per style guide — found camelCase: 'firstAfibDate'
- [warning] CTEs recommended over subqueries — found nested subquery in FROM clause

Override these findings and continue? (y/n)
```

If no style guide exists for the language: "No style guide found for <language> — skipping style check."
If no style violations found: "Style check: No issues."

**Step 2: Architecture compliance**

Read `team_configurations.md` for a `target_architecture:` field. If set, look up `standards/architectures/<target>.md` and check the script against its promotion criteria. Report unmet criteria:

```
Architecture compliance (<target>):
- [error] Script is not templatized — promotion criteria require Jinja2 placeholders for study-specific values
- [warning] No provenance header found

Override these findings and continue? (y/n)
```

If `target_architecture` is not set in `team_configurations.md` or the architecture file does not exist: "No target architecture configured — skipping architecture compliance check."
If all criteria met: "Architecture compliance: All criteria met."

**Step 3: Logic validation**

Read the script file and check for logic issues (same checks as `/explain --validate` for scripts):
- Inconsistent inclusion/exclusion criteria within the file
- Joins that could cause row duplication or unintended patient loss
- Date filter mismatches
- Population scope changes relative to stated IRB parameters
- Divergences from the source script in the provenance header

Report findings:

```
Logic validation:
- [warning] Date range in WHERE clause may not match study period in specs
- [warning] JOIN on pat_enc_dx could produce duplicate rows if patient has multiple encounters

Override these findings and continue? (y/n)
```

If no issues: "Logic validation: No issues found."

**Step 4: IRB number check**

Read the provenance header's `Study:` line to identify the study. If no provenance header is found, ask: "Which study does this script belong to?" and use that answer as the study ID. Look up `studies/<id>/study.md`. If `**IRB Number:**` is `(pending)`:

```
Study <id> has no IRB number yet. Warehouse provenance should carry the stable IRB number, not a working slug. Consider `/transition rename <id> to IRB-XXXX` first.

Promote anyway? (y/n)
```

If IRB number is present: proceed without comment.

### Domain and confirmation (steps 5–6)

**Step 5: Domain**

Propose a warehouse domain based on the script's content (e.g., cardiac, labs, demographics, qc, outcomes). Present as a suggestion:

```
Proposed warehouse domain: cardiac
(Enter a different domain or press Enter to accept)
```

**Step 6: Confirmation**

Summarize the promotion and wait for final confirmation:

```
Ready to promote:
  Source:      studies/<id>/scripts/<filename>
  Destination: warehouse/<domain>/<filename>
  Study:       <IRB number from study.md, or working slug if IRB is still pending — note: `(no IRB number — consider /transition rename before promoting)>

Proceed? (y/n)
```

On confirmation:
1. Before writing: check if `warehouse/<domain>/<filename>` already exists. If it does: "A file with this name already exists in `warehouse/<domain>/`. Overwrite? (y/n)" — wait for confirmation before proceeding.
2. Create `warehouse/<domain>/` if it does not exist.
3. Copy the script to `warehouse/<domain>/<filename>`.
4. Ensure the provenance header's `Study:` line carries the IRB number at time of promotion (not a slug).
5. Report: "Promoted to `warehouse/<domain>/<filename>`."

## Red flags — STOP

- Script file does not exist → "File not found: <path>"
- Target is not a text file → "Cannot promote a binary file."
