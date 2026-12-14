---
name: pass-bars
description: Handbook for turning a platform's risk tolerance into a pass bar, the written numbers a moderation model, vendor or rule must meet before it may act on its own. Covers the three decisions that come first (which error is worse, what happens when a scan fails, the margins), signing before any score exists, the noise band and borderline rule, what a sample can and cannot prove, splitting by reversible and irreversible actions, staged bars, components, obstacles and a Verify list. Use when setting thresholds for automated moderation, writing exit criteria for a shadow test or vendor switch, or when someone asks "is it good enough to turn on".
---

# Pass bars for automated actions

**Why this exists:** "is the new model good enough?" has no answer until someone with authority
says how much risk the platform accepts. A pass bar is that risk tolerance written as numbers.
Most teams skip the decision and pick numbers after they see the results, which means the bar
bends to fit the model. This chapter sets the decisions in order, signs the numbers before any
score exists, and is honest about what a sample can prove.

**How to use it:**
- **Before any test:** steps 1 to 3, in order, with the named deciders.
- **Writing the bar:** steps 4 to 6.
- **Reading results:** step 7.
- **Closing out:** run `## Verify`.

See also: the model evaluation chapter (how to build the test set and score it) and the scanner
migration chapter (where the gates sit).

## Words used here

| Term | Meaning |
|---|---|
| **Risk tolerance** | How much of each kind of mistake the platform accepts. Set by people with authority, not by data. |
| **Pass bar** | The written numbers a model or vendor must meet before it acts. |
| **Miss** (false negative) | Harmful content that passes. |
| **False flag** (false positive) | Harmless content that gets blocked or removed. |
| **Margin** | How much worse than today a new path may be before it fails. |
| **Noise band** | How much a score moves between runs or samples with nothing changed. |
| **Borderline** | A result inside the noise band of the line. Not a pass. |
| **Confidence interval** | The range the true rate probably sits in, given the sample. |
| **Reversible action** | Can be undone without lasting harm: hide, mark risky, send to review. |
| **Irreversible action** | Hard to undo: delete, ban, legal report. |

---

## The method

```mermaid
flowchart LR
    A[1. Which error<br/>is worse?] --> B[2. What happens<br/>when a scan fails?]
    B --> C[3. Margins per<br/>media type and action]
    C --> D[4. Sign before<br/>any score]
    D --> E[5. Noise band and<br/>borderline rule]
    E --> F[6. Sample size<br/>reality check]
    F --> G[7. Read results<br/>against the signed bar]
```

### 1. Decide which error is worse (direction)

| Option | What it means for the bar |
|---|---|
| **Lean safe** (accept more wrong removals) | Tight miss margin, wider false flag margin. More review load and appeals. |
| **Lean open** (accept more misses) | Wider miss margin, tight false flag margin. Less load, more exposure. |
| **Split by action** | Loose on reversible actions, tight on irreversible ones. Strict or loose per harm type. |

**Who decides:** leadership, in writing. The safety team recommends and records.
**Why first:** every number below follows from it.
**Starting point:** "split by action" is often how a system already behaves (precautionary marks
run loose, deletes and bans get careful), so it is the cheapest to defend. Child safety is strict
under every option.

### 2. Decide what happens when a scan fails (per surface)

When the scanner errors or times out, does content pass, get marked for review, or wait?

| Surface | Today | Decision | Revisit date |
|---|---|---|---|
| `<surface>` | `<pass, hold, mark>` | | |

**Who decides:** the moderation owner, with engineering on what is buildable.
**Why before the margins:** it changes what an error costs. Fail open: an error is a miss. Fail
closed: an error is a false hold.
**Check what you told others.** What a vendor, a regulator or your own docs were told about
failures must match the code. Fix whichever is wrong.

### 3. Set the margins per media type and action

| Media type | Miss margin | False flag margin (reversible) | False flag margin (irreversible) | Measurable by the deadline? |
|---|---|---|---|---|
| Video | | | | |
| Image | | | | |
| Text | | | | |
| Audio | | | | |

**Who signs:** the moderation owner. Engineering supplies baselines.

**Add the lines that averages hide:**

| Line | Why |
|---|---|
| **Severe harm recall** (separately) | A model can catch most harm and still miss the worst |
| **Per category floor** | An average hides a category the model misses entirely |
| **False flags on harmless casual text** | Often the main reason to own a model |
| **Unreadable output** counts as both a miss and a false flag | Hiding broken output flatters the score |
| **Stability** (verdict flips between runs) | Noisy labels can't train or gate anything |
| **Speed** on the real hardware, where users wait | Right but slow is broken |
| **Broken input** (empty, huge, odd characters) | A crash is an outage, not a score |

**Report only, never a bar:** agreement with the old provider (agreeing is not being right), and
precision on a test set built to be harm heavy (it won't match real traffic).

### 4. Sign before any score exists

| Rule | Why |
|---|---|
| **Signature dated before the first scored run** | Otherwise the bar bends to the result |
| **Test set frozen** (a hash recorded) before the first run | No quiet swaps |
| **Severe list fixed from the gold labels** at the same time | It can't be reshaped after |
| **One policy version** per bar | A policy change means a new bar |
| **No moving the line** | A change after a score exists becomes a new version, with a date and a reason, and results shown against both |

### 5. Use a noise band and a borderline rule

Scores move between runs (model randomness) and between samples. Measure that band first.

```
  run the old and new config several times each, same set, one change only

  WIN        if  mean(new) - mean(old) > band   AND   worst(new) > best(old)
  LOSS       if  mean(old) - mean(new) > band   AND   worst(old) > best(new)
  NO CHANGE  otherwise   (report "inside noise", never "a small win")
```

**Borderline is not a pass.** A mean within the band of the line can't pass. Write the effective
line (the written line plus the band) next to each bar, so nobody is surprised.

**Small slices don't decide.** A category with too few positive rows is reported, not gated.

### 6. Reality check: what a sample can prove

| Fact | What it means |
|---|---|
| **A hundred reviews gives a wide interval** | Near the middle, roughly plus or minus ten points. Too wide for a tight "no worse than" call. |
| **Zero misses proves less than it sounds** | Zero events in n items only shows the rate is under about 3 in n (the rule of three). |
| **Near zero can't be proven by a weekly sample** | Child safety needs a separate test, set up under your child safety data rules |
| **Use a proper interval** | For small samples or rates near 0 or 1, a Wilson interval behaves better than the simple normal one |
| **Your baseline may be unmeasured** | The first weeks of review are also the first baseline. Say "no worse than an unmeasured baseline" out loud |

**If a media type can't be measured in time,** the moderation owner picks: a wider margin with a
short fallback on the old path, or more review volume.

### 7. Stage the bar

| Stage | Data | Compared to | Unlocks |
|---|---|---|---|
| **A: invented test set** | Invented and public text only | Absolute numbers | Teacher may label training data; student may enter stage B |
| **B: real content, shadow** | Real traffic, after privacy and legal say yes | The current path, judged by blind human review | Canary |
| **C: canary and ramp** | Real traffic, acting | Ops and quality per surface | Full traffic |

Nothing goes live on stage A alone. Stage B numbers are proposed early so nothing is a surprise,
and confirmed again before real content is scored.

---

## Case study

Case study: to add. No public write up was found of a platform signing moderation pass bars
before testing. The statistics in step 6 come from the public references under Sources.

---

## The components, as engineering work

| Component | Build notes |
|---|---|
| **Decision record** | Direction, failure policy per surface, margins; each with decider, date and revisit date |
| **Signed bar file** | Numbers, effective lines, policy version, test set hash, signature date |
| **Entry gate for runs** | A run is "not comparable" if the bar was signed after it, the set hash changed, or the model or settings were not recorded |
| **Runner** | Several runs per config, all kept; mean, min and max reported |
| **Scorer** | Per line, per slice, with intervals; unreadable output counted on both sides |
| **Report** | Each line: written bar, effective line, result, interval, pass, fail or borderline |
| **Independent rerun** | Someone other than the builder reruns every number before "pass" is said |

---

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it by |
|---|---|---|
| **No written risk tolerance** | Nobody with authority was ever asked | Ask the three questions in order, in writing |
| **"Leadership accepts these gaps"** | Gaps read as choices | Check: most are capacity or were unknown. Ask, don't assume |
| **Bar set after results** | Pressure to ship | Signature date before the first run, checked by a gate |
| **Tuned on the test** | The policy or prompt was adjusted against the same set | Burn that set; build a new one the policy never saw |
| **Policy examples in the test** | The model reads its own examples | Check overlap with policy text before labeling |
| **Small wins inside noise** | Every run differs | Noise band rule; "inside noise" is a result |
| **Review capacity limits the sample** | Few reviewers | Say the interval out loud; pick a wider margin or more review |
| **Old provider's dead rules** | Agreement inherits its blind spots | Judge those classes against human labels |

---

## Sources (public)

- Wikipedia, *Rule of three (statistics)* (zero events in n gives a 95% upper bound near 3/n):
  https://en.wikipedia.org/wiki/Rule_of_three_(statistics)
- Wikipedia, *Binomial proportion confidence interval* (Wilson score interval for small samples
  and skewed rates): https://en.wikipedia.org/wiki/Binomial_proportion_confidence_interval

---

## Verify

Before calling a pass bar ready, or a result a pass:

1. **Direction decided** in writing by a named leader, or the bar says plainly it is missing.
2. **Failure policy per surface** written, with decider and revisit date, and matching what others were told.
3. **Margins per media type and action**, with severe recall and per category floors as separate lines.
4. **Signed first:** signature date earlier than the first scored run; test set hash recorded.
5. **Noise band measured** and effective lines written next to each bar.
6. **Borderline results** reported as borderline, never as passes.
7. **Intervals shown** for every rate, and any "near zero" claim checked against the rule of three.
8. **Independent rerun** of every number before "pass".
9. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the bar or write the gap down plainly.
