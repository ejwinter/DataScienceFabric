# /transition

Manages study lifecycle changes. Two modes: rename and lifecycle state change.

## Usage

```
/transition rename <old-id> to <new-id>
/transition <id> to qc
/transition <id> to complete
/transition <id> to archived
/transition <id> refinement
/transition <id> back to active
```

## Rename

```
/transition rename <old-id> to <new-id>
```

1. Confirm: "Rename study `<old-id>` to `<new-id>`? This will rename the directory and patch all provenance headers."
2. Check that `studies/<new-id>/` does not already exist. If it does, stop: "studies/<new-id>/ already exists. Choose a different ID."
3. On confirmation:
   a. Rename `studies/<old-id>/` → `studies/<new-id>/`.
   b. Edit `studies/<new-id>/study.md`:
      - Update the `# <old-id>` heading to `# <new-id>`.
      - If `<new-id>` matches `IRB-*` pattern: set `**IRB Number:** <new-id>`.
      - Add or update an `## Aliases` section with: `- <old-id> (renamed <YYYY-MM-DD>)`.
   c. Show the sed command and confirm before running:
      ```bash
      find studies/<new-id>/scripts studies/<new-id>/qc -type f | xargs sed -i 's/Study: <old-id>/Study: <new-id>/g'
      ```
   d. If `.focus` contains `id: <old-id>`, update it to `id: <new-id>`.
4. Report: "Renamed `<old-id>` → `<new-id>`. X script headers patched."

## Lifecycle transitions

```
/transition <id> to <status>
```

Valid statuses: `qc`, `complete`, `archived`

1. Read `studies/<id>/study.md`. Check current `**Status:**` field.
2. Validate progression:
   - Forward: `active → qc → complete → archived`
   - Backward (refinement): any status except `archived` may transition back to `active` via `/transition <id> refinement` or `/transition <id> back to active` (archived → stop, see Red flags)
   - If the requested transition is neither a valid forward step nor a refinement trigger, say: "Unexpected transition from `<current>` to `<requested>`. Valid next status: `<next>`. To start a refinement cycle, use: `/transition <id> refinement`."
3. If the study directory does not exist: "Study <id> not found. Available studies: [list studies/*/]."

### → qc

- Update `**Status:** qc` in `study.md`.
- Check `studies/<id>/qc/` — if empty: "Status updated to `qc`. No QC scripts yet — run `/qc-review` to generate them."
- If QC scripts exist: "Status updated to `qc`."

### → complete

- Check `studies/<id>/reports/` — if empty, warn: "No reports found in `reports/`. Run `/build-report` before marking complete. Mark complete anyway?"
- Wait for confirmation (soft gate — warn-and-confirm, not a hard block).
- Update `**Status:** complete` in `study.md`.

### → archived

Archive ceremony:

1. Scan `studies/<id>/scripts/` and `studies/<id>/qc/` for all script files.
2. Check `warehouse/` for matching filenames (same basename). Scripts with a warehouse match are considered already promoted — skip them.
3. For each unpromoted script, surface it one at a time:
   ```
   studies/<id>/scripts/<file> — not promoted to warehouse.
   Options: (1) Mark as promotion candidate  (2) Skip  (3) Mark as not reusable
   ```
4. Record all decisions in `study.md` under `## Archive notes`:
   ```markdown
   ## Archive notes
   Archived: <YYYY-MM-DD>

   ### Promotion candidates
   - scripts/extract_cohort.sql — candidate for warehouse/cardiac/

   ### Not reusable
   - scripts/one_off_fix.sql — study-specific, not worth promoting
   ```
5. Update `**Status:** archived` in `study.md`. Add `**Archived:** <YYYY-MM-DD>`.
6. Note: `/promote` (Iteration 3) handles actual warehouse promotion — this ceremony records intent only.
7. Note: archived studies remain searchable by `/find-similar`.

### → refinement (or back to active)

Triggered by `/transition <id> refinement` or `/transition <id> back to active`.
Applies to any study not in `archived` status.

Read `team_configurations.md` for the `## Refinement` section to determine mode.
Default mode if not present: `parallel-directories`.

#### Parallel-directories mode (default)

1. **Determine round stamp** — use the current lifecycle status and current month:
   format: `<status>-<YYYY-MM>` (e.g., `qc-2026-04`).

2. **First refinement — migrate flat structure:**
   If `studies/<id>/scripts/` exists directly (flat, un-rounded study):
   - Determine the original round stamp from `study.md` `**Created:**` date:
     format: `active-<YYYY-MM>` using the Created month.
   - Create `studies/<id>/active-<YYYY-MM>/`.
   - Move `scripts/`, `results/`, `sensitive/`, `qc/`, `reports/`, `specs/`, `study.md`
     into `studies/<id>/active-<YYYY-MM>/`.
   - Create the `## Iteration Log` section in the moved `study.md` (see step 5).
   - Write the round 1 entry using the study's `**Created:**` date:
     `| 1 | <active-YYYY-MM>/ | <Created-date> | Initial |`

3. **Create new round directory:**
   Create `studies/<id>/<status>-<YYYY-MM>/scripts/`.
   Create `studies/<id>/<status>-<YYYY-MM>/results/` (empty — gitignored).
   Create `studies/<id>/<status>-<YYYY-MM>/sensitive/` (empty — gitignored).
   Create `studies/<id>/<status>-<YYYY-MM>/qc/` (empty — for `/qc-review` output).
   Create `studies/<id>/<status>-<YYYY-MM>/reports/` (empty — for `/build-report` output).

4. **Copy scripts forward:**
   Copy all files from the previous round's `scripts/` into the new round's `scripts/`.
   Do not copy `results/`, `sensitive/`, `qc/`, or `reports/` — these stay with their round.

5. **Scaffold study.md in new round:**
   Copy the previous round's `study.md` into the new round directory. Then:
   - Update `**Status:** active`.
   - Ensure an `## Iteration Log` section exists. If the previous round had none,
     create it with round 1 as the initial entry (using the original Created date).
   - Append a new row to the iteration log table:
     ```
     | <N> | <new-round-dir> | <YYYY-MM-DD> | <trigger> |
     ```
     where trigger is: "Refinement from `<previous-status>`"
   - Add a `## Refinement Notes (Round <N>)` section with placeholder:
     ```markdown
     ## Refinement Notes (Round <N>)
     <!-- Describe what triggered this refinement cycle: what changed, what the PI or
     reviewer decided, and which scripts need updating. -->
     ```
   - Prompt the user: "What triggered this refinement? (Describe the change — this
     becomes the Refinement Notes for round <N>.)" Wait for their answer and write it
     into the Refinement Notes section, replacing the placeholder comment.

6. **Update `current` symlink:**
   In `studies/<id>/`, create or update `current` symlink pointing to `<status>-<YYYY-MM>/`.

7. **Update .focus if set:**
   If `.focus` contains `id: <id>`, it remains valid — all commands resolve `current`.

8. **Report:**
   ```
   Refinement cycle started for <id>.

   Round 2 directory: studies/<id>/qc-2026-04/
   Scripts copied forward: N files
   Previous round (qc): studies/<id>/active-2026-03/ — results and outputs preserved there.

   study.md updated with iteration log and refinement notes.
   Next: update the scripts in studies/<id>/current/scripts/ to reflect the revised criteria.
   ```

#### Git mode

If `team_configurations.md` `## Refinement` section has `mode: git`:

1. Determine round number N from the iteration log in `study.md` (count existing rows + 1).
   If no `## Iteration Log` exists yet, the study is on round 1. Add round 1 first:
   `| 1 | (flat) | <Created-date> | Initial |`, then proceed with round 2.
2. Create a git tag: `study/<id>/round-<N-1>` marking the current HEAD as the end of the previous round.
   Show the command and confirm before running:
   ```bash
   git tag study/<id>/round-<N-1>
   ```
3. Update `study.md`:
   - Add `## Iteration Log` if absent.
   - Append row: `| <N> | (git tag: study/<id>/round-<N-1>) | <YYYY-MM-DD> | Refinement from <previous-status> |`
   - Add `## Refinement Notes (Round <N>)` placeholder and prompt for the trigger description.
   - Update `**Status:** active`.
4. Report: "Refinement cycle started (git mode). Tag `study/<id>/round-<N-1>` marks the previous round. Update scripts as needed."

## Red flags — STOP

- `/transition rename` and new-id already exists as a directory → stop immediately, do not rename
- Lifecycle transition to an unknown status (not qc/complete/archived) → say: "Unknown status. Valid transitions: `to qc`, `to complete`, `to archived`."
- `/transition <id> refinement` on an archived study → stop: "Archived studies cannot be refined. If this study needs more work, create a new study that references it."
- Round stamp collision — `studies/<id>/<status>-<YYYY-MM>/` already exists → stop: "Round directory `<stamp>` already exists. Has a refinement already been started this month? Resolve manually before proceeding."
