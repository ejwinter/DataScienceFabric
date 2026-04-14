# DataScienceFabric

## Your team's scripts are scattered. Your studies are on fire. Your senior analyst just left.

Every clinical research team has the same problem: years of extraction scripts living in someone's home directory, a shared drive nobody fully trusts, or a repo that hasn't been touched since the analyst who wrote it moved on. When a new study comes in, you start from scratch — or you spend three days hunting for the script you know exists somewhere, hoping you find the right version, hoping it still works.

**DSFabric fixes this.**

---

## What DSFabric Is

DSFabric is a Claude Code framework that turns your team's institutional knowledge into a working system. It knows your scripts, your studies, your conventions, and your IRB constraints — and it puts all of that at your fingertips through a conversational interface, right in your terminal.

It doesn't replace your workflow. It makes your workflow ten times faster.

---

## The Before

> "Does anyone have an AFib cohort script? I know Marcus wrote one last year."

> "Check the cardiac repo. Or maybe the shared drive. There's also a version in the IRB-2023 folder but I don't know if it's current."

> "The one in the cardiac repo uses the old ADT schema. Don't use that one."

> "Which one does use the new schema?"

> "...I'll just write a new one."

**3 days lost. Duplicate work. No shared memory.**

---

## The After

```
/find-similar AFib cohort extraction with demographics

Found 4 results:

1. [warehouse] warehouse/cardiac/extract_afib_cohort.sql
   Extracts AFib patients (I48.*) with demographics. Validated across 3 studies.

2. [repo-cardiac] extract_cohort.sql
   ICD-10 I48.*, date range filtering, similar output shape.
   Note: pre-2023 ADT schema — may need updating.
```

**30 seconds. Ranked. Annotated. The team's own guidance, applied automatically.**

---

## The Core Loop

### 1. Drop in a protocol. Get structured specs.

Hand DSFabric a PDF, an email, a spec document — whatever the PI sent you. It reads it and gives you back structured cohort criteria: inclusion/exclusion rules, ICD codes, date ranges, data elements. Not a summary. A spec you can actually script against.

```
/ingest study IRB-2025-0047: cardiac_protocol_v3.pdf

Extracted:
  Study period: 2022-01-01 – 2024-12-31
  Inclusion: ICD-10 I48.* (AFib), ≥1 encounter
  Exclusion: Age < 18 at index date; prior cardiac surgery (CPT 33XXX) within 12 months
  Data elements: MRN, DOB, sex, first_afib_date, BMP/CBC labs

Ambiguity flagged: "reduced LVEF" threshold not specified — confirm cutoff before scripting?
```

### 2. Find what you already have.

Search across every registered source repo and your team's warehouse in one command. Results are ranked. Warehouse scripts — the ones your team has already validated — rank first.

### 3. Adapt it for your study.

Point DSFabric at a script and tell it what changed. It reads your study specs, proposes exact changes, checks for relevant utilities in your registered libraries, and waits for your sign-off before writing a single line. Every output gets a provenance header so you always know where it came from.

```sql
-- Source: ../../repos/cardiac/extract_cohort.sql
-- Adapted: 2026-04-14
-- Study: IRB-2025-0047
-- Changes: Updated date range to 2022-2024; added age < 18 exclusion
```

### 4. Promote the good ones.

When a script survives QC and a real study, promote it to the warehouse. Style checks. Architecture compliance. Logic validation. IRB number gate. Then it's an institutional asset — available to the next analyst who needs it.

---

## What Your Team Gets

**The new analyst onboards in hours, not weeks.**
Your script catalog is indexed, searchable, and annotated with your team's own guidance. "Prefer newer scripts — older ones predate the 2023 ADT schema migration" is in the catalog, not in someone's head.

**No more mystery scripts.**
Every adapted script carries a provenance header: source file, date, study, what changed. Rename a study? One command patches every header. The audit trail is automatic.

**PHI stays where it belongs.**
Patient ID lists and cohort files live in `sensitive/` — gitignored, never committed. Raw outputs go in `results/` — same protection. If a generated script would write patient data to a committed path, DSFabric stops and tells you before it happens. You decide. It never silently blocks or silently proceeds.

**Your institutional knowledge compounds.**
Every promoted script makes the warehouse stronger. Every study adds to the catalog. Every adaptation builds on a real prior. The team gets smarter the longer you use it — and that knowledge survives turnover.

**IRB compliance is structural, not procedural.**
Study population scope changes are flagged before execution. Scripts can't be promoted without an IRB number. PHI-adjacent fields trigger reminders. The guardrails are built into the workflow, not written in a policy doc nobody reads.

---

## Built for How You Actually Work

DSFabric does not run your scripts. You run your scripts — in your environment, with your credentials, using whatever execution workflow your team has. DSFabric is the layer that helps you find, understand, build, and track them.

It lives inside Claude Code. No new infrastructure. No new accounts. No integration project. Point it at your repos, configure your conventions, open the directory — you're done.

Source repos are read-only. DSFabric never writes back to them. Your existing repos stay exactly as they are.

---

## Commands That Do Real Work

| What you need | Command |
|---|---|
| Turn a protocol into cohort criteria | `/ingest` |
| Find scripts your team already has | `/find-similar` |
| Adapt a script for a new study | `/adapt` |
| Build a new extraction from scratch | `/new-extraction` |
| Understand what a script does | `/explain` |
| Check a script for logic issues | `/explain --validate` |
| Translate SQL to Python (or vice versa) | `/translate` |
| Index your source repos | `/catalog refresh` |
| Run QC on a script | `/qc-review` |
| Promote a script to the warehouse | `/promote` |
| Generate a study report | `/build-report` |

---

## This Is Not a New Tool to Learn

If your team uses Claude Code, DSFabric is a configuration away. It's a framework, not a service. Your data stays on your infrastructure. Your repos stay where they are. Your workflow stays yours — just with an AI assistant that actually knows your codebase.

---

## The Problem It Solves, One More Time

Clinical research data science is slow because institutional knowledge doesn't transfer. Scripts get rewritten. Mistakes get repeated. New analysts start from zero. Senior analysts spend their time answering the same questions instead of doing the work only they can do.

DSFabric is the system that captures that knowledge — in your catalog, your warehouse, your provenance headers — and makes it available to everyone on the team, on every study, from day one.

**Your team's best work, available to everyone. Your PHI, never at risk. Your scripts, always findable.**

---

*DSFabric requires Claude Code. Works with any SQL, Python, R, or SAS script repo.*
