# /submit-fabric-idea — Submit an Idea to the DSFabric Backlog

## Purpose

File a GitHub issue against the DataScienceFabric framework repo to suggest an improvement, flag a gap, or propose a new feature. The agent drafts the issue from current session context; the user confirms before anything is submitted.

## GitHub Repo

Read `.claude/fabric-source.md` and find the `Remote:` line. Parse the `owner/repo` slug from the URL (e.g., `https://github.com/ejwinter/DataScienceFabric` → `ejwinter/DataScienceFabric`). This is the target repo.

## Flow

### Step 1 — Draft from context

Using your current session context (which command the user was running, what problem or friction surfaced, what they were trying to accomplish), pre-populate three fields:

- **Title** — one-line description of the idea
- **Problem** — what gap, friction, or missing capability prompted this
- **Proposed solution** — what change to DSFabric would address it (directional is fine; does not need to be fully specified)

### Step 2 — Guided review, one field at a time

Present each field with its draft value and wait for confirmation before moving to the next.

1. Show the draft title. Ask: "Does this title capture the idea, or would you like to change it?"
2. Show the draft problem statement. Ask: "Does this capture the problem?"
3. Show the draft proposed solution. Ask: "Does this capture the proposed solution?"

### Step 3 — Final confirmation

Display the complete issue body (using the template below) and ask: "Ready to submit this issue?"

Do not submit until the user explicitly confirms.

### Step 4 — Submit

**Primary:** Run:

```bash
gh issue create \
  --repo <owner/repo> \
  --title "<confirmed title>" \
  --body "<confirmed body>"
```

**Fallback** (if `gh` is unavailable, not installed, or not authenticated): Print:

> "I couldn't submit via `gh`. Open this URL to file the issue manually:"
>
> `https://github.com/<owner/repo>/issues/new?title=<url-encoded-title>&body=<url-encoded-body>`

URL-encode the title and body (spaces → `%20`, newlines → `%0A`, `#` → `%23`, etc.).

## Issue Body Template

```
## Problem

<problem description>

## Proposed Solution

<proposed solution>

## Context

Submitted from instance: <basename of the instance directory>
Command context: <one sentence describing what the user was doing when the idea came up>
```
