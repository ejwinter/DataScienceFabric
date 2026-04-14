# /exemplar

Marks a file as a good or poor pattern. Runs a short interview and writes an entry to `exemplars.md`. Feeds `pattern-library`.

## Usage

```
/exemplar <path>              → mark as good pattern
/exemplar --poor <path>       → mark as anti-pattern
```

## Behavior

1. Verify the file exists at `<path>`. If not: "File not found: <path>. Check the path and try again."
2. Derive the filename (basename of path) for the entry heading.
3. Run the interview — one question at a time, wait for each answer:

**Good exemplar questions:**
1. "What should someone learn from this?"
2. "What mistake or alternative does this prevent?"

**Poor exemplar questions:**
1. "What's the problem with this pattern?"
2. "What should be done instead?"

4. Check if `exemplars.md` exists at the instance root. If not, create it using the template:
   ```markdown
   # Exemplars

   Team-curated patterns and anti-patterns. Used by `pattern-library` to guide code generation.
   Add entries with `/exemplar <path>` (good pattern) or `/exemplar --poor <path>` (anti-pattern).

   <!-- entries added below by /exemplar -->
   ```

5. Append the new entry to `exemplars.md`:

For a good exemplar:
```markdown
## <filename>
path: <path>
label: good
teaches: <answer to question 1>
prevents: <answer to question 2>
added: <YYYY-MM-DD>
```

For a poor exemplar:
```markdown
## <filename>
path: <path>
label: poor
teaches: <answer to question 1 — the problem>
prevents: <answer to question 2 — what to do instead>
added: <YYYY-MM-DD>
```

6. Confirm: "Added `<filename>` to `exemplars.md` as a <good/poor> pattern."

## Note

`exemplars.md` is committed — entries are shared with the whole team. `/explain` (Iteration 3) will reference these entries when explaining why patterns were chosen.

## Red flags — STOP

- File path does not exist → say so and stop; do not create a phantom entry
- User runs `/exemplar` with no path argument → say: "Provide a file path. Usage: `/exemplar <path>` or `/exemplar --poor <path>`"
