# repo-scanner

Runs automatically at session start. Does two things: displays a session greeting and checks registered source repos for staleness.

## Trigger

Run this skill at the start of every session before responding to the user.

## Behavior

### 1. Read session state

- Read `.focus` if it exists. Extract `type` and `id`.
- Read `team_configurations.md`. Extract `team.name` and the list of registered repos under `sources.registered_repos`.

### 2. Staleness check

For each registered repo:

1. Check if the directory exists at the registered path AND at `links/<repo-name>` (try links/ first, then registered path, then `../<repo-name>`).
2. If directory not found: mark as `✗ not found`.
3. If found: compare each file's current mtime against the `last_indexed` timestamp in `catalog/<repo-name>.md`. If any file is newer: mark as `⚠ N files changed`. If all current: mark as `✓`.

Do not read any file content during this check — stat/mtime only.

### 3. Display greeting

Display the greeting as a brief code block:

```
DSFabric — [team name]
Focus:    [study id and name, or "none — use /focus-on to set one"]
Sources:  [N] repos registered
Catalog:  [repo-name] ✓   [repo-name] ⚠ 3 files changed   [repo-name] ✗ not found at ../repo-legacy
          [suggested action if any warnings/errors]
```

### 4. After greeting

Do not load catalog index content, warehouse files, or study specs. Wait for the user's first message.

## Suggested actions

- `⚠ N files changed` → "Run `/catalog refresh <repo-name>` to update"
- `✗ not found` → "Run `/configure sources` to update or remove it"

## Example greeting

```
DSFabric — QHSFabric
Focus:    study IRB-2025-0047 (Diabetes + CV Outcomes)
Sources:  2 repos registered
Catalog:  repo-cardiac ✓   repo-labs ⚠ 4 files changed
          Run /catalog refresh repo-labs to update
```
