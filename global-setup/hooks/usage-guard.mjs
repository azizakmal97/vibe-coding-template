#!/usr/bin/env node
/**
 * UserPromptSubmit hook: plan-limit and context-length guard.
 *
 * Tells the agent when a chat is too long or the weekly pace needs a check.
 * Only the owner's own chats are touched.
 *
 * Night block removed 2026-11-28 at owner's request.
 */

import { closeSync, existsSync, openSync, readFileSync, readSync, statSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

// The red tier on a 1M window. It changes together with the tier table in
// CLAUDE.md section 2 "Token Budget", the one place the tiers are written.
const FRESH_CHAT_TOKENS = 300_000;
const PACE_CHECK_EVERY_MS = 4 * 60 * 60 * 1000;
const TRANSCRIPT_TAIL_BYTES = 512 * 1024;

const claudeDir = join(homedir(), '.claude');
const statePath = join(claudeDir, '.usage-guard.json');

// Scheduled jobs start from a clean environment and report sdk-cli. A desktop
// session that nobody is attending must pass too, so desktop needs the attended flag.
export function isOwnerChat(env) {
  if (env.CLAUDE_CODE_ENTRYPOINT === 'cli') return true;
  return env.CLAUDE_CODE_ENTRYPOINT === 'claude-desktop' && env.CLAUDE_CODE_SESSION_ATTENDED === '1';
}

export function shouldBlock() { return false; }

function readBytes(path, start, length) {
  const buffer = Buffer.alloc(length);
  const handle = openSync(path, 'r');
  try {
    return buffer.toString('utf8', 0, readSync(handle, buffer, 0, length, start));
  } finally {
    closeSync(handle);
  }
}

export function lastContextTokens(transcriptPath) {
  if (!transcriptPath || !existsSync(transcriptPath)) return 0;
  const size = statSync(transcriptPath).size;
  const start = Math.max(0, size - TRANSCRIPT_TAIL_BYTES);
  const lines = readBytes(transcriptPath, start, size - start).split('\n').reverse();
  for (const line of lines) {
    if (!line.includes('"usage"') || !line.includes('"assistant"')) continue;
    try {
      const usage = JSON.parse(line).message?.usage;
      if (!usage) continue;
      const tokens = (usage.input_tokens ?? 0) + (usage.cache_read_input_tokens ?? 0) + (usage.cache_creation_input_tokens ?? 0);
      if (tokens > 0) return tokens;
    } catch {
      // The tail read can start in the middle of a line; the next one is whole.
    }
  }
  return 0;
}

function paceCheckIsDue(now) {
  const state = existsSync(statePath) ? JSON.parse(readFileSync(statePath, 'utf8')) : {};
  if (now.getTime() - (state.lastPaceCheck ?? 0) < PACE_CHECK_EVERY_MS) return false;
  writeFileSync(statePath, JSON.stringify({ ...state, lastPaceCheck: now.getTime() }));
  return true;
}

function collectNotices({ payload, env, now }) {
  const notices = [];
  const contextTokens = lastContextTokens(payload.transcript_path);
  if (contextTokens > FRESH_CHAT_TOKENS) {
    notices.push(`This chat is ${Math.round(contextTokens / 1000)}k long, past the ${FRESH_CHAT_TOKENS / 1000}k limit. Never stop mid-task for this. When the current task is finished and checked, end that reply with one line telling the owner this is a good moment to run /close and open a fresh chat. If work is still going, say how much is left before that moment.`);
  }
  if (env.CLAUDE_CODE_ENTRYPOINT === 'claude-desktop' && paceCheckIsDue(now)) {
    notices.push(`Pace check: read the plan limits with mcp__ccd_session_mgmt__get_usage (load it with ToolSearch). A safe week is 14% a day. If "Weekly · all models" is ahead of that, tell the owner in one line how much per day is left until the reset.`);
  }
  return notices;
}

function main() {
  const payload = JSON.parse(readFileSync(0, 'utf8'));
  const now = new Date();
  const env = process.env;
  if (!isOwnerChat(env)) return;
  const notices = collectNotices({ payload, env, now });
  if (notices.length) process.stdout.write(`${notices.join('\n')}\n`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    main();
  } catch (error) {
    // Exit 1 shows the error without blocking: a bug here must never lock the owner out.
    process.stderr.write(`[usage-guard] ${error.message}\n`);
    process.exit(1);
  }
}
