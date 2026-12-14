# Instructions for agents

You are using a trust and safety handbook. Each chapter in `chapters/<name>/SKILL.md` is a skill.

## When you use a chapter

1. Read the whole chapter before acting. Start from its method, not from a vendor or a tool.
2. Write the chapter's scores or measurements into the plan **before** any build.
3. Run the chapter's `## Verify` list at the end. A failed check is written down plainly, never
   skipped.
4. Never invent a fact and credit it to a source. If a source page no longer says it, say so.
5. Anything legal goes to a human lawyer. Anything that changes what users can see or do goes to
   a human owner for a yes before it ships.

## When you edit this repo

- **Public sources only.** Link the page. Never copy members only, paywalled or confidential
  material, even paraphrased.
- **No personal data and no company internals.** Use placeholders: `<platform>`, `<vendor>`,
  `<owner>`, `<feature>`.
- **Keep the chapter shape** described in the README, and keep the `## Verify` section last.
- **Plain writing.** Short lines, bold anchor words, tables over long paragraphs. No em or en
  dashes.
- **Log every change** in `CHANGELOG.md`: date, chapter, change, and why.
- **Never** bypass the pre commit hook or the edit guard hook, and never change the repo's visibility. Publishing is the
  owner's call.
