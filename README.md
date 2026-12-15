# Trust and Safety Handbook

Practical chapters for startups that want to protect their platform and their users, especially
kids, without a big safety team. Every chapter works two ways:

- **For people:** read it on GitHub. Each chapter leads with the why, then the method, then the
  engineering, then the obstacles.
- **For agents:** each chapter is also an agent skill (`SKILL.md` with frontmatter). Load it,
  follow the method, and run its `## Verify` checklist before calling the work done.

## Chapters

| Chapter | Use it when |
|---|---|
| [Age assurance](chapters/age-assurance/SKILL.md) | You need to decide whether, where and how to check a user's age, or build teen protections |
| [Safety vendor risk](chapters/safety-vendor-risk/SKILL.md) | You are choosing, integrating, migrating or exiting a vendor that sees user content or makes safety decisions |
| [UGC safety gate](chapters/ugc-safety-gate/SKILL.md) | Features ship fast and new UGC surfaces keep reaching users without moderation |
| [Agent memory safety](chapters/agent-memory-safety/SKILL.md) | AI agents help with safety work and keep memory across sessions |
| [Model evaluation](chapters/model-evaluation/SKILL.md) | You compare, replace or train a moderation model and need proof it works on your content |
| [Policy calibration](chapters/policy-calibration/SKILL.md) | Models or reviewers make inconsistent calls, especially on gaming context |
| [Safety SLAs](chapters/safety-slas/SKILL.md) | You need to show moderation is working: timings, coverage, quality, appeals |
| [Scanner migration](chapters/scanner-migration/SKILL.md) | You are moving scanning to a new vendor or your own model and must not lose anything the old path caught |
| [Scan coverage audit](chapters/scan-coverage-audit/SKILL.md) | You need to find where user content silently skips moderation |
| [Severity levels](chapters/severity-levels/SKILL.md) | Flat text moderation labels flag too much harmless text, or miss real threats |
| [Pass bars](chapters/pass-bars/SKILL.md) | You must decide when a model, vendor or rule is good enough to act on its own |
| [Safety reporting](chapters/safety-reporting/SKILL.md) | You report safety work to non engineers, leadership or regulators |
| [Safety artifacts](chapters/safety-artifacts/SKILL.md) | You build or share a dashboard, scoreboard or design page about safety work |
| [Moderation alerting](chapters/moderation-alerting/SKILL.md) | You need alerts that catch a moderation pipeline going quiet, not just erroring |
| [Moderation callbacks](chapters/moderation-callbacks/SKILL.md) | A vendor sends moderation results to your webhook and you must prove they are real |
| [Hold or expose](chapters/hold-or-expose/SKILL.md) | You must decide what new uploads do while moderation is still running |
| [System risk tiers](chapters/system-risk-tiers/SKILL.md) | You need to know how much safety rigor a system needs, especially recommendations and feeds |
| [Metrics instrumentation](chapters/metrics-instrumentation/SKILL.md) | You need safety metrics (coverage, time to action, appeal overturns) and the logs don't support them yet |
| [Policy as code](chapters/policy-as-code/SKILL.md) | A policy has to become rules, queues and review gates you can version, test and roll back |
| [Transparency report pipeline](chapters/transparency-report-pipeline/SKILL.md) | You must publish transparency reports or send statements of reasons, and want them built from data, not by hand |
| [Safety incident runbook](chapters/safety-incident-runbook/SKILL.md) | Harmful content is spreading, moderation went quiet, or a safety system is making many wrong calls at once |

More chapters will follow the same shape.

## How a chapter is built

1. **Why** it matters, in a few lines
2. **Words used here**, a short glossary
3. **Method**: numbered steps you can run
4. **Case study** from public sources
5. **Engineering components** as a buildable list
6. **Obstacles** and how to handle them
7. **Sources**, public only
8. **Verify**: checks to run before calling the work done

## Using it with agents

Install the repo as a Claude Code plugin, so every chapter loads as a skill in every repo:

```text
/plugin marketplace add Evet7/trust-and-safety-for-startups
/plugin install trust-and-safety-handbook@trust-and-safety-handbook
```

The repo is private, so git needs a stored credential first (`gh auth login`, then
`gh auth setup-git`). Turn on auto update for the marketplace in `/plugin`. For one chapter
without the plugin, link its folder into `~/.claude/skills/`.

See [AGENTS.md](AGENTS.md) for the rules agents follow when using or editing this repo.

## The rules for this repo

- **Public sources only.** Every outside fact links to a page anyone can read. No members only,
  paywalled or confidential material, not even paraphrased.
- **No personal data.** No names of individuals, emails, handles, or anything that identifies a
  person.
- **No company internals.** No employer, repo, ticket, table or class names, internal URLs, real
  volumes or costs, or secrets. Use placeholders like `<platform>` and `<vendor>`.
- **Not legal advice.** Chapters point at laws and regulators so you know what to ask. Your
  lawyer makes the call.

`scripts/check-no-company-data.sh` runs as a pre commit hook. It blocks terms on a private deny
list, anything that looks like a secret, and any chapter missing a `## Verify` section.
`scripts/guard-edit.sh` runs the same deny list and secret checks earlier, as a Claude Code hook
(`.claude/settings.json`) before any Write or Edit reaches disk.

## Status

Public. New chapters follow the same shape. Issues and suggestions are welcome.

## How this was made

I wrote this handbook and own every chapter. Claude (Anthropic) was my collaborator for drafting and review, and I check every claim and source before it goes in.

## License

Chapters are [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): reuse and adapt them with credit. Scripts and plugin files are MIT. See `LICENSE`.
