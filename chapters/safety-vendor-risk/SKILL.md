---
name: safety-vendor-risk
description: Handbook for choosing, integrating, changing or exiting a safety vendor (content moderation, age assurance, hash matching, classifiers). Evidence tiers for every claim, a 26 question risk template with hard gates, a maturity and failure lens, the shadow mode gate, a worked example, the engineering components, obstacles, and a definition of done. Use when a team evaluates, integrates, migrates or reviews any vendor that sees user content or makes safety decisions, or asks "is this vendor safe to put in production".
---

# Safety vendor risk

**Why this exists:** a safety vendor sits on the path between user content and the decision to
show it. When it is wrong, slow or down, users get hurt or content you should catch goes live.
Most teams assess the happy path (accuracy on a demo set, price) and find the rest in production.
This chapter makes every vendor go through the same full assessment before it touches users.

**How to use it:**
- **Choosing:** run the method (steps 1 to 6) and fill the template **before** signing.
- **Integrating:** use the component table and the obstacle table as a checklist.
- **Closing out:** run `## Verify` and the definition of done at the end.

Only public sources are used here. They are listed at the bottom.

## Words used here

| Term | Meaning |
|---|---|
| **Hard gate (HG)** | A question about auth, secrets, user data or UGC safety. One High here means the vendor cannot be a plain Keep. |
| **Shadow mode** | The vendor sees real traffic and returns answers, but nothing acts on them yet. You compare its answers with the current path. |
| **Fail open** | When the vendor is down or slow, content goes live unchecked. |
| **Fail closed** | When the vendor is down or slow, content waits or is hidden until checked. |
| **Kill switch** | A fast way to stop acting on the vendor's answers, or to pull content it let through. |
| **Point of failure** | Anything that, if it breaks, breaks the moderation path. |
| **Subprocessor** | A company your vendor sends your data to, such as its cloud or LLM provider. |
| **Hash matching** | Comparing content against a list of known illegal content by fingerprint, before anyone looks at it. |
| **TSG** | Troubleshooting guide: what on call does when an alert fires. |

### Evidence tiers

Every claim in an assessment carries one of these labels, so a reader can judge how much to
trust it.

| Tier | Meaning | What to show |
|---|---|---|
| **Measured** | Real numbers: metrics, logs, counts, today's impact | The number and its source |
| **Code proven** | Visible in your code or contract, no data shows it happening | `file:line` or contract clause |
| **Vendor stated** | The vendor says it publicly, not verified by you | Link to the page |
| **Suspected** | Plausible, nothing backs it | Say so plainly |

**Never** present a weaker tier as Measured.

---

## The method

```mermaid
flowchart LR
    A[1. Fill the template<br/>with evidence tiers] --> B[2. Apply the maturity<br/>and failure lens]
    B --> C[3. Pick a verdict]
    C --> D[4. Run in shadow mode<br/>against written gates]
    D --> E[5. Decide fail open<br/>or fail closed]
    E --> F[6. Close out with the<br/>definition of done]
```

### 1. Fill the template

Copy this table per vendor. One row per question. Fill Answer, Rating (Low, Medium, High,
Unknown) and Evidence (a tier from above). **Unknown on a hard gate counts as High** until
answered.

| # | Area | Question | HG | Answer | Rating | Evidence |
|---|---|---|---|---|---|---|
| 1 | Data shared | What exact fields do we send (content, user ids, IPs, emails, metadata)? | HG | | | |
| 2 | Data shared | Can any of it include minors' data or possible illegal content? | HG | | | |
| 3 | Data shared | Where is it stored, for how long, and can we force deletion? | HG | | | |
| 4 | Data shared | Who are their subprocessors (cloud, LLM providers) and does our data reach them? | HG | | | |
| 5 | Data shared | Is our data used to train models shared with other customers? | HG | | | |
| 6 | Auth | How do we authenticate to them, and them to us (callbacks)? Key scope, rotation, signing? | HG | | | |
| 7 | Auth | Where are our secrets for them stored, and who can read them? | HG | | | |
| 8 | Auth | Can vendor staff access our data? Is it logged? | HG | | | |
| 9 | Security posture | Independent audit report (SOC 2 Type II, ISO 27001) in hand? Last pentest? Breach notice window? | HG | | | |
| 10 | Failure modes | When they are down or slow, do we fail open or fail closed? | HG | | | |
| 11 | Failure modes | Timeouts, retries, queue backlog: what happens to content in flight? | | | | |
| 12 | Failure modes | Wrong answers: false negative and false positive rate on **our** content, measured how? | HG | | | |
| 13 | Failure modes | Can a model or policy change on their side silently shift our decisions? | | | | |
| 14 | Failure modes | Incidents so far: count, duration, user impact | | | | |
| 15 | SLA | Uptime, latency p95 and p99, support response in the contract? Credits if missed? | | | | |
| 16 | SLA | Do we measure it ourselves, or trust their status page? | | | | |
| 17 | Lock in | Who owns models trained on our data and labels? Can we export them? | | | | |
| 18 | Lock in | How proprietary is the integration (custom formats, their UI as source of truth)? | | | | |
| 19 | Lock in | Vendor viability: age, funding, size, dependence on a few customers | | | | |
| 20 | Exit plan | Named fallback (other vendor, in house, rules) and how long to switch? | | | | |
| 21 | Exit plan | Contract: termination notice, data return, deletion certificate | | | | |
| 22 | Cost | Price per unit, minimums, what happens at 2x volume | | | | |

### 2. Apply the maturity and failure lens

| # | Question | Why it matters |
|---|---|---|
| 23 | Does the vendor's maturity (years operating, customer count and quality) match the risk of this use case? | Mature means stable but slow to customize. Young means flexible and tailored, but more risk of inconsistency or downtime. |
| 24 | List every point of failure. Is there a backup, and what impact can we tolerate if it fails? | Same thinking as multi region redundancy. |
| 25 | Is each problem a true blocker or only a timeline issue? | Only a real technical incompatibility blocks. Sync vs async, callbacks and timeouts just move dates. |
| 26 | Is the critical response decoupled from the nice to have data? | Losing extras (like AI reasoning) is fine. Losing the moderation decision is not. |

For row 24, write a points of failure table:

| Point of failure | Backup | Tolerable impact |
|---|---|---|
| Vendor API down or slow | `<kill switch or fallback>` | `<delayed uploads, or violations live for N minutes>` |
| Callback never arrives | `<timeout that re queues or polls>` | `<content stuck in pending>` |
| Forged callback sent to us | `<signature check>` | Not tolerable: an attacker could clear violating content |
| Wrong answers | `<shadow mode, old path still running>` | Fine in shadow, not in production |
| Extras missing (reasoning) | Fetch later by ID | Tolerable |
| Vendor shuts down | `<second vendor or self hosted model>` | `<weeks of migration>` |

### 3. Pick a verdict

Every assessment ends in one of:

| Verdict | When |
|---|---|
| **Keep** | No High on any hard gate |
| **Keep with fixes** | Highs exist, each has a fix with an owner and a gate |
| **Plan exit** | Highs with no realistic fix, but users are not hurt today |
| **Exit now** | Users are being hurt today and no fix is close |

Write the top 3 fixes under the verdict.

### 4. Run in shadow mode against written gates

Shadow mode is where you earn the numbers that turn Suspected rows into Measured ones. Write
the gates to leave it **before** it starts, for example:

- **Inbound auth signed off:** every callback is verified before it is parsed or acted on.
- **Accuracy at a written target:** agreement with human labels per content type. "100%" cannot
  be measured, so pick a number.
- **Operations at a written target:** latency (p95, p99), availability, and failure and retry rate,
  measured from your side for old and new paths side by side. An accurate vendor that is slow or
  flaky is unusable, so track this from day one, not after cutover.
- **Accuracy weighed with cost:** compare quality and cost per unit together. A small accuracy gain
  at many times the cost is rarely the right call.
- **Fallback written down:** the trigger that sends you back and where you go (for example, keep the
  old vendor running a little longer). Never end up with no vendor if the new one fails.
- **Fail decision written down** (step 5).
- **Definition of done items have owners** (step 6).

### 5. Decide fail open or fail closed

| | Fail closed | Fail open |
|---|---|---|
| **Users see** | Delayed uploads while the vendor is slow | Content live before it is checked |
| **Risk** | Frustration, support load | Violations live for minutes, reaching kids |
| **Fits when** | The content type or audience is high risk | Low risk content with a fast catch later |

This is a product decision, not an engineering default. Write it down with its owner. If users
must be told why content was moderated, the delayed path needs that message too.

### 6. Close out with the definition of done

A vendor integration is closed only when all four are true. **Nothing should depend on one
person being in the loop:** automate, document, hand off.

| Priority | Item | Done when |
|---|---|---|
| P0 | Production rollout | Full scope live, shadow mode off, no serious user facing delay |
| P0 | Operations | Dashboard with the right KPIs, wired into on call, with TSGs |
| Backlog | Legacy cleanup | Follow up and deprecation tickets filed for the old path, even low priority ones |
| Backlog | Legal and contract | Items needing future review written down (data processing agreement, renewal, termination, deletion) |

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose `<platform>` wants to replace its current image moderation vendor with a newer one that
covers more categories.

| Step | What happens |
|---|---|
| **Template** | The 26 questions are filled in before onboarding. Rows nobody can answer yet are marked Unknown, each with an owner and a date. |
| **Lens** | The newer vendor is missing a feature the team wants. Treat it as a timeline question, not an automatic no. |
| **Verdict** | Keep with fixes: shadow mode limits the blast radius, a kill switch exists, and a fallback path makes exit realistic. |
| **Shadow mode** | Results are compared per content type. Before blaming the vendor, the team checks its own side: how content is sampled, resized and sent. |
| **Gates** | Inbound auth, an accuracy target per content type, a written fail decision, and owners for the definition of done. |

**Lessons:**
- **Missing features move dates.** They rarely block.
- **Check your own pipeline first.** Errors in how content is sent look exactly like vendor
  errors.
- **Decouple the extras.** Return the decision fast, fetch the reasoning later in a batched call
  by ID.
- **Watch silent drift.** Vendor model upgrades can shift results without notice. Keep a
  comparison running after launch, not only during shadow mode.

---

## The components, as engineering work

```mermaid
flowchart TB
    UP[Upload] --> HM[Hash matching<br/>known illegal content]
    HM -->|no match| VA[Vendor adapter]
    HM -->|match| BLK[Block and report]
    VA -->|sync or async| VEN[(Vendor)]
    VEN -->|signed callback| CB[Callback receiver<br/>verify then parse]
    CB --> DEC[Decision store]
    DEC --> ENF[Enforcement<br/>show, hide, remove]
    CB -.decision id.-> RSN[Reasoning fetch<br/>batched, later]
    KS[Kill switch] --> ENF
    DEC --> SH[Shadow compare<br/>vs current path]
```

| Component | Job | Design rule |
|---|---|---|
| **Hash matching** | Catch known illegal content | Runs **before** any third party sees the content |
| **Vendor adapter** | One place that calls the vendor | Sends the minimum fields; one adapter per vendor so you can swap |
| **Callback receiver** | Accepts async results | Signature over the raw body plus a timestamp; reject stale ones; verify before parsing; idempotent |
| **Secret store** | Holds vendor keys and signing secrets | Never in code or config files; rotated on a schedule |
| **Decision store** | One row per content item: decision, source, time | Pending is a real value, never null |
| **Enforcement** | Acts on the decision | Follows the written fail open or fail closed decision |
| **Reasoning fetch** | Pulls the vendor's explanation | Separate, batched, by ID; never blocks the decision |
| **Kill switch** | Stops acting on the vendor fast | Tested before launch, documented in a TSG |
| **Shadow compare** | Measures vendor vs current path | Keeps running after launch to catch drift |

---

## Obstacles and how to handle them

| Obstacle | Why it is hard | Handle it by |
|---|---|---|
| **Demo accuracy is not your accuracy** | Vendors test on their data, not yours | Measure on your own content per type in shadow mode |
| **Sync timeouts on long content** | Long video takes longer than the vendor's sync limit | Async with signed callbacks; a timeout that re queues or polls |
| **Unsigned callbacks** | Anyone who finds the URL can post a fake "clean" result | Signature plus timestamp; treat it as a hard gate |
| **Silent model changes** | Vendor upgrades or retrains shift results | Keep shadow compare running; ask for change notices in the contract |
| **Data reaching subprocessors** | Content may flow to the vendor's LLM provider | Get the subprocessor list; check it against your privacy terms |
| **Illegal content reaching a vendor** | Sending it on is itself a harm and a legal problem | Hash match first; ask legal what the vendor may receive |
| **Lock in through labels** | A custom model trained on your labels may not be yours | Settle ownership and export in the contract |
| **One person holds the context** | Integration knowledge lives in one head | Definition of done: dashboards, TSGs, written backlog |
| **Status page trust** | Their uptime is not your uptime | Measure latency and errors from your side |

---

## Sources (public)

- NIST, *SP 800-161 Rev. 1, Cybersecurity Supply Chain Risk Management Practices for Systems and Organizations*: https://csrc.nist.gov/pubs/sp/800/161/r1/upd1/final
- GitHub Docs, *Validating webhook deliveries* (a public example of signed callbacks): https://docs.github.com/en/webhooks/using-webhooks/validating-webhook-deliveries
- Google, *Site Reliability Engineering*, chapter "Addressing Cascading Failures" (graceful degradation): https://sre.google/sre-book/addressing-cascading-failures/
- Microsoft, *PhotoDNA* (hash matching): https://www.microsoft.com/en-us/photodna

**Further reading:** Everything in Moderation, *How to evaluate Trust & Safety vendors* (a free guide to running a vendor RFP, complementary to this chapter's risk template): https://www.everythinginmoderation.co/p/trust-safety-vendor-rfp-guide

---

## Verify

Before calling a vendor assessment, integration or migration done:

1. **Template filled:** all 26 rows answered, each with a rating and an evidence tier.
2. **No hidden Unknowns:** every Unknown on a hard gate is counted as High in the verdict.
3. **Tiers honest:** nothing labeled Measured lacks a number and a source.
4. **Points of failure listed:** each has a backup or a written "none", and a tolerable impact.
5. **Callbacks verified:** a test proves a forged or stale callback is rejected before parsing.
6. **Hash matching first:** content reaches the vendor only after hash matching.
7. **Fail decision written:** fail open or fail closed, with its owner.
8. **Extras decoupled:** a test proves the decision lands when the reasoning fetch fails.
9. **Definition of done met:** rollout, dashboard with TSGs on call, legacy backlog, contract items.
10. **Ops measured:** latency, availability and failure rate for both paths, from your side.
11. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the plan or write the gap down plainly.
