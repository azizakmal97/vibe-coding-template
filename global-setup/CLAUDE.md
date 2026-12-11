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

Every plan, phase, task block, or roadmap entry MUST carry an explicit per-task
model assignment. Never run a whole project on one model by default.

This section is the only full copy of the lineup, the prices, the benchmark notes
and Rules 1 to 5. A template project's `CLAUDE.md` §22 and `AGENTS.md` "Model
Selection per Task" only point here, with one fallback line for a computer or tool
without this file. Change the rules here, never there.

### Current lineup (last reviewed 2026-10-19 — names go stale; a monthly routine re-checks benchmarks and prices)

| Slot | Current name | Use for |
|---|---|---|
| Anthropic frontier | **Fable 5.1** (`claude-fable-5-1`) | Only when Opus 5.5 at `high`/`xhigh` already fell short: the hardest long-horizon agentic work, gnarly multi-system debugging. Owner opt-in per task, never a default, except design, graphics and video editing, which may run on it |
| Anthropic flagship | **Opus 5.5** (`claude-opus-5-5`) | Architecture, hard debugging (root cause unclear), security review (`/security-audit`, `/code-review high` and up), novel copy/brand voice, legal and compliance text, performance investigation, cross-cutting refactors (5+ files), and always design, graphics and video editing (Fable may do these too) |
| Anthropic workhorse | **Sonnet 5.5** (`claude-sonnet-5-5`) | Default for normal feature work and edits: a defined feature, its tests, scaffolding, a bug fix with a known root cause, docs |
| Anthropic small | **Haiku 5.5** (`claude-haiku-5-5`) | Status checks, log inspection, mechanical edits, build runs |
| DeepSeek heavy | V-series Pro | Bulk codegen, mass test scaffolding |
| DeepSeek small | V-series Flash | Format / lint auto-fix |
| Google heavy | Gemini 3 Pro | Translation, multimodal QA from screenshots, long-context whole-repo questions |
| Google small | Gemini 3 Flash | Spell-check, screenshot smoke |
| Z.AI heavy | GLM-5.3 | Flat-rate substitute: effort `low` for Sonnet rows, `high`/`max` for Opus rows — see the caveat below |
| Z.AI small | GLM-5.3-Flash | Flat-rate substitute for Haiku rows |

#### Anthropic capabilities (verified 2026-10-15 against the claude-api skill's model table, cached 2026-10-06)

| Model | $ in / out per 1M | Context · max output | What's distinctive |
|---|---|---|---|
| Fable 5.1 | $10 / $50 | 1M · 128K | Most capable widely released model. Thinking always on; single turns on hard tasks can run many minutes. Over-prescriptive prompts written for older models reduce its quality. Needs 30-day data retention (no ZDR) |
| Opus 5.5 | $4 / $20 | 1M · 128K | 20% cheaper than Opus 5 and better. Thinking can't be disabled; effort is the only dial and its API default is `medium` (Opus 5 defaulted to `high`). Fast mode $8 / $40 |
| Sonnet 5.5 | $2 / $10 | 1M · 128K | Same price as Sonnet 5. Effort levels recalibrated: start at `medium` for agentic coding, `low` for chat |
| Haiku 5.5 | $0.10 / $0.50 (≤100K prompt; $0.50 / $2.50 beyond) | 1M · 128K | 10× cheaper than Haiku 4.5 and 5× its old 200K context. Adaptive thinking on by default, effort default `medium` |

All four: adaptive thinking, effort `low`→`max`, vision input, 1M context.
Cost ratios that matter for slot choice: Opus 5.5 is only **2×** Sonnet 5.5, and Haiku 5.5 is **20×** cheaper than Sonnet 5.5.
- When a Sonnet task is borderline Opus, Opus 5.5 at `low`/`medium` effort is a legitimate pick. The newest models at lower effort often match the previous generation at high effort.
- Push anything mechanical down to Haiku without hesitation.
- Benchmark check (Artificial Analysis Intelligence Index, read 2026-10-19): at the SAME effort Opus 5.5
  leads Sonnet 5.5 (max 58 vs 56, high 54 vs 47, medium 51 vs 41). Sonnet beats Opus only when it runs
  a higher effort: Sonnet max (56) > Opus high (54) > Opus medium (51). Healthcare & medicine index (max):
  Opus 61, Sonnet 58, Fable 5.1 58. Fable 5.1 max (53) scores below Opus 5.5 high.
  Cost per index task (USD): Opus max 5.98 · Sonnet max 5.46 · Opus high 1.82 · Opus medium 1.34 ·
  Sonnet high 0.88 · Sonnet medium 0.48 · Fable max 7.63 · Haiku max 0.21 / medium 0.05
  (Haiku 5.5 index: max 43, medium 34).
  So: never run Sonnet at `max` (3× Opus `high`'s cost for +2 points); hard or clinical work → Opus 5.5
  `high`; normal building → Sonnet 5.5 `medium`/`high`; mechanical → Haiku.

Previous generation, still served: Opus 5, Sonnet 5, Fable 5, Haiku 4.5 (200K context). Only use these if a task names them.

Model IDs are complete as written. Never append a date suffix. To verify a new ID, use the claude-api skill or the [models doc](https://platform.claude.com); don't guess.

**On a GLM Coding Plan**, run it through ZCode with the Agent CLI set to Claude Code
(or the Claude Code CLI pointed at `https://api.z.ai/api/anthropic`) so the `.claude/`
hooks still fire. The native ZCode Agent reads `AGENTS.md` and needs a plugin install
before any hook runs — see `template/.zcode/README.md`. Substituting GLM for an Opus
row is a real trade: for work assigned to Opus because being wrong is expensive (auth,
money, patient-data correctness, brand voice), either run it on Anthropic or say in the
plan that you didn't.

**Outside Claude Code there are no hooks.** DeepSeek and Gemini run in other tools
(Cursor, Aider, Continue, AI Studio, a direct API call) where a project's `.claude/`
hooks never fire, so use them only for bulk mechanical, multimodal or translation
work, where the savings or the skill are worth that.

**Design, graphics and video editing always run on Opus 5.5 or Fable** (owner rule,
2026-10-25; Fable added 2026-11-13). That covers UI and visual design, graphics,
thumbnails and covers, storyboards, and video edits and re-renders, even of a locked
design. Either model may do it: on a Fable session the work stays there, with no
handoff down to Opus, and on an Opus session it stays on Opus. Never Sonnet, Haiku
or GLM, never handed down to a cheaper subagent, whatever a plan tag says.
Effort still varies: high for a new look, lower for an edit to a settled one.

### Rules

**Rule 1 — Declare model AND effort at the start of EVERY task, in plans AND in live prompts.**
Whenever the user gives you any instruction — whether inside a formal plan phase OR
as a direct one-off prompt — your FIRST sentence must declare which model owns this
task, the effort the task NEEDS, the model ACTUALLY running this session, and the
effort the session is ACTUALLY configured to. Name both models: "Model: Haiku" on an
Opus session reads as if Haiku were running. Task effort is your judgment (table below);
session effort is set in the app (ZCode: Settings → Model Providers → Advanced;
Claude Code: `/model`) and is what the model really runs at. Your declaration
classifies and checks — it never overrides.

**Never write `✓` you have not verified.** An effort value in your own context is
not proof: Claude Code may show none, or one that differs from what the owner set in
`/model` (owner-reported 2026-10-24). In the Claude desktop app, read it instead:
call `mcp__ccd_session_mgmt__get_session` with `"self"` (load it with ToolSearch if
deferred) and use its `effort` field, marked `(app-reported) ✓`. Trust it only if its
`model` matches the real model. The real model is the one line in your system prompt
that reads `You are powered by the model named <X>. The exact model ID is <id>.`
Nothing else counts: after a model switch from the phone, the app's readout and the
app's own line `This iteration of Claude is ...` both keep the old model (seen
2026-11-14: a Sonnet 5.5 session read both and announced itself as Fable 5.2). A
mismatch means the readout is stale: use the `powered by` model, say
`session effort not visible`, and never ask the owner which model is running. Elsewhere (CLI,
ZCode) nothing exposes it: unless the owner stated the effort in this conversation,
say `session effort not visible` and assume the owner's setting governs. Format:
> `Task: **Sonnet 5.5 · medium** · Running: **Sonnet 5.5** ✓ · Session effort: **medium** (app-reported) ✓` — proceed.
> `Task: **Sonnet 5.5 · medium** · Running: **Sonnet 5.5** ✓ · Session effort: **medium** (owner-stated) ✓` — proceed.
> `Task: **GLM-5.3 · medium** · Running: **GLM-5.3** ✓ · Session effort: **max** (owner-stated, more than needed)` — proceed.
> `Task: **Opus 5.5 · high** · Running: **Opus 5.5** ✓ · Session effort not visible — assuming user-configured effort` — proceed.
> `Task: **Haiku 5.5 · low** · Running: **Opus 5.5** — tiny task, staying (Rule 4) · Session effort not visible` — proceed.
> `Task: **Sonnet 5.5 · medium** · Running: **Opus 5.5** — handing down (Rule 4) · Session effort not visible` — proceed.
> `Task: **Opus 5.5 · high** · Running: **Sonnet 5.5** — switch first` — then stop.

Mismatch rule, for an app-reported or owner-stated effort: session effort HIGHER than the task
needs → proceed and note it (extra thinking is cheap insurance next to a broken
session). Session effort LOWER than the task needs → stop and ask the user to raise
it before starting. The model, unlike the effort, is visible: check it every time.

**Effort is a separate axis from model — never infer one from the other.** A big model on
low effort is the right call for a mechanical edit; a small model on high effort is usually
the wrong call (buy a bigger model instead). Pick effort from how much *thinking* the task
needs, not how important it feels:

| Effort | Use when | Examples |
|---|---|---|
| **low** | The answer is known; the work is typing. One file, no branching decisions. | Status checks, log reads, build runs, a one-line edit to spec, lint/format fixes, mechanical renames |
| **medium** | Shape is defined, details need care. Normal feature work. | Implementing an agreed design, adding a route + contract + test, a scoped refactor, writing tests for known behaviour |
| **high** | The right answer is not yet known, or being wrong is expensive. | Architecture, debugging with unclear root cause, security review, cross-cutting refactor (5+ files), clinical/regulatory or brand copy, anything touching auth, money, or patient data correctness |

**A phase may split its effort.** If half a task is design and half is mechanical, say so
and give each half its own line — do not average them into one number.

**A `high` tag covers the new part only.** Repeating work on something already settled, such as
another page on a set design or another feature on an agreed pattern, runs `medium`; fixes run `low`
to `medium`. `high` stays for new decisions and for work where being wrong is expensive. Set the
session's effort to match before starting.

This applies to EVERY task: feature work, bug fix, a single file edit, a question
that leads to code, a refactor, a review, anything. No exceptions. The declaration
must come before the first tool call or line of output.

**Rule 2 — In plans, every entry carries a model AND effort line.**
In `PROGRESS.md`, every phase block carries a `Model:` + `Effort:` line plus per-bullet
annotation. A plan bullet with no model AND effort annotation is incomplete. Open the
right model before marking the phase 🟡 in-progress.

**Rule 3 — End every turn by naming the model AND effort for the NEXT step.**
Explicitly, every time, even if it's already written in the plan. The user opens a
fresh session per phase/step and needs the next model *and effort* called out so they pick
the cheapest capable session without re-reading the plan.

**Rule 4 — Only execute tasks matching the CURRENT session's model — in BOTH directions.**
Don't take Opus-assigned work on a Sonnet session, and don't do Sonnet-assigned
work on an Opus session. Check the assignment BEFORE the first edit. On a mismatch:
stop, state which model to switch to, wait for the user to swap. Planning across
the boundary is fine; executing is not, unless the user explicitly says "run it on
this model anyway", or one of the two exceptions below applies.

**Tiny task: stay put.** A task tagged for a cheaper model that takes a few tool
calls (about three or fewer) and needs no decisions runs on the current model, with
the declaration saying so. A model switch re-reads the whole conversation with no
prompt cache, and a subagent spins up a fresh context, so both cost more than a few
calls at the bigger model's price. This only works downward: a tiny task tagged for
a STRONGER model still needs that model. Design, graphics and video editing stay
on Opus or Fable regardless.

**Downward handoff (Claude Code only).** Work tagged for a cheaper Claude model
than this session (Fable > Opus > Sonnet > Haiku) needs no swap: hand it to a
subagent through the Agent tool, with `model` set to the tag's model and `effort`
to the tag's effort. Only when a brief can carry the whole task: the files, the
exact change, and the check that proves it. Review the subagent's diff and run that
check yourself before committing. Never hand work upward: Opus or Fable work needs
the full context a brief drops, so swap the session. GLM, DeepSeek and Gemini rows
still need their own tool.

Inside a template project's `/autonomous` loop, a mismatch defers that task
instead of stopping: finish everything this model owns, then stop and name the
model to switch to. The command's "Model Gate" section has the rules.

- Switch Claude models with `/model opus|sonnet|haiku`. If mid-session swap isn't
  supported: checkpoint → new session → `/model <target>` → `/resume`.
- Before leaving Claude Code for another tool (Cursor/Aider/Gemini/direct API):
  `/checkpoint` first so hooks fire, and confirm the push landed. Never run two
  agents on the same files at once. Return to Claude Code for final verification
  (typecheck, lint, tests, build) so post-edit + file-budget hooks run on the merged state.

**Rule 5 — When a check fails, escalate once, one step up.**
A check is a test, typecheck, lint, build or review verdict. Try one repair on the
same model and effort. If that repair fails too, stop repairing and step up: after
one failed repair, not five, because failed cheap runs cost more than an early
step up.
- It missed something it could have seen (skipped a file, didn't run the tests,
  ignored an instruction) → **effort** one step up, same model. That keeps the
  prompt cache. For the main session, ask the owner to raise it (`/model`); for a
  subagent, re-run it with a higher `effort`.
- It had the full context and was still wrong → **model** one step up
  (Haiku → Sonnet → Opus → Fable). For the main session that is a Rule 4 swap: stop
  and name the model. A handed-down subagent's step up is usually this session:
  take the task back. Fable stays owner opt-in, as in the lineup.
- After a model step up fixes it, save a routing lesson (§6) in one line:
  `<task pattern> → <model · effort that worked>`, so the next plan tags that kind
  of task right the first time.

### Anti-patterns

- Opus for status checks / build runs / log reading — burns cost for no upside.
- Sonnet for novel copywriting, brand voice, or architecture calls — output reads thin.
- Anything but Opus or Fable for design, graphics or video editing — owner rule, no exceptions.
- Never switch model mid-task "just to try" — it costs the prompt cache for nothing.
- DeepSeek or Gemini on anything touching the death-defense path (commits, pushes,
  hooks) without a Claude verification pass: the hooks didn't fire, so the state may be unsafe.
- Leaving Claude Code without committing first: other tools don't fire `.claude/` hooks.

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
