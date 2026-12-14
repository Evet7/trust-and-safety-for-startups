---
name: moderation-callbacks
description: Handbook for securing the webhook a moderation vendor calls to deliver results (async scan verdicts, reviewer decisions, reasoning). Covers why a forged or replayed verdict is a safety incident, the verification order (TLS, size, signature over raw body, timestamp window, replay store, then schema), matching every result to a job you actually submitted, secret rotation, fail closed meaning content stays held, polling as a fallback, what never to log, components, obstacles and a Verify list. Use when a vendor moves from synchronous scanning to async results, when building or reviewing a callback endpoint, or when a vendor offers a custom webhook.
---

# Moderation callbacks: trust the verdict only after you verify the sender

**Why this exists:** large media can take longer to scan than a synchronous call allows, so
moderation moves to async: you submit content, the vendor calls you back with the verdict. That
callback URL is public and it changes what users see. A forged "clean" verdict publishes harmful
content. A forged "violating" verdict takes down a real user's post. A replayed old verdict can
undo a takedown. So the callback is a safety control, not just plumbing.

**How to use it:**
- **Building the endpoint:** steps 1 to 5.
- **Vendor offers a custom webhook:** run step 1 with them before they build it.
- **Closing out:** run `## Verify`.

**General pattern:** this chapter adds the safety rules on top of the standard webhook checks in
the OWASP Webhook Security Cheat Sheet (see Sources).

## Words used here

| Term | Meaning |
|---|---|
| **Callback** | An HTTP call from the vendor to your endpoint carrying a result. Also called a webhook. |
| **HMAC signature** | A hash of the message made with a shared secret. Proves the sender has the secret and nothing was changed. |
| **Replay** | Sending a real, captured callback again later. The signature is still valid, so it needs its own check. |
| **Job ID** | The ID you got when you submitted content. Every result must match one. |
| **Fail closed** | When verification or processing fails, the content stays in its safest state (held or hidden), never published. |

---

## The method

### 1. Agree the contract with the vendor first

Ask these before they build, and write the answers down:

| Ask | Why |
|---|---|
| **Signing scheme** (HMAC over timestamp plus raw body, header names) | Without it the endpoint can't tell the vendor from anyone else |
| **Timestamp in the signed part** | Lets you reject old replays |
| **Unique event ID** per delivery | Lets you drop duplicates and replays inside the window |
| **Two secrets at once** during rotation | Rotation without downtime |
| **Retry policy** (how often, how long, which codes) | Tells you how to answer and what a retry storm looks like |
| **Result by ID API** | Your fallback when callbacks stop, and a way to fetch current state |
| **Source IPs or mTLS**, if offered | Extra layer, never a replacement for the signature |

**A vendor that can't sign callbacks** is a hard gate finding in the vendor risk assessment
(see the `safety-vendor-risk` chapter), not a timeline note.

### 2. Verify in this order, before parsing anything

| # | Check | Reject when |
|---|---|---|
| 1 | **TLS** | Not HTTPS |
| 2 | **Size** | Body over your limit |
| 3 | **Signature present** | Header missing |
| 4 | **Timestamp fresh** | Outside your window |
| 5 | **HMAC valid** | No match over the raw bytes, compared in constant time |
| 6 | **Not seen** | Event ID already processed (answer success, do nothing) |
| 7 | **Schema** | Body fails strict validation |

### 3. Add the safety checks the general pattern doesn't have

| Check | Rule |
|---|---|
| **Known job** | The job ID must be one you submitted, for this content, and still open. Unknown ID: reject and log. |
| **Right content** | The content ID in the result must match the job. Never act on a content ID the callback names alone. |
| **Current state** | If the content was deleted, edited or already actioned since submit, record the result but don't act on stale data. |
| **Your policy decides** | Map the vendor label to your action with your own rules. The callback never names the action. |
| **No downgrade by replay** | A later "clean" result never reverses a takedown on its own. Reversals go through appeal or review. |
| **Untrusted text** | Reasoning text from the vendor is untrusted input. Escape it before showing it to reviewers, and never feed it to an LLM as instructions. |

### 4. Fail closed, answer fast

- **Fail closed:** if verification or processing fails, the content stays held or hidden. It never publishes because a callback broke.
- **Answer fast:** verify, store, return success, then act from a queue. Slow handlers cause retries and duplicates.
- **Idempotent:** handlers are safe to replay. Answer success when the end state already holds.
- **Fallback:** a job with no result after your timeout gets polled through the result by ID API, then flagged for review.

### 5. Log and alert without leaking

- **Log:** event ID, job ID, outcome, reject reason, latency.
- **Never log:** the secret, the signature, the full body, signed media URLs, user content.
- **Alert on:** reject spikes (someone is probing, or the secret drifted), callbacks going quiet
  while submits continue, and jobs past timeout. See the `moderation-alerting` chapter.

---

## Worked example (hypothetical)

This example is made up to show the method. It does not describe any one platform.

Suppose `<platform>` calls `<vendor>` synchronously and large files often time out. The team decides
to move to async: submit, then receive the verdict on a webhook.

| Step | What happens |
|---|---|
| **Diagnosis** | Timeouts cluster on the largest files, so a longer sync timeout only delays the problem. |
| **Gap** | Nobody has written down how to prove a callback really came from `<vendor>`. |
| **Fix** | Agree the step 1 contract first, then build steps 2 to 5 with polling as the fallback. |

**Lessons:**
- **Async is a timeline change, not a blocker.** The hard part is trust in the callback.
- **New integrations are untested by others.** Verify them like your own code.
- **Decouple the extras:** fetch reasoning separately by ID, so losing it never loses the verdict.

---

## The components, as engineering work

```mermaid
flowchart LR
    S[Submit content] --> J[(Job store<br/>job ID, content ID, state)]
    V[Vendor] -->|signed callback| E[Endpoint]
    E --> C{Verify<br/>TLS, size, HMAC,<br/>time, replay, schema}
    C -->|fail| R[Reject, log reason<br/>content stays held]
    C -->|pass| K{Known job,<br/>right content?}
    K -->|no| R
    K -->|yes| Q[Queue, return 2xx]
    Q --> P[Policy maps label to action]
    J -->|no result by timeout| F[Poll result by ID,<br/>then flag for review]
```

| Component | Build notes |
|---|---|
| **Callback endpoint** | Public, HTTPS, size limited, verify before parse |
| **Secret store** | Two active secrets, in the secret manager, rotation runbook |
| **Replay store** | Event IDs with a TTL at least twice the time window |
| **Job store** | Job ID, content ID, submit time, state; the source of truth for "known job" |
| **Action queue** | Decouples answering the vendor from acting on content |
| **Poller** | Fetches results for overdue jobs by ID |
| **Metrics** | Accepts, rejects by reason, duplicates, overdue jobs; no payloads |

## Obstacles and how to handle them

| Obstacle | Why it happens | Handle it |
|---|---|---|
| **Vendor has no signing yet** | Young vendor or new feature | Hard gate: no unsigned results act on content. Poll until signing ships |
| **Body parsed before verify** | Framework parses JSON first | Read the raw bytes in the handler; sign and verify those |
| **Retry storms** | Handler errors on duplicates | Idempotent upsert; answer success when state already holds |
| **Clock drift** | Server time off | Sync clocks; log the skew on timestamp rejects |
| **Rotation outage** | One secret swapped at once | Accept both during the overlap, then revoke the old one |

## Sources (public)

- **OWASP Webhook Security Cheat Sheet** (HMAC over raw body, constant time compare, timestamp
  window, event ID cache, rotation with overlap, signature proves sender not safe contents):
  https://cheatsheetseries.owasp.org/cheatsheets/Webhook_Security_Cheat_Sheet.html
- **Standard Webhooks specification** (a public signing scheme with ID, timestamp and signature
  headers): https://raw.githubusercontent.com/standard-webhooks/standard-webhooks/main/spec/standard-webhooks.md
- **GitHub Docs, Validating webhook deliveries** (a public example of signed callbacks):
  https://docs.github.com/en/webhooks/using-webhooks/validating-webhook-deliveries

---

## Verify

Before calling the callback done:

1. **Contract written:** signing scheme, timestamp, event ID, retries, rotation and result by ID API agreed with the vendor.
2. **Tampered body** fails, before any parsing.
3. **Old timestamp** fails, and a **replayed event ID** changes nothing.
4. **Unknown job ID** and **mismatched content ID** are rejected and logged.
5. **Fail closed:** a test where verification throws leaves the content held.
6. **No downgrade:** a "clean" callback after a takedown does not restore the content.
7. **Rotation:** old and new secrets both pass during the overlap, old fails after revoke.
8. **Fallback:** an overdue job is polled and flagged.
9. **Logs** contain no secret, signature, body, signed URL or user content.
10. **Sources hold up:** every fact credited to an outside source still matches that source's public page.

If a check fails, fix the endpoint or write the gap down plainly.
