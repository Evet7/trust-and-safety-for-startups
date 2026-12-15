---
name: safety-incident-runbook
description: Handbook for running a trust and safety incident from the engineering side. Covers what makes something a safety incident, declaring it and naming roles, containment before root cause (kill switches, hold uploads, limit reach), evidence preservation, legal and reporting duties, user and staff wellbeing, communication, recovery and a blameless review. Use when harmful content is spreading, moderation goes quiet, a coordinated abuse wave hits, or a safety system makes many wrong decisions at once.
---

# Safety incident runbook

**Why this exists:** a safety incident is different from an outage. The servers may be healthy
while harmful content spreads, or moderation may be "up" while silently clearing everything. The
cost is measured in harm to people, not minutes of downtime, and some steps carry legal duties.
Decide the shape now, so nobody invents it during the incident.

**How to use it:**
- **Before any incident:** steps 1, 2 and the components list.
- **During:** steps 3 to 7, in order.
- **After:** step 8, then run `## Verify`.

**Not legal advice.** Steps that touch evidence, reporting to authorities or user notices go to
your lawyer and safety lead.

## Words used here

| Term | Meaning |
|---|---|
| **Safety incident** | An event where users are being harmed, or safety controls stopped working, at a scale that needs coordination. |
| **Incident lead** | The one person who runs the response and makes the calls. Not necessarily the most senior. |
| **Containment** | Steps that stop the harm growing, before you know the cause. |
| **Kill switch** | A pre built control that turns a feature, surface or path off fast, without a deploy. |
| **Evidence hold** | Keeping data needed for legal duties or investigation, under restricted access. |

## The method

### 1. Agree what counts as a safety incident

| Type | Example signal |
|---|---|
| **Spread** | One piece of severe content, or many copies, reaching users fast |
| **Silent failure** | Scan coverage drops, a queue stops draining, results stop arriving |
| **Wrong decisions at scale** | A rule or model change removes or clears far more than normal |
| **Coordinated abuse** | A raid, spam or grooming pattern across many accounts |
| **Exposure** | Private content or reports visible to the wrong people |

Any engineer can declare one. Declaring and standing down is cheaper than waiting.

### 2. Name the roles before you need them

| Role | Does |
|---|---|
| **Incident lead** | Owns decisions, priorities and the timeline |
| **Ops lead** | Runs the technical work: containment, fixes, queries |
| **Safety and policy lead** | Decides what content is in scope and what action is right |
| **Comms lead** | Updates staff, and users or press if needed |
| **Legal contact** | Reporting duties, evidence, notices |

One person can hold two roles in a small team, but write down who holds which.

### 3. Contain first

Use what was built in advance:

- **Kill switch** on the affected feature or surface.
- **Hold new uploads** of the affected type until scanned (see `hold-or-expose`).
- **Limit reach:** remove from recommendations, search and trending.
- **Hash and block** known copies so re uploads are stopped.
- **Pause** an automated rule or model that is making wrong decisions at scale, and fall back.

Containment can be rough. You can refine it after the harm stops growing.

### 4. Preserve evidence, safely

- **Keep** what legal duties or investigation need, in a restricted store with an access log.
- **Never** paste harmful media or user data into chat, tickets or the incident doc. Use ids.
- **Record** what you deleted and when, so later reports are accurate.

### 5. Check legal and reporting duties early

- **Mandatory reports** to authorities can have short deadlines (for example, child sexual abuse
  material reporting duties for US providers under 18 U.S.C. 2258A).
- **Statements of reasons** may still be owed to affected users for actions taken in bulk.
- **Regulator notification** may apply depending on your jurisdiction and size.

The legal contact owns this list. Engineering supplies counts and timelines from the logs.

### 6. Protect people

- **Users:** prioritise minors and people being targeted. Offer reporting and blocking paths.
- **Staff:** limit exposure to harmful media, rotate reviewers, use blurred previews, and check in
  after.

### 7. Communicate on a rhythm

- **Internal updates** at a fixed interval: what we know, what we did, what's next.
- **One live incident doc** with the timeline, decisions and owners.
- **External** statements only through the comms lead.

### 8. Recover and review

1. **Undo containment** in steps, watching the metrics, once the cause is fixed.
2. **Reverse wrong decisions** and notify affected users where required.
3. **Blameless review** within a set number of days: timeline, what helped, what slowed us,
   and action items with owners.
4. **Add the missing control** (alert, kill switch, test) so the same incident is caught earlier.

## Case study

The Google SRE book's chapter on managing incidents describes an unmanaged incident (everyone
fixing at once, no one in charge, no shared state) and then the same kind of event run with clear
roles, a live incident document and explicit handoffs. Those practices apply directly to safety
incidents; this chapter adds containment of harm, evidence and legal duties, and staff wellbeing.

## The components, as engineering work

- **Kill switches** per surface and per automated rule, usable without a deploy, tested.
- **Upload hold** switch per content type.
- **Reach controls** to pull content from recommendations and search in bulk.
- **Hash block list** that new uploads are checked against.
- **Restricted evidence store** with an access log and retention rules.
- **Incident doc template** with roles, timeline, decisions and the legal checklist.
- **Paging path** for safety incidents, separate from general infrastructure if needed.
- **Review template** with action items tracked to closure.

## Obstacles and how to handle them

| Obstacle | Handling |
|---|---|
| **No kill switch exists** | Containment becomes a deploy under pressure. Build switches before you need them. |
| **Unsure if it's an incident** | Declare it. Standing down costs minutes. |
| **Everyone wants to see the content** | Only the safety lead and reviewers who must. Others work from ids and counts. |
| **Legal and speed pull different ways** | Containment does not wait for legal; deletion of evidence does. |
| **Review turns into blame** | Focus on the system and the missing control, not on who pushed what. |

## Sources (public)

- **Google SRE book, Chapter 14: Managing Incidents** (roles, live document, handoffs):
  https://sre.google/sre-book/incident-response/
- **Google SRE workbook, Chapter 9: Incident Response**:
  https://sre.google/workbook/incident-response/
- **18 U.S.C. 2258A** (US provider reporting duty for child sexual abuse material):
  https://www.law.cornell.edu/uscode/text/18/2258A

---

## Verify

Before calling incident readiness done:

1. **Incident types** and who can declare are written down.
2. **Roles** are named, with backups.
3. **Kill switches,** upload holds and reach controls exist and were tested.
4. **Evidence store** is restricted, logged and has retention rules.
5. **Legal checklist** lists reporting duties and deadlines, owned by a named contact.
6. **Reviewer wellbeing** steps are in the runbook, not left to the moment.
7. **The last incident** has a blameless review with closed action items.
8. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the setup or write the gap down plainly.
