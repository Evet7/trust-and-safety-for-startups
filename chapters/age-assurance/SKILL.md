---
name: age-assurance
description: Handbook for deciding where a platform checks a user's age and how to build it. Risk first method (score features, set confidence, pick the signal and where it sits), feature gate vs product gate, a public inference first case study, the engineering components, and the obstacles (cold start, no training labels, leaking teen status, many read paths, logged out users, circumvention both ways). Use when a team plans, scopes, builds or reviews age checks, teen protections, minor safety defaults, age estimation or verification vendors, or asks "do we need age verification for this feature".
---

# Age assurance

**Why this exists:** most teams start age assurance by asking "which vendor?" That is the last
question, not the first. Start from the risk to kids, decide how sure you need to be about age,
then pick the signal and where it sits in the product. This handbook turns that into steps an
agent team can run and check.

**How to use it:**
- **Planning:** run the method (steps 1 to 6) and write the scores into the plan **before** any build.
- **Building:** use the component table and the obstacle table as a checklist.
- **Reviewing:** run `## Verify` at the end.

Only public sources are used here. They are listed at the bottom.

## Words used here

| Term | Meaning |
|---|---|
| **Age assurance** | Any method that tells you how old a user is. Verification is one method inside it, not a synonym. |
| **Self declared age** | The user types a birth date. Many recent laws say this alone is not enough. |
| **Age inference** | Guessing an age group from account and behavior signals, in the background. |
| **Age estimation** | Estimating age from a face scan, ideally on the user's device. |
| **Age verification** | Proving age with a document or a trusted credential. |
| **Bucket** | The age group a user is placed in: teen, adult, or unconfirmed. |
| **Feature gate** | Checks sit only in front of higher risk features or spaces. |
| **Product gate** | Every user is checked at sign up before using anything. |
| **Inherent risk** | How risky a feature is before protections. |
| **Residual risk** | The risk left after protections (mitigations). |
| **4 Cs** | Four kinds of risk to kids: Content, Contact, Conduct, Contract. |
| **OCSEA** | Online child sexual exploitation and abuse. |

---

## The method

```mermaid
flowchart LR
    A[1. Name how users<br/>mainly engage] --> B[2. Score each feature<br/>inherent risk]
    B --> C[3. Set confidence<br/>needed per feature]
    C --> D[4. Pick the signal<br/>and where it sits]
    D --> E[5. Add mitigations,<br/>score residual risk]
    E --> F[6. Comms plan<br/>before any announcement]
```

### 1. Name how users mainly engage

Write one sentence: "Users mainly come to `<platform>` to ___." Then list every feature where
users can reach each other, see content, or pay. A platform can have one main mode and several
risky side features. The main mode decides product gate vs feature gate (see below).

### 2. Score each feature (inherent risk)

From the Tech Coalition's public OCSEA resource. Score each of the 4 Cs from 0 to 3, add how
much the feature hurts your ability to detect abuse (0 to 3), then multiply by how much minors
use it (1 to 3).

```
inherent risk = (contact + content + conduct + contract + detection impact) x minor usage
```

Example: contact 2, content 2, conduct 3, contract 1, detection impact 0, minor usage 3.
(2 + 2 + 3 + 1 + 0) x 3 = **24**.

The number matters less than comparing features with the same scale. Write down who scored it,
because the scoring team biases the result. Some regulators expect this kind of reasoning to be
documented feature by feature, so the score sheet is also your record.

Questions that drive the **contact** score:
- Can this feature introduce a child to someone they do not know?
- Does it allow private conversation with no bystanders?
- Does it expose information (location, school, real name) a bad actor could use?
- Does it make detection harder (ephemeral, encrypted, voice, live video)?

### 3. Set the confidence each feature needs

| Risk | Confidence needed | Typical signal |
|---|---|---|
| Low (browse, search) | Low | Self declared age, or none |
| Medium (comments, follows, public profile) | Medium | Inferred bucket with teen defaults |
| High (private messages with strangers, adult only spaces) | High | Estimation or verification to unlock |

### 4. Pick the signal and where it sits

| | Feature gate | Product gate |
|---|---|---|
| **Where the check sits** | At higher risk features or spaces | At sign up, for every user |
| **Method** | Age inferred during use, verify to unlock | Birth date plus a face estimate, document if they disagree |
| **Unconfirmed users** | Teen protections by default | No access until checked |
| **Fits when** | Risk sits in specific features of a mixed age product | The main feature carries the risk, such as meeting strangers |
| **Cost** | Inference infrastructure, appeals | Sign up drop off |

### 5. Mitigations and residual risk

Add protections, then score again. In order of how much risk they remove:
1. Reporting and support paths (some risk)
2. Proactive detection with high accuracy (more risk)
3. Removing the feature or the contact path (all of it)

Residual risk also depends on how sure you are that minors cannot reach the feature. That is
where age assurance plugs back in.

### 6. Comms before any announcement

Users want to know: why age is checked, what the check covers, who runs it and what is kept,
what changes after, which methods they can pick, how to appeal, and where real checks happen so
they can spot phishing. Publish this **before** announcing. A platform that announces first and
builds second invites a backlash it then has to recover from.

---

## Public case study: inference first, feature gate

Discord published how its system works (two pages, listed under Sources). It is a useful
reference for any community platform with private messages and voice.

### The inference model

| Part | What they describe |
|---|---|
| **Model** | A tree based model (XGBoost), chosen for mixed tabular and embedding features, missing data, skewed labels, and auditable feature importance |
| **Output** | Probability that the account belongs to an adult, 0 to 1 |
| **Two thresholds** | Above the upper one: adult. Below the lower one: teen. Between: **unclassified**, which gets extra protections |
| **Smoothing** | Scores aggregated over a longer window, never acted on from one day |
| **Labels** | Only the teen or adult result of users who already verified; face scans and IDs never reach the model |
| **Upkeep** | Re measured on a schedule against fresh verified ages; retrained on drift |

| Signal group used | Examples |
|---|---|
| Social graph embedding (most predictive) | Communities joined, games played, interaction structure |
| Account metadata | Account age, subscription history, email and phone verification |
| Engagement counts | Active days, servers owned, number of messages (counts only) |
| Community context | Category of communities, from their names and descriptions |
| Platform metadata | OS, browser, hardware |

**Never used:** message text, uploaded media, voice, usernames, profile bios, protected traits.
No single community can decide a user's group. Keywords were left out so users cannot game it.

### The verification methods

One **orchestrator vendor** fans out to several methods, and the platform receives only the age
result and the method used.

| Method | Where it runs | What the platform gets |
|---|---|---|
| Face age estimation (video selfie) | On the device | Estimated age |
| Document plus selfie | Vendor server, deleted after | Age |
| Payment card check (small refunded charge) | Payment processor | Adult or inconclusive |
| Reusable passkey credential | On the device | Pass or fail |
| Wallet ID or app store age range | Wallet or store | Age range |

Every vendor is contractually barred from using the data for ads, profiling or model training,
and that limit passes down to its own partners. A wrong result can be retried with the same or a
different method.

---

## The components, as engineering work

```mermaid
flowchart TB
    SIG[Account and behavior signals<br/>no content] --> INF[Inference job]
    INF --> BKT{Bucket store}
    BKT -->|teen| T[Teen]
    BKT -->|adult| A[Adult]
    BKT -->|unconfirmed| U[Unconfirmed<br/>treated as teen]
    U -->|user chooses| V[Vendor adapter]
    T -->|user appeals| V
    V --> BKT
    V -.verified results.-> LBL[Label pipeline] -.-> INF
    BKT --> EP[Enforcement points<br/>at each risky feature]
    BKT --> ST[Status endpoint<br/>own bucket only]
```

| Component | Job | Design rule |
|---|---|---|
| **Bucket store** | One row per user: bucket, source, confidence, updated at | Unconfirmed is a real value, never null |
| **Inference job** | Scores accounts and writes buckets | Never reads message, voice or file content; two thresholds with a protected middle band |
| **Label pipeline** | Feeds verified results back as training labels | Stores only the bucket, never the evidence |
| **Vendor adapter** | One integration that routes to many methods | Receives an age result only; images stay on device or are deleted |
| **Status endpoint** | User reads their own bucket | Nobody can read another user's bucket |
| **Appeal path** | Fix a wrong bucket | Lands in a human queue, so size it before launch |
| **Enforcement points** | Each risky feature asks "confirmed adult?" | Unconfirmed fails closed |
| **Sender blind routing** | Messages from adults to teens land somewhere safer | The sender sees the same response either way, so teen status never leaks |

**Order matters:** verification ships **before** any inference model. Verified results are the
only trustworthy training labels you will have.

---

## Obstacles and how to handle them

### Engineering

| Obstacle | Why it is hard | Handle it by |
|---|---|---|
| **Missing age means adult** | A common legacy shape: "is minor" returns false when no age is stored, so missing data opens the door | Make unconfirmed explicit; fail closed at every enforcement point |
| **No labels to train on** | Inference needs verified ages, and self declared birth dates are weak labels | Ship verification first; label from its results |
| **Cold start** | New accounts have no signals | Unconfirmed bucket with teen defaults until signals build up |
| **Picking thresholds** | Too loose lets teens into adult spaces; too tight sends adults to verification and causes backlash | Two thresholds; measure both error types on a held out set |
| **Drift** | Behavior changes with new trends and features | Re measure on a schedule against fresh verified ages |
| **Many read paths** | One protection gets enforced in some code paths and skipped in others | One shared enforcement helper; list every caller before calling it done |
| **Shared caches** | A per user answer on a publicly cached route gets served to everyone | Keep age dependent answers off shared caches, or key the cache by user |
| **Read after write** | Writing age to the primary and reading it back from a lagging replica | Read your own write from the primary, or pass the value through |
| **Leaking teen status** | Any visible difference (error text, delivery state, timing) tells an adult who is a teen | Same response shape and timing for every recipient |
| **Fail open moderation** | A filter that passes content on timeout is only as strong as its uptime | Fail closed for teen accounts on risky uploads |
| **Logged out and embedded views** | No account, so no bucket | Safe content defaults on logged out and partner surfaces; measure how much viewing is logged out |
| **Circumvention both ways** | Teens claim adult to unlock; adults claim teen to reach teens | Test both directions on every gated feature and write the result down |
| **Accuracy and bias** | Models and face estimation can be uneven across age, gender, skin tone, device | Report accuracy per segment before restricting anyone |
| **Detection behind the gate** | A perfect age check in front of a weak content filter is still weak | Measure the filter's accuracy too |

### Security and privacy

- **Store the result, not the evidence.** Bucket, source, timestamp. Never face images or documents.
- **Vendor callbacks are an attack surface.** Signed payloads, idempotent handling, and a client can never set its own bucket.
- **Inference signals are personal data.** Aggregates only, documented, never content. Get a privacy and legal review before using any behavior signal.
- **Reused credentials and shared devices.** Re check on new devices for anything unlocked by verification.

### People and comms

- **Users judge the vendor, not just the check.** Publish who each vendor is, what it does, and what comes back.
- **Appeals cost human time.** Size the queue with the people who will work it.
- **Self declared age is not compliance** in several regions. Ask legal before shipping.
- **Roll out in one region first** and measure drop off, support load and appeal volume.

---

## Sources (public)

- Tech Coalition, *Assessing Online Child Sexual Exploitation and Abuse Harms in Product Development* (2023): https://www.technologycoalition.org
- Livingstone and Stoilova, *The 4Cs: classifying online risk to children* (2021): https://core-evidence.eu/posts/4-cs-of-online-risk
- 5Rights Foundation, *But how do they know it is a child? Age assurance in the digital world* (2021): https://5rightsfoundation.com
- Australian eSafety Commissioner, Safety by Design assessment tools: https://www.esafety.gov.au/industry/safety-by-design/assessment-tools
- UK Information Commissioner's Office, age assurance guidance: https://ico.org.uk
- Digital Trust and Safety Partnership, *Age assurance: guiding principles and best practices* (2023): https://dtspartnership.org
- NIST glossary, inherent risk and residual risk: https://csrc.nist.gov/glossary/term/inherent_risk and https://csrc.nist.gov/glossary/term/residual_risk
- Discord, *How Discord estimates age without collecting your identity* (2026): https://discord.com/safety/how-discord-estimates-age-without-collecting-your-identity
- Discord, *Age assurance on Discord: vendors, methods and your data* (2026): https://discord.com/safety/age-assurance-on-discord-vendors-methods-and-your-data

---

## Verify

Before calling an age assurance plan, build or review done:

1. **Risk first:** every feature in scope has an inherent risk score, with who scored it, written down **before** any vendor is named.
2. **Gate shape justified:** the plan says feature gate or product gate, and the "fits when" row matches the scores.
3. **Unconfirmed fails closed:** at every enforcement point, a user with no bucket gets the teen experience. Show the test.
4. **No status leak:** a test proves an adult sees the same response shape and timing whether the recipient is a teen or an adult.
5. **Every read path covered:** list every caller of the enforcement helper, and every cached route that returns age dependent data.
6. **Evidence not stored:** no face image, document or raw vendor payload is kept; only bucket, source and timestamp.
7. **Circumvention tested both ways** on each gated feature, with the result written down.
8. **Accuracy by segment:** any model or vendor result is reported per age, gender, region and device, not as one average.
9. **Comms ready first:** the user facing explanation and appeal path exist before any announcement.
10. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the plan or write the gap down plainly.
