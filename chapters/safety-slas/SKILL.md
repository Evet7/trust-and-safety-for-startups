---
name: safety-slas
description: Handbook for defining safety service levels and KPIs (time from post to scan to action, report handling time, reversed actions, appeals won) and splitting them from insights, with severity set by legal and user risk. Covers the pipeline timestamps to record, KPI vs insight, thresholds you choose, legal anchors, components, obstacles and a Verify list. Use when building a safety dashboard, setting alerts, or answering "is moderation working?".
---

# Safety SLAs

**Why this exists:** "is moderation working?" needs an answer that isn't a feeling. Generic
infrastructure metrics (latency, uptime) say if the servers work, not if harmful content comes
down fast and fairly. Safety SLAs measure the moderation workflow end to end, and some of it
is also what regulators expect you to be able to show.

**How to use it:**
- **Designing a dashboard:** steps 1 to 4.
- **Setting alerts:** step 5.
- **Closing out:** run `## Verify`.

**No numbers here on purpose.** Thresholds depend on your platform, audience and legal duties.
Pick them with the people accountable for safety and legal risk, and write them down.

## Words used here

| Term | Meaning |
|---|---|
| **SLA** | A target the team commits to, like "content is scanned within N minutes of posting". |
| **KPI** | A metric with a threshold that answers "is it working?" Breaching it is actionable. |
| **Insight** | A trend worth reviewing that doesn't page anyone on its own. |
| **Reversed action** | A moderation decision later undone (by a reviewer, an appeal, or a policy fix). |
| **Appeal** | A user's complaint against a moderation decision about them. |

## The method

### 1. Record timestamps along the pipeline

```mermaid
flowchart LR
    P[Posted] --> S[Scanned]
    S --> D[Decision]
    D --> A[Action taken]
    R[Reported by user] --> RV[Report reviewed]
    RV --> A
    A --> AP[Appealed]
    AP --> AD[Appeal decided]
```

**Every arrow is a duration you can measure.** Log the timestamp at each step with a content ID,
not the content.

### 2. Pick the KPIs

| KPI | Measures | Why it matters |
|---|---|---|
| **Post to scan** | How long content is live before it is checked | Exposure window for harm |
| **Scan coverage** | Share of content types and surfaces that get scanned at all | Unscanned surfaces are blind spots |
| **Report to action** | How long a user report waits | Users who report expect action |
| **Detection quality** | Precision and recall per policy and media type | Fast and wrong is still wrong |
| **Appeal to decision** | How long an appeal waits | Fairness for the user |

### 3. Pick the insights

| Insight | What it can tell you |
|---|---|
| **Reversed actions** | Over enforcement, a bad model change, or an unclear policy |
| **Appeals won** | Same, from the user's side |
| **Actions per surface over time** | Where harm is moving |
| **Reports received** | Community trust and new abuse patterns |

**Insights become KPIs only** when you set a threshold and someone owns the response.

### 4. Set severity by legal and user risk

| Severity | Example triggers |
|---|---|
| **Sev 1** | Legal exposure (for example severe illegal content live past your threshold), a child safety failure, scanning down for a surface |
| **Sev 2** | Report backlog past threshold, a quality KPI breached |
| **Sev 3 or lower** | Insight trends worth a weekly look |

**Rule:** severity comes from business and legal risk, not engineering taste. Few things are
Sev 1. Alert on everything and people stop reading alerts.

### 5. Wire it into on call

- **Each KPI** gets a threshold, an owner, an alert and a troubleshooting guide.
- **Trends** are a toggle on a KPI, not separate widgets.
- **One view** for the safety team; leave generic infrastructure metrics to the teams that own them.

## Legal anchors (EU example)

The EU Digital Services Act is one example of why these metrics matter. It requires hosting
providers to have notice and action mechanisms and to process notices and decide in a timely,
diligent, non arbitrary and objective manner (Article 16). It requires online platforms to offer
an internal complaint handling system and to reverse a decision without undue delay when a
complaint shows it was unfounded (Article 20). Check with your lawyer which rules apply to you.

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose a safety team's first dashboard mixes a raw "harmful actions" rate, scan coverage and a week
over week widget. Reviewers ask what the raw rate means without a baseline.

| Change | Why |
|---|---|
| **Split the raw rate** into coverage and detection quality per media type | Two goals were hidden in one number |
| **Rank quality above coverage** | Media types change rarely; coverage is maintenance |
| **Make week over week a toggle** | It's a view of a KPI, not a KPI |
| **Add ops metrics** next to quality when comparing old and new paths | A slow or flaky path is unusable however accurate |

---

## The components, as engineering work

| Component | Build notes |
|---|---|
| **Event log** | One event per pipeline step: content ID, step, timestamp, surface, media type. No content. |
| **Aggregations** | Durations per step, coverage per surface, quality per policy |
| **Dashboard** | KPIs on top with baselines, insights below |
| **Alerts** | Only on KPIs, routed by severity |
| **TSGs** | One per alert |

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it |
|---|---|---|
| **Raw numbers with no baseline** | Easy to chart | Show every number next to a baseline or target |
| **Vendor dashboards only** | Data sits in the vendor's tool | Log your own timestamps; their uptime is not your uptime |
| **Alert fatigue** | Every metric pages | Only KPIs alert; insights get a weekly review |
| **Personal data in logs** | Logging the content to debug | Content IDs only; look up content in the access controlled system |

## Sources (public)

- **Digital Services Act, Article 16** (notice and action, timely and diligent processing):
  https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-16/
- **Digital Services Act, Article 20** (internal complaint handling, reversal without undue delay):
  https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-20/

---

## Verify

Before calling safety SLAs done:

1. **Timestamps** logged for each pipeline step, with content IDs only.
2. **Each KPI** has a written threshold, owner, alert and TSG.
3. **Insights** have no pages and a review cadence.
4. **Severity** is set by legal and user risk, signed off by the accountable owner.
5. **Legal check** done on which rules apply.
6. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the setup or write the gap down plainly.
