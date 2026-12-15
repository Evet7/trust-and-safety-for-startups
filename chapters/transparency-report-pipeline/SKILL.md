---
name: transparency-report-pipeline
description: Handbook for building the data pipeline behind a transparency report and per decision statements of reasons. Covers mapping legal fields to logged events, one source of truth for counts, statements of reasons submitted by API with no personal data, reconciliation between the report and the per decision records, freezing a reporting period, review and sign off, and a Verify list. Use when a law requires transparency reporting, when the numbers are pulled together by hand each year, or when the report and other disclosures disagree.
---

# Transparency report pipeline

**Why this exists:** a transparency report is a set of counts that a regulator, a journalist or a
researcher can check against other things you publish. Built by hand once a year, it drifts from
your per decision records, can't be reproduced, and takes weeks. Built as a pipeline on the same
events as your metrics, it is a query and a review.

**How to use it:**
- **First report:** steps 1 to 6.
- **Statements of reasons only:** steps 1, 3 and 4.
- **Closing out:** run `## Verify`.

**Not legal advice.** Which reports apply, and their exact fields, is for your lawyer. The EU
Digital Services Act is used below because its templates are public and detailed.

## Words used here

| Term | Meaning |
|---|---|
| **Transparency report** | A periodic public report of moderation counts (notices, orders, actions, appeals, automation). |
| **Statement of reasons** | The explanation sent to a user about a decision affecting their content or account. |
| **Transparency database** | Under the DSA, the EU database where online platforms submit their statements of reasons. |
| **Reporting period** | The fixed window a report covers. |
| **Reconciliation** | Checking two outputs built from the same data give the same totals. |

## The method

### 1. Map every required field to an event

| Report needs | Comes from |
|---|---|
| **Notices received**, by type and source | `report.received` with `source` |
| **Orders from authorities** | A separate intake log for legal orders, with dates and outcome |
| **Own initiative actions**, by policy and type | `decision.made` and `action.applied` with `source` = proactive |
| **Use of automation** | `automation` on each decision (none, partly, fully) |
| **Complaints (appeals)** and outcomes | `appeal.opened`, `appeal.resolved`, `decision.reversed` |
| **Median handling times** | Timestamps from the events above |

Any field with no event behind it is a gap to fix now, not at report time. The events come from
the `metrics-instrumentation` chapter.

### 2. One source of truth for counts

- **Report counts** come only from the event store, through queries checked into the repo.
- **Definitions** written once ("an action counts once per item per policy") and reused by the
  report, the dashboards and the statements of reasons.
- **Category mapping** from your internal policy labels to the report's categories, kept as a
  table with an owner. This is where most mismatches start.

### 3. Statements of reasons from the decision, not from scratch

1. **Build** each statement from the decision event: ground, category, content type, automation,
   date of decision, territorial scope, and the facts relied on.
2. **Write facts specific to the case.** A template sentence for every decision says nothing.
3. **Strip personal data.** No usernames, emails, raw content or reviewer names. The DSA
   transparency database requires submissions with no personal data.
4. **Send** to the user and, where required, to the database. Batch API calls, and treat any
   response other than success as not stored.

### 4. Make submission reliable

| Risk | Control |
|---|---|
| **A batch fails** | Under the DSA API a batch with one invalid statement stores none. Validate before sending and retry the rest. |
| **Duplicates** | A stable platform unique id per statement, so retries are safe. |
| **Silent backlog** | Alert when decisions without a submitted statement grow. |
| **Schema changes** | Pin the schema version and test against the sandbox before production. |

### 5. Freeze the period, then build the report

1. **Freeze** the event data for the period (a snapshot or a dated table).
2. **Run** the report queries on the frozen data only.
3. **Reconcile** report totals with the count of statements of reasons for the same period and
   categories. Explain every difference in writing.
4. **Suppress** very small counts where they could identify a person or teach evasion.

### 6. Review and sign off

- **Legal** confirms the fields and categories.
- **Safety owner** confirms definitions and explains any big change from the last period.
- **Engineering** confirms the queries ran on the frozen data and the reconciliation passed.
- **Publish** with the definitions, so readers can tell what each number means.

## Public case study: what researchers found in the database

A 2024 analysis of the DSA Transparency Database (Kaushal and others, FAccT 2024) found some
transparency gains, but also wide platform discretion in how fields were filled, free text
"facts" that were often generic standard sentences, and inconsistencies with platforms' separate
transparency reports. The lesson for builders: generate the report and the statements from the
same events and definitions, and write case specific facts, because outside researchers will
compare them.

## The components, as engineering work

- **Field map** from each required report field to an event and a query.
- **Category mapping table** from internal labels to legal categories, with an owner.
- **Statement builder** that turns a decision event into a statement of reasons.
- **PII filter** with tests, run on every statement before it leaves your system.
- **Submission worker** with batching, validation, idempotent ids, retries and a backlog alert.
- **Period freeze** job and a reconciliation report.
- **Report generator** that outputs the required template from frozen data.

## Obstacles and how to handle them

| Obstacle | Handling |
|---|---|
| **Internal labels don't match legal categories** | One mapping table, reviewed by legal, used everywhere. |
| **Old decisions lack fields** | Report them as a separate "not recorded" line with a start date. Never estimate silently. |
| **Vendor decisions** | Log them as your decisions with `actor_type` = vendor. You are still the one reporting. |
| **Numbers jump between periods** | Write the reason (new surface, new rule, new detection) next to the number. |
| **Report reveals detection detail** | Report outcomes and counts, never thresholds or rules. |

## Sources (public)

- **DSA Transparency Database, API and schema** (fields, batching, no personal data):
  https://transparency.dsa.ec.europa.eu/page/api-documentation
- **European Commission, harmonised transparency reporting rules** (templates, data collection from 1 July 2025, reporting frequency):
  https://digital-strategy.ec.europa.eu/en/news/commission-harmonises-transparency-reporting-rules-under-digital-services-act
- **Commission Implementing Regulation (EU) 2024/2835** (the templates):
  https://eur-lex.europa.eu/eli/reg_impl/2024/2835/oj/eng
- **Digital Services Act, Article 15** (transparency reporting) and **Article 24** (statements of reasons to the database):
  https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-15/ and
  https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-24/
- **Kaushal and others, Automated Transparency: A Legal and Empirical Analysis of the Digital Services Act Transparency Database** (FAccT 2024):
  https://arxiv.org/abs/2404.02894

---

## Verify

Before calling the pipeline done:

1. **Every required field** maps to an event and a checked in query.
2. **One category mapping** is used by the report, dashboards and statements.
3. **Statements of reasons** are built from decision events, with case specific facts.
4. **No personal data** leaves in any statement; the PII filter has tests.
5. **Submission** is batched, validated, idempotent and alerts on backlog.
6. **The report** ran on frozen data and reconciles with statements for the same period.
7. **Legal, safety and engineering** signed off before publishing.
8. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the pipeline or write the gap down plainly.
