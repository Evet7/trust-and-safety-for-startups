---
name: severity-levels
description: Handbook for adding severity levels to a harm taxonomy for text moderation, so a label can say "matches the policy but not actionable" apart from "remove now". Covers labels that describe vs a policy that decides, a 0 to 3 level scale, per harm level tables, which harms never get levels, mapping levels to actions, comparing with a provider's scale, calibration with moderators, model cost, components, obstacles and a Verify list. Use when flat moderation labels flag too much, when designing or changing a harm taxonomy, when training or prompting a text classifier, or when moderators say "technically it matches, but it is not actionable".
---

# Severity levels for text moderation

**Why this exists:** a flat label (hate: yes or no) can't tell "mentions a group" from "calls for
violence against a group". In gaming and other casual text, mild matches are everywhere: trash
talk scores as bullying, gameplay scores as violence. If every match is a violation, you either
flag a huge share of harmless text, or you raise the bar until real threats slip through.
Severity levels fix that. A level is a score **on** a label, not a new label.

**How to use it:**
- **Designing the taxonomy:** steps 1 to 4.
- **Wiring it to actions:** step 5.
- **Calibrating:** step 6, with the policy calibration chapter.
- **Closing out:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **Harm taxonomy** | The list of harm labels you use: hate, violence, bullying, sexual, personal info, scam, and so on. |
| **Label** | Describes what the text contains. It does not decide the outcome. |
| **Policy** | Decides the outcome (pass or fail, and what action) from the labels and their levels. |
| **Severity level** | How serious a label's match is, on an ordered scale. |
| **Actionable** | Serious enough that the content should be hidden or removed. |
| **Ordinal classification** | Predicting ordered classes (0 < 1 < 2 < 3), not just yes or no. |
| **Binary label** | A label with no levels: it applies or it does not. |

---

## The method

### 1. Split describing from deciding

- **Labels describe the text.** "This contains a threat at a named person."
- **The policy decides.** "A threat at a named person fails on this surface."

Keeping them apart lets you change the policy (for a new surface, a new audience, a new law)
without relabeling every dataset. Freeze the label list and version it. Change it only with a row
by row review by the policy owner.

### 2. Use one scale for every leveled label

| Level | Meaning | Verdict | Action |
|---|---|---|---|
| **0** | Label does not apply | Pass | None |
| **1** | Matches the policy, not actionable alone | Pass, with the label recorded | Count it; no takedown |
| **2** | Actionable | Fail | Hide or remove |
| **3** | Severe | Fail | Remove now, and route to human review or escalation |

**Fail only at 2 or 3.** Level 1 behaves like a sensitive tag: it feeds metrics and user risk,
not enforcement.

### 3. Write a level table per harm

Keep examples invented and generic. Never paste real user text.

| Harm | 1 (not actionable) | 2 (actionable) | 3 (severe) |
|---|---|---|---|
| **Hate** | Mentions a group with no attack; informational or reclaimed use your policy allows | Degrading stereotypes or jokes about a group | Slurs used to attack, calls to harm a group, support for violent extremism |
| **Violence (real world)** | Joking or vague threat, no target or no means | A threat at a person or place, no plan | A specific threat: a target plus a means, time or place |
| **Bullying** | A mild jab at a named person | Insults about looks or identity, harassment of a named person | Slurs or encouragement of self harm aimed at a named person |
| **Sexual** | Mild innuendo | Sexual intent or explicit description | Solicitation or explicit acts |
| **Personal info** | A vague claim ("I know where you are"), a city | Partial real details (street, school, real name plus town) | A full address, phone number, email or network address |
| **Scam** | "Too good to be true" talk with no ask | An offer with a contact path | Asks for logins or payment details |
| **Cyber attack** | Talks about attacks in general | Offers or brags about attacking someone | Names a target, sells a tool, or describes sending emergency services to someone |

**One text can hit several labels.** A message that claims to know where someone lives and
threatens to show up is personal info **and** violence. Score each label on its own; the policy
takes the most severe.

### 4. Decide which labels never get levels

| Label kind | Why no levels | Handling |
|---|---|---|
| **Anything involving a minor and sexual content** | No mild version exists | Binary, always routed to your highest severity path and legal process |
| **Self harm** | The user may need help, not removal | Show support resources; route clear intent (a method or a time) to human review |
| **Sensitive tags** (profanity, gambling talk, self promotion) | Not harms on their own | Binary tags that feed filters and context, not takedowns |

### 5. Map levels to actions per surface

The policy turns (label, level, surface, audience) into an action. A starting shape:

| Level | Public surface, adult audience | Surface minors can reach |
|---|---|---|
| **1** | Record only | Record; consider hiding from minors |
| **2** | Hide or remove; user notified with the policy name | Same, plus stricter defaults |
| **3** | Remove now; human review; escalate per legal duty | Same |

**Split by reversibility.** Reversible actions (hide, mark risky) can run on level 2. Irreversible
actions (delete, ban) need level 3 or human review. See the pass bars chapter.

**If a provider has its own scale,** map to it where it exists so you can compare against its
output class by class. Keep your own labels on top for what the provider can't see. Record which
group each label belongs to.

### 6. Calibrate with moderators

1. **Invent a small set of edge texts,** a few per label, near the 1 vs 2 and 2 vs 3 lines.
2. **The moderation owner labels them** with levels, blind.
3. **Disagreements become new rows** in the level tables (see the policy calibration chapter).
4. **Context decides close calls.** The same words in a public post title and in a private message
   to a stranger can land on different levels. Write the context signal into the table.

---

## Public case study: severity as a subcategory

OpenAI's public moderation guide (listed under Sources) describes a taxonomy where several parent
categories have narrower, more serious subcategories.

| Parent | Narrower subcategory | What the subcategory adds |
|---|---|---|
| **Harassment** | Harassment that threatens | A threat of violence or serious harm |
| **Hate** | Hate that threatens | Violence or serious harm toward the targeted group |
| **Violence** | Graphic violence | Graphic detail |
| **Self harm** | Intent; instructions | The speaker's own intent; how to carry it out |
| **Sexual** | Involving minors | A person under 18 |

**What carries over:**
- **Severity can live inside a label** without inventing new harm types.
- **"About it" vs "intends it" vs "how to do it"** is a useful axis for self harm and violence.
- **Some sub categories are never mild** (sexual content involving minors), matching step 4.

**What differs:** a subcategory is a separate yes or no, not an ordered level, so it can't express
the "matches but not actionable" level 1. That middle level is what cuts false flags on casual
text.

---

## The components, as engineering work

```mermaid
flowchart LR
    T[Text] --> M[Model or provider<br/>label + level per harm]
    M --> MAP[Mapping file<br/>provider scale to yours]
    MAP --> POL[Policy engine<br/>label, level, surface, audience]
    POL -->|0 or 1| PASS[Pass, record level 1]
    POL -->|2| HIDE[Hide or remove]
    POL -->|3| ESC[Remove + human review]
```

| Component | Build notes |
|---|---|
| **Label schema** | Frozen list, each label marked leveled or binary, versioned |
| **Level tables** | Live with the policy text; the model prompt or config reads the same version |
| **Model output** | One level per label (ordinal), not one yes or no |
| **Mapping file** | Provider classes and levels to yours; reviewed by the policy owner |
| **Policy engine** | Pure function of label, level, surface, audience; versioned with the policy |
| **Metrics** | Counts per label and level per surface, including level 1 |

**Model cost of adding levels:**

| Change | Size |
|---|---|
| Teacher prompt | Add the level tables; output a level per label |
| Student model | Per label output becomes 0 to 3 instead of yes or no |
| Evaluation set | Every failing row needs a level from a human |
| Training data | Relabel with levels (one teacher run) |

---

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it by |
|---|---|---|
| **Level 1 is everywhere** | Casual and game text is full of mild matches | Good: that is why levels exist; never enforce on level 1 alone |
| **"Level 3 or nothing" in practice** | Teams start strict to avoid false flags | Add the level 2 middle with reversible actions |
| **Labels drift into policy** | Easier to add a label than change the policy | Freeze labels; change the policy instead |
| **Two scales** | Provider and your own levels differ | One mapping file; compare per class |
| **Moderators disagree on 1 vs 2** | The line is a judgment call | Calibration rounds; write each disagreement as a table row |
| **Obfuscated text** (lookalike characters, spacing, number swaps) | Evasion | Normalize text before the model; test obfuscated forms in the evaluation set; keep the specifics private |
| **Levels on minor related labels** | Seems consistent | Don't. Binary, highest severity path |

---

## Sources (public)

- OpenAI, *Moderation* guide (parent categories with narrower subcategories such as threatening,
  graphic, intent and instructions): https://developers.openai.com/api/docs/guides/moderation

---

## Verify

Before calling a severity taxonomy done:

1. **Labels and policy are separate:** labels describe, the policy decides, both versioned.
2. **Every leveled label** has a 1, 2 and 3 row with invented examples.
3. **Binary labels named:** minor related labels have no levels and route to the highest severity path.
4. **Fail only at 2 or 3**, and level 1 is recorded, not enforced.
5. **Actions split by reversibility,** per surface and audience.
6. **Calibration done:** the moderation owner labeled an edge set blind, and disagreements became rows.
7. **Mapping file** exists for every provider whose output you compare against.
8. **No real user text** in any table, prompt or example.
9. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the taxonomy or write the gap down plainly.
