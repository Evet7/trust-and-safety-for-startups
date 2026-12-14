---
name: system-risk-tiers
description: Handbook for sorting the systems that touch user content into risk tiers (safety critical vs best effort) so each gets the right reliability, review and controls. Covers what makes a system safety critical, why recommendation and feed systems are best effort for uptime but not for what they amplify, sensitive categories (minors, live, political, self harm) that need fast controls on any tier, the controls each tier needs, recommender duties for minors (DSA Article 28, Ofcom children's codes), components, obstacles and a Verify list. Use when joining or building a recommendation, feed or search system, when deciding how much rigor a change needs, or when a best effort system starts surfacing sensitive content.
---

# System risk tiers: safety critical vs best effort

**Why this exists:** not every system that touches user content needs the same rigor. A
moderation pipeline that misses a scan can put illegal content in front of kids. A recommendation
feed that is down for an hour shows a fallback list. Treating both the same either slows the
feed for no reason or under protects the pipeline. But "best effort" is about uptime and ranking
quality, not about what the system amplifies. A feed that pushes harmful content to minors is a
safety problem, whatever its tier.

**How to use it:**
- **New system or new role on one:** steps 1 to 3.
- **Sensitive category shows up in a best effort system:** step 4.
- **Closing out:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **Safety critical** | A failure can directly cause harm to users or break a legal duty: moderation, reporting, age checks, blocking, takedowns. |
| **Best effort** | A failure degrades quality, not safety: ranking, personalization, suggestions. Fallbacks are acceptable. |
| **Amplification** | A system increasing how many people see content, beyond who sought it out. |
| **Sensitive category** | Content where speed of control matters on any tier: minors, live video, self harm, violent events, political content in elections. |
| **Fast control** | A switch that removes or demotes content or a category within minutes, without a deploy. |

---

## The method

### 1. Tier every system that touches user content

| Question | If yes |
|---|---|
| **Does a failure let harmful content reach users** that would otherwise be stopped? | Safety critical |
| **Does a failure break a legal duty** (takedown, notice, reporting, minors)? | Safety critical |
| **Does a failure only lower quality** with a safe fallback? | Best effort |
| **Does it decide who sees content at scale?** | Best effort for uptime, safety owned for what it amplifies |

### 2. Give each tier its controls

| Control | Safety critical | Best effort (recommendation, feed, search) |
|---|---|---|
| **Failure mode** | Fail closed, written per surface | Fall back to a safe default list |
| **Review** | Safety owner on every change | Safety owner on changes to eligibility and sensitive categories |
| **Rollout** | Shadow, then staged, with a rollback | Experiment or staged |
| **Alerting** | Pages on silence and errors | Reports on quality; pages only on safety filter failure |
| **Eligibility** | n/a | Only content that passed moderation is eligible to be recommended |
| **Minors** | Protections enforced | Harmful content filtered out of minors' feeds; less prominence for other harmful content |

### 3. Make eligibility a hard rule

A best effort system can still fail closed on one thing: **what is allowed into it.**

- **Not scanned, not eligible.** Held, limited or unscanned content never enters recommendations.
- **Actioned means removed** from candidate sets and caches, not just hidden on the item page.
- **Minor accounts** get a stricter eligibility set.
- **Owner:** safety owns the eligibility rules; the feed team owns ranking.

### 4. Fast controls for sensitive categories, on any tier

| Category | Why speed matters | Control |
|---|---|---|
| **Live video** | Harm happens in real time | Stop a stream and its recommendations fast |
| **Minors** | Highest duty of care | Category off for teen feeds without a deploy |
| **Self harm, violent events** | Spread in hours | Demote or remove a category or a cluster platform wide |
| **Political, during elections** | Scrutiny and legal duties | Demote or label quickly, with a reason logged |

**Rule:** every fast control is tested, owned, and has a runbook. A control nobody has used is a
hope, not a control.

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose the team that owns moderation at `<platform>` is asked to review the recommendation feed.

| Question | Answer |
|---|---|
| **Is the feed safety critical?** | No for uptime: a fallback list is fine. |
| **So no safety work?** | No: what the feed amplifies is safety owned, especially for minors. |
| **What carries over?** | Eligibility rules, fast controls for sensitive categories, and moderation state as an input. |

**Lessons:**
- **Tier the failure, not the team.** The same system can be best effort for uptime and safety owned for content.
- **Eligibility is the bridge** between moderation and recommendations.
- **Sensitive categories** need fast controls wherever they appear.

---

## The components, as engineering work

```mermaid
flowchart LR
    C[New content] --> M[Moderation<br/>safety critical]
    M -->|passed| E{Eligibility rules<br/>safety owned}
    M -->|held, limited, actioned| X[Not eligible]
    E -->|eligible| R[Ranking<br/>best effort]
    E -->|minor account| ER[Stricter set]
    ER --> R
    R --> F[Feed]
    K[Fast controls<br/>per category] --> E
    K --> F
```

| Component | Build notes |
|---|---|
| **Tier register** | Each system, its tier, failure mode, owner |
| **Eligibility filter** | Reads moderation state; unscanned and actioned content excluded |
| **Minor eligibility set** | Stricter rules for teen accounts |
| **Fast controls** | Per category switches, no deploy needed, audited |
| **Safe fallback list** | What the feed shows when ranking fails |
| **Metrics** | Ineligible items served (should be none), control use, fallback rate |

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it |
|---|---|---|
| **"It's just ranking"** | Best effort uptime read as no safety duty | Split the tier: uptime vs amplification |
| **Stale candidate caches** | Actioned content still in precomputed sets | Purge on action; check eligibility at serve time too |
| **Controls never tested** | Rarely needed | Drill them; record the last test date |
| **Engagement vs safety pressure** | Filters lower some metrics | Eligibility rules are not an experiment arm |

## Sources (public)

- **Regulation (EU) 2022/2065, the Digital Services Act** (Article 27, recommender system
  transparency; Article 28, protection of minors; Article 34, systemic risk assessment for very
  large platforms): https://eur-lex.europa.eu/eli/reg/2022/2065/oj
- **Ofcom, "Tech firms must tame toxic algorithms to protect children online"** (2024 proposals:
  filter the most harmful content out of children's feeds, reduce prominence of other harmful
  content, let children give negative feedback):
  https://www.ofcom.org.uk/news-centre/2024/tech-firms-must-tame-toxic-algorithms-to-protect-children-online

---

## Verify

Before calling the tiering done:

1. **Tier register** lists every system that touches user content, with tier, failure mode and owner.
2. **Eligibility:** a test shows unscanned, held and actioned content never reaches the feed.
3. **Caches:** an actioned item leaves candidate sets and caches.
4. **Minors:** teen accounts get the stricter eligibility set.
5. **Fast controls:** each sensitive category has a tested switch, an owner and a runbook.
6. **Fallback:** a ranking failure shows the safe default, not unfiltered content.
7. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the setup or write the gap down plainly.
