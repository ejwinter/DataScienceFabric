# /init — Scaffold a New DSFabric Instance

## Purpose
Create a new DSFabric instance in a folder next to the DataScienceFabric repo. Run this command from within the DataScienceFabric repo.

## Arguments
- `$ARGUMENTS` — the name or relative path for the new instance, interpreted relative to the **parent folder of the DataScienceFabric repo** (required).

  Examples (assuming DataScienceFabric is at `~/source/DataScienceFabric`):
  - `/init QHSFabric` → creates `~/source/QHSFabric`
  - `/init teams/cardiology` → creates `~/source/teams/cardiology`

  To resolve the target path: take the DataScienceFabric repo root, go up one level, then append `$ARGUMENTS`.

## Pre-Flight

1. Verify `$ARGUMENTS` is provided. If not, ask: "What should the instance folder be named? It will be created next to the DataScienceFabric repo."
2. Resolve the absolute target path as described above. Show the user the resolved path and confirm before proceeding.
3. Check for early-exit conditions in the target folder:
   - If the folder exists and its `CLAUDE.md` contains `@import .claude/fabric-core.md` → warn: "A DSFabric instance already exists here. Do you want to reinitialize (overwrites framework files, preserves team data) or abort?"
   - If the folder exists with other content → warn and confirm before writing into it.

## Scaffold Steps

### 1. Create directory structure

```
<target>/
  .claude/
    commands/        # Copied from Fabric/.claude/commands/
    skills/          # Copied from Fabric/.claude/skills/
    architectures/   # Copied from Fabric/standards/architectures/
    qc-processes/    # Copied from Fabric/standards/qc-processes/
    report-templates/ # Copied from Fabric/standards/report-templates/
    style-guides/    # Copied from Fabric/standards/style-guides/
    fabric-core.md   # Copied from Fabric/.claude/fabric-core.md
    fabric-irb.md    # Copied from Fabric/.claude/fabric-irb.md
    fabric-source.md # Generated (see step 3)
  catalog/           # Catalog index files live here
    README.md
  links/             # Symlinks to registered source repos live here
    README.md
  staging/           # Ingest staging area
    README.md
  studies/           # One subdirectory per study
    README.md
  team_configurations.md  # Copied from Fabric/template/team_configurations.md
  CLAUDE.md               # Generated from Fabric/template/CLAUDE.md
  .gitignore              # Copied from Fabric/template/.gitignore
```

Use `cp -r` to copy each `Fabric/.claude/` subdirectory into `<target>/.claude/`. Do not copy the DataScienceFabric `.claude/` root directory (which contains `init.md` and `update.md`) — only the `Fabric/.claude/` contents.

### 2. Ask for team name

Ask: "What is this team's name? (This will appear in the instance CLAUDE.md and session greeting)"

Replace `[TEAM_NAME]` in the copied `CLAUDE.md` with the team's name.

Also update `team_configurations.md`: replace `"[TEAM_NAME]"` under `## Team` with the team's name.

### 3. Create `.claude/fabric-source.md`

The local DataScienceFabric path is known — it's the repo this command is running from. Compute it as a relative path from the new instance (typically `../DataScienceFabric`).

Write `<target>/.claude/fabric-source.md`:

```markdown
# DSFabric Source

<!--
  Used by /update to find the DSFabric framework repo.
  Update Local if you move your local clone. Remote is used as fallback if Local is missing.
-->

Local: ../DataScienceFabric
Remote: https://github.com/ejwinter/DataScienceFabric
```

### 4. Create README files

Write a one-line `README.md` in each instance directory:

- `catalog/README.md`: "Catalog index files. One .md file per registered source repo. Managed by /catalog."
- `links/README.md`: "Symlinks to registered source repos. Managed by /configure sources."
- `staging/README.md`: "Staging area for /ingest. Files here are ephemeral — do not commit."
- `studies/README.md`: "One subdirectory per study. Created by /focus-on when a new study ID is first used."

### 5. Write checksums

After all framework files are copied, compute the SHA-256 hash of each and write `<target>/.claude/fabric-checksums.md`:

```markdown
# DSFabric Checksums

<!-- Auto-maintained by /init and /update. Do not edit manually. -->

| File | SHA-256 |
|------|---------|
| .claude/fabric-core.md | <hash> |
| .claude/fabric-irb.md | <hash> |
| .claude/commands/adapt.md | <hash> |
| ... | ... |
```

Use `shasum -a 256 <file>` for each file. Record every file under `.claude/commands/`, `.claude/skills/`, `standards/architectures/`, `standards/qc-processes/`, `standards/report-templates/`, `standards/style-guides/`, and each `.claude/fabric-*.md` that was copied.

Exclude `fabric-checksums.md` and `fabric-source.md` from the checksum list.

### 6. Offer source registration

Ask: "Do you want to register any source repos now? You can also do this later with `/configure sources`."

If yes: walk through the `/configure sources` interactive flow (see that command's definition) for each source the user wants to add, writing entries into `team_configurations.md`.

If no: move on.

### 7. Offer git init

Ask: "Should I initialize a git repo in the new instance?"

If yes: run `git init` in `<target>`, then `git add -A` and `git commit -m "init: scaffold DSFabric instance"`.

### 8. Wrap up

Print the resolved instance path and tell the user:

```
DSFabric instance created at: <absolute target path>

Open Claude Code there to start working:
  cd <target path>
  claude

Next steps:
  /configure sources    Register your source repos
  /ingest               Ingest a protocol or study document
  /find-similar         Find relevant scripts in your sources
```

## Red flags — STOP

- `$ARGUMENTS` resolves to a path inside the DataScienceFabric repo itself → refuse: "The instance must be outside the DataScienceFabric repo. Provide a path next to it, not inside it."
- Target path already has a git repo and untracked changes → warn before `git init`
