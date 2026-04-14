# /update — Apply DSFabric Updates to an Instance

## Purpose
Update framework-owned files in an existing DSFabric instance. Run this command from within the DataScienceFabric repo after pulling the latest changes.

## Arguments
- `$ARGUMENTS` — the target folder path of the DSFabric instance to update (required).

## Pre-Flight

1. Verify `$ARGUMENTS` is provided. If not, ask: "Which DSFabric instance should I update? Provide the folder path."
2. Resolve the path: if `$ARGUMENTS` is relative, interpret it relative to the parent of the DataScienceFabric repo (same convention as `/init`).
3. Verify the target folder contains a `CLAUDE.md` with `@import .claude/fabric-core.md`. If not, warn: "This doesn't look like a DSFabric instance. Run `/init` first."
4. **Self-update check** — compare the SHA-256 of `Fabric/.claude/commands/update.md` against the stored checksum for `.claude/commands/update.md` in the target. If they differ, copy the new `update.md` to the target immediately and stop:
   > "The update command itself has changed. I've applied that change. Please re-run `/update` to continue with the updated instructions."

## Candidate Files

Framework-owned files that may be updated:

- `.claude/fabric-core.md`
- `.claude/fabric-irb.md`
- All files under `.claude/commands/`
- All files under `.claude/skills/`
- All files under `standards/architectures/`
- All files under `standards/qc-processes/`
- All files under `standards/report-templates/`
- All files under `standards/style-guides/`

### Never touch

- `CLAUDE.md` — team-owned content
- `team_configurations.md` — team data
- `catalog/`, `links/`, `staging/`, `studies/` — instance content
- `.gitignore` — instance-specific
- `.claude/fabric-source.md` — instance-specific config
- `.claude/fabric-checksums.md` — rewritten by this command, not a candidate for source copy

## Checksum-Driven Update

`.claude/fabric-checksums.md` records the SHA-256 hash of each framework file as last written by `/init` or `/update`.

For each candidate file:

1. Compute the **source hash**: `shasum -a 256 Fabric/.claude/<file>`
2. Look up the **stored hash** in the target's `fabric-checksums.md`
3. If source hash == stored hash → no change; skip
4. If source hash != stored hash (or file is new in source):
   a. Compute the **instance file hash**: `shasum -a 256 <target>/.claude/<file>`
   b. If instance hash == stored hash → file unchanged locally; overwrite silently
   c. If instance hash != stored hash → file was locally modified; warn:
      > "`.claude/<file>` has both a framework update and local modifications. Overwriting will replace your local changes. Proceed?"

If `fabric-checksums.md` does not exist in the target (instance predates checksum support): overwrite all candidate files and generate the checksum file afterward.

After all updates are applied, rewrite `<target>/.claude/fabric-checksums.md` with current hashes of all framework files in the target.

## Reporting

After completing, report:

1. Files updated (source changed and written)
2. Files skipped (source unchanged)
3. New commands or skills added (in source but not previously in target)
4. Commands or skills removed (in target but not in source) — list them; do not auto-delete
5. Any files with local modifications that were skipped (user declined overwrite)

## Red flags — STOP

- Target path is inside the DataScienceFabric repo → refuse
- `fabric-source.md` Local path points elsewhere → note it: "Your instance tracks a different DataScienceFabric clone. Proceed with this one?"
