---
name: policy-calibration
description: Handbook for turning written content policies into rules that people and models apply the same way, with context (in game vs real world, competitive banter vs targeted hate). Covers writing edge cases, a context checklist, calibration rounds with reviewers and models, and a Verify list. Use when a model or a new reviewer keeps making calls the team disagrees with, when launching on a new surface, or when moving moderation to a new model or vendor.
---

# Policy calibration

**Why this exists:** the same words or images mean different things in different places. Trash
talk in a competitive match is not the same as hate aimed at a person. Violence inside a game is
not the same as real violence. Models trained on general internet data don't know your
community, and new reviewers don't either. Calibration is how a written policy becomes
consistent decisions.

**How to use it:**
- **Writing or changing a policy:** steps 1 and 2.
- **Onboarding a model, vendor or reviewer:** steps 3 and 4.
- **Closing out:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **Policy** | The written rule: what is not allowed and why. |
| **Edge case** | A real kind of content where reasonable people disagree without guidance. |
| **Context signal** | Facts outside the content itself that change the call: surface, audience, target, intent. |
| **Calibration round** | A session where reviewers (and models) label the same sample, compare, and fix the policy text. |
| **Shared language** | Common names for harm types, so teams and tools mean the same thing. |

## The method

### 1. Use shared language for harm types

Start from a public taxonomy instead of inventing names, so your categories map to what the
industry and researchers use. The Fair Play Alliance and ADL framework catalogues disruptive and
harmful conduct in online games and is a good starting point for gaming platforms.

### 2. Write edge cases next to each policy

For each policy, add a table like this. Keep examples generic and never paste real user content.

| Content type | Allowed when | Not allowed when |
|---|---|---|
| **Competitive trash talk** | Aimed at play or skill, mutual, in a match context | Targets a protected trait, a real person outside the game, or continues after the match |
| **In game violence** | It's gameplay footage of fictional violence | Real world violence, or game footage used to threaten a real person |
| **In game sexual content** | Allowed by your policy for the audience, and fictional | Real people, any minor, or the surface is open to minors and your policy says no |
| **Slurs and coded terms** | Reclaimed use your policy explicitly allows | Used to attack; coded variants count the same |
| **Gambling content** | Your policy allows it for the audience | Promotion to minors, or real money where your policy or law forbids it |

### 3. Check context signals before deciding

| Signal | Question |
|---|---|
| **Surface** | Where will this be seen (public video, title, comment, profile, private chat)? |
| **Audience** | Can minors see it? |
| **Target** | Is a real person or group targeted? |
| **Intent** | Is it play, joke, report, education, or attack? |
| **Recording** | Is it in game footage, or a real world scene (for example a camera recording of a screen with people in frame)? |
| **Pattern** | Is this one message, or part of repeated targeting? |

### 4. Run calibration rounds

1. **Pick a sample** of edge cases (generic or approved, never shared outside access controls).
2. **Label independently:** reviewers and each model.
3. **Compare** with label agreement (see the model evaluation chapter).
4. **Fix the text,** not the people: every disagreement becomes a clearer edge case row.
5. **Repeat** when a policy, surface or model changes.

**Models get the same policy text** as reviewers, including the edge case table, in their prompt
or configuration. Version it with the policy.

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose a gaming platform evaluates a new moderation model. Early labels flag competitive banter
and in game content that the platform's policy allows. Reviewers also note that real world
footage can look like gameplay, and nothing in the input tells the model which is which.

**Lessons:**
- **Gaming context first.** General models need the platform's edge cases spelled out.
- **Recording type is a signal.** Camera footage can mix game and real world content.
- **Disagreement is data.** Each one becomes a new edge case row, not a reviewer correction.

---

## The components, as engineering work

```mermaid
flowchart LR
    POL[Policy text<br/>+ edge cases, versioned] --> REV[Reviewer guide]
    POL --> MOD[Model prompt or config]
    SMP[Calibration sample] --> REV
    SMP --> MOD
    REV --> AG[Agreement check]
    MOD --> AG
    AG -->|disagreement| POL
```

| Component | Build notes |
|---|---|
| **Policy repo** | Policies and edge case tables versioned together |
| **Model config** | Pulls the same policy version reviewers use |
| **Calibration sample** | Access controlled, refreshed per round |
| **Agreement report** | Per policy and surface, kept with the policy version |

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it |
|---|---|---|
| **Model over flags banter** | Trained on general internet data | Add edge cases to the model's instructions; measure again |
| **Reviewers drift** | Policy text is vague | Calibration rounds on a schedule |
| **Examples leak** | Real content pasted into guides | Generic examples only; real samples stay access controlled |
| **Policy and model out of sync** | Separate update paths | One version number for both |

## Sources (public)

- **Fair Play Alliance and ADL, Disruption and Harms in Gaming Framework** (shared language and a
  catalogue of problematic in game conduct): https://thrivingingames.org/disruption-and-harms-in-gaming-framework/

---

## Verify

Before calling a policy calibrated:

1. **Every policy** has an edge case table with allowed and not allowed columns.
2. **Context signals** are in the reviewer guide and the model's instructions.
3. **Same version** of the policy is used by reviewers and models.
4. **Calibration round** done, agreement measured, and disagreements turned into edge cases.
5. **No real user content** in any guide, prompt or example.
6. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the policy or write the gap down plainly.
