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
