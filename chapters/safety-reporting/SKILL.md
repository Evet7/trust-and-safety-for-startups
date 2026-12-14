---
name: safety-reporting
description: Handbook for reporting trust and safety work to people who are not engineers (a planning meeting, leadership, the whole company) and to regulators, without leaking case details. Covers a regular digest built from evidence, a room version and an engineer backup, translating engineer wording into user outcomes, one comparison number per section, private by default rules, labeling how each claim is known, a single headline metric, components, obstacles and a Verify list. Use when writing a weekly or biweekly safety update, a leadership summary, a transparency report draft, or when safety work feels invisible to the rest of the company.
---

# Safety reporting for non engineers

**Why this exists:** safety work is invisible when it works. The best week is the one where
nothing happened, and nobody hears about it. Other teams show up to planning with a roadmap;
safety shows up with memory. A regular digest makes safety a peer workstream: what changed for
users, what is being built, what needs a decision. It also has to protect the people involved,
because safety evidence is full of sensitive detail.

**How to use it:**
- **Each cycle:** run steps 1 to 6.
- **Writing:** use the translate table in step 4.
- **Before sending:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **Digest** | A short, regular update built from evidence gathered since the last one. |
| **Room version** | What the wide audience reads. Plain words, outcomes, one number per section. |
| **Backup file** | The engineer detail behind the room version: links, counts, sample sizes. |
| **Private by default** | Detail from private channels is read for outcomes only; the detail itself stays out. |
| **Headline metric** | One number leadership can track over time to answer "are users safer?" |
| **Evidence label** | How a claim is known: measured, read in code, someone said so, or suspected. |

---

## The method

### 1. Fix the window and the meeting

- **Window = since the last update,** read from the calendar, never assumed.
- **No meeting, no digest.** If the meeting moved or was cancelled, say so in one line and stop.

### 2. Sweep the evidence, everywhere decisions happen

| Source | What to take |
|---|---|
| **Code changes** by the safety people | What shipped or is in review, by path |
| **The safety channel** | Decisions, launches, incidents at outcome level |
| **Private team chats** | Outcomes only: shipped, decided, blocked |
| **The tracker** (initiatives, projects) | Status, dates, owners |
| **Pipeline metrics** | Scan volume, coverage, backlog age, each with a baseline |

**A lot of safety decisions never reach the public channel.** A digest that reads only the
channel misses half the week. Read the private ones, but for outcomes only (step 5).

### 3. Write two outputs

| | Room version | Backup file |
|---|---|---|
| **Reader** | Product, design, ops, leadership | Engineers, the safety team |
| **Language** | Plain sentences, user outcomes | Terse, with links and ids |
| **Numbers** | One per section, as a comparison | Raw counts, sample sizes, sources |
| **Length** | Fits on one screen | As long as needed |
| **Private items** | Never | In a separate "for the owner only" section |

**Room version shape:**

```
Trust and Safety (date)
One sentence: the biggest change for users this cycle

Shipped        what users or moderators get now, owner first name
In progress    what is being built, when it should land, owner
Decisions      the question in plain words, who decides (?)
Heads up       outcome level risk, one line, no case details
```

### 4. Translate, do not abbreviate

| Engineer wording | Room wording |
|---|---|
| Scanning enabled on `<surface>`, n of N scanned | Content on `<surface>` is now checked for safety. Before this, none was. |
| Review backlog age down from `<x>` to `<y>` | Reports now reach a moderator faster than before. |
| Vendor contract window closes on `<date>` | Our safety vendor deal has a deadline and we need a decision. |
| Feature behind a kill switch pending a fix | `<feature>` is paused while we fix a problem. |
| Shadow batch partly done | We are testing a new safety check on real content. About halfway through. |

**Rules:**
- **Lead with the user or moderator.** What they get, not what we built.
- **Name the job, not the tool.** "Safety vendor", not a brand. "Checked for safety", not a model name.
- **No jargon.** No PR, ticket ids, flags, pipelines, backfills, webhooks or table names.
- **One number per section, as a comparison:** "up from none", "about half", "halfway through".
- **Decisions name who decides** and are questions this room can actually answer.

### 5. Private by default

Never in the room version, and never in the shareable part of the backup:

| Never include | Instead |
|---|---|
| Child safety report details (counts, contents, reporters) | "Moderator tools for the most serious reports improved" |
| Legal holds, regulator cases, legal escalations | "A legal question is with counsel" |
| Names, handles or ids of users in a case | Nothing |
| Vendor contract terms or prices | "A vendor decision is due" |
| Open coverage gaps or detection specifics | "We are closing a scanning gap" at most |
| Personal remarks from private chats | Nothing |

Put sensitive items in a **for the owner only** section with a link to the source, so the owner
decides what to raise and how.

### 6. Label how each claim is known

| Label | Meaning |
|---|---|
| **Measured** | A number with a source and a time window |
| **Read** | Seen in code, a merged change or a tracker, with a link |
| **Said** | Someone stated it; not checked |
| **Missing** | Could not reach the source; write `<<METRIC: what to look up>>` |

**Never claim a number you did not read.** A made up number in front of the company is worse than
a visible gap. Every shipped item traces to a link from the sweep.

### 7. Pick one headline metric over time

A digest of activity answers "is the team busy?". Leadership needs "are users safer?". Pick one
number you can measure the same way every cycle, show it with its trend and its definition, and
explain why it moves. See the public case study below.

---

## Public case study: one headline number for the whole company

YouTube published how it measures its Violative View Rate (listed under Sources).

| Part | What they describe |
|---|---|
| **What it measures** | The share of views that land on content breaking their rules |
| **How** | A sample of videos goes to human reviewers who decide whether each one violates policy |
| **Why sampling** | It catches violating content the automated systems missed |
| **Why not only speed** | Takedown speed alone doesn't show how much harm viewers actually met |
| **Status** | Described as the primary metric for their responsibility work, tracked for years and published regularly |
| **Honesty about movement** | They say it fluctuates, and can rise for a while after a policy change |

**What carries over:**
- **Measure exposure, not activity.** "Removed N items" grows when harm grows. A view based rate
  shrinks when users are safer.
- **Human sampled, not model reported.** A model can't count what it misses.
- **Explain the wiggles before they happen,** so a rise after a policy change isn't read as failure.

---

## Legal anchor (EU example)

The EU Digital Services Act requires intermediary services to publish transparency reports at
least once a year, covering orders, notices, own initiative moderation, complaints and the use of
automated tools including accuracy indicators (Article 15, with an exemption for micro and small
enterprises unless designated as very large). A digest that already logs these items makes the
yearly report a roll up, not a scramble. Check with your lawyer which rules apply to you.

---

## The components, as engineering work

| Component | Build notes |
|---|---|
| **Collector script** | Deterministic sweep of code changes by the safety people, with a path based verdict (safety path or not) |
| **Channel and tracker reads** | Read only; outcomes extracted, detail left behind |
| **Metric reads** | Each number with source, window and baseline, or a `<<METRIC>>` gap |
| **Room template** | The shape in step 3, with the translate table |
| **Backup file** | Engineer detail plus a "for the owner only" section |
| **Private term check** | Blocks case ids, user handles, legal and child safety terms from the room version |
| **Send step** | A human sends. The tool never posts. |

---

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it by |
|---|---|---|
| **Jargon leaks in** | Writers think in their own words | The translate table; read it aloud as a non engineer |
| **Activity instead of outcomes** | Easier to count PRs | One user outcome sentence at the top |
| **Numbers with no baseline** | Easy to paste | Every number is a comparison |
| **Private detail slips** | It was the interesting part | Private term check; "owner only" section |
| **Decisions happen in private chats** | Small teams talk in DMs | Sweep them for outcomes, not detail |
| **Made up or stale numbers** | Tool unreachable | `<<METRIC>>` placeholder, listed in the handoff |
| **Off weeks** | Meeting cadence changes | Check the calendar first, stop if no meeting |

---

## Sources (public)

- YouTube, *Building greater transparency and accountability with the Violative View Rate* (2021):
  https://blog.youtube/inside-youtube/building-greater-transparency-and-accountability/
- Digital Services Act, Article 15 (transparency reporting obligations):
  https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-15/

---

## Verify

Before sending a safety update:

1. **Window** read from the calendar, and the meeting confirmed.
2. **Every shipped item** traces to a link from the sweep.
3. **Every number** is a comparison with a source and window, or a visible `<<METRIC>>` gap.
4. **No jargon** in the room version: no ids, tool names, flags or table names.
5. **Private check passed:** no child safety detail, legal case, user identity, contract term or open gap.
6. **Decisions** name who decides.
7. **A human sends it.** Nothing was posted by a tool.
8. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the update or write the gap down plainly.
