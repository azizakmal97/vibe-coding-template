# Every project can check itself, and knows what it is for

Date: 2026-12-25 · Status: agreed

Done-check: 1 GAPS 2026-12-25 (A7 and A8: the weekly job, Sundays 05:00 Malaysia time, covers 13 projects since the owner asked "why u make spendku only?"; a read-only trial on 25 December opened all 13; its first real run is 27 December. A1: both setup scripts tried in empty folders. A2: every recipe says which steps were run and which were not; SpendKu's was run from a clean copy, its page test passed. A3 and A4: the lines are in the template and in all 14 projects. A5: 14 projects, every file named in the pages exists. A6: pages read against the projects' own files, guesses marked)

Owner's words: "do what u recommend" and "u can implement and optimize other projects too" (2026-12-25), after
reading Boris Cherny's twelve tips (https://x.com/bcherny/status/2135821781680509089, tips 4, 5 and 8).

## Stories

### S1 (P1): an agent proves its work in the real app before the owner sees it
Why P1: the owner keeps finding faults that passing tests and still pictures missed.

Acceptance:
- A1. Given a new project made from the template, when setup has run, then it has a self-check recipe that says
  plainly it is not filled in yet.
- A2. Given a filled recipe, when an agent follows it on this computer, then every command in it works as written.
- A3. Given a feature that is about to be called finished, when `/done-check` runs, then it sends the agent to the recipe.
- A4. Given a project that filled in its recipe, when it takes a template update, then its recipe is not overwritten.

### S2 (P2): an agent knows what the product is for and what must be protected
Why P2: without it an agent guesses, and guesses too carefully or not carefully enough.

- A5. Given an active project, when an agent opens its docs, then one short page says who the product is for and what
  it will not do, and one says what must be protected, from whom, and what is accepted.
- A6. Given either page, when it states something about the project, then the code or an owner decision supports it,
  and a guess is marked as a guess.

### S3 (P2): the projects get a small weekly clean-up
Why P2: small rot piles up between features.

- A7. Given the weekly time, when the job runs, then it takes the two of 13 projects whose code changed most and have no
  clean-up waiting, proposes its changes for approval, and never changes the live
  app, the database or `main`.
- A8. Given nothing worth fixing, when the job runs, then it says so and changes nothing.

## Edge cases
- A project with no screen: the recipe checks its real output (a file, a render, a reply) instead of a page.
- A recipe step that costs money, posts in public or touches live data: the recipe forbids it by name.
- Another chat has unsaved work in the project: only the new files are saved, its work is left alone.

## Out of scope
- Moving work to the cloud, apart from the weekly job.
- A weekly job for each project: one job takes turns, so the plan limit is not spent on quiet projects.
- Weekly clean-up of projects the cloud cannot reach (no GitHub copy of the owner's own) or that hold only notes.
- Shortening the existing rule files.

## Assumptions
- Active projects are the owner's own repos with a commit in December 2026 and the template's `.claude/` folder.
- The security page is `docs/THREAT_MODEL.md`: GitHub shows a `docs/SECURITY.md` as the public "how to report" page.

## Open questions
- none
