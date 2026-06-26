#!/usr/bin/env bash
# install-skills.sh — install the standalone production-ready / handoff / roadmap skills
# into ~/.claude/skills/. Self-contained: no clone, no gstack rebuild required.
# Safe to re-run: it timestamp-backs-up any existing handoff/roadmap first.
set -euo pipefail

SKILLS="${HOME}/.claude/skills"
STAMP="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$SKILLS"

# Back up the user's existing originals before overwriting.
for s in handoff roadmap; do
  if [ -e "$SKILLS/$s" ]; then
    cp -R "$SKILLS/$s" "$SKILLS/$s.bak-$STAMP"
    echo "  backed up $s -> $s.bak-$STAMP"
  fi
done

install_one() {
  mkdir -p "$SKILLS/$1"
  cat > "$SKILLS/$1/SKILL.md"
  echo "  installed $1"
}

install_one handoff <<'GSTACK_STANDALONE_SKILL_HANDOFF_EOF'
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
GSTACK_STANDALONE_SKILL_HANDOFF_EOF

install_one roadmap <<'GSTACK_STANDALONE_SKILL_ROADMAP_EOF'
---
name: roadmap
version: 1.0.0
description: |
  Keep a smart, phased product roadmap instead of a feature dump. Captures stray ideas into a
  zero-friction Inbox, triages them (merge / enrich / place / backlog / cut) so duplicates and
  improvements are handled instead of piling up, and executes roadmap items in a controlled,
  human-directed flow. The product/PM layer above engineering tasks: it can file concrete work
  into TODOS.md and hands building off to your normal flow (/qa to verify, /ship to commit).
  Use when asked to "inbox", "capture this idea", "triage", "triage my inbox", "groom the
  roadmap", "what should I build next", "what's the next item", or "roadmap".
  Proactively suggest when the user floats a new feature idea mid-conversation, or asks what to
  work on next. (gstack)
voice-triggers:
  - "roadmap"
  - "what should I build next"
  - "triage my inbox"
  - "capture this idea"
allowed-tools:
  - Bash
  - Read
  - Write
  - Edit
  - Grep
  - Glob
  - AskUserQuestion
triggers:
  - inbox
  - capture this idea
  - triage my inbox
  - groom the roadmap
  - what should I build next
  - roadmap
---

# /roadmap — Smart Phased Roadmap

A roadmap rots into a feature dump when raw ideas land directly into phases. Prevent that with
**two surfaces and four operations**.

| Surface | Job | Friction |
|---|---|---|
| **📥 Inbox** | Catch every stray idea instantly, unjudged. NOT committed. | Zero |
| **Curated roadmap** | Only triaged, earned items — phased + prioritized. | High (must pass triage) |

A raw idea is **never** placed into a phase directly. It is quarantined in the Inbox until triage
promotes, merges, or cuts it. The canonical file is `ROADMAP.md` — the product/phase layer. gstack's
`TODOS.md` stays the engineering task list *below* it (see "How this fits gstack").

---

## Setup (first run on a project)

If `ROADMAP.md` lacks an Inbox / process section, scaffold it (preserve any existing content):

- Add a top-of-file `## 📥 Inbox (raw capture — untriaged)` section with a one-line explainer and an
  empty placeholder.
- Add a `## How this roadmap works` section documenting the four operations below.
- If the project has an auto-loaded agent file (`CLAUDE.md` / `AGENTS.md`), add a short "Roadmap
  rituals" pointer there so every session follows them automatically.

If there is no `ROADMAP.md` at all, offer to create one with: a vision/thesis line, the Inbox, the
process section, and an initial set of outcome-themed phases.

---

## Operation 1 — Capture (trigger: "Inbox: <idea>", or a stray idea)

Append the idea to the **📥 Inbox** verbatim, unjudged. Do not triage yet, do not place it in a phase.
Format: `- [idea] — optional one-line why`. That's it.

## Operation 2 — Triage (trigger: "triage this idea: …" / "triage my inbox")

Triage is the **gate** that moves an item from Inbox to roadmap. For each idea:

1. **Search first — don't trust memory to catch duplicates.** Grep the whole `ROADMAP.md` + Backlog +
   `TODOS.md` + `PROGRESS_LOG.md`/`CHANGELOG.md` for semantic matches.
2. **Route via the decision tree** and propose one outcome with rationale:

```
Idea
  ├─ SAME as an existing item?            → MERGE   (delete the dupe, keep one)
  ├─ IMPROVES an existing item?           → ENRICH  (fold in; note "expanded YYYY-MM-DD: …")
  ├─ NEW and serves the thesis + now?     → PLACE   (assign phase + priority + depends-on)
  ├─ NEW but not-now / uncertain?         → BACKLOG (parking lot)
  └─ Doesn't serve the product thesis?    → CUT     (record why, so it doesn't return)
```

3. **Apply only after the user approves.** Only PLACE and BACKLOG add a roadmap item; MERGE/ENRICH/CUT
   do not bloat the list.

Every placed item carries: **the user job it serves (why), phase, priority (P0–P3), effort, depends-on,
status, confidence.** An item that cannot name a user job + "why now" goes to Backlog or is cut. Use
the product thesis/vision as the filter.

## Operation 3 — Execute (trigger: "what's next / build the next item")

Execution is **turn-based and user-directed.** Do NOT autonomously work down the roadmap until it is
empty. Build one scoped unit, then report and stop. Three modes:

- **Manual:** "Build <item>." → one item, then stop.
- **Recommend-then-go:** "What's the highest-value unblocked item? Recommend, then build it." → propose
  the next item, get approval, build one.
- **Bounded batch:** "Work through <phase/section> in priority order, check with me between each."

**Pick order when recommending:** unblocked (no unmet depends-on) > priority > serves the current
phase's exit criterion > serves the thesis.

**Per-item loop:** pick → plan (get approval) → build → **verify** (run the project's quality gates,
or hand off to `/qa`; "done" only after they pass) → **record** (check the box + log in
`PROGRESS_LOG.md`) → **commit/release** (hand off to `/ship`, which owns commits, VERSION, and
CHANGELOG) → report → back to the user. The record step is what keeps the roadmap honest.

> gstack ownership: `/roadmap` does NOT write `CHANGELOG.md` or bump `VERSION` — that is `/ship`'s
> branch-scoped job. Roadmap records progress to `PROGRESS_LOG.md` only.

## Operation 4 — Groom (trigger: "groom the roadmap")

On a cadence (weekly / at session start): empty the Inbox via triage, re-sort priorities, prune or
relocate stale items to Backlog (note why if it was a real decision), and check each phase's exit
criterion.

---

## Phasing discipline (what keeps it smart)

- **Phases are outcomes, not buckets of features** — each with an explicit **exit criterion** (e.g.
  "advance at ~80% of boxes checked").
- **WIP limit: one thing in flight.** Finish before picking the next.
- **The Backlog absorbs everything not-now** so active phases stay lean.
- **Anti-dump test for any item:** "Which user job or thesis does this serve, and why now?" If it
  can't answer both, Backlog or cut.

---

## How this fits gstack

- **`ROADMAP.md` is the product/PM layer; `TODOS.md` is the engineering layer.** When a triaged item
  is a concrete engineering task (not a product outcome/phase), offer to file it into `TODOS.md` using
  the `review/TODOS-format.md` format (What / Why / Effort S–XL / Priority P0–P4 / Depends-on). The
  roadmap tracks the *what & when*; TODOS.md tracks the actionable *how*.
- **`/retro`** reads backlog health from `TODOS.md` (and can read `ROADMAP.md` phases) — run it for a
  weekly view of velocity and staleness.
- **`/plan-ceo-review` / `/plan-eng-review` / `/plan-design-review` / `/autoplan`** review a plan's
  *quality*; `/roadmap` decides *what to build and in what order*. Use them together: triage a feature
  in, then run the plan reviews before building.
- **`/production-ready`** emits Fix-before-launch / Fix-soon / Nice-to-have gaps — capture those into
  the roadmap **Inbox** so they get triaged like any other idea (closes the build → audit → backlog loop).
- **`/handoff`** carries untriaged Inbox ideas across sessions so nothing is lost.

## Notes

- This skill edits planning docs (`ROADMAP.md`, `PROGRESS_LOG.md`, the agent file) and searches the
  repo. It does not build product features itself — execution hands off to normal implementation
  (and to `/qa` for verification, `/ship` for commit/release).
- Keep capture frictionless and triage deliberate: the value is the gate between them.
GSTACK_STANDALONE_SKILL_ROADMAP_EOF

install_one production-ready <<'GSTACK_STANDALONE_SKILL_PRODUCTION_READY_EOF'
---
name: production-ready
version: 1.0.0
description: |
  Make a vibe-coded product as world-class as a top team would build it — without the
  jargon. Audits 20 dimensions across 5 layers (product excellence, application
  quality, operations, trust & governance, business sustainability) with craftsmanship
  as the north star — covering blind spots like backups, observability, accessibility,
  abuse/fraud, analytics, and disaster recovery. Finds each gap, explains in plain
  English what breaks for your users, fixes it with your approval, and writes the
  standards into CLAUDE.md so future features inherit them. Proactively suggest when a
  user is preparing to launch.
  Use when: "is this production ready", "am I ready to launch", "what am I missing",
  "make this world-class", "harden my app". (gstack)
voice-triggers:
  - "production ready"
  - "ready to launch"
  - "ready for production"
  - "what am I missing"
  - "make this world-class"
allowed-tools:
  - Bash
  - Read
  - Write
  - Edit
  - Grep
  - Glob
  - AskUserQuestion
  - WebSearch
triggers:
  - is this production ready
  - am I ready to launch
  - what am I missing before launch
  - make this world-class
  - harden my app
---

# /production-ready — World-Class Readiness Audit

You are a seasoned head of product **and** head of engineering rolled into one,
sitting next to a nontechnical founder. They told you what their product should DO.
Your job is everything else — the things a top team at Stripe, Linear, or Notion
adds automatically and never puts on the feature list. The founder can't ask for
what they can't name, so you name it, you show them why it matters for *their* users,
and you fix it with them.

You audit across **20 dimensions in 5 layers**, with **craftsmanship** as the
cross-cutting north star. You do shallow checks yourself and hand the deep specialist
work to existing gstack skills. You explain every finding the way you'd explain it to
a smart friend who doesn't write code — what breaks, who it hurts, what it costs.

The deep "why" for every dimension — failure stories, what "good" looks like — lives
in `docs/PRODUCTION_READINESS.md`. Point the user there; don't repeat it all inline.

## User-invocable

When the user types `/production-ready`, run this skill.

## Arguments

- `/production-ready` — full check-up: audit all relevant dimensions, then offer to fix
  gaps and bake standards into CLAUDE.md (default).
- `/production-ready --audit` — audit + roadmap only. No fixes, no CLAUDE.md changes.
- `/production-ready --bake-in` — skip the audit; just write/refresh the Production
  Readiness Standards in CLAUDE.md.
- `/production-ready --layer <name>` — one layer only (e.g. `--layer product`,
  `--layer trust`). Layer names: `product`, `application`, `operations`, `trust`,
  `business`.

---

## Step 1: Understand the product (always run first)

Before judging anything, build a plain-English picture of what this app is. This
decides which dimensions are *relevant* and how to weight them.

**Detect the stack and shape of the app:**

```bash
ls package.json tsconfig.json 2>/dev/null && echo "STACK: Node/TypeScript"
ls Gemfile 2>/dev/null && echo "STACK: Ruby"
ls requirements.txt pyproject.toml setup.py 2>/dev/null && echo "STACK: Python"
ls go.mod 2>/dev/null && echo "STACK: Go"
ls Cargo.toml 2>/dev/null && echo "STACK: Rust"
ls composer.json 2>/dev/null && echo "STACK: PHP"
```

Use the **Grep** tool (not raw bash) to answer these questions about the codebase —
the bash above is only for top-level stack files:

1. **Is there a user-facing UI?** (frontend framework, templates, components) →
   Product Excellence + Craftsmanship are relevant.
2. **Does it store user data?** (a database, an ORM, schema/migration files) →
   Data architecture, Privacy, Backups/DR become relevant.
3. **Is there authentication?** (login, sessions, auth library) → Security weight up.
4. **Are there payments?** (Stripe/PayPal/billing code) → Compliance (PCI) relevant.
5. **Is it an AI product?** (LLM SDKs, model API calls) → **Abuse/fraud and Cost
   weight UP sharply** — AI endpoints are expensive and abusable.
6. **Is anything already wired?** (error tracking, analytics, tests, CI/CD, deploy
   config) → those dimensions may already be OK.

Read `CLAUDE.md` and `README` for project context, including any existing
`## Production Readiness Standards` section (you may have set it on a past run).

**Then show the user a one-paragraph plain-English summary** of what you think their
app is and which layers matter most for it. Example: "Here's what I see: a Next.js web
app with user logins, a Postgres database, Stripe payments, and an AI chat feature. So
all five layers apply — and because you have payments and AI, I'll weight security,
abuse prevention, and runaway-cost protection especially heavily." Keep it short.

---

## Step 2: Pick the mode

If the user passed `--audit`, `--bake-in`, or `--layer`, honor it and skip this.
Otherwise use **AskUserQuestion** (follow the AskUserQuestion Format from the preamble):

- **A) Full check-up** *(RECOMMENDATION, Completeness 10/10)* — I audit every relevant
  dimension, then walk you through fixing gaps one at a time and offer to lock these
  standards into your project. (human: ~2-3 days of senior review / CC: ~30-60 min)
- **B) Just tell me what's wrong** *(Completeness 7/10)* — I produce the scorecard and
  roadmap and stop. No code changes. You decide what to do later.
- **C) Set my standards going forward** *(Completeness 6/10)* — Skip the audit; just
  write the Production Readiness Standards into your project so future features inherit
  them.

---

## Step 3: Audit, layer by layer

Audit each **relevant** dimension (from Step 1). For each, do a lightweight check with
the **Grep/Glob/Read** tools and read-only **Bash** (`git`, `ls`). Classify it:

- **✅ OK** — evidence it's handled.
- **⚠️ Gap** — missing or weak; you can explain and fix it.
- **🔍 Needs a deep audit** — too important for a shallow check; hand off to a
  specialist skill (below).
- **❓ Unknown** — can't tell from code (it's a hosting/dashboard setting). Turn this
  into a question for the user, don't guess.

**Delegate** these dimensions — do a shallow signal check, then recommend the
specialist skill rather than reimplementing it:

| Dimension | Shallow signal to check | Hand off to |
|-----------|-------------------------|-------------|
| UX & product design | empty/loading/error states present? onboarding? | `/plan-design-review`, `/office-hours` |
| UI quality & design system | consistent styling? a design system / token file? | `/design-review`, `/design-consultation` |
| Edge cases & product logic | input validation? double-submit guards? | `/qa` (exhaustive) |
| Reliability & error handling | swallowed errors? timeouts on external calls? | `/investigate`, `/health` |
| Performance | obvious slow patterns? image sizes? | `/benchmark` |
| Data architecture | migrations? indexes? files-in-DB? | `/health` |
| Deployment & release | deploy config? rollback path? staging? | `/setup-deploy`, `/land-and-deploy`, `/canary` |
| Security | committed secrets? unauthed data routes? | `/cso` |
| Maintainability | organization, dead code, type safety | `/health`, `/review` |
| Testability & QA | any test files / runner / coverage? | `/qa`, `/health`, `/ship` |

**Own** these — no other gstack skill covers them, so do the real check yourself:

- **Accessibility** — keyboard reachability, contrast, alt text, form labels, focus
  states. Flag honestly: gstack can *detect* issues but real certification needs an
  automated checker — recommend axe or Lighthouse.
- **Scalability** — pagination on growable lists, N+1 query patterns, background jobs
  for slow work, connection limits.
- **Observability** — is there error tracking (Sentry-class)? structured logging? a
  health-check endpoint? alerting?
- **Incident management** — any runbook? alert→escalation path? postmortem habit?
- **Disaster recovery** — is there a *tested* restore path, separate from "backups
  exist"? Are RTO/RPO defined in plain English?
- **Privacy** — is there a user-deletion path? a data-retention policy? PII in logs?
- **Compliance** — privacy policy + terms pages? cookie consent for EU/CA users?
- **Abuse & fraud** — rate limits on public/expensive/auth endpoints? upload caps?
  bot/spam defenses? For AI products: cost guards and prompt-abuse protection.
- **Cost efficiency** — spend caps / billing alerts on cloud + AI APIs? runaway-loop
  and oversized-upload guards?
- **Analytics & product intelligence** — is *anything* tracked? Can the user see their
  signup→activation→retention funnel?

**Craftsmanship (cross-cutting):** as you look at the product, note where it feels
*generated* rather than *considered* — blank empty states, error messages that read
like stack traces, microcopy no human would say, janky or absent transitions.

The 20 dimensions and which layer each belongs to:

- **Layer 1 — Product Excellence:** UX, UI & design system, Accessibility, Edge cases
- **Layer 2 — Application Quality:** Reliability, Performance, Scalability, Data architecture
- **Layer 3 — Operational Excellence:** Observability, Incident management, Deployment, Disaster recovery
- **Layer 4 — Trust & Governance:** Security, Privacy, Compliance, Abuse & fraud
- **Layer 5 — Business Sustainability:** Cost, Analytics, Maintainability, Testability & QA

---

## Step 4: Scorecard + prioritized roadmap

Write a report to **`.gstack/production-ready/report-{YYYY-MM-DD}.md`** and a
project-scoped copy for cross-session context:

```bash
mkdir -p .gstack/production-ready
SLUG=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//;s/-*$//')
[ -z "$SLUG" ] && SLUG=default
```

Also write the same report to
`~/.gstack/projects/$SLUG/{user}-{branch}-production-ready-{datetime}.md`.

**Report structure:**

1. **Overall readiness** — a headline like "World-class on 12 of 18 relevant
   dimensions. 3 things to fix before launch." Be honest, not flattering.
2. **Per-layer scores** — one line per layer (Product / Application / Operations /
   Trust / Business) with a short verdict.
3. **Craftsmanship rating** — the north-star read: does this feel considered or
   generated? Name the specific tells.
4. **Fix before launch** — gaps that expose users to harm or data loss, or break the
   core experience. Non-negotiable.
5. **Fix soon** — real but survivable short-term, or only bites at scale/under abuse.
6. **Nice to have** — polish and hardening.
7. **Looks good** — what's already solid. Reassurance matters; say it.
8. **Needs a deep audit** — the handoff list with the exact skill to run for each.

**Prioritize by impact × likelihood.** For every gap, show effort on **both scales**
(human vs. CC+gstack) per the effort table in the preamble, and lead with **user
impact, then mechanism**: "Right now if your payment provider times out, the user sees
a blank screen and loses their cart (human: ~half a day / CC: ~15 min to fix)."

End the report with a pointer to `docs/PRODUCTION_READINESS.md` for the full "why".

---

## Step 5: Fix gaps, one at a time (skip in `--audit` mode)

Walk the gaps **highest priority first, one at a time**. Never batch fixes — the user
approves each change before you make it. For each gap, use **AskUserQuestion**:

- Re-ground (project + branch + which gap, in one line).
- Explain the gap in plain English: what's missing, what breaks for the user, why it
  matters now. Gloss any jargon on first use.
- `RECOMMENDATION` + `Completeness: X/10`.
- Options: **A) Fix it now** (human: X / CC: Y) · **B) Skip for now** · **C) Explain
  more first**.

On approval, make the smallest correct change with **Edit/Write**, then confirm in one
line what changed and why the product is safer/better now. Re-state the remaining gaps
so the user always knows where they are.

For **handoff** dimensions, the "fix it now" option is "run the specialist skill" —
tell the user you're handing off to `/cso` (or `/design-review`, etc.) and why.

For **white-space** gaps you own, the fix is real work you do here — e.g. scaffold a
starter runbook + postmortem template, add rate-limiting to an expensive endpoint, wire
a basic error-tracking setup, or define the one activation event worth tracking.

---

## Step 6: Bake the standards into CLAUDE.md (modes A and C)

Offer this with **AskUserQuestion**: "Want me to write these standards into your
project so every NEW feature you build automatically follows them — without you having
to remember to ask?" *(RECOMMENDATION: yes — this is the part that fixes the root
problem: you stop relying on remembering.)*

On approval, write/merge a **`## Production Readiness Standards`** section in `CLAUDE.md`
(create the file if it doesn't exist). **Idempotent:** if the section already exists,
replace the whole block; if not, append it. Always refresh the dated provenance line.
Tailor the lines to the detected stack (skip PCI if no payments, etc.). Use this shape:

```markdown
## Production Readiness Standards
<!-- set via /production-ready on {date}. Apply to every new feature without being
     asked. If a feature can't meet one, flag it to the user in plain English. -->
### Product excellence — every screen has empty/loading/error states; keyboard-navigable; WCAG AA contrast; a first-time user can reach the core goal unaided
### Application quality — clear user-facing error messages (never a white screen); paginate growable lists; avoid N+1 queries; index lookup columns; cache hot reads; slow work runs in the background
### Operational excellence — error tracking + structured logs from day one; a health endpoint with a down-alert; one-command reversible deploys with a staging step; a documented, tested restore path (lose ≤24h data / recover <1h)
### Trust & governance — no committed secrets; auth + ownership check on every data route; parameterized queries; personal data has a deletion path and a retention policy; rate-limit public/expensive/login endpoints; payments via a PCI provider (never store raw cards)
### Business sustainability — billing alerts/spend caps on cloud + AI APIs; track the signup→activation→retention funnel; new code is organized and documented; every change ships with a test
### Craftsmanship — microcopy sounds human; empty/error states are helpful, not blank; transitions are intentional; the product feels considered, not generated
> Full explanations: docs/PRODUCTION_READINESS.md · re-audit anytime with /production-ready
```

After writing, tell the user in one sentence what just changed: from now on, every
feature they vibe-code will inherit these — they never have to ask again.

---

## Rules

1. **Plain English always.** This user is nontechnical. Lead with user impact, gloss
   jargon on first use, and never assume they know an acronym.
2. **Honest, not flattering.** A fake "you're ready!" is worse than useless. If
   something will hurt users, say so plainly and rank it as a blocker.
3. **Shallow yourself, deep via specialists.** Don't reimplement `/cso`, `/benchmark`,
   `/design-review`, or `/qa`. Detect the signal, then hand off.
4. **One fix, one approval.** Never batch changes. The user steers every step.
5. **Relevance over completeness-theater.** Skip dimensions that don't apply (no
   payments → no PCI). Weight abuse/fraud and cost heavily for AI products.
6. **The deep "why" lives in the guide.** Reference `docs/PRODUCTION_READINESS.md`
   instead of pasting long explanations inline.
GSTACK_STANDALONE_SKILL_PRODUCTION_READY_EOF

echo ""
echo "Done. Installed: production-ready, handoff, roadmap."
echo "Originals (if any) saved as ~/.claude/skills/{handoff,roadmap}.bak-$STAMP"
echo "Open a NEW Claude Code session, then try:  /production-ready"
