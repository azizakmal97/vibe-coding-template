---
name: verify
description: How to run THIS project and prove a change works in the real thing, not only in tests. Use before calling any change finished, before showing the owner anything, and from /done-check.
---

<!-- GENERATED from .claude/ by scripts/sync-zcode.mjs — DO NOT EDIT. Edit the .claude/ source and re-run. -->

# Verify

> SETUP REQUIRED: this recipe is not filled in yet. Before you rely on it, replace every [bracket] with what
> you ran and saw work in this project, then delete this block. Never write a command you did not run.

Tests prove the code runs. This proves the owner gets what they asked for. Do it yourself, never ask the owner to.

## 1. Start it

- Command: `[start command]`, ready when [what you see, e.g. "http://localhost:5173 answers"].
- Sign in or sample data: [how, with test data only].
- Already running? [how to tell; reuse it, don't start a second one].

## 2. Look at what changed

| You changed | Do this | It works when |
|---|---|---|
| [a screen] | [open it at desktop and phone width, click through it] | [what you see, no uncaught errors] |
| [a calculation] | [feed a known input] | [the exact expected result] |
| [the output: a file, a render, a reply] | [make one and open it] | [what a good one looks like] |

Take a picture of anything a person will look at, open it, and look for what is wrong before what is right.

## 3. Try to break it

[The three or four things that really went wrong here before, one line each.]

## 4. Never while checking

- [Whatever costs money, posts in public, or touches live data in this project.]

## 5. Stop what you started

[How to stop it, by the process or task id you started, never by program name.]

## Report

Say what you ran, what you saw, and what you did not check. When a step here is out of date, fix this file in the
same change.
