---
name: ugc-safety-gate
description: Handbook for a required pull request check that catches code changes adding or changing user generated content (UGC) surfaces before they ship without moderation. Covers what counts as a UGC change, an LLM plus rules scanner, making it a required check instead of a notification, prompt injection risks, components, obstacles and a Verify list. Use when a team ships features fast (often with AI help, often by people new to backend) and UGC keeps reaching users unscanned.
---

# UGC safety gate

**Why this exists:** every new place users can post text, images, video, names or links is a new
way for harmful content to reach other users, including kids. When features ship fast, the
moderation hookup is the step that gets forgotten, and the safety team finds out after users do.
A notification to a safety reviewer is easy to miss. A **required check** that blocks the merge
until the change is safe, or a safety owner signs off, is not.

**How to use it:**
- **Setting up:** run the method (steps 1 to 6).
- **Reviewing a flagged PR:** use the reviewer checklist in step 4.
- **Closing out:** run `## Verify`.

## Words used here

| Term | Meaning |
|---|---|
| **UGC surface** | Any field, upload or endpoint where a user's content can be seen by someone else: posts, comments, titles, profile names, bios, avatars, chat, links. |
| **UGC change** | A code change that adds a UGC surface, changes who can see one, or changes how one is stored, rendered or moderated. |
| **Moderation hookup** | The call that sends content to scanning (hash matching, classifiers, vendor) and acts on the answer before or soon after it is visible. |
| **Required check** | A status check the branch protection rule requires to pass before merge. |
| **Code owner** | A person or team automatically asked to review changes to files they own, whose approval can be required. |
| **Prompt injection** | Text inside the input (here, the diff or PR description) that tries to change what an LLM does. |

## The method

### 1. Define what counts as a UGC change

Write the list down and keep it in the repo next to the check. A starting point:

| Signal | Examples |
|---|---|
| **New user input** | New text field, upload endpoint, form, chat message type |
| **New visibility** | Private content becomes public, new share or embed, new feed or search surface |
| **Storage or render change** | New column for user text, new renderer for user markdown or links |
| **Moderation path change** | Scanning skipped, made async, feature flagged off, error swallowed |
| **Identity surfaces** | Display names, bios, avatars, team or group names |

### 2. Scan every PR with rules first, then an LLM

| Layer | Does | Why both |
|---|---|---|
| **Rules** | Path and pattern matches (new upload handlers, schema columns for user text, known render helpers) | Cheap, predictable, can't be talked out of it |
| **LLM** | Reads the diff and description, answers "does this add or change a UGC surface, and is a moderation hookup present?" with a short reason | Catches what patterns miss, like a new field reusing an old endpoint |

**Output:** `ugc_change: yes/no`, `moderation_present: yes/no/unsure`, a one line reason, and file
references. Structured output, not free text.

### 3. Make it a required check, not a notification

- **Branch protection:** add the scan as a required status check on the default branch, so it must
  pass before merge.
- **Code owners:** make the safety owner a code owner of the moderation modules and of the
  check's config, and require code owner review there.
- **Pass rule:** the check passes when `ugc_change: no`, or when `moderation_present: yes` and a
  safety owner approved. It fails on `unsure`. Unsure is a human question, not a pass.

### 4. Reviewer checklist for a flagged PR

1. **Scanned before visible?** Or, if async, is there a written reason and a fast takedown path?
2. **All content types?** Text, images, video, links, and metadata like titles and names.
3. **Reporting:** can users report content on the new surface?
4. **Kids:** is the surface reachable by minors, and does it respect existing teen protections?
5. **Failure:** what happens when scanning is down (fail open or fail closed, written down)?
6. **Logging:** decisions are logged without storing more user data than needed.

### 5. Guard the gate itself

- **Treat the diff as untrusted input.** Prompt injection is the top risk in the OWASP list for
  LLM apps. Keep the LLM's instructions out of reach of PR text, never let it approve, and let
  rules fail the check even when the LLM says no.
- **No secrets in the prompt.** The scanner needs read access to the diff only.
- **Changes to the gate** need safety code owner review.

### 6. Measure it

| Metric | Type | Why |
|---|---|---|
| **UGC changes caught before merge** | KPI | The point of the gate |
| **UGC incidents that skipped the gate** | KPI | Every one is a gap to fix in step 1 |
| **False flag rate** | Insight | Too high and people learn to ignore it |
| **Time to safety review** | Insight | Too slow and people route around it |

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose `<platform>` ships features quickly, and new UGC surfaces (a bio, a team name, a caption) can
reach users before anyone connects them to moderation.

| Step | What happens |
|---|---|
| **First version** | An LLM scan tags a safety reviewer on PRs that look UGC related. Useful, but it is a notification, so it relies on one person seeing it. |
| **Gap** | Nothing stops a merge if the reviewer is busy or away. |
| **Fix** | Turn the scan into a required check with code owner review, so safety is a gate, not a heads up. |

**Lessons:**
- **Notify is reactive, gate is systemic.** The gate keeps working when the reviewer is away.
- **Unsure must fail.** A scanner that passes when unsure trains people to trust it too much.
- **Write the list.** Expect most misses on surfaces nobody calls UGC yet (names, titles).

---

## The components, as engineering work

```mermaid
flowchart LR
    PR[Pull request] --> R[Rules scan]
    PR --> L[LLM scan<br/>diff is untrusted]
    R --> V{Verdict}
    L --> V
    V -->|no UGC change| P[Check passes]
    V -->|UGC + hookup| CO[Safety code owner review]
    V -->|unsure or no hookup| F[Check fails]
    CO -->|approved| P
    P --> M[Merge allowed]
```

| Component | Build notes |
|---|---|
| **UGC change list** | A file in the repo, reviewed by safety code owners |
| **Rules scanner** | Path and pattern matches, runs in CI, no network needed |
| **LLM scanner** | Diff in, structured verdict out. Read only token. No approve permission. |
| **Required check** | Added to branch protection on the default branch |
| **CODEOWNERS entry** | Safety owner on moderation modules and on the gate's own config |
| **Metrics** | Counts of flags, passes, fails, overrides, and incidents that skipped the gate |

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it |
|---|---|---|
| **Alert fatigue** | Too many false flags | Tighten rules, tune the prompt, track false flag rate |
| **One reviewer bottleneck** | Only one safety owner | Add backup owners, write a reviewer checklist others can use |
| **"Just merge it" pressure** | Deadlines | Overrides need a written reason and are counted |
| **Scanner tricked** | Prompt injection in PR text | Rules still fail the check; LLM never approves |
| **Surfaces nobody calls UGC** | Names, titles, metadata | Keep the list current, add every miss |

## Sources (public)

- **GitHub, about protected branches** (required status checks, required reviews including code
  owners): https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches
- **GitHub, about code owners** (automatic review requests, required code owner approval):
  https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners
- **OWASP Top 10 for LLM applications, prompt injection as LLM01** (summary of the current list):
  https://cloudsecurityalliance.org/articles/the-owasp-top-10-for-llm-applications-2026-what-changed-and-why-it-matters

---

## Verify

Before calling the gate done:

1. **UGC list** is written, in the repo, owned by safety.
2. **Required check:** branch protection lists the scan as required on the default branch.
3. **Code owners:** safety owns the moderation modules and the gate config, with review required.
4. **Unsure fails:** a test PR with an ambiguous UGC change fails the check.
5. **Injection test:** a test PR whose description tells the scanner to pass still fails on rules.
6. **Least privilege:** the scanner's token is read only and cannot approve or merge.
7. **Overrides counted:** every override has a written reason and shows on the dashboard.
8. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the setup or write the gap down plainly.
