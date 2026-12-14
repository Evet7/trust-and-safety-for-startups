---
name: model-evaluation
description: Handbook for proving a moderation model (in house, open source or vendor) is good enough on your own content before it makes decisions. Covers building an evaluation set from human curated, LLM generated and public data, label agreement, per policy and per media type scoring, quality weighed with cost and ops, teacher and student setups, components, obstacles and a Verify list. Use when comparing moderation models or vendors, replacing one, or training your own.
---

# Moderation model evaluation

**Why this exists:** proving a cheaper model saves money is easy. Proving it catches the same
harm is the hard part, and the part that protects users. Demo accuracy on someone else's data
says little about your content, your policies and your users. This chapter is the method for
earning that proof before a model acts on anything.

**How to use it:**
- **Before comparing models:** build the set (steps 1 to 3).
- **Comparing:** score with steps 4 and 5.
- **Closing out:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **Evaluation set** | Content with trusted labels, kept apart from anything used to train or tune. |
| **Gold label** | The label you treat as correct, usually from trained human reviewers. |
| **Label agreement** | How often two labelers (people or models) give the same label. Cohen's kappa corrects raw agreement for agreement by chance. |
| **Precision** | Of what the model flagged, how much was really violating. Low precision means false positives. |
| **Recall** | Of what was really violating, how much the model flagged. Low recall means harm gets through. |
| **Teacher and student** | A large, strong (often costly) model labels data that trains or checks a smaller, cheaper one. This is a form of knowledge distillation. |

## The method

### 1. Write the policies as labels

- **One label per policy** you enforce, plus "allowed". Use your written policy, not the model's.
- **Edge cases written down** for each label (see the policy calibration chapter).

### 2. Build the evaluation set from three sources

| Source | Strength | Weakness | Use it for |
|---|---|---|---|
| **Human curated** from your platform | Real content, real context | Small, slow, sensitive | Gold labels and the final score |
| **LLM generated** | Fast, covers rare cases | Can be unrealistic, can carry the generator's bias | Stress tests for edge cases |
| **Public datasets** | Large, comparable | Not your content or your policies | Sanity checks and coverage |

**Rules:** keep the human curated set the source of truth. Store it under the same access controls
as production moderation data. Never train on the evaluation set.

**When you generate data with an LLM:**

| Rule | Why |
|---|---|
| **Write the test set first** | Test items written after the training data tend to copy its patterns, so the score goes up without the model getting better. |
| **Same neutral wording on both sides** | For a pair that sits on either side of a policy line, use the same neutral filler on both. Otherwise the model learns the filler, not the line. |
| **Run a leak filter** | Drop generated training items that are near copies of test items before training. |
| **Keep the answer key out of the generator** | Never commit expected labels next to the script that generates the items. Anyone, or any agent, reading the generator then sees the answers. |

### 3. Check your labels before checking the model

- **Two reviewers** label a sample independently. Measure agreement (kappa).
- **Low agreement means the policy is unclear,** not that the model is bad. Fix the policy text first.

### 4. Score per policy and per media type

| Cut | Why |
|---|---|
| **Per policy** | A model can be strong on one harm and weak on another |
| **Per media type** (text, image, video, audio) | Quality can differ a lot between media types |
| **Per surface** (comments, titles, profiles, uploads) | Context changes what is harmful |
| **Precision and recall separately** | One number hides which way the model fails |

**For child safety and other severe harms,** weight recall: a miss hurts more than a false flag.

### 5. Weigh quality with cost and ops

| Dimension | Measure |
|---|---|
| **Quality** | Precision and recall per policy and media type |
| **Cost** | Cost per item at today's volume and at a higher one (don't assume it scales linearly) |
| **Ops** | Latency p95 and p99, availability, failure rate, measured from your side |

A small quality gain at many times the cost, or with poor ops, is rarely the right call. Write
the trade-off down.

### 6. Keep evaluating after launch

- **Drift:** rerun the set on a schedule and after every model or prompt change.
- **Shadow first:** a new model runs in shadow mode against written gates before it acts.

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose a team wants to test open source text models against its current moderation path. Its human
curated set is small, so it adds LLM generated edge cases and public datasets, and uses a strong
model as a teacher to label more data for checking a smaller student model.

**Lessons:**
- **Small gold set, big supporting sets.** The gold set decides. The others widen coverage.
- **Context matters.** Generic toxicity models flag banter that policy allows. Write policy edge
  cases first.
- **Approval before data.** Production moderation data is not used until its owner approves.

---

## The components, as engineering work

```mermaid
flowchart LR
    P[Policy labels] --> G[Gold set<br/>human curated]
    P --> S[Stress set<br/>LLM generated]
    P --> PUB[Public sets]
    G --> R[Runner<br/>model A, model B]
    S --> R
    PUB --> R
    R --> SC[Scores per policy,<br/>media type, surface]
    SC --> D[Dashboard<br/>quality, cost, ops]
```

| Component | Build notes |
|---|---|
| **Label schema** | One label per policy, versioned with the policy text |
| **Gold set store** | Access controlled, logged, never in training data |
| **Runner** | Sends the same set to each model, stores raw outputs |
| **Scorer** | Precision, recall, agreement per cut |
| **Dashboard** | Quality next to cost per item and ops metrics |

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it |
|---|---|---|
| **Gold set too small** | Labeling is slow and sensitive | Add LLM and public sets for coverage, keep gold as the decider |
| **Reviewers disagree** | Policy is vague | Measure agreement, rewrite the policy, relabel |
| **Eyeballing results** | It feels faster | Automate scoring; no decision from spot checks alone |
| **Leakage** | Eval items end up in training | Separate stores and hashes to detect overlap |
| **Severe content in sets** | Real harmful media | Follow your legal process; never copy it into general tools |

## Sources (public)

- **scikit-learn, Cohen's kappa** (inter-annotator agreement, corrected for chance):
  https://scikit-learn.org/1.7/modules/generated/sklearn.metrics.cohen_kappa_score.html
- **Hinton, Vinyals, Dean, Distilling the Knowledge in a Neural Network** (compressing an ensemble's
  knowledge into a single model): https://arxiv.org/abs/1503.02531

---

## Verify

Before trusting a model's evaluation:

1. **Labels map to written policy,** with edge cases.
2. **Gold set** is human curated, access controlled and kept out of training.
3. **Agreement measured** on the gold set, and unclear policies fixed.
4. **Scores split** per policy, media type and surface, with precision and recall.
5. **Cost and ops** sit next to quality in the comparison.
6. **Drift rerun** is scheduled.
7. **Data approval** recorded before any production data was used.
8. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the setup or write the gap down plainly.
