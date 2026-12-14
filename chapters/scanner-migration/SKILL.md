---
name: scanner-migration
description: Handbook for moving content scanning from one provider to another (vendor to vendor, or vendor to an in house model) without letting anything the old path caught go uncaught. Covers a vendor neutral scan flow (one port, one adapter per provider), a parity matrix per surface, shadow mode that acts on nothing, gates with numbers written first, a worst days register, ramp and rollback per surface, components, obstacles and a Verify list. Use when a team plans, builds or reviews a scanner migration, a vendor swap, a shadow run, a canary or ramp of a new moderation path, or asks "can we turn the old vendor off yet".
---

# Scanner migration

**Why this exists:** swapping the thing that scans user content is one of the riskiest changes a
safety team makes. The old path catches things nobody wrote down. The new path fails in ways
nobody has seen yet. Most teams discover both after users do. This chapter makes the move
measurable: build a flow that does not care which provider runs, prove parity surface by surface
while the old path still decides, and only then let the new path act.

**The rule behind everything:** the date can move, the bar cannot. If a gate fails, use the
fallback written for it. Never lower the gate to keep a date.

**How to use it:**
- **Planning:** run steps 1 to 4 and write the gates down **before** any shadow traffic.
- **Running:** steps 5 to 7, with the worst days register open.
- **Closing out:** run `## Verify`.

See also: the safety vendor risk chapter (assessing the vendor itself) and the model evaluation
chapter (proving quality). This chapter is about the move.

## Words used here

| Term | Meaning |
|---|---|
| **Provider** | Anything that returns a moderation answer: a vendor, a self hosted model, a rules engine. |
| **Port** | The one interface your product code calls to scan content. It never names a provider. |
| **Adapter** | The code that translates between the port and one provider. The only place a provider's name lives. |
| **Surface** | One place content enters: video upload, comment, username, chat image, and so on. |
| **Parity matrix** | One row per surface: what is sent, who waits, what comes back, what acts on it, what the new provider covers. |
| **Shadow mode** | The new provider sees real traffic and its answer is recorded, but nothing acts on it. |
| **Canary** | A small slice of real traffic where the new provider's answer is acted on. |
| **Ramp** | Raising that slice in steps until it reaches all traffic. |
| **Rollback window** | Time after a surface reaches all traffic while the old provider keeps running as a safety net. |
| **Worst days register** | A list of the specific disasters this migration could cause, each with a first warning sign and a first hour response. |

---

## The method

```mermaid
flowchart LR
    A[1. Build the port<br/>and adapters] --> B[2. Parity matrix<br/>per surface]
    B --> C[3. Worst days<br/>register]
    C --> D[4. Gates with<br/>numbers written first]
    D --> E[5. Shadow:<br/>acts on nothing]
    E --> F[6. Canary and ramp<br/>per surface]
    F --> G[7. Rollback window,<br/>then old path off]
```

### 1. Build a vendor neutral flow first

If the old provider's name is in your tables, spans, alerts, routes and data objects, every swap
is a rewrite. Build the new flow once, with no provider name in it.

**The rule:** a provider's name may appear in exactly three places: its adapter, its config and
secrets, and its label mapping file. Nowhere else.

| Piece | Neutral version |
|---|---|
| **Submit and result** | A scan request in, a verdict out, in **your** labels and severity, plus provider id and a raw reference |
| **Labels** | Your policy taxonomy. One mapping file per provider translates its classes to yours |
| **Decisions from a provider console** | Your own action list. The adapter maps provider actions to it |
| **State** | One scan task record with a `provider` field |
| **Allow and block lists** | Yours, provider independent |
| **Telemetry and alerts** | Neutral names with a `provider` attribute |
| **Fetch rules** (CDN, allowlisted fetchers) | One list per provider |

**Keep it small.** Build the port when you have two real adapters (old wrapped, new), not a plugin
framework for vendors you don't have. Your model leads; never mirror one vendor's response shape.

**Wrap, don't rename.** Wrap the old provider in a thin adapter over its existing code. Don't
rename its tables or routes while it is live. Delete the adapter when it is off.

**Enforce it.** A test that fails the build when a provider name appears outside the three places.
Without a test, the name creeps back within a quarter.

### 2. Build the parity matrix

One row per surface. **Nothing moves until its row exists.**

| Column | Question |
|---|---|
| **What is sent** | Exactly which fields leave your system (content, ids, metadata, signed URLs)? |
| **Who waits** | Is it synchronous (a user waits) or asynchronous? |
| **What comes back** | Labels, scores, actions? |
| **What acts on it** | Which code reads the answer and does what? A verdict nothing reads is not enforcement. |
| **How "not passed" is decided today** | Rule names, thresholds, action ids? Often this lives in a vendor console, not your code. |
| **New provider coverage** | Same outcome per policy category, or a gap with an owner? |
| **Failure policy** | Fail open, fail closed, or hold, decided per surface, with a revisit date |
| **Data clearance** | Has security and legal cleared what this surface sends? |

**Judge parity by outcome per policy category, not by score.** Risk scores from two providers are
not comparable. "Did the same kind of content end up hidden?" is.

**Label every cell** with how you know it: read in code yourself, read by someone else, vendor
claim, not measured. A peer's "verified" is a claim until you open it.

### 3. Write the worst days register

Name the worst days this migration could cause, as stories in **your** system, not categories.

| Worst day (what users or the press see) | How it would happen in a migration | First warning sign | First hour response |
|---|---|---|---|
| **Graphic content reaches many users** | A timeout or error reads as "clean" | Error or timeout rate up; content with no verdict after N minutes | Flip the surface back; run the no verdict sweep |
| **Child safety failure** | Hash matching or the reporting path changes hands | Any gap in the child safety check on a surface | Stop the step; escalate to the accountable owner and legal |
| **Minors see mature content** | Label names change and a mature filter stops matching | Mature content appears in protected feeds | Roll back; check every maturity filter |
| **Moderator takedowns never arrive** | Decision callbacks fail, are unsigned, duplicated or late | Decisions received per day fall below baseline | Replay from the provider; fall back to polling |
| **Innocent users punished** | A wrong label mapping, or a default action firing on a score that means something else | Takedown and appeal rates rise after a ramp | Pause the ramp; restore wrongly removed content |
| **Users punished with no appeal** | Appeals tied to the old provider's decision ids | Appeal submissions fail | Restore the appeal path or reverse the actions |
| **Signed media links leak** | A signed URL (a bearer token) logged in a span, ticket or console | Any token bearing URL in telemetry or docs | Shorten token life; purge it |
| **User data reaches the wrong terms** | A surface sends before retention and training terms cover it | A surface sends before its parity row is cleared | Stop sending; request deletion |
| **Silent loss, found weeks later** | One path (a content type, a size limit, an error branch) not covered; enqueued marked as scanned | A surface with sends but no verdicts | Run the silent loss probe; re drive the missing set |
| **Provider outage at the worst time** | Weekend outage with weekday support | Status page incident; error spike | Flag the whole path back |

**Rules from the register:**
1. **No step without a one flip rollback.** The old path stays alive until the owner says it can go.
2. **No ramp without a named watcher** and a number that means stop.
3. **Every status update names** which worst days the step touches.

### 4. Write the gates, with numbers, before the data

| Gate | Passes when | Who signs |
|---|---|---|
| **Shadow to canary** | Matches or beats the old path on agreement with human review, and misses no more severe cases on a seeded hard set | The moderation policy owner, never the build team alone |
| **Canary to ramp** | Latency under a target written per surface (user waiting surfaces are tightest), measured at evening peaks; zero unscanned content; error rate not above the old path | The accountable owner |
| **Ramp to all traffic** | A clean period at the last step; a reconciliation sweep finds zero lost content | The accountable owner |
| **Old path off** | Rollback window done; no open severe disagreement; "enqueued is not scanned" check clean | The accountable owner, with leadership informed |

See the pass bars chapter for how to set the numbers and how much a sample can prove.

### 5. Shadow: acts on nothing, and prove it

- **Router per surface:** a flag picks the mode (off, shadow, primary) and the share of traffic.
- **Shadow writes only to the comparison store.** A test and a live count prove zero shadow
  attributed changes to content state, risk or user actions.
- **A small share is not enough for rare harms.** A sliver of traffic will not contain enough
  severe cases. Use a seeded hard set for severe categories, and raise the shadow share before
  the canary.
- **Blind review of disagreements:** a human labels the items where the two paths disagree, plus
  a sample where they agree, without seeing which provider said what.
- **Review time is a long pole.** Book the reviewers' hours before shadow starts.

### 6. Canary and ramp, per surface

- **One flag per surface,** one switch rolls it back.
- **A failure policy must exist** before a surface flag can turn on. Make the router refuse to
  route a surface with no written policy, and alert if it ever falls back quietly.
- **Clear the data per surface.** What the new provider receives, how long it keeps it, and
  whether it trains on it, before that surface sends anything.
- **Send only fields the new provider reads today.** Reusing the old payload builder is not a
  reason to send its fields. Data sent cannot be recalled by a revert.
- **Avoid freezes.** Anything at full traffic before a holiday freeze must already be stable.

### 7. Rollback window, then turn the old path off

- Keep the old provider running in shadow for a written window per surface.
- If a surface reaches full traffic late, its window shrinks. Below a written floor, it needs an
  explicit extension decision, not a silent slip.
- **Buy insurance early.** If one surface (often images or long video) is the long pole, price a
  short extension for that surface only, early, instead of a full extra term late.
- Delete the old adapter, its flags and its alerts when it is off.

---

## Public case study: replacing a critical code path with a shadow experiment

GitHub described replacing the code behind its pull request merge button (listed under Sources).
It is not a moderation system, but it is the cleanest public example of shadow parity testing.

| Part | What they describe |
|---|---|
| **Control and candidate** | The old path (control) and the new path (candidate) both ran; users always got the control's result |
| **Candidate failures contained** | Exceptions in the new path were caught and recorded, so it could not affect users |
| **Order randomized** | The two paths ran in random order, so one could not hide the other's bugs or slowness |
| **Mismatches recorded** | Every mismatch and every slow run went to a place the team reviewed daily |
| **Ramp** | Started on a small share of requests and grew as trust grew |
| **Speed counts as correctness** | Slow candidate runs were treated as seriously as wrong answers |
| **Exit** | Ran on all requests for a full day with no mismatch or slow case, then the old code was deleted |

**What carries over to scanning:**
- **Users get the old answer** until the new one has earned trust.
- **Slow is broken.** A scanner that is right but slow fails the user who waits.
- **Some mismatches are the old path's bugs.** Disagreement is a question for a human, not an
  automatic win for the old provider.
- **Their library only wraps reads.** A scan that triggers actions is a write. Shadow mode must
  strip every action, which is why step 5 asks for a test and a count.

---

## The components, as engineering work

```mermaid
flowchart TB
    C[Product code:<br/>uploads, comments, chat, profiles] --> S[Scan service<br/>the port]
    S --> R{Router<br/>flag per surface}
    R -->|primary| P1[Adapter A]
    R -->|shadow| P2[Adapter B]
    P1 --> V[Verdict in your labels]
    P2 --> CMP[Comparison store<br/>restricted]
    V --> ENF[Enforcement]
    V --> CMP
    WH[Callback entry<br/>one route per provider] -->|signature checked in adapter| V
```

| Component | Job | Design rule |
|---|---|---|
| **Scan service (port)** | The only thing product code calls | No provider name in its types or telemetry |
| **Router** | Picks provider and mode per surface | Refuses surfaces with no failure policy; logs unknown surface names |
| **Adapters** | Translate to and from each provider | Own the signature check, the label mapping and the field list |
| **Label mapping file** | Provider classes to your policy labels | Reviewed by the policy owner, versioned |
| **Comparison store** | Both verdicts per item, for the parity report | Restricted access, same rules as moderation data, retention set |
| **Callback entry** | Receives async decisions | Verify before parse; idempotent; reject stale |
| **Reconciliation sweep** | Finds content sent but never resolved | Runs before every ramp step and on a schedule |
| **No provider name test** | Keeps the flow neutral | Fails the build |

---

## Obstacles and how to handle them

| Obstacle | Why it is hard | Handle it by |
|---|---|---|
| **The old rules live in a console** | Nobody exported them; names matter to code | Export every rule into the parity matrix; check which code depends on rule names |
| **Scores are not comparable** | Each provider calibrates differently | Compare outcomes per policy category against human labels |
| **Rare harms don't show in a small shadow** | Severe content is rare | Seeded hard set; raise shadow share before canary |
| **Shadow that quietly acts** | Shared write paths | Strip actions in the router; test and count shadow writes |
| **Agreement with the old path looks like quality** | The old path has its own blind spots | Judge against human labels, not against the old provider |
| **Vendor claims about speed and coverage** | Not measured on your content | Label them as claims; measure in shadow from your side |
| **New provider lacks a label you rely on** | Taxonomies differ | The policy owner decides per gap; the hard set tests each one |
| **Our own side fails** | Retry logic, pods, timeouts in your code | Fix your own failure paths before the new provider runs on them |
| **Review capacity** | Few moderators, many disagreements | Book hours early; pre sort with a model; keep reviewing through the ramp |
| **Freezes and contract dates** | Calendar is fixed | Plan backward from the end date with the freeze inside the rollback window |

---

## Sources (public)

- GitHub, *Move Fast and Fix Things* (2015), replacing the merge path with a shadow experiment:
  https://blog.github.com/engineering/engineering-principles/move-fast/
- GitHub, *Scientist* library (control and candidate, mismatches published, reads only):
  https://github.com/github/scientist
- Alistair Cockburn, *The Hexagonal (Ports and Adapters) Architecture*:
  https://alistair.cockburn.us/hexagonal-architecture/
- Martin Fowler, *Strangler Fig* (replace a legacy system piece by piece):
  https://martinfowler.com/bliki/StranglerFigApplication.html

---

## Verify

Before calling a scanner migration step done:

1. **Neutral flow:** a build test fails if a provider name appears outside its adapter, config or mapping file.
2. **Parity row exists** for every surface that moved, with every cell labeled by how it is known.
3. **Gates written first:** each gate's numbers and signer are dated before the data they judge.
4. **Shadow acts on nothing:** a test and a live count show zero shadow attributed writes.
5. **Failure policy per surface** is written, with an owner and a revisit date, before its flag turns on.
6. **Data cleared per surface:** the field list sent to the new provider matches what it reads today.
7. **Reconciliation sweep** finds zero lost content before each ramp step.
8. **Worst days named** in every status update for the step.
9. **One flip rollback** tested for every surface at full traffic.
10. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the plan or write the gap down plainly.
