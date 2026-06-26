---
name: handoff
version: 1.0.0
description: |
  One skill for never losing context across sessions. Default mode writes a grounded,
  committed HANDOFF.md so a fresh session with zero memory can resume — every claim verified
  against real repo state (git + files + quality gates) before writing. Also does fast
  ephemeral checkpoints (quick), resume (restore), and listing (list). Replaces the former
  /context-save and /context-restore.
  Use when asked to "write a handoff", "wrap up the session", "save my work", "resume", or
  "pick up where I left off".
  Proactively suggest when a session is ending or before a long break. (gstack)
voice-triggers:
  - "handoff"
  - "write a handoff"
  - "wrap up the session"
  - "save my work"
  - "where was i"
allowed-tools:
  - Bash
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - AskUserQuestion
triggers:
  - write a handoff
  - update the handoff
  - handoff doc
  - hand off this work
  - wrap up the session
  - save context for the next session
  - save progress
  - save state
  - save my work
  - resume where i left off
  - restore context
  - where was i
  - pick up where i left off
---

# /handoff — Never Lose Context Across Sessions

One skill for context continuity. It keeps `HANDOFF.md` — a **committed, single source of
truth** that lets a fresh session (with zero memory of this work) resume with no loss of
context, logic, or momentum — and also handles fast ephemeral checkpoints and resume.

**HARD GATE:** This skill never implements product code changes. It reads broadly across the
repo, then writes only `HANDOFF.md` (durable mode) or a saved-context file (quick mode), or
reads saved context (restore/list).

---

## Detect mode

Parse the user's input to choose a mode. Default to **save** when no mode is given.

- `/handoff` or `/handoff save [title]` → **Save (durable)** — write/refresh committed `HANDOFF.md`.
- `/handoff quick [title]` (or `save --quick`) → **Quick (ephemeral)** — fast checkpoint to local state.
- `/handoff restore [title-fragment|number]` → **Restore** — load the most recent saved context.
- `/handoff list [--all]` → **List** — show saved ephemeral checkpoints.

Durable vs ephemeral, in plain terms: **save** is the thorough, committed document you write at a
real stopping point or before handing work to someone else (or to tomorrow's you). **quick** is a
30-second personal bookmark that lives in local state and is never committed.

---

## Mode: Save (durable) — the grounded HANDOFF.md ritual

Favor exhaustive and concrete over concise; this document is allowed to be long. The failure
mode this mode exists to prevent: a handoff written from the current session's memory, which has
**drifted** from what is actually on disk. So the non-negotiable rule is **ground before you write**.

### Step 0 — Ground yourself before writing (never skip)

Do not write from memory alone. Inspect the actual repository and capture real state:

1. **Git state.** Run `git log --oneline -15`, `git status`, `git branch --show-current`.
   Record the current commit hash + message, the branch, whether the working tree is clean,
   and whether HEAD is pushed to the remote.
2. **Read the existing handoff + companion docs** so the update reconciles with them instead of
   contradicting them. Look for whichever of these exist: `HANDOFF.md`, `CLAUDE.md` / `AGENTS.md`,
   `README.md`, `ROADMAP.md`, `PROGRESS_LOG.md` / `CHANGELOG.md`, `TODOS.md`, and any
   architecture/spec docs.
3. **If a roadmap with an Inbox exists,** note any untriaged ideas so pending ideas survive across
   sessions. (See `/roadmap`.)
4. **Verify before you cite.** Open every key file you are about to describe and confirm the paths,
   function/symbol names, and snippets you quote actually exist as written. Never cite from memory.
5. **Quality gates.** Detect the project's gates from its manifest (e.g. `package.json` scripts,
   `Makefile`, `pyproject.toml`, CI config) — type-check, tests, lint, build. Record the **exact
   command** for each and its current pass/fail status. If you did not run a gate this session, say
   so rather than asserting it passes.

Label every "current state" claim as **[verified]** (checked this session) or **[assumed]** (from
context, unconfirmed).

### Step 1 — Update in place; preserve the thread

`HANDOFF.md` is the **only** source of truth, not a fresh doc each time. Merge into the existing
file (create it if absent):

- Keep still-valid history and rationale; update what changed; prune or mark what is now stale.
- **Never silently delete a past decision** — note when and why it was superseded.
- If anything would contradict `CLAUDE.md`/`AGENTS.md` or `ROADMAP.md`, fix the contradiction and
  state which doc you treated as canonical.
- Where conventions live canonically elsewhere (e.g. `CLAUDE.md`, which the harness auto-loads),
  **summarize and point there** rather than duplicating wholesale — duplication drifts.

#### Sections to write

0. **TL;DR cockpit (top of doc)** — a 30-second orient: one-line goal, current phase/milestone,
   last commit (hash + message), tree clean/dirty + pushed?, the single most important next action,
   and any blocker. Date it with an **absolute** date (e.g. 2026-06-21); never "today/yesterday".
1. **Project goal** — what is being built and why, in 2–3 sentences.
2. **Architecture** — structure, key files with real paths, how the pieces fit, the stack/dependencies
   with versions, **and the external/infra state**: deploy targets, databases, services, env vars —
   what is configured vs missing (call out secrets or keys that gate features).
3. **How to run & verify** — exact commands to install, run, and exercise the change locally; the
   quality gates and how to run them; and what "working" looks like so the next session can confirm
   before trusting anything. Note setup landmines (generated code, required env vars). State the rule:
   don't claim "done" until the gates pass.
4. **Decisions & rationale** — every meaningful decision, why, and the alternatives rejected and why.
   The part normally lost. Include superseded decisions with the reason they changed.
5. **Conventions** — naming, patterns, style, rules being followed, so the next session stays
   consistent. (Summarize + link if these live canonically in another doc.)
6. **Current state** — what is done and working **[verified/assumed]**, what is partial, and exactly
   where work stopped (which file, which function, which line of thinking). Tie it to the git state
   from Step 0.
7. **Open threads & gotchas** — unresolved questions, known bugs, fragile or counterintuitive things,
   **and an explicit DO-NOT-DO list** (traps the next session could fall into — things already tried
   and rejected).
8. **Next steps** — remaining to-dos in priority order, each concrete enough to act on without
   re-asking: which file, what change, expected outcome, what it depends on.
9. **Resume instruction** — a one-paragraph "start here" telling the next session the first concrete
   action.

### Step 2 — Self-check before finishing

Re-read the draft and verify:
- every file path and symbol cited exists;
- every command is runnable;
- nothing contradicts the repo or the companion docs;
- every state claim is labelled **[verified]/[assumed]**;
- no relative dates.

Fix what fails. If anything stays ambiguous or unconfirmed, **flag it explicitly in-line rather than
guessing.**

Pairs well with a commit step — after writing, commit the updated `HANDOFF.md` (or run `/ship`).

---

## Mode: Quick (ephemeral) — fast personal checkpoint

A 30-second bookmark to local state. **Infer, don't interrogate** — use git state and conversation
context to fill it in; only ask for a title if it genuinely can't be inferred.

### Step 1 — Gather state

```bash
SLUG=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//;s/-*$//')
[ -z "$SLUG" ] && SLUG=default
echo "=== BRANCH ==="; git rev-parse --abbrev-ref HEAD 2>/dev/null
echo "=== STATUS ==="; git status --short 2>/dev/null
echo "=== DIFF STAT ==="; git diff --stat 2>/dev/null
echo "=== STAGED DIFF STAT ==="; git diff --cached --stat 2>/dev/null
echo "=== RECENT LOG ==="; git log --oneline -10 2>/dev/null
```

### Step 2 — Summarize context

From the gathered state plus conversation history, produce: (1) **what's being worked on**,
(2) **decisions made** (and why), (3) **remaining work** (priority order), (4) **notes** (gotchas,
blocked items, open questions, things tried that didn't work). If the user gave a title, use it;
otherwise infer a concise 3–6 word title.

### Step 3 — Write the saved-context file

Compute the path in bash (NOT in the LLM prompt) so user-supplied titles can't inject shell
metacharacters. The sanitizer is an allowlist: only `a-z 0-9 - .` survive.

```bash
SLUG=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//;s/-*$//')
[ -z "$SLUG" ] && SLUG=default
CHECKPOINT_DIR="${GSTACK_HOME:-$HOME/.gstack}/projects/$SLUG/checkpoints"
mkdir -p "$CHECKPOINT_DIR"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
RAW="${TITLE_RAW:-untitled}"
TITLE_SLUG=$(printf '%s' "$RAW" | tr '[:upper:]' '[:lower:]' | tr -s ' \t' '-' | tr -cd 'a-z0-9.-' | cut -c1-60)
TITLE_SLUG="${TITLE_SLUG:-untitled}"
FILE="${CHECKPOINT_DIR}/${TIMESTAMP}-${TITLE_SLUG}.md"
if [ -e "$FILE" ]; then
  SUFFIX=$(LC_ALL=C tr -dc 'a-z0-9' < /dev/urandom 2>/dev/null | head -c 4 || printf '%04x' "$$")
  FILE="${CHECKPOINT_DIR}/${TIMESTAMP}-${TITLE_SLUG}-${SUFFIX}.md"
fi
echo "FILE=$FILE"
```

The on-disk directory name is `checkpoints/` — a legacy path kept so context saved by the former
`/context-save` remains loadable. Users never see it. Write the file to the exact `$FILE` printed
above. Saved files are **append-only** — never overwrite or delete. File format:

```markdown
---
status: in-progress
branch: {current branch name}
timestamp: {ISO-8601, e.g. 2026-04-18T14:30:00-07:00}
files_modified:
  - path/to/file1
---

## Working on: {title}

### Summary
{1-3 sentences: high-level goal and current progress}

### Decisions Made
{architectural choices, trade-offs, reasoning}

### Remaining Work
{numbered next steps, priority order}

### Notes
{gotchas, blocked items, open questions, things tried that didn't work}
```

`files_modified` comes from `git status --short` (staged + unstaged), relative paths. After writing,
confirm: title, branch, file path, files modified — and remind: "Resume later with `/handoff restore`."

---

## Mode: Restore — resume where you left off

**Default: load the most recent saved context across ALL branches** (cross-branch / Conductor
workspace handoff). Do NOT filter the candidate set by current branch — `list` does that, `restore`
does not.

### Step 1 — Prefer the canonical HANDOFF.md, then checkpoints

If a committed `HANDOFF.md` exists at the repo root, it is the canonical source — read it and present
its TL;DR cockpit + Resume instruction first. Then also locate ephemeral checkpoints:

```bash
SLUG=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//;s/-*$//')
[ -z "$SLUG" ] && SLUG=default
CHECKPOINT_DIR="${GSTACK_HOME:-$HOME/.gstack}/projects/$SLUG/checkpoints"
if [ ! -d "$CHECKPOINT_DIR" ]; then
  echo "NO_CHECKPOINTS"
else
  FILES=$(find "$CHECKPOINT_DIR" -maxdepth 1 -name "*.md" -type f 2>/dev/null | sort -r | head -20)
  [ -z "$FILES" ] && echo "NO_CHECKPOINTS" || echo "$FILES"
fi
```

"Most recent" means the filename `YYYYMMDD-HHMMSS` prefix (stable across copies/rsync), NOT
filesystem mtime. The `sort -r` puts newest first.

### Step 2 — Load and present

- If the user gave a title fragment or number, match it among the candidates; otherwise load the
  first file from `sort -r` (newest).
- Present a summary: title, branch (from frontmatter), saved time, status, then Summary / Remaining
  Work / Notes. If the current branch differs from the saved branch, note it and suggest switching.

### Step 3 — Offer next steps (AskUserQuestion)

A) Continue working on the remaining items · B) Show the full saved file · C) Just needed the
context, thanks. If A, summarize the first remaining item and suggest starting there.

If both `HANDOFF.md` is absent and Step 1 printed `NO_CHECKPOINTS`: "No saved context yet. Run
`/handoff` (durable) or `/handoff quick` (fast) to save your working state first."

---

## Mode: List — browse ephemeral checkpoints

```bash
SLUG=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//;s/-*$//')
[ -z "$SLUG" ] && SLUG=default
CHECKPOINT_DIR="${GSTACK_HOME:-$HOME/.gstack}/projects/$SLUG/checkpoints"
if [ -d "$CHECKPOINT_DIR" ]; then
  find "$CHECKPOINT_DIR" -maxdepth 1 -name "*.md" -type f 2>/dev/null | sort -r
else
  echo "NO_CHECKPOINTS"
fi
```

**Default:** show checkpoints for the **current branch** only (read each file's `branch` frontmatter).
With `--all`, show every branch and add a Branch column. Parse the title from the filename (the part
after the timestamp). Present as a table (#, Date, Title, [Branch], Status). If none: "No saved
checkpoints yet. Run `/handoff quick` to save your current state."

---

## Notes

- **One mental model.** `/handoff` is the single home for context continuity. It absorbs and replaces
  the former `/context-save` and `/context-restore` (still available as thin aliases that redirect
  here). The ephemeral checkpoint path is unchanged, so previously-saved files still load.
- **Durable vs ephemeral:** use `save` (default) for the committed, exhaustive, grounded `HANDOFF.md`
  at real stopping points; use `quick` for a fast local bookmark mid-session.
- **Read-mostly, one writer.** Reads broadly across the repo; writes only `HANDOFF.md` (save) or a
  checkpoint file (quick). Never modifies product code.
- Quote real file paths, function names, and snippets where they matter — don't abstract them away.
- Pairs with `/roadmap` (carry untriaged Inbox ideas across sessions) and `/ship` (commit the updated
  `HANDOFF.md`).
