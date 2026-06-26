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
