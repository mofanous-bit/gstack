# Production Readiness: the plain-English guide for builders

You described what your product should **do**. This guide is about what makes it
**world-class** — the stuff a top product-and-engineering team adds automatically,
the stuff nobody puts in the feature list because everyone on a great team already
assumes it.

If you're building with AI and you mostly think in terms of features ("add a
signup page", "let users upload a photo"), this is the other half of the job. You
can't ask for what you can't name. So here are the names — twenty of them, grouped
into five layers — each explained the way you'd explain it to a smart friend who
doesn't write code.

You don't have to read this cover to cover. The companion skill, **`/production-ready`**,
walks your actual project against this list, tells you which parts you're missing,
explains why each one matters for *your* users, and fixes them one at a time with
your say-so. It can also write these standards into your project so every future
feature you build inherits them without you having to remember. This guide is the
"why" behind that skill.

Each dimension below follows the same four beats:

1. **The question** — in plain English.
2. **Why it matters / what breaks** — a concrete story.
3. **What "good" looks like** — the bar a real team holds.
4. **How gstack helps** — which skill does the deep work.

---

## Layer 1 — Product Excellence

This is the layer most "vibe-coded" apps get wrong, and it's the most visible. A
product can be perfectly secure and still feel like an amateur built it. This layer
is the difference.

### 1. User experience (UX)

**The question:** Can a first-time user reach their goal without getting confused?

**Why it matters / what breaks:** You know your product too well to see it the way
a stranger does. A founder launches, watches the first ten real users, and discovers
that eight of them never found the one button that matters. The product worked
perfectly — and they bounced anyway, because the path to value wasn't obvious. Empty
screens with no guidance ("you have no projects yet" — okay, now what?), forms that
don't say what went wrong, spinners that never resolve: each one quietly sends a
user away.

**What "good" looks like:** A new user lands and, without a tutorial, figures out
the first useful thing to do. Every screen has a state for *empty* (nothing here
yet — here's how to start), *loading* (something's happening — here's a hint), and
*error* (something broke — here's what to do). Navigation is obvious. You're not
making people think.

**How gstack helps:** `/plan-design-review` audits information architecture and
required states *before* you build. `/office-hours` pressure-tests whether you even
know who the user is and what success looks like for them.

### 2. UI quality & design system

**The question:** Does it look like a serious company built it?

**Why it matters / what breaks:** Trust is visual before it's rational. Inconsistent
spacing, three different shades of blue, fonts that don't match, buttons that look
different on every page — none of these is a bug, but together they whisper "this
might not be safe to put my credit card into." People judge credibility in
milliseconds, and a sloppy interface costs you signups you'll never even know you
lost.

**What "good" looks like:** Consistent spacing, type, and color that come from a
small set of reusable decisions — a *design system (a shared set of styles and
components so everything looks like one product)* — rather than being eyeballed per
page. It works on a phone as well as a laptop. Nothing looks accidental.

**How gstack helps:** `/design-review` audits a live site for visual consistency and
fixes it. `/design-consultation` builds you a design system from scratch if you don't
have one.

### 3. Accessibility

**The question:** Can *everyone* use it — including people who can't see well, can't
use a mouse, or rely on a screen reader?

**Why it matters / what breaks:** Roughly one in six people has a disability. If your
buttons can't be reached by keyboard, your text is too low-contrast to read, or your
images have no labels for screen readers, you're locking those people out — and in
many markets that's also a legal liability. The enterprise customer you want in year
two will hand you an accessibility checklist and walk if you fail it. *Accessibility
(designing so people with disabilities can use the product)* is cheap to build in and
expensive to retrofit.

**What "good" looks like:** Every action works with a keyboard alone. Text meets the
*WCAG (the standard rulebook for accessible websites)* AA contrast bar. Images have
text descriptions. Form fields have labels. Focus is visible so keyboard users can
see where they are.

**How gstack helps:** `/qa` and `/design-review` *detect* common accessibility
problems. For real certification you'll also want an automated checker like axe or
Lighthouse — `/production-ready` will point you there, because detecting issues and
*testing* compliance are different jobs.

### 4. Edge cases & product logic

**The question:** What happens when users do weird things?

**Why it matters / what breaks:** Real users double-click the submit button. They
hit "back" mid-payment. They abandon a half-finished form and come back an hour
later. They paste a 10,000-character name. The happy path always works in the demo;
products feel either professional or fragile based entirely on what happens off the
happy path. A double-submit that charges someone twice is the kind of bug that turns
into a refund, a chargeback, and a one-star review.

**What "good" looks like:** Submitting twice does the thing once. Invalid input gets
a clear message, not a crash. Half-finished work is saved or cleanly discarded.
Network hiccups retry or fail gracefully. The product assumes users will be
unpredictable and stays calm when they are.

**How gstack helps:** `/qa` (exhaustive mode) deliberately tests the weird paths —
long inputs, empty states, rapid clicks, first-time vs. power user. `/plan-eng-review`
catches missing edge-case handling while it's still a plan.

---

## Layer 2 — Application Quality

The engineering foundation. This is the layer people *think* of when they hear
"production ready," and it matters — it's just not the whole story.

### 5. Reliability & error handling

**The question:** When something fails — a payment, an upload, a third-party service —
does the user see a sane message, or a blank white screen?

**Why it matters / what breaks:** Things outside your control fail constantly. The
payment processor times out. The email service has a bad minute. If your product
responds to that by showing nothing — a white screen, a frozen spinner, a raw error
code — the user assumes *your* product is broken and leaves. The failure was
temporary; the lost customer is permanent.

**What "good" looks like:** Every external call has a time limit and a fallback. Users
always see a human message ("Payment didn't go through — your card wasn't charged,
try again"). Errors are caught and handled, never swallowed silently and never dumped
raw on the screen.

**How gstack helps:** `/investigate` does root-cause debugging when something breaks.
`/health` flags swallowed errors and missing handling in your code.

### 6. Performance

**The question:** Does it *feel* fast?

**Why it matters / what breaks:** Speed is a feature. Every extra second of load time
measurably drops conversions. A product that feels sluggish feels low-quality, even if
it's doing impressive work under the hood. Users don't see your clever architecture;
they see the spinner.

**What "good" looks like:** Pages load quickly, interactions respond instantly, images
are sized for the web, and expensive work is cached so it isn't redone on every
request. Where something genuinely takes time, the product *feels* fast anyway —
optimistic updates, skeletons, progress that moves.

**How gstack helps:** `/benchmark` measures real load times and Core Web Vitals (the
industry's standard speed scores) and catches regressions before users feel them.

### 7. Scalability

**The question:** Does it still work when 100 times more people show up?

**Why it matters / what breaks:** Launch day, a post goes viral, a thousand people
arrive at once — and the site falls over, at the exact moment you finally had
attention. The usual culprit is invisible in testing with five users: a page that
makes one database query *per item* on a list (an *N+1 query (one extra query for
every row instead of one query for all of them)*) is fine with ten rows and fatal
with ten thousand.

**What "good" looks like:** Long lists are *paginated (loaded in pages instead of all
at once)*. Database lookups use *indexes (a lookup shortcut so the database doesn't
scan every row)*. Slow work (sending emails, processing images) runs in the
background instead of making the user wait. The system has been thought about at 100x,
not just at demo size.

**How gstack helps:** `/benchmark` surfaces slow patterns; `/production-ready` checks
for the common scale-killers directly.

### 8. Data architecture

**The question:** Will your data model survive success?

**Why it matters / what breaks:** Your database schema is the hardest thing to change
later, because it has all your real data sitting in it. Get it wrong early and you're
doing risky surgery on a moving train at the worst possible time — when you're growing.
A missing relationship between tables, no plan for changing the structure safely, files
crammed into the database instead of proper storage: these are the decisions that look
free on day one and cost months on day five hundred.

**What "good" looks like:** A schema that reflects how the data actually relates.
Changes to the structure happen through *migrations (versioned, reversible schema
changes)* so nothing is done by hand in production. Lookup columns are indexed. Uploaded
files live in *object storage (a service built to hold files, like S3)*, not the
database. Deleting user data is recoverable (soft delete) where it should be.

**How gstack helps:** `/health` flags schema and data-layer smells in your code.

---

## Layer 3 — Operational Excellence

The difference between a hobby and a business is what happens *after* you ship. This
layer is how you find out about problems and recover from them like a professional.

### 9. Observability

**The question:** If your server crashes at 2am, do you find out — or does a user tell
you the next morning?

**Why it matters / what breaks:** Without *observability (being able to see what your
running system is doing)*, you are flying blind. The first you hear of an outage is an
angry email, hours after it started, with no way to tell what went wrong. Every hour
you didn't know is an hour of lost users and lost trust.

**What "good" looks like:** *Error tracking (a service that records every crash with
details, like Sentry)* from day one. *Structured logging (logs written in a consistent,
searchable format)* so you can actually investigate. A *health check (an endpoint that
reports whether the app is alive)*. And *alerting (automatic notifications when
something goes wrong)* so the system tells *you*, not the other way around.

**How gstack helps:** `/canary` watches a freshly deployed site for errors and visual
regressions. `/production-ready` checks whether error tracking and alerting exist at all
— a gap nothing else in gstack flags.

### 10. Incident management

**The question:** When something breaks, can you respond like a professional instead of
panicking?

**Why it matters / what breaks:** The best teams aren't the ones that never have
incidents — everyone has incidents. They're the ones that recover fast and don't make
the same mistake twice. Without a plan, an outage becomes a frantic scramble: nobody
knows who does what, the fix makes it worse, and the same fire reignites a month later
because nobody wrote down what happened.

**What "good" looks like:** A *runbook (a written "if this breaks, do these steps"
guide)* for your most likely failures. A clear path for who gets alerted and who
escalates. A habit of writing a short blameless *postmortem (a write-up of what broke,
why, and what'll prevent it next time)* after anything serious — so the organization
gets smarter, not just tireder.

**How gstack helps:** `/production-ready` generates starter runbook and postmortem
templates — this is a genuine white space no other gstack skill covers.

### 11. Deployment & release management

**The question:** If a new release breaks the site, can you undo it in under a minute?

**Why it matters / what breaks:** You will ship a bad change eventually — everyone
does. The question is whether that's a thirty-second *rollback (instantly switching back
to the previous working version)* or a thirty-minute panic while users hit a broken
site. Deploys done by hand, with no way back, turn every release into a gamble.

**What "good" looks like:** Deploys are one command (or automatic) and repeatable. There's
a *staging environment (a private copy of production for testing)* to catch problems
before users do. Rollback is instant. Risky changes can hide behind *feature flags
(switches that turn features on or off without a redeploy)*.

**How gstack helps:** `/setup-deploy` configures a real deploy pipeline. `/land-and-deploy`
runs the merge-deploy-verify loop. `/canary` confirms the deploy is healthy.

### 12. Disaster recovery

**The question:** If your whole environment vanished — database, servers, everything —
could you rebuild it, and how much data would you lose?

**Why it matters / what breaks:** Here's the trap: **having backups is not the same as
being able to recover.** Plenty of companies discover, on the worst day of their lives,
that their backups were corrupted, incomplete, or that nobody actually knew how to
restore from them. A backup you've never tested is a guess, not a safety net.

**What "good" looks like:** A documented, *tested* restore process — you've actually
done a practice run. Clear targets in plain English: how much data you can afford to
lose (your *RPO (recovery point — the most data you'd lose, e.g. "up to 1 hour")*) and
how fast you can be back up (your *RTO (recovery time — how long to recover, e.g.
"within 1 hour")*).

**How gstack helps:** `/production-ready` checks for a documented, ideally drilled,
restore path — separately from whether backups merely exist.

---

## Layer 4 — Trust & Governance

This is the layer where mistakes don't just annoy users — they expose them, and you.
Get this wrong and the cost isn't a bad review; it's a breach, a lawsuit, or a fine.

### 13. Security

**The question:** Could a stranger read or change other people's data, or take over an
account?

**Why it matters / what breaks:** This is the one that makes the news. A single
unprotected route, a secret key committed to your code, a login that can be tricked —
any of these can leak every user's data at once. The damage isn't recoverable: you
can patch the hole, but you can't un-leak the data, and you can't rebuild the trust.

**What "good" looks like:** No secrets in your code. Every route that touches user data
checks both that you're logged in *and* that this is *your* data. Input is treated as
hostile until proven otherwise. The basics of the OWASP Top 10 (the industry's standard
list of the most common web vulnerabilities) are covered.

**How gstack helps:** `/cso` is a full Chief-Security-Officer audit — OWASP Top 10,
threat modeling, secret scanning, dependency supply chain. `/production-ready` does a
shallow check and hands the real audit to `/cso`.

### 14. Privacy

**The question:** Is personal information protected, and kept only as long as it's
actually needed?

**Why it matters / what breaks:** Collecting personal data is collecting liability.
Every email, name, and address you store is something you're now responsible for
protecting — and something a regulator can ask you to delete. *PII (personally
identifiable information — anything that identifies a real person)* sitting in plaintext
logs or kept forever "just in case" is a breach and a fine waiting to happen.

**What "good" looks like:** You collect the minimum you need. Sensitive data is never
written to logs in the clear. There's a real way to delete a user and everything about
them (the "right to be forgotten"). You have a *data retention (how long you keep data
before deleting it)* policy instead of hoarding everything.

**How gstack helps:** `/cso` covers the security side of data protection; `/production-ready`
checks for the deletion path and retention policy specifically.

### 15. Compliance

**The question:** Do you have the legal pieces you'll get in real trouble without?

**Why it matters / what breaks:** Depending on where your users are, you may legally
need a privacy policy, terms of service, cookie consent, and specific data rights. These
feel like boring paperwork until a regulator or an enterprise customer asks, and then
they're the thing standing between you and a fine or a lost deal.

**What "good" looks like:** A privacy policy and terms exist and are current. Cookie
consent is handled if you have EU users (*GDPR (the EU's data-protection law)*) or
California users (*CCPA (California's equivalent)*). If you're chasing enterprise deals,
you understand what *SOC2 (a security-and-trust audit big customers ask for)* readiness
involves.

**How gstack helps:** `/production-ready` gives you a compliance checklist tuned to who
your users are, and points you to the right resources — this isn't covered elsewhere.

### 16. Abuse & fraud prevention

**The question:** Can malicious users exploit your product — spam it, scrape it, run up
your bill, or abuse your AI?

**Why it matters / what breaks:** The moment you have something worth using, someone will
try to abuse it. Bots create fake accounts. Scrapers vacuum your content. And for AI
products this is *especially* sharp: someone scripts your expensive AI endpoint in a loop
and hands you a five-figure bill overnight, or jailbreaks your prompt to make your product
say something that ends up in a screenshot. Most builders don't think about this until it
happens to them — once.

**What "good" looks like:** *Rate limits (caps on how often someone can call something)*
on public, expensive, and login endpoints. Defenses against bots and fake signups. Caps
on uploads. For AI products: limits and monitoring on the costly calls, and guardrails
against prompt abuse. *Account takeover (an attacker getting into someone else's account)*
is made hard with sensible login protections.

**How gstack helps:** `/cso` covers some of the security side, but abuse and fraud
prevention is largely a white space — `/production-ready` owns it, and weights it heavily
for AI products.

---

## Layer 5 — Business Sustainability

A product can be beautiful, secure, and fast, and still quietly fail — because it costs
too much to run, or because nobody can tell whether it's working, or because the code
becomes impossible to change. This layer is about lasting.

### 17. Cost efficiency

**The question:** Could a bug or an abuser spike your bill to thousands of dollars
overnight while you sleep?

**Why it matters / what breaks:** Cloud and AI services bill by usage, and usage can run
away. An infinite loop, a misconfigured job, or an abuser hitting your AI endpoint can
turn a $50 month into a $5,000 month before you wake up. The bill is real and it's yours.

**What "good" looks like:** Spending caps and billing alerts on every paid service —
cloud *and* AI APIs. Limits on the expensive operations. Guards against runaway loops and
oversized uploads. You find out about a cost spike from an alert, not an invoice.

**How gstack helps:** `/production-ready` checks for spend caps and billing alerts
directly.

### 18. Analytics & product intelligence

**The question:** How do you know whether users are actually succeeding?

**Why it matters / what breaks:** This is the most common silent killer. The product
works perfectly, and the company still dies — because nobody could see that users signed
up, poked around once, and never came back. Without measurement you're guessing: you don't
know which feature matters, where people drop off, or whether anything you ship moves the
needle. You're flying blind on the only questions that decide whether the business lives.

**What "good" looks like:** Key actions are tracked as *events (recorded user actions you
can count and analyze)*. You can see your *conversion funnel (the drop-off at each step from
landing to signup to paying)*. You know your *activation (the moment a new user first gets
real value)* and your *user retention (how many people come back over time)*. Decisions are
informed by what users do, not by vibes.

**How gstack helps:** Analytics is a genuine white space in gstack — `/production-ready`
checks whether anything is instrumented at all and helps you define the one activation event
that matters most.

### 19. Maintainability

**The question:** Could someone (including you, six months from now) safely change this
without breaking everything?

**Why it matters / what breaks:** This is where most vibe-coded apps quietly die. The first
hundred features go in fast. Then the codebase becomes a tangle nobody understands, every
change breaks two other things, and progress grinds to a halt — not because the idea was
wrong, but because the foundation became unworkable. *Technical debt (shortcuts that make
today fast and tomorrow slow)* compounds like real debt.

**What "good" looks like:** Code is organized so related things live together. Conventions
are consistent. The non-obvious decisions are written down. Debt is paid down deliberately
instead of ignored until it's a wall.

**How gstack helps:** `/health` scores code quality, dead code, and type safety. `/review`
and the slop-scan tooling catch quality problems and simplify as you go.

### 20. Testability & QA

**The question:** How do you know a change didn't quietly break something that used to
work?

**Why it matters / what breaks:** Without tests, every deploy is a gamble. You fix one thing
and unknowingly break another, and you don't find out until a user does. As the product
grows, the fear of breaking things slows you down more than any feature ever speeds you up —
you stop changing code because you can't trust that it's safe.

**What "good" looks like:** Automated tests cover the important paths — unit tests for logic,
integration tests for how pieces fit, end-to-end tests for the real user journey, and a
quick smoke test on every deploy. Green tests mean it's safe to ship.

**How gstack helps:** `/qa` runs the test-fix-verify loop and bootstraps tests if you have
none. `/health` wires up your test runner and scores coverage. `/ship` audits coverage before
you create a pull request.

---

## The capstone — Craftsmanship

**The question:** Does every interaction feel *intentionally designed*?

This is the one that separates a working product from a world-class one — and it's almost
never about architecture. It's the microcopy that sounds like a human wrote it. The empty
state that helps instead of just being blank. The transition that makes the app feel alive
instead of janky. The error message that's kind instead of cryptic. The little moment of
delight you didn't have to add but did.

Stripe, Linear, Notion, Airbnb — what makes them feel *expensive* isn't a secret algorithm.
It's a thousand small decisions where someone cared. Craftsmanship is the sum of those
decisions, and users feel it even when they can't name it. A product without it works; a
product with it is one people love and tell their friends about.

You can't bolt craftsmanship on at the end. It comes from holding the bar on the four
Product Excellence dimensions above — and from caring about the seams, not just the
features.

**How gstack helps:** `/design-review` and `/design-consultation` push on visual and
interaction polish. `/production-ready` calls out where the product feels generated rather
than considered — the empty states that are truly empty, the error messages that read like a
stack trace, the microcopy that no human would say.

---

## How to use this

1. **Run `/production-ready`** on your project. It walks this whole list against your actual
   code, scores each layer, and shows you what's missing — in plain English, ranked by what to
   fix before launch versus what can wait.
2. **Let it fix gaps one at a time.** For each problem it finds, it explains what breaks for
   your users, recommends a fix, and implements it once you say go. For the deep specialist
   work, it hands off to the right skill (`/cso`, `/benchmark`, `/design-review`, and so on).
3. **Let it bake the standards in.** It can write a *Production Readiness Standards* section
   into your project's `CLAUDE.md`, so every new feature you build from then on inherits these
   defaults automatically — and you never have to remember to ask for them again.

You don't have to become an engineer to build like one. You just need the list, and a tool
that holds you to it.
