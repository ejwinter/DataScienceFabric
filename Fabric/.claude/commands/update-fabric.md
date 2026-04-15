# /update-fabric — Update This DSFabric Instance

## Purpose

Pull the latest DSFabric framework files into this instance. Run this command from within your instance directory.

## Source Resolution

Find the DataScienceFabric framework source in this order:

1. **Sibling directory** — check for `../DataScienceFabric` relative to this instance root. Use it if present.
2. **`fabric-source.md` Local path** — read `.claude/fabric-source.md` and check the `Local:` line. Use it if the path exists and differs from the sibling.
3. **Not found** — read the `Remote:` line from `.claude/fabric-source.md` and stop with:
   > "I couldn't find the DataScienceFabric source. Two options:
   > - Clone it: `git clone <remote> ../DataScienceFabric`
   > - Create a symlink: `ln -s /path/to/your/local/clone ../DataScienceFabric`
   > Let me know once it's in place and I'll proceed."

## Self-Update Check

Before processing any other files:

1. Compute: `shasum -a 256 <source>/Fabric/.claude/commands/update-fabric.md`
2. Look up the stored hash for `commands/update-fabric.md` in `.claude/fabric-checksums.md`
3. If they differ:
   a. Copy `<source>/Fabric/.claude/commands/update-fabric.md` to `.claude/commands/update-fabric.md`
   b. Stop with:
      > "The update-fabric command itself has changed. I've applied that change. Please re-run `/update-fabric` to continue with the updated instructions."

## Candidate Files

Framework files eligible for update (paths relative to `.claude/` in both source and instance):

- `fabric-core.md`
- `fabric-irb.md`
- All files under `commands/`
- All files under `skills/`
- All files under `../standards/architectures/`
- All files under `../standards/qc-processes/`
- All files under `../standards/report-templates/`
- All files under `../standards/style-guides/`

In the source, these live under `<source>/Fabric/.claude/` and `<source>/Fabric/standards/`.

## Never Touch

- `CLAUDE.md`
- `team_configurations.md`
- `catalog/`, `links/`, `staging/`, `studies/`
- `.gitignore`
- `.claude/fabric-source.md`
- `.claude/fabric-checksums.md` (rewritten by this command, not a candidate)
- `exemplars.md`
- `template/` contents

## Update Logic

For each candidate file:

1. Compute **source hash**: `shasum -a 256 <source>/Fabric/.claude/<relative-path>`
2. Look up **stored hash** in `.claude/fabric-checksums.md` for this file
3. If source hash == stored hash → skip (no framework change)
4. If source hash != stored hash (or file is new in source):
   a. Compute **instance hash**: `shasum -a 256 .claude/<relative-path>`
   b. If instance hash == stored hash → file unmodified locally; overwrite silently
   c. If instance hash != stored hash → warn and wait:
      > "`.claude/<relative-path>` has both a framework update and local modifications. Overwriting will replace your local changes. Proceed?"

If `.claude/fabric-checksums.md` does not exist (instance predates checksum support): overwrite all candidate files, then generate the checksum file afterward.

After all updates are applied, rewrite `.claude/fabric-checksums.md` with SHA-256 hashes of all current framework files in the instance.

## Reporting

After completing, report:

1. **Updated** — files where a framework change was applied
2. **Skipped** — files with no framework change
3. **Added** — new commands or skills present in source but not previously in this instance
4. **Removed from source** — commands or skills in this instance but absent from source (list them; do not auto-delete)
5. **Skipped (local modifications)** — files where the user declined overwrite
