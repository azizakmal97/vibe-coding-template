# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/), and this project adheres to
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- **A Chrome window left blank is closed.** `close-finished-chrome-groups.ps1` now closes a window that holds only blank tabs, also the last one: Chrome puts a blank tab in place of the last page a chat closes, and that window stayed open. It waits 3 seconds and leaves a window in front alone while the PC is in use. Owner request, 2026-12-25.
- **Each project carries its own self-check, product page and threat model.** New `.claude/skills/verify/` (how to run this project, what to look at, what must never happen while checking), `docs/PRODUCT.template.md` and `docs/THREAT_MODEL.template.md`. `AGENTS.md` rule 18, `/done-check`, `/spec` and `/security-audit` point at them, and `/update-template` never overwrites a filled recipe. From Boris Cherny's tips of 2026-12-24; owner (2026-12-25): "do what u recommend".
- **The graph rebuild opens no terminal window and runs once.** `graphify-bootstrap.mjs` starts its helpers hidden and a lock stops several chats from rebuilding the same graph at the same time. Owner (2026-12-23): "I don't want to see blank terminal appearing".
- **The antislop checker also checks a string.** `antislop-check.mjs` exports `textFindings(text, rules)` and `loadProjectRules(folder)`, so a job can check a comment or reply before posting it with the same rules; checking files works as before. Owner (2026-12-23): automatic comments had em dashes.
- **The next chat starts where the last one said.** `/close` must give the owner the same next step as `PROGRESS.md`, and ask for any yes it still needs before closing. `/autonomous` asks for a waiting yes before it picks other work. Owner (2026-12-22): a chat promised one task and the next chat did another.
- **Shorter model rules, Opus 5.6 and Sonnet 5.6.** `global-setup/CLAUDE.md` §1 drops the price, benchmark, DeepSeek, Gemini and GLM tables (about 11,000 characters in every chat). Sessions on the owner's non-Claude launchers skip the Claude model rules and just do the work. The project pin is `claude-sonnet-5-6`. Owner, 2026-12-22.
- **`production-readiness.md` loads only when needed.** It has `paths:` now (server, database, deploy files) instead of loading in every chat, which cost about 3.9k tokens each time, also in repos with no server. The commands and `AGENTS.md` rule 14 still open it by name. Owner (2026-12-22): new chats load too much context.
- **Chats close their finished child chats.** New global hook `close-child-chats.mjs` (UserPromptSubmit + Stop, registered by `register-hooks.mjs`) lists the chats a chat started that are still open and holds the turn until it has checked them. Owner (2026-12-11): finished chats cluttered the sidebar. Global rules add "subagent first, new chat second": child chats report only to the chat that started them.
- **Human figures need natural dressed proportions.** The motion, video and Blender skills ban tube/capsule bodies and stick arms in reels; use approved dressed artwork and check every human at full size.
- **Night block removed from usage guard.** Owner request (2026-11-28). `shouldBlock()` now always returns false. Long-chat and pace-check warnings remain.
- **New `/close` wording.** Owner's words (2026-11-21): the command and skill description now reads "Update all related files and do proper closing before i close and delete this session and start on new session, so the new session get the context to continue." Changed in every active repo too.
- **Short replies by default.** Owner rule (2026-11-19): no essays. A new output style, `.claude/output-styles/owner-short.md`, is on in `settings.json` (answer first, about 5 short plain lines, no recap), and `user-prompt-owner-rule.js` repeats it with every message. `AGENTS.md` rule 17 covers other tools, and `/update-template` now copies `output-styles/`. Rolled out to all 13 active repos.
- **Design, graphics and video editing may run on Fable too.** Owner rule (2026-11-13): these now run on Opus 5.5 or Fable. A Fable session keeps design work instead of handing it down to Opus. Still never Sonnet, Haiku or GLM, and never handed down to a cheaper subagent.
- **Recursive delete is no longer blocked.** The `rm -rf` deny-list entry and the `validate-command.js` hard block were removed at the owner's decision on 2026-11-11. Every other block (force push, hard reset, destructive SQL, secret-file reads) is unchanged.
- **One travel direction no longer means one camera move.** `motion-design`: it covers cuts between scenes only; each scene gets its own move, and no picture source runs more than 3 scenes in a row.
- **Illustrator scripts run with no confirm dialog.** `global-setup/scripts/run-illustrator-jsx.ps1` runs a .jsx through COM; `poster-design` says never to pass a .jsx on the Illustrator command line.
- **Replies never name other people's group, date or agency.** `social-growth` reply rules: answer the feeling, not the logistics.
- **Fresh chat at 300k, not 200k.** The token tiers on a 1M window now reach red at 300k (green under 200k, orange from 250k). A 200k chat had about 60k of room after setup, so one job took ten chats that each paid for setup again; a chat already past 200k is still closed after a break longer than the cache lifetime. The usage-guard hook's notice follows the same number.
- **Token tiers live in one global place.** The tier table and its reasons are now written only in `global-setup/CLAUDE.md` section 2, next to a note that `FRESH_CHAT_TOKENS` in `usage-guard.mjs` changes with it. A project's `token-budget.md` points there and keeps one fallback line of numbers for a computer or tool without the global setup; `/autonomous` points there and repeats no numbers. That fallback line is still a second copy, so it is kept to one line marked as fallback: the next change is one global edit with no `/update-template` run, and a fallback that lags only matters where the global rule is missing.
- **Model rules live in one global place.** The lineup, prices, benchmark notes and Rules 1 to 5 are now written only in `global-setup/CLAUDE.md` section 1. A project's `CLAUDE.md` §22 points there and keeps only what is its own (the Sonnet pin, the `Model:` and `Effort:` lines in `PROGRESS.md`, a slot for its own overrides); `AGENTS.md` "Model Selection per Task" points there and carries the one fallback line (which slot for hard, normal and mechanical work, the GLM substitutes, and that every plan bullet has a model and an effort) for a computer or tool without the global setup. Before the cut, what only the template copies said moved into the global section: legal text, performance work and 5+ file refactors on Opus, the GLM effort per row, the Haiku index scores, opening the right model before a phase goes 🟡, no hooks outside Claude Code, confirming the push and never two agents on the same files, and two anti-patterns. `/autonomous`, `/next-phase`, `/security-audit`, `rules/memory.md` and `PROGRESS.md` now point at the global rule instead of `CLAUDE.md` §22. A monthly lineup change is now one global edit with no `/update-template` run.
- **Fresh chat at 200k, not 500k.** The token tiers on a 1M window now reach red at 200k, because chats past that size were half of all calls but 69% of the burn on the plan limit.
- **Effort follows the work, not the phase tag.** A `high` tag covers the new part only: repeat work on something settled runs `medium`, fixes and re-renders `low` to `medium`, and `high` stays for new decisions and work where being wrong is expensive.

### Added
- **`/close` refreshes the graph.** Step 1 now runs `scripts/graphify-bootstrap.mjs` after the session's commits when the repo ships it. The script self-skips on a fresh graph (under 7 days, same source files) or fewer than 50 source files, so it costs nothing; it catches repos whose commits happened outside Claude Code, where the SessionStart and post-commit hooks never fire.
- **The antislop checker flags a comma before a Malay joining word.** `antislop-check.mjs` now fails on ", dan", ", atau", ", serta", ", untuk" and ", oleh" (rule `MALAY`). The owner's rule lived only in prose, so it kept slipping through.
- **The global rules carry the owner's laptop-only rules.** `global-setup/CLAUDE.md` now holds the Malay comma rule, close browser tabs, close child sessions, no stuck background shells, share RAM, low RAM and the full RAM report. They existed only in the installed copy, which a re-run of `setup.ps1` would have overwritten.
- **Optional usage guard.** `.\setup.ps1 -UsageGuard` stops new messages from 11:30pm to 6am (start with "urgent" to override; /close, night jobs, the app's resume after a plan-limit reset and chats started by another chat all pass) and warns on long chats and weekly pace. Off by default.
- **`content-method` skill.** One method for every brand repo: the same commands, the viral gate, a required `look:` line per post, the owner's yes on a reel script, and a nightly job that builds approved reels on the engine.
- **`poster-design`: every cover comes from Google Flow.** A new picture per cover, with the text set in code.
- **`database.md`: two Cloudflare D1 traps.** The compound SELECT limit, and how to change a `CHECK` on a referenced table.
- **`/deploy`: chain the deploy with `&&`.** A failed gate or commit can no longer be followed by a deploy.
- **`docs/HEADLESS_JOBS.template.md`: how to run unattended agent work.** One fresh `claude -p` per job, started by a scheduler, with the nine rules that keep it reliable.

### Fixed
- **New projects get the short-replies style.** `.claude/output-styles/owner-short.md` was in neither setup list, so `settings.json` named a style that was never copied.
- **A session switched from the phone no longer announces the old model.** The phone's model switch does apply, but the desktop app keeps showing the old model in two places: its `get_session` readout and its own system prompt line `This iteration of Claude is ...`. A Sonnet 5.5 session read both, announced itself as Fable 5.2 at high effort and took Fable work. The rules (`global-setup/CLAUDE.md`, `template/CLAUDE.md`, `/autonomous`, `user-prompt-owner-rule.js`) now name the one line that is always right: `You are powered by the model named <X>.`
- **The ZCode sync no longer drops ZCode's shell tool names.** `sync-zcode.mjs` widened only a matcher that was exactly `Bash`, so the `Bash|PowerShell` matcher would have regenerated the post-commit hooks without `Shell|Terminal|RunCommand`. It now widens each tool in the matcher.
- **Commits made in PowerShell now auto-push.** The post-commit hooks were registered for Bash only, so on Windows a PowerShell commit stayed local. Re-running `setup.ps1` updates an existing install.
- **A session no longer trusts a stale model readout.** `get_session` can lag behind the real model when a session is started or changed from the phone: a session running Haiku read back Opus at high, then stopped to ask the owner which model it was on. The system prompt's model now wins, a mismatch means the effort is not visible, and the owner is never asked.
- **Sessions read their effort in the desktop app instead of saying "not visible".** `/autonomous` still told agents that any effort the owner did not state counts as not visible, so those sessions never called `get_session`. It now says to read it first, and `user-prompt-owner-rule.js` repeats that on every message.
- **Hooks no longer crash in a project whose `package.json` says `"type": "commonjs"`.** The `.js` hooks use `import`, so Node refused to load them and every one failed quietly, including auto-push and the session resume banner. New `.claude/hooks/package.json` marks that folder as ES modules.
- **New projects get `/close` and the graph hook.** `close.md` and `post-commit-graphify.js` were in neither setup list, so `settings.json` called a hook that was never copied.
- **The graph no longer goes missing or stale after structural changes.** `graphify-bootstrap.mjs` only counted files under `src/ lib/ app/ worker/ packages/ apps/`, so a project whose code lives in another folder (anim-forge: `animforge/`) never reached 50 and never got a graph, and a graph under 7 days old was never rebuilt after files were added. It now counts source files anywhere in the repo and rebuilds when the source-file list changes (`graphify-out/.source-files`). New `post-commit-graphify.js` (Claude settings, ZCode hooks, ZCode installer) re-runs it after every commit, detached, so nothing depends on anyone remembering. Existing projects get it via `/update-template`.
- **Applying the template to an existing project no longer overwrites its `CLAUDE.md` or `PROGRESS.md`.** `pick-preset.mjs` copied the preset `CLAUDE.md` (and `file-budgets.json`, `commands.json`, CI files) over existing ones, and `init-progress.mjs` rewrote any `PROGRESS.md`, despite setup's "exists, skipping". Both now skip project-owned files. Found while adopting the template in omfshsr-ig, reel-engine and smart-trading (restored from git before commit).
- **`sync-zcode.mjs` strips `$CLAUDE_PROJECT_DIR/` from hook paths**, so ZCode runs the project's own hook instead of falling back to the global copy.

### Added
- social-growth: every post names one reason a stranger would keep or send it (stress, awe, surprise, story, mistake, belonging, useful), based on evidence that awe and anxiety spread while sadness alone does not, rotated so useful posts never become the default. The cover and first words carry the reason, and a name the viewer does not know never leads. Two new hook formulas (The Dread, One Chance). The hook score no longer marks down story and awe hooks for not saying "you".
- **`/spec` and `/done-check` run by themselves.** The owner is not a coder and would never type them, so the new `user-prompt-owner-rule.js` reminds the agent on every message to run both unasked. A real test showed a session-start reminder was read and ignored. `/spec` asks only plain questions, with its own pick when the owner doesn't know. The reminder alone was not enough for `/done-check`, so the new `stop-done-check.js` holds the turn open when code changed after an agreed spec was last checked. `pre-commit-checkpoint.js` blocks `done(<phase-id>)` on a phase with a spec until `/done-check` has written PASS into it, and now also sees `git add ... && git commit`.
- **`/spec` and `/done-check`: a feature starts from a short written spec and is checked against it before it is called done.** Until now `/new-feature` jumped to types and code, and "done" only meant the tests passed, so a feature could pass every test and still miss what was asked. `/spec` writes `specs/<slug>.md` (stories ranked P1 to P3, numbered Given/When/Then tests, edge cases, out of scope, at most 5 questions asked one at a time); `/done-check` marks each item met, partial or missing with `file:line` evidence, turns gaps into plan bullets, and only `DONE-CHECK: PASS` allows `done(...)`. Wired into `/new-feature`, `/next-phase`, `/autonomous`, `PROGRESS.md` and CLAUDE.md §21. Ideas adapted from github/spec-kit (MIT).
- **`/close` in every project** (`template/.claude/commands/close.md`, global skill `global-setup/skills/close/`): one word instead of a long closing prompt. It commits and pushes every repo the session touched, updates PROGRESS.md, CHANGELOG and docs, saves memory, stops background jobs and ends with a SAFE TO CLOSE line. Why: the owner's closing prompt kept catching changelog and memory updates that ordinary task endings skipped.
- **Session effort read from the desktop app.** Rule 1 (`global-setup/CLAUDE.md`, `template/CLAUDE.md`, `/autonomous`) now calls `mcp__ccd_session_mgmt__get_session("self")` and marks its `effort` `(app-reported) ✓`. Only the CLI and ZCode still say `session effort not visible`.
- **Token tiers sized for 1M context** (`rules/token-budget.md`, both `/autonomous` copies, global §2): green < 200k, orange from 350k, red from 500k, with a 200k column kept for models that name 200k. A large next phase is no longer a reason to bail while green. The reason given is the cache: cached turns are cheap but grow with size, and a break past the cache lifetime (1 h on a plan, 5 min on credits) reprocesses everything, so start a fresh session after an overnight break.
- motion-design, video-studio, blender-3d: method notes from scenario-labs/skills (MIT): at most 3 full-frame flashes a second, caption QA on both sides of each change, sync measured on the final file; mux with `-t` not `-shortest`, alpha only in WebM or ProRes 4444, one LUT grade on the master; `--python-exit-code 1` on headless Blender, no headless mask fill or mesh filter, and a GLB check before a three.js scene.
- social-growth: the send line names a group most viewers are in or know, never a narrow one tied to a date, permit, booking or one event, which gets almost no sends.
- motion-design: glow, particles and bloom are allowed when they carry meaning at film quality; only cheap versions (flat sprite dots, a halo round everything, idle specks) stay banned.
- video-studio, poster-design and the simplicity rule: stop every local server, watcher or background render you started before reporting, failures included, and prefer opening a local file directly over serving it.
- social-growth: reply passes 30 and 60 minutes after each post, yt-dlp to study outlier reels frame by frame (method only, never re-uploaded), and comments are read from the inbox, the comment manager and each post, because a TikTok profile grid leaves out photo posts.
- video-studio: when Google Flow hits its credit or daily limit, carry on in another Chrome profile signed in to a different Google account instead of falling back to stills.
- video-studio: every video also ships a layered After Effects project or Premiere FCP XML timeline so the owner can hand-fix small slips; the hand fix still passes the review gate and its lesson goes back into the job files.
- motion-design: §6b long-form video rules (mixed picture sources, scale figures, presenter, overlay and contrast checks, word-synced text, one route per journey, no dead air, frame-by-frame cut check, full-watch gate before approval).
- **`video-studio`: `scripts/slideshow_reel.py` turns carousel slides into a looping 9:16 reel cut** (slides untouched over a blurred copy, no flat borders), and **`social-growth`: Instagram rules** (post carousels as reel cuts, a send line naming the person, sticker Stories, hashtag counts per platform).
- **`social-growth`: what a new TikTok account's numbers showed.** Practical "how do I" posts beat fact posts by 3 to 15 times; a follow-gated freebie converts about 6 times better than "save this"; growth-stage reels are 20 to 30 s with the payoff on frame 1, because long reels lost most viewers at second 2; read watch time, completion and new followers per post. Also the FYP research rules: a 70% completion gate before longer reels, never deleting live posts, own files only, no same topic twice a day, replies in the first hour.
- **`blender-3d`: check where the anatomy is mapped, and make labels land on their structure.** An orthographic check against the model's own structures, and leader-line anchors taken from each structure's geometry, zoom-checked. **`poster-design`:** Flow can't follow a described anatomic path, so generate the hero without it and draw the structures in code.
- **`video-studio`: research a viral sound for every post.** Topic search, use count from the sound page, never one of the last 5 posts, written in the brief; the For You list and saved favourites are only a fallback.
- **`poster-design`: Flow's "unusual activity" message is a usage cap, so retry**, and how to widen a picture with an outpaint plus a feathered merge of the original pixels.
- **`motion-design`: a presenter's hands stay whole.** A talking character keeps both arms and all ten fingers inside the frame with a margin in every pose and frame; poses are made on a wider canvas, never cropped.
- **`social-growth`: owner-approved daily engagement.** A project can run a paced daily engagement job (replies, follows where the owner allows them, comments, one Story) once the owner sets the numbers. It keeps caps, stops at an action block and uses no bots. This replaces "never automate engagement", which contradicted the owner's explicit request.
- **Owner rules go where the work reads them** (`template/.claude/rules/memory.md`). A
  rule stated in chat is written the same turn into the command, skill or `CLAUDE.md` line
  that decides the behaviour, with any contradicting line removed. Subagents get every
  rule in their first brief, and an ambiguous note gets a one-line question. The section
  also adds efficiency habits: reuse approved work, measure instead of guessing, preview
  the risky part, run the expensive step once. Why: rules kept only in one session's
  memory never reached the jobs, so the owner had to repeat them for days.
- **Media skills synced** (`global-setup/skills/`): Flow first for pictures and video, with
  a code or Blender fallback; never reuse a photo; a high design bar; close every browser
  tab you open; download only the Flow result you use; a method for talking cartoons of a
  real person; and the work-efficiently rule.
- **Global `social-growth` skill: hooks, outlier research, captions and replies for
  Instagram and TikTok.** New `global-setup/skills/social-growth/`, adapted from
  Jakeschincariol/instagram-agent-skill (MIT): the 26 hook formulas and the five-check hook
  score done by hand, outlier research (views over the account's own median) read in Claude
  in Chrome with no API or scraping service, the caption line before "more" on each
  platform (TikTok photo-post title 90 characters, description 4,000, a sound on every
  photo post), carousel copy, comment-reply triage with every draft approved by the owner
  and no automated engagement, and reading insights by outlier multiple and sends per reach.
  It links to `video-studio`, `motion-design` and `poster-design` instead of repeating them.
  `setup.ps1` installs it with the other media skills and the session-start sync keeps it
  current. Why: reach was being planned from raw view counts and guesses, not from evidence.
- **Global media skills: one shared method for videos, motion, 3D and posters.** New
  `global-setup/skills/video-studio/` (Blender scenes, Kokoro VO, numpy music and SFX,
  After Effects by script, encode), `motion-design/` (retention structure, VO-timed beats,
  GSAP recipes and HyperFrames registry items, banned effects, sound cues), `blender-3d/`
  (headless Blender, the render review gate, the AI-3D flaw catalogue, TRELLIS, toon look,
  glTF and Blender gotchas) and `poster-design/` (designed covers, one cover safe area,
  text in code, Flow / Nano Banana Pro prompting, contact-sheet review). `setup.ps1` installs
  them like `update-template`, backing up the old file as `.bak`. One cover rule for every
  brand: text inside the centre 1080x1350 of a 1080x1920 cover; one safe-zone set (top 270,
  bottom 420, right 120 px). Every skill keeps the owner rule that design, graphics and video
  editing run on Opus 5.5 only. Why: three projects carried the same method in local skills
  and drifted (two cover crops, four safe-zone sets); each now keeps only its brand rules.
- **`/security-audit`: a verified, full-repo security audit.** New skill
  `template/.claude/skills/security-audit/` (`SKILL.md`, `CHECKLISTS.md`, `NOTICE.md`)
  and command `.claude/commands/security-audit.md`. Recon writes a system map and a
  coverage ledger (surface × attack class). Hunters run in parallel. Every candidate
  must name a principal, input, control, crossed boundary, affected resource and result,
  and then goes to a fresh verifier that tries to refute it. Verdicts are `confirmed`
  (only these get a severity), `needs_validation` (an exact owner check, no severity)
  or `rejected` (kept so later runs do not repeat it). The report and `findings.json`
  go to `docs/security/` (`.security-audit/`, gitignored, for public repos), and the
  fixes become a `SEC-<date>` phase in `PROGRESS.md` with model and effort per bullet.
  Source and existing tests only: the audit never calls a deployed app, a production
  database or a provider API. Finding IDs come from OWASP Top 10:2025, API Top 10:2023,
  LLM Top 10:2025 and CWE. The checklists add Workers/Hono/D1/R2, Supabase RLS, Next.js,
  React, AI/MCP tool and GitHub Actions items. The method is adapted from
  cloudflare/security-audit-skill (MIT, notice kept). A few checklist ideas come from
  mukul975/Anthropic-Cybersecurity-Skills (Apache-2.0), rewritten, with nothing copied
  or installed. Why: the old `security-auditor` checklist reported "missing best
  practice" items as vulnerabilities and nothing verified them, so real findings drowned.
- **`security-auditor` agent: review / hunter / verifier modes, the candidate gate,
  `model: opus`.** Review mode keeps the old checklist and adds NEEDS OWNER CHECK and
  HARDENING NOTES sections, so hardening advice stops being reported as severity.
- **Wiring.** `/audit` Part 1.3 summarises the latest security report and roadmaps a
  `/security-audit` when it is missing or stale. `/pre-publish` refuses SAFE TO PUBLISH while
  `docs/security/` holds an unfixed confirmed finding. `ensure-gitignore.mjs` adds
  `.security-audit/`. The `AGENTS.md` model table row and both setup scripts are updated.
- **Rule: more free-tier read lessons.** `database.md` "Read Budgets" now also covers: never defeat an index (function on a column, `LIKE` month filters, `EXPLAIN QUERY PLAN` check), measure per-query insights before fixing, the daily cap is shared by every database on the account (a neighbour or demo copy can stop the app, and migrations fail while capped), polling multiplies reads, and no `INSERT OR REPLACE` inside triggers. `AGENTS.md` and Copilot rule 15 mention the first and third. Found from omfs-system history (2026-07 and 2026-10) and a SpendKu cap alert caused by another project.
- **Rule: price aggregate reads against free-tier caps.** New "Read Budgets" section in `template/.claude/rules/database.md`, pointers in `production-readiness.md`, `template/AGENTS.md` rule 15 and the plain-language readiness doc. Cause: a clinic app on Cloudflare D1 free tier hit its 5M-reads/day cap (history-sized COUNTs recomputed on every save). Found from omfs-system.
- **Global files follow the template automatically.** New global SessionStart hook
  `global-setup/hooks/session-start-template-sync.mjs`: each session it asks GitHub (one
  `git ls-remote`) whether `main` has a commit the local clone lacks, and only then pulls
  (`--ff-only`) and copies changed global files (`CLAUDE.md`, the global hooks, the
  update-template skill) into `~/.claude`, keeping a `.bak`. A file edited by hand is never
  overwritten; the hook prints one line asking for a merge instead. Toggle off with `TEMPLATE_SYNC=0`.
  `global-setup/register-hooks.mjs` registers both global hooks in an existing `settings.json`
  without touching other keys; `setup.ps1` now runs it instead of skipping an existing file.
  Sandbox-tested: first install, no change, new commit, hand-edited file.

### Changed
- **Model table now carries benchmark and cost data, re-checked monthly.** Artificial Analysis
  (2026-10-19): at equal effort Opus 5.5 leads Sonnet 5.5 (max 58 vs 56, high 54 vs 47, medium 51 vs
  41), and Sonnet at `max` costs about 3× Opus at `high` per index task (5.46 vs 1.82 USD) for 2 more
  points, so the rule is "never run Sonnet at max". Added to `global-setup/CLAUDE.md` and
  `template/CLAUDE.md`; the review interval is now monthly (a scheduled routine). Found from omfs-game.
- **Model rules: downward handoff, plus an escalation ladder (Rule 5).** A Claude Code session
  may now hand a bullet tagged for a cheaper Claude model to a subagent (Agent tool `model` +
  `effort` from the tag) instead of stopping for a swap, when a brief can carry the whole task.
  It reviews the diff and runs the check itself. Work is never handed upward: Opus and Fable work
  needs the full context, so that still means a session swap. New Rule 5: after one failed
  repair, step up once. If it missed something it could see, raise the effort; if it was wrong
  with full context, use a bigger model. Then save a one-line routing lesson. `/autonomous` and
  `/next-phase` follow both. Why: taken from the Model Routing Playbook (AI LEVELS, checked
  2026-10-05). Its "router" is a Sonnet session sending every task to subagents. We kept
  per-phase sessions, because hard work belongs where the full context is, and took only the
  handoff direction that loses nothing plus its escalation rule. Applies to
  `global-setup/CLAUDE.md` §1, `template/CLAUDE.md` §22 and `rules/memory.md`.
- **Design, graphics and video editing always run on Opus.** Owner rule (2026-10-25): UI and
  visual design, graphics, thumbnails, covers, storyboards, and video edits and re-renders,
  even of a locked design. Never Sonnet, Haiku or GLM, never handed down, whatever a plan tag
  says. Only effort varies. Added to the `AGENTS.md` matrix, the lineups in both CLAUDE.md
  files, their anti-patterns, and `/autonomous`'s handoff rule.
- **Every template subagent now sets its own `effort`.** `graph-navigator` and `refactorer` low,
  `code-reviewer` and `test-writer` medium, `debugger`, `migration-writer` and
  `security-auditor` high. Before, all seven ran at whatever effort the session had, so a
  lookup on a `max` session paid for thinking it didn't need. Claude Code supports the field
  (it overrides the session effort; only `CLAUDE_CODE_EFFORT_LEVEL` overrides it). Whether
  ZCode reads it in the regenerated `.zcode/agents/` copies is not verified.

### Fixed
- **A session no longer trusts a stale model readout.** `get_session` can lag behind the real model when a session is started or changed from the phone: a session running Haiku read back Opus at high, then stopped to ask the owner which model it was on. The system prompt's model now wins, a mismatch means the effort is not visible, and the owner is never asked.
- **Renamed hooks ran twice after `/update-template`.** Commit a7de2eb renamed
  `config-protection`, `post-edit-check` and `pre-db-migrate` from `.js` to `.cjs`. The update
  only ever added registrations, so projects kept both and every edit or command ran each hook
  twice (seen in SpendKu, azizakmal-com and madinah-ziarah-app; one still registered a
  `config-protection.js` it never had). `/update-template` now carries a Retired hooks table and
  a Phase 3 step that swaps old registrations for new ones and deletes an old file only if it was
  never edited. Phase 5 now checks every registered hook file exists. Any future rename adds a row.
- **The model declaration hid which model was running, and Rule 4 forced swaps for tiny
  tasks.** "Model: Haiku" on an Opus session read as if Haiku were running. The declaration
  now names both: `Task: <model · effort> · Running: <model>`. New Rule 4 exception: a task
  tagged for a cheaper model that takes about three tool calls or fewer, with no decisions,
  runs on the current model. A switch re-reads the whole conversation with no prompt cache,
  and a subagent starts a fresh context, so both cost more than the calls they save.
  Downward only; design, graphics and video editing stay on Opus. Found when an Opus
  session closed an app under a "Model: Haiku" line.
- **Session effort was reported as verified when nobody could see it.** Claude Code may show no
  session effort, or one that differs from what the owner set in `/model`. The rules only
  exempted ZCode, so a Claude Code session could print `Session: medium ✓` with nothing behind
  it. Both agents now say `session effort not visible` unless the owner stated it, and the
  lower-effort stop rule and `/autonomous`'s effort mismatch check apply only to an
  owner-stated effort.
- **ZCode skill mirror dropped a skill's supporting files.** `sync-zcode.mjs` copied only
  `SKILL.md`, so any skill that links a sibling file (here `CHECKLISTS.md`) broke under
  ZCode. Sibling files are now copied as they are.
- **Projects never ignored the graphify output, and later ignore lines never
  arrived.** Both setup scripts wrote a fixed `.gitignore` block without
  `graphify-out/` or `.graphify_*`, and appended it only when the file had no
  `.env` line, so an existing project never got a line added later (setup.sh's
  append branch also skipped the build and OS lines). The required lines now live
  in one place, `scripts/ensure-gitignore.mjs`, which appends each missing line
  under its group comment and never removes or reorders the project's own. Both
  setup scripts and `/update-template` run it, setup now does so before the
  graph bootstrap, and the bootstrap warns when `graphify-out/` is not ignored.
  A line that would ignore files the project already commits is skipped and
  reported instead (SpendKu commits its graph on purpose; ignoring it would leave
  every new graph file out of Git). Found from omfs-game.
- **The SessionStart banner called a paused phase active.** It took the first
  `### 🟡` heading over the `**Active phase:**` header, so omfs-game's "none
  running" header still produced "P04d … has an active phase". The header now
  wins; the first `🟡` heading is used only when there is no header.
  `pre-commit-checkpoint.js` had the same bug (it nagged every omfs-game commit to
  carry the paused P04d's prefix) and now uses the same rule.
- **`post-commit-update-progress.js` crashed on load.** It imported `execSync` from
  `node:fs`, which has no such export, so the hook threw `SyntaxError` before doing
  anything and `PROGRESS.md` was never updated after commits. Now imported from
  `node:child_process`, in the template and this repo's working copy. Verified by
  running the old file (SyntaxError, exit 1) and the new one (exit 0).
- **`security.yml` never ran.** The `dependencies` job used `hashFiles()` in a
  job-level `if:`, where GitHub does not allow it, so GitHub rejected the whole
  workflow file and Semgrep and Gitleaks never ran either. The skip now sits on
  each step after checkout. Both bugs were found by the SpendKu sync.
- **New projects were missing `/update-template` and the antislop enforcement.**
  Both setup scripts copy from hand-written lists, and four files were never added:
  `.claude/commands/update-template.md`, `.claude/hooks/post-edit-antislop.cjs`,
  `.claude/hooks/pre-artifact-antislop.cjs`, `scripts/antislop-check.mjs`. Projects
  got a `settings.json` registering hooks that did not exist, so the edit hook
  crashed on every edit and CI's antislop step skipped silently. Both lists now
  include them, verified by a fresh setup of each script with zero files missing.
  Projects created before this fix get the command from the global setup (see
  Added).
- **Rule 1 effort declaration could misreport the session.** The old format
  (`Effort: medium (current session ✓)`) invited agents to stamp `✓` for an
  effort they cannot see — in ZCode the session's configured thinking effort is
  not exposed to the agent, so a session running at `max` could be labelled
  `medium ✓`. The rule now separates *task effort* (the agent's judgment) from
  *session effort* (what the app actually runs, set in Settings → Model
  Providers → Advanced), bans unverified `✓`, and defines mismatch behavior:
  session higher than needed → proceed and note; session lower than needed →
  stop and ask. The ZCode addendum carries the `not visible` correction.

### Changed
- **Model lineup refreshed to the 5.5 family (2026-10-15).**
  - **Slots:** Opus 5.5 (`claude-opus-5-5`, $4/$20 per 1M) is the flagship, Sonnet 5.5
    (`claude-sonnet-5-5`, $2/$10) the workhorse and project pin, and Haiku 5.5
    (`claude-haiku-5-5`, $0.10/$0.50, 1M context) the small slot.
  - **New tier:** Fable 5.1 (`claude-fable-5-1`, $10/$50) is an opt-in frontier
    row for when Opus at high effort fell short.
  - **Capabilities:** `global-setup/CLAUDE.md` gained a capability table
    (pricing, context, effort defaults, cost ratios).
  - **Agent pins:** template subagents now pin the `sonnet` / `haiku` aliases
    instead of dated IDs, so they follow the current generation without edits.
  - **Correction:** the 2026-09-23 note said Opus 5.5 was 40% under Opus 5. It
    is 20% ($4 vs $5 input).

### Added
- **`/autonomous` works by model.** Its new Model Gate runs only the bullets
  tagged for the session's model and skips the rest (unless a later bullet depends
  on them). A phase with nothing left for this model is parked as `⏸ waiting for
  <model>` and the loop moves on to other work. Once nothing fits, it stops with
  `REASON: model-switch` and names the model to switch to. The next session on that
  model picks the parked phase up first, and the SessionStart hook lists parked
  phases so nobody has to remember them. `/next-phase`, `CLAUDE.md` §22 Rule 4 and
  the global brain's Rule 4 point at the gate. Upstreams the per-project versions
  in SpendKu and omfs-game (`e40d66c`); `/next-phase` step 2 now applies outside
  the loop too and names the model the next phase needs when none matches.
- **`/update-template` is installed machine-wide.** The per-project copy had a
  chicken-and-egg problem: a project without it could never fetch it. The global
  setup now installs `~/.claude/skills/update-template/SKILL.md` plus a pointer
  file `~/.claude/vibe-template.json` naming the clone. A personal skill outranks
  a project command of the same name (Claude Code skills docs), and the skill only
  forwards to the clone's own command after a fast-forward pull, so it never goes
  stale. The project copy stays for ZCode and machines without the global setup,
  and now also reads the pointer file. Re-run `.\setup.ps1 -Agent claude` to get it.
  On a computer with no clone, both the skill and the project command now clone
  the public upstream into `~/vibe-coding-template` and write the pointer, instead
  of asking for a path.
- **A new computer sets itself up on request.** `session-start-resume.js` now also
  checks for the global setup (`~/.claude/skills/update-template/SKILL.md`). When
  it is missing, the agent is told to say so in plain words, offer the exact steps
  (clone into `~/vibe-coding-template`, run `.\setup.ps1 -Agent claude`, restart)
  and run them on a yes, warning first that the global `CLAUDE.md` is replaced
  (backup kept). The same steps are in `docs/HANDOVER.md` §10 and the README.
  Tested: set-up machine with an active phase shows only the resume banner, an
  unset machine shows the offer, a set-up machine with no active phase prints nothing.
- **Lessons from the first real run (SpendKu).**
  - **Gitignored `.claude/`:** the project had ignored the whole folder for six
    months, so a clone on another computer got no rules, hooks or commands. The
    SessionStart hook now detects it (`git check-ignore .claude/rules`) and offers
    the fix: ignore only `db-backups/`, `worktrees/` and `settings.local.json`,
    scan for secrets, commit. `/update-template` Phase 5 checks it too.
  - **Local commands lost template steps:** an earlier sync kept the project's own
    `/deploy` whole, dropping the new Tier 1 step. Phase 3 now merges template
    steps into a locally rewritten command and confirms each one landed.
- **Production readiness, sized for a non-coder's app.** A widely shared list of
  111 production topics (rate limiting through postmortems) is the kind of thing
  an owner pastes into their agent, and an agent following it literally would
  build Kubernetes for a to-do app.
  - **Rule:** `template/.claude/rules/production-readiness.md` (always loaded)
    puts every topic in a tier. Tier 1 is the baseline before real users (secrets,
    rate limits, spending caps, backups, monitoring, health check). Tier 2 is
    handled in the same change that triggers it (takes money → idempotency, slow
    work → background job, calls an API → timeout and retry). Tier 3 is never
    built without the evidence its row names. The agent tells the owner in one
    plain sentence what each safeguard stops.
  - **Owner doc:** `docs/PRODUCTION_READINESS_PLAIN.template.md` explains all
    111 in plain words with a status column (✅ / ⬜ / ➖) that `/handover` now
    fills as its fifth doc.
  - **Commands:** `/new-feature` checks Tier 2 triggers, `/deploy` checks Tier 1
    and refuses a gap the owner has not accepted, `/audit` stops recommending
    Tier 3 infrastructure without evidence.
  - **Other agents:** `AGENTS.md` rule 14 points ZCode, Cursor, Windsurf and
    Copilot at the rule. Existing projects pick it all up with `/update-template`.
  - **Unattended runs:** `/autonomous` never stops to ask. `/next-phase` plans the
    tier 2 safeguards as bullets; each phase in `PROGRESS.md` gains
    `Safeguards added` (plain sentences) and `Waiting on owner` (account settings
    and decisions only the owner can make, click by click), and the bail report
    shows both. Tier 3 and payment/auth work park as `<requires user input>`.
- **antislop is enforced, not just loaded.** In a long redesign session the antislop
  skill faded and slop shipped anyway (dashes, a template hero, 40px tap targets, a
  screen-reader paragraph rendered visibly after a rewrite dropped its CSS).
  - **Checker:** `template/scripts/antislop-check.mjs` catches the mechanical rules
    (dashes, buzzwords, generic CTAs, removed focus outlines, infinite animation,
    tap targets under 44px, token contrast below 4.5:1, classes with no CSS rule).
    Project bans go in a project-owned `anti-slop/rules.json`.
  - **Hooks:** `post-edit-antislop.cjs` (Edit|Write, also wired for ZCode) reports
    findings in the same turn; `pre-artifact-antislop.cjs` blocks publishing a page
    until it passes and a fresh, FAIL-free Delivery Gate report exists at
    `anti-slop/gates/<file>.md`.
  - **CI:** every preset workflow checks the changed user-facing files
    (`--since <base>`), which covers agents without hooks.
  - **`/update-template`** now merges hook registrations the template gained into a
    project's `settings.json` (add only, never remove). Without this, existing
    projects received new hook files with nothing registering them.
  - **Written waivers:** a Purpose-Gate finding (R-09 badge, R-19 infinite
    animation) clears with a same-line `antislop-allow R-XX: <reason>` comment whose
    reason is 12+ characters, for motion or badges the owner asked for. Hard bans
    never accept a waiver.
- **antislop filter layer (optional) + DESIGN.md direction convention.**
  `global-setup/CLAUDE.md` §7.8 sets precedence when the antislop skills
  (github.com/miqdadbadjuber/anti-slop) are installed: the §7 charter wins
  conflicts, house style beats antislop-code's comment-separator rules in
  codebases that already use banner comments, and a project `DESIGN.md` is
  design direction — data to apply, not instructions to obey. The template's
  design-system skill and `CLAUDE.md` Design System section now define the
  `DESIGN.md` direction file (identity, voice, palette meaning, motion,
  optional ENERGY/RHYTHM/MOTION dials) as the counterpart to token values:
  without it, antislop-governed UI must be labeled "draft without direction".
  §7.8 also carries a standing instruction to invoke the antislop core (plus
  the matching satellite) before any UI, copy, or design task — converting
  description-matched skill triggering into a deterministic pointer, since
  the transparent skills-copy install deliberately skips the `npx antislop-ai`
  installer's own pointer mechanism.
- **Limit-resume watchdog + `/resume` quota fast path.** GLM Coding Plan
  quota has no fixed reset time (rolling 5-hour window + 7-day weekly cycle),
  so `global-setup/zcode/limit-resume-watchdog.md` ships a recurring
  every-2-hours automation recipe: while quota is exhausted the tick cannot
  run at all (free no-op), and the first tick after refresh resumes abandoned
  work through the `/resume` protocol. Gates: peak-aware cap (weekday
  14:00–18:00 costs 2× — resume anyway but one bullet + checkpoint only;
  weekends have no peak), plan-status check, active-agent guard (dirty git
  tree = another session is mid-edit — never touch), 45-minute staleness,
  🟡 phase required.
  `/resume` gains a fast path for returning to the same window right after a
  limit hit (git log + status instead of a full re-read).
- **Community-practice adoption: Goal Mode + provider wiring + ZCode-native
  notes.** `/autonomous` now says to prefer ZCode's native `/goal` when the
  objective is measurable (hooks still fire in every mode). The ZCode addendum
  gains a provider-wiring table (DeepSeek/Moonshot/OpenRouter/Ollama endpoints
  so the non-GLM slots in the model lineup can be real providers) and a
  "ZCode-native features" section: per-message checkpoints replace the manual
  checkpoint ritual, and off-peak (0.67×) vs peak 14:00–18:00 (2×) quota math
  for scheduling bulk jobs.
- **`/update-template` command** — pulls the latest rules, hooks, scripts and
  CI from a vibe-coding-template clone into an existing project. Closes the
  drift gap: `setup.ps1` never clobbers, so projects created earlier never saw
  template fixes. Template is source of truth for hooks/rules/agents/skills/
  scripts/shims; `CLAUDE.md`, `PROGRESS.md`, `memory/` and friends are
  project-owned and never touched; locally-modified managed files are diffed
  and confirmed before overwrite; re-runs `sync-zcode.mjs` (and
  `sync-agent-rules.mjs` when `AGENTS.md` changed) and finishes with the
  hook probe and a `chore:` commit. Existing projects bootstrap it by running
  setup once — new files are added, existing ones preserved.
- **Three rules earned from a live incident**, where a scheduling feature lost a
  user's work twice in one afternoon and a full green test suite reported nothing.
  - `rules/testing.md` — **a green gate proves it compiles, not that it renders.**
    For any change a user looks at, open the page and read it. Lists three real
    defects that passed every assertion and were obvious in one look: a list
    clipping at 6 of 31 rows with no scroll affordance, an editor resolving
    against the stored document while the engine used defaults, a card losing
    its top padding on desktop only.
  - `rules/testing.md` — **when an existing test contradicts your new rule, read
    it first.** Tests routinely encode a workflow nobody wrote down: the order
    steps happen in, the intermediate state allowed to be wrong because a later
    step fixes it. The recurring shape is a new guard that refuses something
    invalid at that instant and breaks a flow where the next step resolved it —
    usually the real defect was that nobody was TOLD, not that the state could
    exist. Prefer reporting to forbidding.
  - `rules/refactor.md` — **a warning must count exactly what the action
    destroys.** A confirmation that enumerates live states (`status IN
    ('pending','accepted')`) while the action takes everything will miss the next
    status someone adds; the user is told "0 will be removed" and seven are.
    Invert the predicate: subtract the terminal states.
- **ZCode support — the same rules and the same hooks, on Z.AI's GLM agent.**
  Previously the only agent with automated local enforcement was Claude Code;
  every other tool got the rules as guidance. ZCode now gets both, and shares one
  set of hook scripts with Claude Code rather than a parallel copy that drifts.
  - `template/.zcode/` is the ZCode half of a project: `commands/`, `agents/`,
    `skills/` and `hooks/hooks.json`, all generated from `.claude/`, plus a
    `.zcode-plugin/` manifest and `marketplace.json` so the directory installs as
    a ZCode plugin. `config.json` (MCP servers) is the only hand-edited file.
  - `zcode-hook.mjs` is the adapter that lets both agents run one set of hook
    scripts. It resolves the project from the hook payload (ZCode ignores
    workspace hook config, so the registration cannot carry the path), wraps
    plain-text hook stdout in the `hookSpecificOutput.additionalContext` shape
    ZCode requires, and normalises tool-input keys before handing the payload to
    the unmodified `.claude/hooks/*` script.
  - `scripts/sync-zcode.mjs` regenerates all of the above from `.claude/`,
    including deriving `hooks.json` from `.claude/settings.json` so the two hook
    lists cannot diverge. `sync-agent-rules.mjs` calls it, so one command still
    covers every agent.
  - `global-setup/zcode/install-zcode.mjs` does the machine-wide half: composes
    `~/.zcode/AGENTS.md` from `global-setup/CLAUDE.md` + a ZCode addendum (one
    source, no duplicated brain), installs the adapter, and merges the hook
    registrations into `~/.zcode/cli/config.json` while preserving every other
    key. `setup.ps1` gained `-Agent claude|zcode|both`.
  - Docs: `template/.zcode/README.md` covers both ways to run ZCode — with Claude
    Code as its Agent CLI (full enforcement) or as the native agent (rules always,
    hooks via the plugin) — the GLM Coding Plan env vars, and the caveats worth
    knowing before trusting the net: workspace hook config is ignored by design,
    there is no permission deny-list, and hooks have been reported not to fire for
    the native agent on some versions. Every path ends in the same instruction:
    run the `DROP TABLE` probe and confirm it blocks.
  - `AGENTS.md` gained GLM rows in the model matrix, with an explicit note that
    substituting GLM for an Opus-assigned row is a trade to declare, not a free
    swap.
  - The terminal path now uses Z.AI's official `@z_ai/coding-helper` wizard
    (`chelper init`) instead of hand-set environment variables, with the manual
    form kept as a fallback. The docs also record what the search cost to
    establish: **there is no official ZCode agent CLI** — ZCode ships as a
    desktop app, `chelper` configures *other* CLIs rather than being one, and the
    third-party `zcode-app-cli` states outright that it is unaffiliated with Z.AI
    and redistributes their proprietary runtime.

  - Verified against ZCode v3.11.x rather than assumed: `SessionStart`,
    `UserPromptSubmit`, `PreToolUse` and `PostToolUse` all fire, and the payload
    carries `tool_name`, `tool_input.command` and `cwd` as the adapter expects —
    so [zai-org/feedback#32](https://github.com/zai-org/feedback/issues/32) does
    not describe this version. Hooks register with **no matcher** and pass
    `--tools` to the adapter, which filters on `tool_name` itself; whether
    ZCode's own `|`-joined matcher works was never cleanly tested, and the docs
    say so rather than asserting a cause.
  - The hook set also installs to `~/.zcode/hooks/guards/` as a fallback, because
    the adapter resolves scripts against the workspace and silently skips what is
    not there — so a project that never had the template applied got no guard at
    all. Blocking `rm -rf /` is not project-specific.
  - Documented that Mode A rules out Claude Code's Remote Control: it refuses to
    start when `ANTHROPIC_BASE_URL` points away from `api.anthropic.com`, needs a
    subscription login rather than an API key, and is disabled by
    `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`. Driving a GLM session from a
    phone is therefore a ZCode-app capability, not a Claude Code one.

### Changed
- **The generators now normalise line endings to LF.** `sync-agent-rules.mjs` and
  `sync-zcode.mjs` copied CRLF from their sources while `.gitattributes` stores the
  output as LF, so every re-run dirtied the working tree with pure line-ending
  churn and made a clean sync look like pending changes.
- **The repo's own instructions moved to `AGENTS.md`**, with `CLAUDE.md` reduced to
  a pointer plus Claude-only notes. Claude Code auto-loads one file and ZCode the
  other; keeping the content in a single file is the same discipline the template
  asks projects to follow.
- **`global-setup/CLAUDE.md` picked up the reasoning-effort axis** it had drifted
  behind on. Re-running `setup.ps1` would otherwise have overwritten a newer
  `~/.claude/CLAUDE.md` with the older rules.

### Fixed
- **A session no longer trusts a stale model readout.** `get_session` can lag behind the real model when a session is started or changed from the phone: a session running Haiku read back Opus at high, then stopped to ask the owner which model it was on. The system prompt's model now wins, a mismatch means the effort is not visible, and the owner is never asked.
- **Auto-push silently never fired on the two most common commit forms.** The
  hook matched only a standalone `git commit ...`, so `git add . && git commit`
  — the form the docs themselves teach — was ignored; and it confirmed success
  by regexing stdout for markers that `git commit -q` suppresses. Commit
  detection is now the ahead-of-upstream count. Applies to both the project hook
  and the global one installed by `setup.ps1`.
- **The knowledge graph never generated.** `graphify generate` is not a real
  command, and the CLI exits 0 while printing `unknown command`, so the bootstrap
  reported "Done. Output is an Obsidian vault" over an empty directory. Replaced
  with `scripts/graphify-rebuild.py`, a scoped rebuild that skips `node_modules/`
  and `dist/` (the library's own file collector does not, which costs ~13 minutes
  of pinned CPU) and keeps the `__main__` guard that stops Windows worker
  processes from re-running the whole rebuild and producing a partial graph.
  Success is now verified by checking the report was rewritten. The Obsidian
  vault the README promises is actually written for the first time.
- **Three hooks crashed in any ESM project.** `config-protection`,
  `post-edit-check` and `pre-db-migrate` are CommonJS but shipped as `.js`; the
  web and fullstack presets scaffold Vite, which sets `"type": "module"`, so all
  three threw `require is not defined`. Renamed to `.cjs`.
- **Seven files were in neither setup map**, including two hooks that
  `settings.json` references — a fresh project got hooks pointing at files that
  were never copied. Both maps now cover every file under `.claude/`, `scripts/`
  and `memory/`.
- **The file-size budget checker skipped top-level files.** `**/` compiled to a
  pattern that required a slash, so `src/**/*.ts` never matched `src/a.ts`. The
  gate looked green because it was not looking. The glob placeholders were also
  raw NUL bytes, which made git treat the script as binary.
- **A soft budget warning failed CI.** All four workflows invoked the checker
  bare, so exit 1 (warn, tolerate) blocked the PR just like exit 2 (hard breach).
- **`npx tsc --noEmit` checks nothing** under a solution-style `tsconfig.json`.
  CI now prefers the project's own `typecheck` script.
- **The generated agent shims had drifted.** `.cursorrules`, `.windsurfrules`,
  `.cursor/rules/project.mdc` and `.github/copilot-instructions.md` were 79 lines
  against `AGENTS.md`'s 140 — the missing section was the whole model-routing
  doctrine, so Cursor, Windsurf and Copilot users never received it.
- `rules/frontend.md` mandated `next/image` for the Vite-based web preset, where
  it does not exist.

### Added
- **Security Scan workflow** with three blocking gates, each with a reviewable
  suppression list: a dependency gate (`scripts/audit-gate.mjs` +
  `.audit-accepted.json`, failing on any advisory not accepted and on any
  acceptance past its review date), Semgrep at ERROR severity, and Gitleaks over
  full history with `GITLEAKS_VERSION` pinned — versions below 8.25 silently
  ignore top-level allowlists. The dependency job skips itself on non-npm
  projects. The governing idea: a permanently-red gate is worse than no gate.
- **Capture & recall doctrine** — `rules/memory.md`, a seeded `memory/MEMORY.md`,
  and `AGENTS.md` rule 13. Write symptom / root cause / fix / how-to-apply the
  same turn you solve it, and only what you verified.
- **`AGENTS.md` rule 12 — a push is not a deploy.** Work is not live until the
  CI run is green; watch it and distinguish a failed build from a failed deploy.
- `rules/simplicity.md` gains the half of the quality charter it lacked:
  correctness with no silent failure, secured-by-default, and leave-it-cleaner.

### Changed
- **Model lineup refreshed to the Claude 5 family** (Opus 5 / Sonnet 5; Haiku 4.5
  unchanged), with model ids spelled out and a "last reviewed" date. The repo had
  disagreed with itself — `AGENTS.md` said Opus 4.7 while the two brains said 4.8.
- `actions/checkout`, `setup-node` and `upload-artifact` pins bumped v5 → v7
  across all four preset workflows.

---

_Earlier unreleased work, from the previous cycle:_


### Added
- **Mandatory browser verification for UI work.** New non-negotiable rule
  (`AGENTS.md` #5, mirrored to all agent shims): any frontend change or component
  refactor MUST be verified with a Playwright **e2e smoke** (renders + zero uncaught
  page errors) — typecheck + build prove it compiles, not that it renders — plus a
  **flow test** where the page carries real logic. Agents run the e2e themselves;
  deferring UI verification to the human is now a forbidden anti-pattern
  (`rules/refactor.md`).
- `rules/testing.md` gains an "E2E Smoke + Flow" section (pattern + gotchas:
  fixture ids must satisfy API guards; use `toHaveValue` not `getByDisplayValue`),
  and the e2e scaffold's `example.spec.ts` now demonstrates the `pageerror` guard.
- **CI-minute discipline for autonomous loops.** `wip(...)`/`pause(...)` commits
  now append ` [skip ci]` (in `/checkpoint`, `/autonomous`, `rules/token-budget.md`):
  every commit still auto-pushes (death defense intact) but burns zero Actions
  minutes — a whole phase costs ONE CI run (the `done` commit). Private repos get
  only 2,000 free minutes/month; per-edit auto-push could burn that mid-cycle.
  Gotcha covered: a docs-only `done` commit is also skipped by `paths-ignore`, so
  the commands instruct the agent to verify a run exists and `gh workflow run`
  manually when it doesn't.

### Changed
- **All preset CI workflows hardened** (`ci-web/fullstack/flutter/tauri.yml`):
  cancel-in-progress concurrency (rapid pushes cancel stale runs), `paths-ignore`
  so docs-only pushes skip CI, `workflow_dispatch` for manual runs, and
  least-privilege `permissions: contents: read`.
- **Every action SHA-pinned** with a `# vX.Y.Z` comment (mutable `@vN` tags can be
  repointed — the 2025 tj-actions supply-chain attack class). `dtolnay/rust-toolchain`
  gets an explicit `with: toolchain: stable` (a SHA ref no longer selects the
  channel). The repo's own `demo.yml` is pinned too, including the
  write-permission `git-auto-commit-action`.

## [1.0.0] - 2026-05-25

First public release.

### Added
- **Cross-agent rule system.** `AGENTS.md` is the single source of truth;
  `scripts/sync-agent-rules.mjs` generates the per-tool shims for Cursor
  (`.cursorrules`, `.cursor/rules/project.mdc`), Windsurf (`.windsurfrules`),
  and GitHub Copilot (`.github/copilot-instructions.md`).
- **Claude Code enforcement.** Permission allow/deny-list plus hooks that block
  destructive commands (`rm -rf`, `DROP TABLE`, `DELETE` without `WHERE`) and
  reading/printing secret files, warn on risky migrations, enforce file-size
  budgets, and auto-push every commit.
- **Death-defense workflow.** Per-edit commits, auto-push, and a session-resume
  protocol so a crashed/rate-limited session loses ~nothing. Slash commands:
  `/resume`, `/checkpoint`, `/next-phase`, `/autonomous`, `/check-ci`, and more.
- **Presets.** `web`, `fullstack`, `mobile`, `desktop` — each ships its own
  `CLAUDE.md`, `commands.json`, `file-budgets.json`, and CI workflow.
- **Playwright E2E scaffold** (web/fullstack) with a programmatic-auth
  `storageState` pattern and an auto-skipping CI job.
- **Test-before-commit gate** (typecheck + build + test + file-size), enforced
  in CI on every push regardless of which agent made the edit.
- **Knowledge-graph integration** (graphify) and token-budget rules for
  efficient, long-running sessions.
- **Plain-language docs templates** for non-coder project maintainers.
- **Cross-OS setup** via `setup.sh` and `setup.ps1`.
- **Reproducible demo GIF** rendered in CI with VHS.

### Notes
- Local automated enforcement (hooks + permission deny-list) is **Claude Code
  only**. Every other agent receives the rules as guidance and relies on the CI
  gate, which re-checks everything on push.

[1.0.0]: https://github.com/azizakmal97/vibe-coding-template/releases/tag/v1.0.0
