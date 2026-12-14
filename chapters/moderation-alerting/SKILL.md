---
name: moderation-alerting
description: Handbook for alerting on a content moderation pipeline, where the worst failures look like silence. Covers what to page on vs report, the alert families (silent loss, provider health, decision callbacks, shadow safety, configuration drift), vendor neutral alert names, setting thresholds from measured baselines, telemetry traps (sampled errors, failures in several fields, counters that mean something else), retry storms from non idempotent receivers, testing alerts before you rely on them, components, obstacles and a Verify list. Use when designing or reviewing alerts for scanning, moderation decisions, reports or appeals, before a vendor shadow or canary, or after an incident where "nothing paged".
---

# Moderation pipeline alerting

**Why this exists:** generic alerts watch errors and latency. A moderation pipeline fails in a
different way: it goes quiet. Scans stop coming back, decisions stop arriving, a rule stops
matching, and every chart stays green because nothing is happening. Users meet the harm before
the team does. This chapter is about alerting on silence and on wrong behavior, not only on
errors, and about keeping alerts few enough that people still read them.

**How to use it:**
- **Designing alerts:** steps 1 to 4.
- **Before relying on them:** step 5.
- **Closing out:** run `## Verify`.

See also: the safety SLAs chapter (KPIs, insights and severity). This chapter is how the alerts
behind those KPIs are built.

## Words used here

| Term | Meaning |
|---|---|
| **Page** | An alert that wakes someone up or demands action now. |
| **Report** | A signal that goes to a dashboard or a weekly review, not to a person's phone. |
| **Silent loss** | Content that should have been scanned, decided or enforced, and quietly was not. |
| **Collapse detector** | An alert that fires when a count falls to near zero, not when it rises. |
| **Decision callback** | A provider sending you a moderator's or model's decision later, over HTTP. |
| **Idempotent** | Safe to run twice: the second run changes nothing. |
| **Sampled telemetry** | Only some events are kept, each standing in for many. |
| **TSG** | Troubleshooting guide: what on call does when the alert fires. |

---

## The method

### 1. Sort every signal: page, important, report

| Bucket | Meaning | Examples | Goes to |
|---|---|---|---|
| **Page** | Legal or child safety exposure, or moderation silently stopped on a surface | Scanning stopped on a surface; decisions stopped arriving; provider rejecting your credentials; shadow traffic acting | On call, now |
| **Important** | Fix within a day or two | Review backlog age, appeal backlog, failure share rising, oversize content growing | Team channel, next working hours |
| **Report** | Trends and quality | Mix of labels, precision, cost per item, week over week | Dashboard, weekly review |

**Rules:**
- **Few things page.** Alert on everything and people stop reading alerts.
- **Every page is actionable.** If the TSG's first step is "wait and see", it is a report.
- **Page on symptoms** (users exposed, decisions lost), use causes (a pod, a queue) to debug.

### 2. Build the alert families

| Family | Alert | Fires when |
|---|---|---|
| **Silent loss** | **No scans** | Zero scans on a live surface over a window |
| | **Verdicts collapsed** | Verdict or flag count falls to near zero while scans continue |
| | **No verdict past age** | Items sent but unresolved past a time limit |
| | **Dead lettered work** | Messages that exhausted retries on a moderation queue |
| | **Queue with no consumer** | A moderation queue has messages and nobody reading |
| **Provider health** | **Auth failure** | Any credential rejection. Usually fails every call on every surface |
| | **Config missing or invalid** | A workflow or model id the provider doesn't know. Never fixes itself |
| | **Provider 5xx burst** | Server errors from the provider above a measured normal |
| | **Failure share** | Failed scans as a share of all scans, per surface, with a minimum count |
| | **Oversize or invalid input** | Content the provider refuses; often a gap in your own sending |
| **Decision callbacks** | **Your side 5xx** | You answered a decision with a server error. One lost decision can be a takedown that never applied |
| | **Refusal run** | Many signature refusals in a row. A few are normal (strangers find the route); a run after a secret rotation looks like an attack and is usually a config mistake |
| | **Decisions per day low** | Below a share of the same weekday median, once you have weeks of data |
| **Shadow safety** | **Shadow acted** | Any write to content or user state attributed to a shadow scan |
| | **Primary seen** | A surface in primary mode that should not be |
| | **Unexpected surface** | A surface sending that was never switched on |
| | **Rate drift** | Shadow volume far above the planned share (someone raised it) |

**Name alerts neutrally.** Watch your own spans and fields with a `provider` attribute, not one
vendor's span names. When a surface moves, a vendor named alert either lies or goes blind.

### 3. Set thresholds from measured data

| Rule | Why |
|---|---|
| **Measure normal first** | Several days in short buckets: normal, peak, and the worst seen |
| **Leave room above peak** | A threshold at the normal level fires daily |
| **Disable until live** | A "no scans" alert on a surface that hasn't started fires at once. Ship it disabled, enable at start |
| **Scope by surface** | One surface's spans mixing into another's alert hides both |
| **Minimum count for ratios** | A failure share on three items is noise |
| **Mark every threshold as draft** until the owner signs it |
| **Know your tool's limits** | Some tools have no dynamic baselines, no ratio alerts, no sums on string fields. Then you get collapse detectors, not "the share fell by a third". Say so in the alert description |

### 4. Avoid the telemetry traps

| Trap | What goes wrong | Do instead |
|---|---|---|
| **Sampled errors** | Error events kept at a far lower rate than successes; raw counts undercount badly | Treat raw error counts as a floor; alert on a kept span with a failure attribute, or correct for sampling |
| **Thresholds on sample corrected numbers** | The trigger and the chart disagree | Alert on raw counts from force kept spans |
| **Failures in several fields** | Provider errors, your client errors and plain exceptions land in different fields | List every failure field; your own side often fails more than the provider |
| **A timeout that looks clean** | A fail open timeout records "passed" | Record the outcome as failed, with a reason, even when the content passes |
| **A counter that means something else** | A field that marks dead lettered messages is read as "errors" and dismissed as a false positive | Read the code that sets each field before alerting on it |
| **Acknowledge then drop** | The API says "ok", a queue drops the work later | Alert on the queue side: dead letters and age |
| **Chart time zones** | Misreading an event's time | Confirm times with a query, not the chart axis |

**Retry storms from non idempotent receivers.** Many providers retry a callback for as long as you
answer with an error. If replaying a decision fails (a duplicate insert, "already deleted"), one
moderator click becomes an endless stream of errors. Make every decision handler safe to replay:
upsert, and answer success when the requested end state already holds. Reserve errors for things
a retry can fix. When an error spike tracks inbound callback volume one to one, suspect this
first, and break down by deployed version before blaming a deploy.

### 5. Test the alerts before relying on them

- **Fire each alert once** in staging or a dry test before any canary.
- **Validate the config** (for alerts as code) and read the plan before it applies. In some setups
  a merge applies by itself after a delay, so the merge is the apply decision.
- **Every page has a TSG** with the first action (flip the surface back, replay decisions, check
  the secret and the provider status page).
- **Decide who gets paged** for each page alert, including out of hours and weekends, when
  provider support may be weekdays only.

---

## Case study

Case study: to add. No public post mortem of a moderation pipeline that went silent was found that
could be checked. The general rules in step 1 follow the Google SRE book chapter under Sources:
page on symptoms, every page actionable, noisy pages train people to ignore them, and white box
signals catch failures that retries hide.

---

## The components, as engineering work

```mermaid
flowchart LR
    S[Scan spans<br/>surface, provider, mode,<br/>outcome, failure reason] --> A[Alert rules<br/>as code]
    CB[Decision callback<br/>route metrics] --> A
    Q[Queue metrics<br/>depth, age, consumers] --> A
    A -->|page| OC[On call + TSG]
    A -->|important| CH[Team channel]
    A -->|report| D[Dashboard]
```

| Component | Build notes |
|---|---|
| **Scan span** | One kept (not sampled away) span per scan: surface, provider, mode (shadow, primary), outcome, failure reason |
| **Outcome field** | Always set: verdict or failed, never missing; a fail open pass still records "failed" |
| **Callback metrics** | Route, status code, provider; no payload, no signed URLs |
| **Queue metrics** | Depth, oldest message age, consumer count |
| **Alert rules as code** | Reviewed like code; one file per data source; neutral names |
| **TSGs** | One per page alert, linked from the alert description |
| **Replay path** | A way to re request decisions from the provider |

---

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it by |
|---|---|---|
| **Everything is green while nothing works** | Silence raises no errors | Collapse and no activity alerts per surface |
| **Alert fatigue** | Every metric pages | Page bucket only for legal, child safety and silent stops |
| **Vendor named alerts** | Built for the first vendor | Neutral spans with a provider attribute |
| **No baseline yet** | New surface or new provider | Ship disabled or as report only; enable after days of data |
| **Missing fields** | The attribute an alert needs doesn't exist yet | Keep those alerts in a pending file; add the field first |
| **Signed URLs in telemetry** | Logged while debugging | Never log tokens; purge if found |
| **"Nothing paged" during an outage** | Auth failures and provider outages not wired to a page | Auth failure is a page from day one |

---

## Sources (public)

- Google, *Site Reliability Engineering*, chapter "Monitoring Distributed Systems" (symptoms vs
  causes, actionable pages, black box and white box monitoring):
  https://sre.google/sre-book/monitoring-distributed-systems/
- GitHub Docs, *Validating webhook deliveries* (a public example of signed callbacks):
  https://docs.github.com/en/webhooks/using-webhooks/validating-webhook-deliveries

---

## Verify

Before calling moderation alerting done:

1. **Every live surface** has a "no scans" and a "verdicts collapsed" alert, scoped to that surface.
2. **Auth failure pages** someone, with a named recipient for out of hours.
3. **Decision callbacks:** your side 5xx alerts, and every handler is shown safe to replay.
4. **Shadow acted** alert or count exists before any shadow traffic.
5. **Neutral names:** no vendor name in any alert name or filter, except provider config values.
6. **Thresholds** come from a measured baseline, or are marked draft or disabled with the reason.
7. **No alert counts sampled error events** as if they were complete.
8. **Each alert fired once** in a test, and each page has a TSG.
9. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the alerts or write the gap down plainly.
