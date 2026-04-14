# /focus-on

Sets or displays the current session focus. Focus persists in `.focus` (gitignored, local only — each user maintains their own without affecting teammates).

## Usage

```
/focus-on                        → display current focus
/focus-on <id>                   → focus a study by ID
/focus-on study <id>             → same, explicit type prefix
/focus-on clear                  → drop focus entirely
```

## Behavior

### Display (no args)

Read `.focus` if present. Display:

```
Focus: study <id> — <Summary field from studies/<id>/study.md>
Set: <date from .focus>
```

If `.focus` does not exist: "No focus set. Use `/focus-on <study-id>` to set one."

### Set focus

1. Look up `studies/<id>/study.md`. If not found, say:
   ```
   Study <id> not found. Available studies:
   - <list directory names under studies/>
   Did you mean one of these?
   ```
2. Read the `**Summary:**` field from `study.md`.
3. Confirm: "Focusing on study <id> — <summary>. Right?"
4. On confirmation, write `.focus`:
   ```
   type: study
   id: <id>
   set: <YYYY-MM-DD>
   ```

### Clear focus

Delete `.focus`. Say: "Focus cleared."

## Effect on output routing

When a study is focused, commands that produce output (`/adapt`, `/new-extraction`, `/qc-review`, `/build-report`) write to that study's directories without asking. When no focus is set, those commands ask before writing.

## Red flags — STOP

- Argument looks like a file path (contains `/` or `.`) → say: "Use a study ID, not a file path. Study IDs are directory names under `studies/`."
- `.focus` exists but the referenced study directory is gone → warn: "Focused study <id> not found — it may have been renamed. Run `/focus-on <new-id>` to update."
