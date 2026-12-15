---
name: policy-as-code
description: Handbook for turning a written content policy into rules, review queues and gates that engineers can version, test and roll back. Covers splitting a policy into machine checkable signals and human judgement, a decision table per policy, routing to queues by severity and confidence, policy versions in every decision, test cases from edge case tables, shadow before enforce, and a Verify list. Use when a policy changes, when a new harm area needs enforcement, or when rules live only in a vendor console or one person's head.
---

# Policy as code

**Why this exists:** a policy written for users ("no harassment") is not something a system can
run. Somewhere it becomes thresholds, keyword lists, routing rules and reviewer guidance. When that
translation lives in a console, a spreadsheet and someone's memory, nobody can say which version
made a decision, test a change before it ships, or roll it back. Treat the enforcement side of a
policy like code: versioned, reviewed, tested, deployable.

**How to use it:**
- **New or changed policy:** steps 1 to 5.
- **Rules already live somewhere opaque:** step 6 first, then 1 to 5.
- **Closing out:** run `## Verify`.

**This chapter is about enforcement, not policy writing.** Policy owners decide what is allowed.
Engineering makes that decision run the same way every time.

## Words used here

| Term | Meaning |
|---|---|
| **Policy** | The written rule users see, plus internal guidance for reviewers. |
| **Signal** | A machine output used by a rule: a classifier score, a hash match, an account age. |
| **Rule** | A condition on signals that leads to an outcome (action, queue, or no action). |
| **Queue** | A list of items waiting for human review, with its own priority and staffing. |
| **Policy version** | An id for the exact rule set in force when a decision was made. |
| **Shadow** | Running a new rule and logging what it would do, without acting. |

## The method

### 1. Split each policy into signals and judgement

| Part | Example | Who decides |
|---|---|---|
| **Bright line** | A hash match against a known illegal content list | System, automatic action |
| **Strong signal** | A classifier is confident on a high severity label | System acts, sample reviewed |
| **Needs context** | Banter vs a real threat, satire vs hate | Human review queue |
| **Out of scope** | Content that is rude but allowed | No action, logged |

Write this table with the policy owner. Every row needs an owner and an example.

### 2. Write a decision table per policy

| Severity | Confidence | Surface | Outcome |
|---|---|---|---|
| High | High | Any | Act now, notify user, add to review sample |
| High | Medium | Public | Hold or limit reach, priority queue |
| High | Medium | Private | Priority queue |
| Low | High | Any | Standard queue or label only |
| Any | Low | Any | No action, logged for calibration |

Keep it as data (YAML, JSON or a table in the repo), not as nested `if` statements spread across
services. One file per policy is easy to review.

### 3. Route to queues by risk, not by arrival

- **Separate queues** for the highest severity areas, with their own staffing and SLA.
- **Priority** from severity, reach (public, followers, minors) and age of the item.
- **Escalation path** written down for content that may need a legal report.
- **Reviewer guidance** linked from each queue, versioned with the rules.

### 4. Stamp every decision with the policy version

Each `decision.made` event (see `metrics-instrumentation`) carries the policy version and rule id.
That is what lets you answer "why was this removed?" months later, write a statement of reasons,
and measure whether a rule change raised the overturn rate.

### 5. Test rules like code

| Test | Built from |
|---|---|
| **Edge case tests** | The edge case tables from `policy-calibration`, as input and expected outcome pairs |
| **Regression set** | Past decisions that were reversed on appeal, so the same mistake fails a test |
| **Shadow run** | The new rule set runs next to the live one; compare outcomes before switching |
| **Rollback** | One step back to the previous version, practiced before you need it |

A rule change goes through a PR with a policy owner as reviewer, then shadow, then enforce.

### 6. Pull rules out of opaque places

1. **List** where enforcement lives today: vendor consoles, config, code, spreadsheets, wikis.
2. **Export** each rule with its owner and last change date.
3. **Move** them into the repo as decision tables, one policy at a time.
4. **Lock** the console settings that matter, or alert when they change.

## Case study

Case study: to add. No public write up was found of a platform moving its enforcement rules into
version control that could be checked. The general pattern (policy as versioned, testable code,
separate from the system that enforces it) comes from infrastructure tooling such as Open Policy
Agent, listed under Sources.

## The components, as engineering work

- **Decision tables** per policy, stored in the repo with an owner.
- **Rule engine** that reads the tables and returns an outcome plus the rule id.
- **Queue router** that maps outcomes to queues by severity, reach and age.
- **Policy version** stamped on every decision event.
- **Test suite** of edge cases and reversed decisions, run in CI.
- **Shadow mode** switch per rule set, with a comparison report.
- **Change alert** for any enforcement setting still living outside the repo.

## Obstacles and how to handle them

| Obstacle | Handling |
|---|---|
| **Policy owners don't read code** | Keep rules as tables they can review in a PR, not as code. |
| **Vendor thresholds can't be exported** | Record them by hand with a date, and alert on console changes. |
| **Too many queues** | Merge queues with the same staffing and SLA. Split only for severity or legal reasons. |
| **Urgent policy change** | Allow an emergency path, but it still gets a version, a log entry and a follow up PR. |
| **Rules leak if the repo is shared** | Keep live thresholds and keyword lists in a private repo or secret config. Public docs describe the shape, never the values. |

## Sources (public)

- **Everything in Moderation, How to operationalise platform policy at scale** (policy to operations):
  https://www.everythinginmoderation.co/p/operationalise-platform-policy-scale
- **Open Policy Agent, documentation** (policy decoupled from enforcement, as versioned code):
  https://www.openpolicyagent.org/docs
- **Digital Services Act, Article 17** (statement of reasons, including the facts and grounds for a decision):
  https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-17/

---

## Verify

Before calling policy as code done:

1. **Each policy** has a signals vs judgement table signed by its policy owner.
2. **Decision tables** live in the repo, one per policy, with an owner.
3. **Every decision** carries a policy version and rule id.
4. **Tests** cover the edge case table and past reversals, and run in CI.
5. **Shadow** results were compared before the last enforcement change.
6. **Rollback** to the previous version is one step and has been tried.
7. **No live thresholds or keyword lists** in any public repo or page.
8. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the setup or write the gap down plainly.
