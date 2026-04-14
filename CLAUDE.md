# DataScienceFabric — Project Context

## What this project is

DataDeliveryFabric (working name: DataScienceFabric) is a framework for healthcare data science teams. It helps a team manage script authoring, cataloging, adaptation, QC, and reporting across clinical research studies. The goal is to let a data scientist inherit, find, understand, adapt, and promote scripts without reinventing work — while keeping PHI safe and provenance clear.

The super-spec lives at `docs/specs/DSFabricPlan.md`. Read it before proposing anything structural.

## Current phase: **ITERATIVE PLAN → IMPLEMENT**

Specifications are complete. We are now in iterative implementation: each iteration gets a plan, then gets built.

**Master plan:** `docs/superpowers/plans/2026-04-11-datasciencefabric-master-plan.md` — covers all 6 iterations. Iteration 1 is fully detailed. Iterations 2–6 are outlined; each gets its own detailed plan before execution.

**Current iteration: Iteration 1 — Walking skeleton**
Goal: `/ingest` + `/find-similar` + `/adapt` + `repo-scanner` + test instance. The core loop a data scientist needs to find a script and adapt it for a study.

**Do:**
- Implement per the master plan, iteration by iteration
- Write the detailed plan for the next iteration before starting it
- Update `**Status:**` markers in `DSFabricPlan.md` §5 as commands are implemented
- Use `superpowers:executing-plans` or `superpowers:subagent-driven-development` to execute plans

**Do NOT without explicit user approval:**
- Skip ahead to a later iteration
- Add features or commands not in the spec
- Create `/init` or instance scaffolding before Iteration 6 (test instances are set up manually)

## Key files

- **`docs/specs/DSFabricPlan.md`** — super spec. §5 commands, §7 skills, §8 ingest, §9 warehouse, §10 study management, §11 configuration, §12 environments, §14 phases.
- **`docs/superpowers/plans/2026-04-11-datasciencefabric-master-plan.md`** — master iteration plan.
- **`docs/specs/todo.md`** — open questions and ideas scratch space (all deficiencies resolved).
- **`docs/specs/2026-04-11-deploy-design.md`** — `/deploy` design spec.
- **`docs/specs/2026-04-11-explain-design.md`** — `/explain` design spec (supersedes `explain-script`).

## Built artifacts

- **`.claude/skills/commit/SKILL.md`** — `/commit` with PHI / secrets / large-file / notebook-output checks. The only commit-time safety layer (no pre-commit hook).
- **`Fabric/`** — distributable framework files (created in Iteration 1).
- **`tests/instance/`** — test instance for validating each iteration (created in Iteration 1).

## Conventions

- **Framework files live in `Fabric/`.** Commands at `Fabric/.claude/commands/`, skills at `Fabric/.claude/skills/`, behavioral rules at `Fabric/.claude/`.
- **Test instance at `tests/instance/`** with a `.claude` symlink to `Fabric/.claude/`. Open Claude Code here to test.
- **Commands get `**Status:**` markers** in DSFabricPlan.md §5 once implemented.
- **Warn-and-confirm, never silently block.** Safety checks surface findings; the human judges.
- **`sensitive/` is the canonical home for PHI inputs.** Gitignored. Outputs go in `results/`. Only summaries in committed paths.
- **No `/run` command.** Execution is the user's responsibility. Each repo has its own README.
- **Lazy loading.** Skills and commands load catalog indices, warehouse, study content, and config files only when needed — not at session start.

## Tone and working style

- Be concise. The user reads fast and prefers short, direct responses.
- When starting a new session, orient around the current iteration and ask what to work on.
- Use `superpowers:brainstorming` before any new creative or design work.
- Don't add features beyond what the plan calls for.
