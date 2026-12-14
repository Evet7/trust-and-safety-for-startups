---
name: scan-coverage-audit
description: Handbook for finding where user content silently skips moderation. Builds a coverage matrix (content type by visibility state), traces the flows that change scan state, checks the five obligations of every content surface, and runs one silent loss probe at a time against a written signal catalog. Covers the known fail open shapes, ranking gaps by reach, components, obstacles and a Verify list. Use when a team audits scanning coverage, investigates "why was this never scanned", plans a periodic safety health check, or asks "what content do we not look at".
---

# Scan coverage audit

**Why this exists:** the worst moderation failures look like nothing happening. Content that was
never scanned raises no flag, no report and no error. A scan that timed out looks clean. A report
that was dropped after the user saw "thanks" leaves no trace. These gaps are usually found by
hand, late, after they have piled up for weeks. This chapter is the method for finding them on
purpose, while they are small.

**How to use it:**
- **First audit:** steps 1 to 4. Build the matrix and the gap list.
- **Ongoing:** step 5, one signal per run.
- **Closing out:** run `## Verify`.

**Keep the results private.** A coverage gap list tells an abuser where to post. Store it with the
same access controls as moderation data, and never put open gaps in a shared doc or a public repo.

## Words used here

| Term | Meaning |
|---|---|
| **Coverage** | Whether a piece of content is checked at all, before or soon after others can see it. |
| **Silent loss** | Content that should have been scanned, reported or enforced, and quietly was not. |
| **Visibility state** | Who can see the content: public, link only, session or group, private, temporary, backup. |
| **Enqueued** | Sent to be scanned. Not the same as scanned. |
| **Terminal state** | The final result of a scan: a verdict, or a failure that something will retry. |
| **Fail open** | When the scan breaks, the content passes. |
| **Exposure** | How many people can reach the content, and how. |

---

## The method

```mermaid
flowchart LR
    A[1. Coverage matrix<br/>type x visibility] --> B[2. Flows that<br/>change scan state]
    B --> C[3. Five obligations<br/>per surface]
    C --> D[4. Rank gaps<br/>by reach]
    D --> E[5. Silent loss probes<br/>one per run]
```

### 1. Build the coverage matrix from code

One row per content type, one column per visibility state. Read the code, not the docs: what
people say is scanned is often stricter than what the code does.

| Content type | Public | Link only | Group or session | Temporary | Backup | Private |
|---|---|---|---|---|---|---|
| Video | | | | | | |
| Image or screenshot | | | | | | |
| Audio or voice | | | | | | |
| Thumbnail or cover | | | | | | |
| Title and description | | | | | | |
| Overlay text, captions | | | | | | |

Fill each cell with one of:

| Mark | Meaning |
|---|---|
| **Scanned at entry** | Checked when it becomes visible |
| **Later or partial** | Checked only on some event (a share, a report), or only some of it |
| **Never** | No scanner reads it |
| **Owner only** | Nobody else can see it; scanned when it becomes visible |

Then add every other user content surface as its own row: comments, chat (first message and
later ones), chat images, usernames, bios, avatars, banners, group names, tags, reviews, report
evidence. **Every visibility state gets a row or column, including the ones nobody built a
scanner for.** Write the code location next to each cell so the next audit can re check it.

### 2. Trace the flows that change scan state

Coverage at upload is half the story. Content changes after upload.

| Flow | Question |
|---|---|
| **Visibility goes up** (private to public, link only to shared) | Is it scanned at the new exposure, at full rate? |
| **Media replaced or edited** | Is the new media scanned? |
| **Text edited** | Is the edit scanned, and can the verdict actually block it? |
| **Content restored** (undelete, appeal, admin restore) | Is it re scanned, or does it come back on its old verdict? |
| **Imported or synced content** | Does it take the same path as uploads? |
| **Scanner timeout or error** | Is it retried, held, or passed? |
| **Backfills and sweeps** | Do they exist, and do they cover today's content or only an old range? |

### 3. Check the five obligations of every content surface

| Obligation | Check |
|---|---|
| **Created, then scanned** | The create path calls the scanner and acts on the answer |
| **Edited, then scanned again** | Every edit path re scans |
| **Deleted by the author** | The author can remove it |
| **Reported by others** | Users can report it, and the report reaches a human or a model |
| **Removed by moderation** | A moderator or a decision callback can take it down |

And the traps that hide coverage gaps:

| Trap | What it looks like |
|---|---|
| **Enqueued is not scanned** | A status set at submit time ("submitted") is read later as "scanned". A downstream failure becomes permanent and invisible. Name where the terminal state is set and what re drives it. |
| **A verdict nothing reads** | The result is stored, but no code acts on it. Recorded is not enforced. |
| **A verdict that can't block** | The scan runs, but the code only fails on rule names or ids that no longer exist, so it always passes. |
| **Fail open by default** | A bare catch or a timeout around the scan returns "clean". Failing open can be the right call, but it must be a written choice. |
| **Allowlists and skips** | Trusted accounts, assumed safe inputs, exempt categories. Their scope is usually wider than their name. |
| **Privacy as an opt out** | A privacy filter on the read query that the scan job also uses. Hiding content from a feed must never hide it from the scanner. |
| **Acknowledge then drop** | The user gets "thanks" before a queue processes the report, and the queue drops it quietly. |
| **Caches and restores** | A block that lands after a cache fills leaves content servable until it expires. |
| **One field, two meanings** | A "risk" field set both by category at upload and by a scan verdict, so gates read the wrong one. |

### 4. Rank the gaps by reach

A gap list in code order is not a plan. Add exposure to each "never" and "later or partial" cell:
views, shares, or how it can be reached (feed, link, search, embed). Rank by reach, then by
audience (surfaces minors can reach first).

**Rules:**
- **"Not scanned" is never "by design"** unless the policy owner wrote that decision down, with
  the reason (often cost) and a revisit date.
- **A lighter scan needs an upgrade event.** If some content gets a lighter check, name the
  event (shared widely, made public) that triggers a full rescan.
- **Facts not blame.** Most gaps are capacity, or were unknown until the audit. Write them as
  "who decides" questions, not as accusations.

### 5. Run silent loss probes, one per run

Keep a catalog of signals. Each run picks **one**, measures it, decides if it is real loss or a
measurement artifact, and writes the finding down. Then stops.

| Signal (generic) | Detects |
|---|---|
| **Scan with no verdict** | A scan call that recorded no result |
| **Verdict rate collapse** | The block or flag rate falls toward zero (a broken rule name, a dead integration) |
| **Started, never finished** | Scans that began and never reached a terminal state |
| **Swallowed exceptions** | Errors caught on moderation paths with no retry |
| **Callbacks received, results not stored** | Async results that arrived and were lost before being written |
| **Dead lettered messages** | Queue messages that exhausted retries; each one is silent loss |
| **Report drops** | Reports accepted by the API and never processed |
| **Sends with no verdicts per surface** | A surface that sends to a scanner but never gets answers back |

**Rules for probes:**
- **Unbaselined is fine.** "I measured this, here is the number" is a complete first finding.
  Never invent a threshold to compare against.
- **Prove it is real.** Many first readings are artifacts: a short circuit that skips the verdict
  on purpose, sampled error data, a field that means something else. Check the code path before
  calling it loss.
- **Cap the tickets.** A sweep that files freely buries the backlog. Stop filing when a small
  number of its own tickets are open. Dedupe by signal id, including closed tickets (a closed one
  coming back is a regression).
- **Read only.** A probe never changes enforcement. Fixes go through normal review.

---

## Case study

Case study: to add. No public write up of a platform's own scan coverage audit was found that
could be checked. The Ofcom risk assessment guidance (under Sources) is the closest public frame:
it asks services to assess risk per functionality and user base, decide and record measures, and
review on a schedule, which is the same loop as steps 1 to 5.

---

## The components, as engineering work

```mermaid
flowchart LR
    CODE[Code trace] --> M[Coverage matrix<br/>with code locations]
    FLOW[Flow trace] --> M
    M --> G[Gap list<br/>ranked by reach]
    REACH[Views and reach<br/>per cell] --> G
    CAT[Signal catalog] --> P[One probe per run]
    P --> F[Finding:<br/>real or artifact]
    F --> T[Ticket, capped<br/>and deduped]
    G --> T
```

| Component | Build notes |
|---|---|
| **Coverage matrix** | Lives next to the code or in the safety team's restricted space; every cell cites a code location |
| **Terminal state per scan** | One record per scan: sent, verdict or failed, with timestamps; "pending" is a real value |
| **Reconciliation sweep** | Finds items sent but not resolved past a time limit, and re drives them |
| **Reach per cell** | Views or shares joined to the matrix, aggregated, no user data |
| **Signal catalog** | Stable ids, the query for each, last measured value |
| **Probe runner** | Picks one signal, read only, files or updates one ticket |
| **Ticket cap and dedupe** | Count open tickets from the probe; stop at the cap |

---

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it by |
|---|---|---|
| **Docs say it is scanned** | Docs describe intent | Trace the code; write the code location in the cell |
| **Sampled telemetry** | Error events are often sampled more than success events | Treat raw error counts as a floor; correct for sampling or count from your own store |
| **Failures hide in several fields** | Your client errors, the provider's errors, and plain exceptions land in different places | List every failure field before counting |
| **Gaps exist for cost** | Scanning everything costs money | Make it a written decision with reach next to cost |
| **The list itself is sensitive** | It is a map for abusers | Restricted storage; no open gaps in shared docs |
| **Ticket flood** | Every probe finds something | Cap, dedupe, one signal per run |
| **Fixing in the probe** | It is tempting | Probes are read only; fixes go through review |

---

## Sources (public)

- Ofcom, *Quick guide to online safety risk assessments* (assess risk, decide and record measures,
  review and update): https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/quick-guide-to-online-safety-risk-assessments/

---

## Verify

Before calling a coverage audit done:

1. **Every visibility state** has a column, and every user content surface has a row, including ones with no scanner.
2. **Every cell cites a code location**, read from the deployed version, not a doc.
3. **Flows traced:** visibility up, media replace, edit, restore, import, timeout, backfill each have an answer.
4. **Five obligations** checked for every surface.
5. **Gaps ranked by reach**, and every "not scanned" has either an owner's written decision or an open question with a named decider.
6. **Terminal state:** no path marks content scanned at submit time without a sweep that re drives failures.
7. **Probes are read only** and the ticket cap is in place.
8. **Gap list stored privately**, with no open gaps in any shared doc.
9. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the audit or write the gap down plainly.
