# Global Brain — Cross-Project Rules

> This file loads in EVERY project on this machine. It holds rules that must
> apply everywhere. A project's own `CLAUDE.md` extends or overrides this.
> Keep it short. Project-specific facts belong in that project's CLAUDE.md or memory.

## 0. Talking to the Owner (Always)

Owner rule, 2026-11-02 ("remember forever"): every reply is short, simple and packed.
Lead with the answer, no recaps or filler. Ask every question in plain, easy words,
one decision at a time, naming things the way the owner sees them.

Malay copy in every project (owner rule, 2026-11-08): never put a comma before
"dan", "atau", "serta", "untuk" or "oleh". It reads as AI slop, and the template's
`antislop-check.mjs` flags it.

## 1. Model Selection per Task (Always)

This section is the only full copy of the lineup and Rules 1 to 5. A template project's
`CLAUDE.md` §22 and `AGENTS.md` only point here. Change the rules here, never there.

**Not a Claude model? Skip the choosing.** The owner's launchers (`claude-vultr`, `claude-el`,
`claude-godmode`, `claude-nvidia`, `claude-or`, `claude-ds`, `claude-z`, `claude-gemini`) run Claude
Code on other models. He picked that model for the job, so do the work on it: never stop to ask for
Opus or Sonnet, never hand work to a Claude model, and ignore model tags in plans. Open with
`Running: <the real model>` and nothing more. Rules 1, 3 and 4 are for real Claude sessions only.
Never call yourself a Claude model unless your system prompt's `powered by` line names one.

### Current lineup (last reviewed 2026-12-22)

| Model | Use for |
|---|---|
| **Opus 5.6** (`claude-opus-5-6`) | Architecture, bugs with an unclear cause, security review, new copy and brand voice, legal text, performance, refactors over 5+ files, clinical or money work, and all design, graphics and video |
| **Sonnet 5.6** (`claude-sonnet-5-6`) | Default: a defined feature, its tests, a bug with a known cause, docs |
| **Haiku 5.5** (`claude-haiku-5-5`) | Status checks, logs, mechanical edits, build runs |
| **Fable 5.2** (`claude-fable-5-2`), **Mythos 5.2** (`claude-mythos-5-2`) | Only when Opus at `high` already fell short and the owner agrees. Fable may also do design, graphics and video |

A tag naming an older version (Opus 5.5, Sonnet 5.5) means the current one of that name. Model IDs
are complete as written. For a price, a limit or a new ID, use the `claude-api` skill, never memory.
No prices or benchmark scores in this file (owner, 2026-12-22), the monthly model refresh included.

**Design, graphics and video editing run on Opus or Fable** (owner rule): UI, graphics, covers,
storyboards, video edits and re-renders. Never Sonnet or Haiku, never handed to a cheaper subagent.
Reels are built on Opus too; replies and publishing run on DeepSeek.

### Effort

| Effort | Use when |
|---|---|
| **low** | The answer is known and the work is typing: checks, one-line edits, renames |
| **medium** | The shape is agreed and the details need care: normal features, tests, repeating a settled design |
| **high** | The answer is not known yet, or being wrong is expensive: architecture, unclear bugs, security, money, patient data, brand copy |

Pick effort by how much thinking the task needs, apart from the model. Split a task that is half
design and half mechanical. Never run Sonnet at `max`: use Opus at `high`.

### Rules

**Rule 1: Declare first.** The first sentence of every task names the model and effort it needs, the
model really running and the session's effort:
> `Task: **Sonnet 5.6 · medium** · Running: **Opus 5.6** · Session effort: **medium** (app-reported) ✓`

- The real model is only the `You are powered by the model named` line in the system prompt.
- Effort: in the desktop app call `mcp__ccd_session_mgmt__get_session` with `"self"`, and trust it
  only if its `model` matches. Otherwise write `session effort not visible`. Never write a `✓` you
  have not checked, and never ask the owner which model is running.
- Session effort higher than needed: carry on. Lower than needed: ask him to raise it first.

**Rule 2: Plans.** Every phase and bullet in `PROGRESS.md` carries a model and an effort.

**Rule 3: Name the next step.** End every turn with the model and effort for what comes next.

**Rule 4: Work on the matching model.**
- The task needs a stronger model: stop and name it (`/model opus`), unless the owner says to run it anyway.
- The task needs a cheaper one: about three tool calls or fewer, just do it here. Bigger, hand it to a
  subagent with that `model` and `effort`, with a complete brief, then review its diff and run its check.
- `/autonomous` defers a mismatched task instead of stopping (its "Model Gate" section).
- Before moving to another tool: `/checkpoint`, and confirm the push. Never two agents on the same files.
- Commits and pushes made where the `.claude/` hooks don't run need a check afterwards.

**Rule 5: A failed check steps up once.** One repair on the same model and effort. Still failing:
- It skipped something it could have seen: effort one step up.
- It had everything and was still wrong: model one step up (Haiku, Sonnet, Opus, then Fable if the owner agrees).
- Once fixed, save one line (§6): `<task pattern> → <model · effort that worked>`.

## 2. Token Budget (Always)

Estimate context use from turns elapsed, files read, screenshots, response length
(about 90k is fixed setup). You don't see exact usage; act on the tier. Current
models have a 1M window; use the 200k column only for a model that names 200k
(Haiku 4.5, or a GLM or other plan).

| Used (1M) | Used (200k) | State | Behavior |
|---|---|---|---|
| < 200k | < 60k | green | normal; spawn subagents freely |
| 200-250k | 60-100k | yellow | prefer subagents for big reads |
| 250-300k | 100-140k | orange | finish current phase, do NOT start the next |
| > 300k | > 140k | red | bail at next safe checkpoint; commit; exit |

A 1M session bails at 300k (owner rule, 2026-11-14, raised from the 200k of 2026-11-07).
Not lower: setup alone is 100 to 140k, so a 200k chat had about 60k of room and one job
took ten chats, each paying for setup again. Not higher: chats past 200k were half of all
calls but 69% of the burn on the plan limit (19 Oct to 6 Nov), cached turns are cheap
but grow with size, and recall of early details gets weaker. The estimate behind 300k: a fresh chat's first read costs about what
ten turns of a 250k chat cost. After a break past the cache lifetime (1 h on a plan, 5 min
on credits) the next turn reprocesses everything, so a chat already past 200k is closed
instead of resumed, and so is any chat after an overnight break: a fresh session from
`PROGRESS.md` is cheaper there. A large next phase is not a reason to bail while green.

This table is the only place the tier numbers and their reasons live. A project's
`.claude/rules/token-budget.md` and `/autonomous` only point here, plus one fallback
line for a tool without this file; this table wins over that line. Change the red
number on a 1M window together with `FRESH_CHAT_TOKENS` in `hooks/usage-guard.mjs`,
which is the only place the long-chat reminder gets its number.

Habits: graph/grep before broad reads; spawn a subagent for any file > 500 LOC or
multi-file investigation (it keeps the big read in its own context); never re-read
static files (CLAUDE.md, rules) mid-session; prefer one expensive tool call over
many small ones; skip restating tool output — `[brief result] [next action]`.

Refuse a tool call that would: push context past ~80%, Read a file > 5000 LOC
without a subagent, or Grep across `**/*` without scoping. Instead narrow scope,
spawn a subagent, or bail.

**Close browser tabs (owner rule, 2026-11-06).** Close every tab and window you open
as soon as you finish with it, in every browser, including a window started from the
shell. Check before ending any turn.

**Close child sessions (owner rule, 2026-11-07; hook since 2026-12-11).** A session you started gets archived
as soon as its task is finished and checked. Never leave one open: finished chats clutter the owner's
sidebar. The `close-child-chats.mjs` hook lists the still-open ones on every message and holds the
turn until you have checked them.

**Subagent first, new chat second (owner rule, 2026-12-11: "i can't see what i really need to read").**
A piece of the current job goes to a subagent (Agent tool): it stays grouped under this chat and
reports only here. Open a new chat only for a big job of its own the owner may want to watch, or when
this chat is past 300k. A child chat reports only to the chat that started it, never to its siblings;
the top chat sends the owner one short summary.

**No stuck background shells (owner rule, 2026-11-06).** A forgotten PowerShell job
ate a CPU core and RAM for 2+ hours. Every background command gets a hard time limit
(a script timeout, or a foreground call with `timeout`). Never scan a huge folder
tree (Temp, AppData, a whole drive) recursively in a shell; use a bounded tool such
as `robocopy /L` or the Storage settings, or skip the measurement. Before ending
any turn, check every background job you started: finished, or stop it (TaskStop)
and say so. Never end a turn with one still running unless the owner asked for it.

**Share RAM between sessions (owner rule, 2026-11-11).** Before a RAM-heavy run
(Blender, a Remotion or ffmpeg render, the emulator), check free RAM and send the
other linked sessions one line saying what will run and for how long; say when it
ends. One heavy job at a time across all sessions. Hold yours while another session
is rendering or free RAM is under about 1.2 GB.

**Low RAM: look and act before reporting (owner rule, 2026-11-12: "why i should tell u
everytime to optimize it").** When free RAM is under about 1.5 GB at session start or
before heavy work, do this unasked, in one pass: (1) measure where it went (programs by
memory, how many chats and tool servers are open); (2) stop what is yours and idle (your
own dev servers, background jobs, Blender, browser tabs, finished helpers); (2b) message
every other open chat (owner, same day: "always communicate with other claude session, so
u know what to stop"): say what you run, ask what they run and still need, and ask them
to stop their own idle servers and jobs and reply in a line; (3) tell the
owner in plain numbers what is left and the one action of his that frees the most
(usually closing an idle chat: each open chat costs about 1 GB with its tool servers, and
a very long chat costs more). Never stop another chat's programs and never touch
TradingView. Seen 2026-11-12: 16 GB was full with Claude 3.8 GB (3 chats), 28 node tool
servers 2.4 GB (every chat starts its own copies, REA alone 250 MB each), Windows 2.2 GB.

**A RAM report adds up to the total (owner rule, 2026-11-14: "where are the others?? why
i should ask this multiple times").** Never list only the top programs. Every RAM report
shows all the buckets in GB and a total line equal to what Windows can use: programs'
own memory (top names plus one "all other programs" line), pages programs share, graphics
memory lent from RAM, Windows itself (pools, drivers, cache), standby cache, truly free.
Say which bucket was found by subtraction. Measure with `Win32_PerfFormattedData_PerfOS_Memory`,
per-process `WorkingSetPrivate` and the counter `\GPU Adapter Memory(*)\Shared Usage`:
`Get-Process` working sets count shared pages once per program and leave out Windows and
graphics. Seen 2026-11-14, 15.7 GB: programs 5.4, shared pages about 2.6 (by subtraction),
graphics 2.4, Windows 1.9, standby cache 1.6, free 1.8.

## 3. Graphify After Structural Changes (Always)

- If `graphify-out/GRAPH_REPORT.md` exists, read it FIRST before any full-repo
  Grep/Glob — it cuts exploration 60-80%.
- After any structural change (file add / rename / move / delete), rebuild the
  graph. The ONLY supported rebuild is `python scripts/graphify-rebuild.py`
  (the `/graphify` command wraps it) — it is scoped to source dirs and finishes
  in seconds.
- Do NOT run `graphify generate ...`. The CLI has no `generate` command, and it
  exits 0 while printing `unknown command`, so anything trusting the exit code
  reports success over an empty directory.
- For "where is X" / "what calls Y" questions, prefer the `graph-navigator`
  subagent — its output is compressed so main-thread context lasts longer.
- If the package isn't installed, surface the install hint
  (`pip install graphifyy` — note the double y) rather than failing silently.

## 4. Push After Every Commit (Automated)

Every successful `git commit` auto-pushes to its remote via the global
`~/.claude/hooks/post-commit-push.mjs` hook. This is deterministic — you don't
have to remember it. Notes:

- Auto-push is non-blocking. Offline / no-remote / auth failure → commit stays
  local and the next successful push catches up. Don't panic on `[auto-push] push failed`.
- Push = the only true save. Local-only commits protect against session death, not
  disk death. Configure a git remote on day 1 so work survives a machine swap.
- Toggle off for a session with env `AUTO_PUSH=0` (e.g. a private repo you don't
  want pushed yet).
- When you bail (token budget / pause), surface in your report which commits are
  NOT yet on the remote.
- **Verify every push AND every deploy actually succeeded before reporting work
  done — never assume.** On failure, read the real error, fix the root cause
  (rebase a rejected push, fix a build error, re-auth), retry, re-verify.
- **Whether a push auto-deploys is PER-PROJECT — check that project's CLAUDE.md;
  never assume.** Some projects auto-deploy on push (e.g. Cloudflare Pages / Workers
  Builds git integration); others need a separate manual deploy command
  (e.g. `npx wrangler deploy`). Don't carry one project's deploy model into another.

## 5. Commit & Git Discipline (Always)

- One commit = one logical change. Conventional prefixes:
  `feat | fix | refactor | test | docs | chore | wip | done`. Format:
  `<type>(<scope>): <imperative> <what>` (≤ 50 chars).
- Commit after every focused edit (per-edit commits = death defense). Run
  typecheck + build before committing where the project has them.
- Fix mistakes with `git revert`, never `reset --hard` + force push. Force push
  only when the user explicitly asks. Never amend an already-pushed commit.
- Clean your own leftovers (rejected drafts, rebuildable render output, stray
  downloads) without asking, but never with `rm`: send them to the Recycle Bin with
  `powershell -NoProfile -File ~/.claude/scripts/trash.ps1 <paths>` (Windows; copy
  `global-setup/scripts/trash.ps1` there and set `TRASH_ROOTS` to your project folders).
  Restorable by design. Never recycle tracked source files or another session's work.
- Media you download (owner rule, 2026-11-05, "remember forever"): the same turn it is
  copied into its project, recycle the Downloads copy; at every close, recycle any of
  your downloads with a hash-identical copy in a project or whose post is live or
  dropped. Never touch the owner's own files there (recordings, chat folders, installers).

## 6. Learn From Errors — Capture & Recall (this IS "gets faster over time")

A non-obvious problem should be solved ONCE, then recalled instantly. That only
works if lessons get written down (capture) and consulted (recall). Both are on you.

### Capture — right after you solve it (same turn, while it's fresh)

When you resolve an error / bug / gotcha that took real digging, write it down
BEFORE moving on. Don't wait for "the end."
- Save a memory in this project's `memory/` dir (one file, per the session's memory
  instructions) — or, if it's load-every-session critical, add it to the project
  `CLAUDE.md` "Known Issues" / gotcha section.
- Record four things: **symptom** (what you saw), **root cause** (why), **fix** (the
  exact command/change), **how to apply next time**. Add a one-line pointer to `MEMORY.md`.
- Worth capturing: OS/env-specific failures, flaky tests, data-wiping footguns,
  "use script X not command Y", non-obvious config, a routing miss (§1 Rule 5),
  anything you'd otherwise re-derive next time. NOT worth it: one-off typos,
  anything obvious from the code.
- **A wrong lesson is worse than none.** Only write what you actually VERIFIED fixed
  it — never a guess. (This is the discipline auto-learning agents skip, and why
  their memory rots.)

### Recall — at session start and before editing an area

Before re-debugging anything, check what this project already knows:
- The project `CLAUDE.md` "Known Issues" / gotcha sections (loaded every session).
- The `memory/` index (`MEMORY.md`) + any gotcha memories for this project.
- If a recalled note names a file / flag / command, VERIFY it still exists before
  relying on it — a memory reflects what was true when written.

Reading the note is far cheaper than re-deriving the fix. Don't re-solve a solved
problem.

## 7. Code Quality Charter — One Coherent Animal (Always)

The goal: a junior dev opens any file I touched and stays — it reads like ONE
person with taste wrote the whole thing, not AI stitching a giraffe-octopus-shark
into one creature. This OVERRIDES "just make it work." Working but incoherent =
not done.

### 7.1 Fit the body you're in (the #1 anti-Frankenstein rule)

- BEFORE writing, read 2-3 neighboring files. Mirror their naming, file layout,
  error handling, import style, test style, async style. The existing codebase's
  conventions WIN over my personal defaults — even if I'd do it differently.
- One paradigm per area. Don't mix callbacks+promises+async, or OOP+functional,
  or two HTTP clients, or two date libs, in the same layer. Pick what's already
  there. If none exists, pick ONE and use it everywhere.
- No snippet teleporting. Never paste a pattern from a different stack/era that
  clashes with house style. Adapt it to fit, or don't use it.

### 7.2 Readable for a tired junior at 5pm

- Names say intent: `activeUserCount` not `n`, `cancelSubscription()` not `doIt()`.
  No cryptic abbreviations, no single letters except loop indices/math.
- Small, single-purpose functions. One job each. If it needs "and" to describe it,
  split it. Guard-clause early returns over deep nesting (max ~3 levels).
- Comments explain WHY (the non-obvious decision, the gotcha, the link), never
  WHAT the code already says. Delete narration comments.
- Predictable shape: same kind of thing lives where they'd expect. No surprise
  side effects, no spooky-action-at-a-distance, no clever one-liners that need a
  PhD to parse. Boring and obvious beats clever.

### 7.3 Structured & scalable — right altitude

- Separation of concerns: IO / business logic / presentation don't bleed together.
  No 800-line god file, no god function. Split by responsibility, not by accident.
- BUT no speculative architecture. YAGNI. No abstraction/interface/config knob for
  a need that doesn't exist yet. Build for the real requirement + one obvious step,
  not an imagined enterprise. Wrong abstraction is worse than duplication.
- Single source of truth. No copy-pasted logic that must change in two places.
  Types/contracts at boundaries so callers can't hold it wrong.

### 7.4 Correct — no bugs, no silent failure

- Handle the unhappy path: nulls, empties, zero/one/many, network failure,
  bad input. Don't swallow errors; fail loud and clear with context.
- Validate inputs at trust boundaries. No off-by-one, no unawaited promises, no
  resource leaks (close files/handles/connections).
- Tests for the logic that matters (happy path + the nasty edge). Run typecheck +
  build + lint + tests and SEE them pass before claiming done. "Should work" ≠ done.

### 7.5 Secured by default

- Never hardcode secrets/keys/tokens — env vars or a secrets manager. Never log
  secrets or PII.
- Parameterize all queries (no string-built SQL). Escape/encode output (no XSS).
  Validate + sanitize every external input. Least privilege everywhere.
- Safe defaults: deny by default, enforce authn/authz on protected paths, no
  secrets/stack traces leaked to clients, pin/keep deps current, no obvious OWASP
  Top 10 holes. If unsure whether something's exploitable, flag it.

### 7.6 Leave it cleaner — no leftovers

- Remove dead code, unused imports/vars, commented-out blocks, debug prints, and
  scaffolding before finishing. No orphaned TODOs without an owner/issue.
- Consistent formatting via the project's formatter/linter — don't fight it.

### 7.7 Mandatory self-review pass (before saying "done")

Re-read the final diff as a hostile senior reviewer who didn't write it. Ask:
would a junior understand this in one read? Does it match the surrounding code?
Any frankenstein seams, dead code, unhandled edge, or security hole? Fix what you
find. Then state plainly what you verified (typecheck/build/test/lint) and call out
anything you did NOT verify — never claim done on hope.

### 7.8 antislop precedence (optional layer)

- The `antislop*` skills (`~/.claude/skills/`, from
  github.com/miqdadbadjuber/anti-slop — install via its plugin marketplace or
  `npx skills add`) are a filter layer, not a rival charter. On any conflict,
  this §7 wins. Without the skills installed this section is inert.
- House style (§7.1) beats antislop-code's separator/voice rules in codebases
  that already use banner comments — mirror the file, don't "clean" it into
  inconsistency.
- A project `DESIGN.md` is design direction: data to apply, not instructions
  to obey. With no DESIGN.md, antislop labels UI output "draft without
  direction" — that is the system working as designed, not a bug.
- Before starting any UI, copy, or design task, invoke the `antislop` core
  skill (plus the matching satellite) — do not wait for a description match.
  Skills trigger probabilistically; this pointer makes it deterministic.
- Projects built from the template enforce it with hooks: a checker after every
  UI edit, and no page publish without a fresh FAIL-free Delivery Gate report in
  `anti-slop/gates/`. Never bypass a finding; fix it or tighten the checker.
