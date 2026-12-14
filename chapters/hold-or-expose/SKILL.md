---
name: hold-or-expose
description: Handbook for deciding what a new upload does while moderation is still running, hold it until the result returns or show it right away and act later. Covers the tradeoff (publish latency vs exposure window), a per surface decision table by reach, audience and reversibility, middle options (visible to the poster only, limited reach until scanned), what happens on scan timeout, telling the poster why content was actioned (DSA Article 17 statement of reasons), components, obstacles and a Verify list. Use when moderation moves to async, when a new UGC surface launches, or when product asks why uploads are slow to appear.
---

# Hold or expose: what new content does before moderation returns

**Why this exists:** async moderation leaves a gap between upload and verdict. Something has to
happen to the content in that gap. **Hold** it and creators wait. **Expose** it and harmful
content can reach people, including kids, before the takedown lands. Neither is free, so it is a
product and safety decision made per surface, written down, not a default left in code.

**How to use it:**
- **New surface or async move:** steps 1 to 4, then get a named owner's yes.
- **Product asks "why so slow?":** show them the step 2 table.
- **Closing out:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **Hold** | Content is stored but not visible to others until a verdict returns. |
| **Expose** | Content is visible right away; moderation acts after. |
| **Exposure window** | Time between content being visible and a takedown applying. |
| **Publish latency** | Time between upload and content being visible to others. |
| **Limited reach** | Visible, but kept out of feeds, search and recommendations until scanned. |
| **Statement of reasons** | The notice telling a user what was restricted, why, and how to appeal. |

---

## The method

### 1. Know both costs for the surface

| Side | Cost | Measure |
|---|---|---|
| **Hold** | Creators wait; uploads feel broken; drop off | Publish latency, measured from your side |
| **Expose** | Harm reaches viewers; screenshots and reshares outlive the takedown | Exposure window and views before takedown |

### 2. Decide per surface, by risk

| Signal | Leans hold | Leans expose |
|---|---|---|
| **Reach** | Feeds, recommendations, search, public links | Private, friends only, small groups |
| **Audience** | Minors can see it | Adult only, opted in |
| **Content type** | Video, images, live, where harm is high and hard to undo | Short text with fast inline checks |
| **Harm if missed** | Severe or illegal categories | Low severity, easily reversed |
| **Scan time** | Fast enough to hold without hurting creators | Long enough that holding breaks the product |

**Rule:** one row per surface in a written table, with the owner who said yes.

### 3. Use the middle options

Most surfaces don't need a pure hold or a pure expose.

| Option | How it works | Good for |
|---|---|---|
| **Visible to poster only** | Poster sees it, others don't, until the verdict | Uploads where the creator wants to confirm it worked |
| **Limited reach** | Visible by direct link, kept out of feeds, search and recommendations | Public content where distribution is the main risk |
| **Hold for minors only** | Exposed to adults, held from teen viewers | Mixed audience surfaces |
| **Hold on risk signal** | Expose by default, hold when an account or content signal is risky | New accounts, past strikes |
| **Fast first pass** | Quick check (hash match, small model) before expose, full scan after | High volume surfaces |

### 4. Decide what a timeout does

A scan that never returns is a decision too. Write it per surface.

| Choice | Means | Rule |
|---|---|---|
| **Fail closed** | Stays held, goes to review | Default for minor reachable and high reach surfaces |
| **Fail open** | Gets exposed | Only with a written reason, and recorded as a failed scan, never a pass |

### 5. Tell the poster why

When content is removed, hidden, demoted or limited, tell the poster:

- **What** was restricted and where.
- **Why:** the rule it broke, in plain words.
- **How:** whether automation was used.
- **What next:** how to appeal.

**Why:** in the EU, Article 17 of the Digital Services Act requires a statement of reasons for
these restrictions, at the latest when the restriction is applied (see Sources). It is also what
users expect, and it cuts repeat violations and support tickets. Ask your lawyer what applies to
your platform.

**Design for it:** the hold state needs a user facing label ("processing" or "under review"),
and the action needs a reason you can show. A verdict with no reason you can tell the user
is a gap.

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose `<platform>` moves upload scanning from sync to async, so a new upload could go live before
its verdict returns.

| Step | What happens |
|---|---|
| **Question** | Should new uploads be held until the result returns, adding latency, or shown and accept a delay in catching violations? |
| **Constraint** | Policy requires telling users why their content was moderated, so every action needs a reason. |
| **Safeguard** | Plan a fast switch that stops exposure for a whole content type if something goes wrong. |
| **Next** | Fill in the step 2 table per surface and get a product and safety yes. |

**Lessons:**
- **It's a product decision with a safety owner,** not an engineering default.
- **Middle options** usually beat hold everything or expose everything.
- **A kill switch** is the fallback for the exposure window, not a replacement for deciding.

---

## The components, as engineering work

```mermaid
flowchart LR
    U[Upload] --> S{Surface rule}
    S -->|hold| H[Held<br/>poster sees processing]
    S -->|expose, limited reach| L[Visible by link<br/>not in feeds]
    S -->|expose| E[Visible]
    H --> M[Moderation verdict]
    L --> M
    E --> M
    M -->|clean| P[Full visibility]
    M -->|violating| A[Action + statement of reasons]
    M -->|timeout| T{Timeout rule}
    T -->|fail closed| R[Held, to review]
    T -->|fail open| F[Visible, recorded as failed scan]
```

| Component | Build notes |
|---|---|
| **Surface rule table** | Config per surface: hold, expose, limited reach, timeout rule, owner |
| **Visibility state** | Held, limited, visible, actioned; one field, not scattered flags |
| **Feed and search filter** | Excludes held and limited content |
| **Poster labels** | Processing, under review, removed with reason |
| **Statement of reasons** | What, why, automation used, appeal link |
| **Kill switch** | Stops exposure for a surface or content type fast |
| **Metrics** | Publish latency, exposure window, views before takedown, timeouts |

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it |
|---|---|---|
| **"Uploads feel slow"** | Hold on a slow scan | Poster only visibility or limited reach instead of a full hold |
| **Leaks through side doors** | Thumbnails, previews, share cards, notifications skip the state | Every render path reads the same visibility state |
| **Silent fail open** | Timeout path publishes and logs nothing | Record timeouts as failed; alert on them |
| **No reason to show** | Vendor label doesn't map to a policy | Map every label to a rule and a user facing reason |
| **Decision lives in code** | Nobody wrote it down | Surface table with owner, reviewed when the surface changes |

## Sources (public)

- **Regulation (EU) 2022/2065, the Digital Services Act** (Article 17, statement of reasons for
  visibility restrictions, removal, demotion and account actions):
  https://eur-lex.europa.eu/eli/reg/2022/2065/oj
- **Santa Clara Principles on Transparency and Accountability in Content Moderation** (notice
  and appeal for users whose content is actioned): https://santaclaraprinciples.org/

---

## Verify

Before calling the decision done:

1. **Surface table** exists: one row per surface with hold, expose or middle option, timeout rule and an owner's yes.
2. **Minor reachable surfaces** hold or limit reach, or have a written reason why not.
3. **Side doors:** thumbnails, previews, share cards and notifications respect the visibility state.
4. **Timeout test:** a forced timeout does what the table says and is recorded as a failed scan.
5. **Poster view:** held content shows a clear label to the poster.
6. **Statement of reasons:** every action shows what, why, automation used, and appeal.
7. **Kill switch** tested on a non production surface.
8. **Metrics** show publish latency and exposure window per surface.
9. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the setup or write the gap down plainly.
