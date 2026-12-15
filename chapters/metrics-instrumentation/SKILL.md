---
name: metrics-instrumentation
description: Handbook for instrumenting a moderation system so trust and safety metrics can be measured instead of guessed. Covers the event schema to log at each step (content created, scanned, decided, actioned, reported, appealed, reversed), the ids that join them, privacy rules for the logs, how to derive coverage, time to action and appeal overturn rate, and a Verify list. Use when building a moderation pipeline, adding a new UGC surface, or when someone asks for a safety metric nobody can compute.
---

# Metrics instrumentation

**Why this exists:** most safety metrics fail at the logging step, not the dashboard step. If the
system never wrote down when content was scanned, or which decision an appeal reversed, no query
can recover it later. Instrument first, then pick KPIs (see the `safety-slas` chapter).

**How to use it:**
- **New pipeline or surface:** steps 1 to 4 before launch.
- **Existing pipeline:** step 5 to find the gaps, then steps 1 to 4 for each gap.
- **Closing out:** run `## Verify`.

**No numbers here on purpose.** Targets come from your platform and legal duties.

## Words used here

| Term | Meaning |
|---|---|
| **Event** | One row that says "this happened to this item at this time". Append only. |
| **Content id** | The stable id of the item being moderated. Never the content itself. |
| **Decision id** | The id of one moderation decision, so later events (appeal, reversal) can point at it. |
| **Coverage** | Share of eligible content that got a scan result. |
| **Time to action** | Time from content posted to the action taken on it. |
| **Overturn rate** | Share of appealed decisions that were reversed. |

## The method

### 1. Log one event per step, with the same shape

```mermaid
flowchart LR
    C[content.created] --> Q[scan.requested]
    Q --> R[scan.completed]
    R --> D[decision.made]
    D --> A[action.applied]
    U[report.received] --> D
    D --> P[appeal.opened]
    P --> V[appeal.resolved]
    V --> X[decision.reversed]
```

| Field | Why |
|---|---|
| **event_type** | One of a short, fixed list. New types need review, so names don't drift. |
| **occurred_at** | When it happened, in UTC, set by the system that did it. |
| **content_id**, **surface**, **content_type** | Join key, plus where it lives and what it is (text, image, video, profile field). |
| **decision_id**, **parent_decision_id** | Links appeals and reversals to the decision they change. |
| **source** | user report, proactive scan, manual review, legal order. |
| **automation** | none, partly, fully. Regulators ask, and quality differs by it. |
| **policy_label**, **action** | The policy applied and what was done (removed, restricted, age gated, no action). |
| **actor_type** | system, vendor, reviewer. Never a reviewer's name. |

### 2. Keep the logs safe

- **Ids, not content.** No text, media, usernames or emails in metric events.
- **Reviewer privacy.** Store a role or a team, not a person, unless a separate access controlled
  system needs it.
- **Retention** set and written down. Metric events usually outlive the content they describe,
  so they must not be able to rebuild it.
- **Small counts** suppressed on any page shared outside the safety team (see `safety-artifacts`).

### 3. Record the "nothing happened" cases

| Case | Event |
|---|---|
| **Scan returned no violation** | `scan.completed` with a clear result. Missing rows read as gaps. |
| **Scan failed or timed out** | `scan.completed` with an error result. Never silently drop it. |
| **Content skipped on purpose** | `scan.skipped` with a reason (out of scope, cost decision). |
| **Decision to take no action** | `decision.made` with action `none`. |

Without these, coverage looks like 100% when it is really "100% of what we remembered to log".

### 4. Derive the metrics from events, never from status columns

| Metric | Derived from |
|---|---|
| **Coverage** | Eligible `content.created` with a `scan.completed` (or a logged skip), per surface and content type |
| **Time to scan** | `scan.completed.occurred_at` minus `content.created.occurred_at` |
| **Time to action** | `action.applied` minus `content.created` (velocity) and minus `report.received` (response time) |
| **Action rate** | Decisions with an action, over all decisions |
| **Appeal overturn rate** | `appeal.resolved` with outcome reversed, over all resolved appeals, per policy and automation level |
| **Reversal rate** | `decision.reversed` from any source, over decisions in the same window |

A status column ("scanned = true") is overwritten and loses history. Events keep it.

### 5. Audit an existing pipeline

1. **List** every UGC surface and content type.
2. **For each,** check which of the step 1 events exist today.
3. **Mark** each gap with what it blocks (which metric, which legal report).
4. **Rank** gaps by reach and legal duty, then fix in that order.

## Case study

The Trust and Safety Professional Association's curriculum defines common moderation metrics
(volume, response time, time to action, error rate, overturn rate, prevalence). Each one is only
computable if the matching timestamps and links were logged at the time. Use it as the checklist
of metrics your events must support.

## The components, as engineering work

- **Event schema** with a fixed `event_type` list, versioned.
- **Emitter library** used by every moderation step, so fields are set the same way.
- **Append only store** (warehouse table or log) partitioned by date.
- **Derived views** for each metric in step 4, with the query checked into the repo.
- **Coverage check job** that compares created vs scanned per surface daily.
- **Schema test** in CI that fails if a moderation path writes no event.

## Obstacles and how to handle them

| Obstacle | Handling |
|---|---|
| **Vendor owns part of the flow** | Log your own submit and receive times. Never rely only on the vendor's dashboard. |
| **Clock skew between services** | Use the time the event happened at its source, and accept small negatives in reports. |
| **Sampled telemetry** | Keep metric events unsampled. Sampling is for traces, not for counts you report. |
| **Old content has no events** | Mark the start date of each metric. Don't backfill guesses. |
| **Event names drift** | One owner for the `event_type` list, changes by PR only. |

## Sources (public)

- **TSPA, Metrics for Content Moderation** (metric definitions):
  https://www.tspa.org/curriculum/ts-fundamentals/content-moderation-and-operations/metrics-for-content-moderation/
- **Everything in Moderation, How to decide what Trust & Safety KPIs to track** (choosing KPIs):
  https://www.everythinginmoderation.co/p/are-you-drowning-in-vanity-metrics
- **Digital Services Act, Article 15** (transparency reporting on moderation activity):
  https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-15/

---

## Verify

Before calling instrumentation done:

1. **Every moderation step** writes an event with the step 1 fields.
2. **No content, usernames or reviewer names** in metric events.
3. **Failures, skips and no action** decisions are logged, not dropped.
4. **Appeals and reversals** carry the id of the decision they change.
5. **Each metric** in step 4 has a checked in query and a start date.
6. **A CI test** fails when a moderation path writes no event.
7. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the instrumentation or write the gap down plainly.
