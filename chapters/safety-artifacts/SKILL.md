---
name: safety-artifacts
description: Handbook for building and sharing trust and safety pages (a safety dashboard, a vendor shadow test scoreboard, a moderation design board) so the wider team can see the work without the page leaking case details, user data, detection thresholds or harmful media. Covers what a safety page may show, small count suppression, mock data labels, reviewer friendly media, safety states on every UGC design, sharing tiers, lifecycle, components, obstacles and a Verify list. Use when making or reviewing any hosted page, artifact or dashboard about moderation, safety metrics or a safety vendor.
---

# Safety artifacts: pages the team can see, that leak nothing

**Why this exists:** a hosted page (an artifact) is the fastest way to bring product, support and
leadership into safety work. A scoreboard beats a status message, and a design board with every
state drawn beats a spec. But a safety page is also the easiest way to leak: links get forwarded,
page source can be read, and a small count can point at one user. This chapter adds the safety
rules on top of a general artifact standard (owner, date, status, sources, feedback, archive).

**How to use it:**
- **Before building:** pick the page type and audience in step 1.
- **While building:** steps 2 to 6.
- **Before sharing:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **Artifact** | A hosted interactive page: dashboard, design board, report, runbook. |
| **Small count** | A number low enough that it could point at one person or one case. |
| **Suppression** | Hiding or grouping small counts so they can't be read or worked out from totals. |
| **Mock data** | Made up values used to show a layout. Must be labeled on the page. |
| **Detection detail** | Thresholds, rules, model scores, keyword lists, open gaps. Helps abusers dodge the system. |
| **Safety states** | The report, block, under review, removed and appeal states of a UGC surface. |

---

## The method

### 1. Pick the page type and the smallest audience

| Page type | Default audience | Never on it |
|---|---|---|
| **Safety dashboard** | Safety team, on call | Case ids, user handles, raw content |
| **Vendor shadow scoreboard** | Safety team, decision makers | Contract terms, detection thresholds |
| **Design board for a UGC surface** | Product, design, safety | Real user content, even blurred |
| **Leadership or company report** | Wide | Anything below the outcome level |

**Rule:** start private. Widen to named people, then to the org, only when the page passes `## Verify`.

### 2. Show outcomes, keep detection detail off the page

- **Show:** rates over time, time to action, coverage by surface, appeal outcomes, vendor agreement as a verdict (good, warn, bad).
- **Keep off:** thresholds, model scores per item, rule lists, known gaps, bypass examples.
- **Why:** a forwarded page is a manual for dodging the system. Gaps go in a private tracker, linked by id only.

### 3. Suppress small counts

- **Hide** any count small enough to point at a person. Group categories or widen the window instead.
- **Also hide** a cell that can be worked out from a total and its neighbours (public health data rules do the same, see Sources).
- **Percentages** count too: a rate over a tiny base leaks the base.
- **Child safety** numbers go to the smallest audience only, never to a wide page.

### 4. Label mock data and sources

- **Mock data** gets a visible banner, not a footnote. Fake numbers get quoted as real.
- **Every real number** shows its source system, query, window and refresh time.
- **Every claim** carries its evidence tier: measured, read in code, vendor stated, suspected.

### 5. Draw the safety states on every UGC design

A design board for a surface that shows user content is not done until it shows:

| State | Why |
|---|---|
| **Report** entry point | Users must be able to flag it |
| **Block** or mute | Users must be able to stop contact |
| **Under review** or hidden pending scan | What viewers see before moderation finishes |
| **Removed** with reason | What the poster and viewers see |
| **Appeal** path | Wrong calls must be fixable |
| **Minor** account view, if the platform has teens | Defaults may differ |

### 6. Protect the people who look at it

- **No raw harmful media** on any page. Use labels or category icons.
- **If media must appear** (a review tool mockup), use placeholders. In real review tools, grayscale by default reduced emotional impact in a public study (see Sources).

---

## Public case study: what to publish, and what not

The Santa Clara Principles (see Sources) list the numbers a platform should report: actions by
rule and region, appeals and their outcomes, reinstatements after wrong calls, flags by source,
and where automation is used with its accuracy and human oversight.

**What carries over:**
- **Aggregates by rule and surface** are the right grain for a shared safety page.
- **Appeals and reversals** belong next to removals, so the page shows fairness, not just volume.
- **Automation** is described by where it runs and how it is checked, not by its thresholds.

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose a safety lead builds a shadow scoreboard comparing a current scanner with a candidate vendor.

| Before | After |
|---|---|
| Page listed sample items with model scores | Items replaced by a verdict per category |
| A category with very few items showed its count | Grouped into "other", count hidden |
| Shared with the whole org on day one | Safety team first, decision makers after Verify |
| Gaps listed on the page | Gaps moved to a private tracker, page links by id |
| No owner or date | Header with owner, status, refresh time, review date |

---

## The components, as engineering work

| Component | Build notes |
|---|---|
| **Aggregation query** | Grouped by rule, surface and window. Suppression applied in the query, not in the page. |
| **Server side data** | The page reads aggregates from a data store. No raw rows in page source. |
| **Mock banner** | Shown whenever any value is not from a live source |
| **Source footer** | Per panel: system, query link, window, refresh time |
| **Private term check** | Blocks case ids, handles, thresholds and child safety terms before sharing |
| **Sharing step** | A human widens sharing. The tool never does. |
| **Archive banner** | "Archived <date>. Replaced by <link>." Page kept, not deleted. |

---

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it by |
|---|---|---|
| **Pressure to share wide fast** | Visibility is the point | Share the outcome summary wide, the detail page narrow |
| **Small categories look important** | Rare harms are serious | Report them to the smallest audience, not on the wide page |
| **Mock data quoted as real** | Screenshots lose context | Banner inside the chart area, not only in the header |
| **Thresholds creep onto the page** | Engineers debug from it | Keep a separate private debug view |
| **Stale page still cited** | No review date | Review date in the header, archive banner when passed |
| **Designs skip safety states** | Not in the design brief | The state table in step 5 is part of done |

---

## Sources (public)

- The Santa Clara Principles on Transparency and Accountability in Content Moderation, Numbers principle:
  https://santaclaraprinciples.org/
- US HHS, CMS cell suppression policy (small counts and derived values may not be published):
  https://www.hhs.gov/guidance/document/cms-cell-suppression-policy
- Karunakaran and Ramakrishnan, *Testing Stylistic Interventions to Reduce Emotional Impact of Content Moderation Workers* (HCOMP 2019):
  https://research.google/pubs/testing-stylistic-interventions-to-reduce-emotional-impact-in-content-moderation-workers/

---

## Verify

Before sharing a safety page beyond its owner:

1. **Header** has owner, status, refresh time and review date.
2. **No** case ids, user handles, raw content or harmful media, in the page or its source.
3. **No** thresholds, model scores per item, rule lists or open gaps.
4. **Small counts** suppressed, including ones that can be worked out from totals or rates.
5. **Mock data** bannered; every real number has a source and window.
6. **Every claim** has an evidence tier.
7. **UGC designs** show report, block, under review, removed and appeal states.
8. **Sharing** is the smallest audience that needs it, widened by a human.
9. **Sources hold up:** every fact credited to an outside source still matches its public page.

If a check fails, fix the page or write the gap down plainly.
