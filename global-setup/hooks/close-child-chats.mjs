#!/usr/bin/env node
// Owner rule 2026-11-07, enforced 2026-12-11 ("the main chat didn't close it, my
// claude desktop is cluttered"): a chat started with start_session is archived as
// soon as its task is finished and checked. The text rule alone was ignored.
//
// UserPromptSubmit: lists the chats this chat started that are still open.
// Stop: blocks the end of a turn once while any are open and the turn never
// looked at them (list_sessions) or closed one (archive_session).
import { readFileSync } from 'node:fs';

const SESSION_ID = /local_[0-9a-f-]{8,}/g;
const START_TOOL = 'mcp__ccd_session__start_session';
const LIST_TOOL = 'mcp__ccd_session_mgmt__list_sessions';
const CLOSE_TOOLS = new Set([
  'mcp__ccd_session_mgmt__archive_session',
  'mcp__ccd_session_mgmt__delete_session',
]);

function readStdin() {
  try { return JSON.parse(readFileSync(0, 'utf8') || '{}'); } catch { return {}; }
}

function resultText(content) {
  if (typeof content === 'string') return content;
  if (Array.isArray(content)) return content.map((part) => part?.text ?? '').join('\n');
  return '';
}

// A user entry that holds the owner's own words (not a tool result) starts a new turn.
function isNewTurn(entry) {
  if (entry?.type !== 'user') return false;
  const content = entry.message?.content;
  if (typeof content === 'string') return true;
  return Array.isArray(content) && content.some((part) => part?.type === 'text');
}

function readChildChats(transcriptPath) {
  let lines;
  try { lines = readFileSync(transcriptPath, 'utf8').split('\n'); } catch { return { open: [], checkedThisTurn: false }; }

  const pendingCalls = new Map(); // tool_use id -> tool name
  const started = new Set();
  const closed = new Set();
  let checkedThisTurn = false;

  for (const line of lines) {
    let entry;
    try { entry = JSON.parse(line); } catch { continue; }
    if (isNewTurn(entry)) checkedThisTurn = false;
    const parts = entry?.message?.content;
    if (!Array.isArray(parts)) continue;

    for (const part of parts) {
      if (part?.type === 'tool_use') {
        const isLinkedList = part.name === LIST_TOOL && part.input?.linked && !part.input?.include_archived;
        if (part.name === START_TOOL || isLinkedList) pendingCalls.set(part.id, part.name);
        if (part.name === LIST_TOOL || CLOSE_TOOLS.has(part.name)) checkedThisTurn = true;
        if (CLOSE_TOOLS.has(part.name) && part.input?.session_id) closed.add(part.input.session_id);
        continue;
      }
      if (part?.type !== 'tool_result' || !pendingCalls.has(part.tool_use_id)) continue;

      const ids = resultText(part.content).match(SESSION_ID) ?? [];
      if (pendingCalls.get(part.tool_use_id) === START_TOOL) {
        if (ids[0]) started.add(ids[0]);
      } else {
        // A linked list leaves out archived chats: a started chat missing from it is gone.
        const listed = new Set(ids);
        for (const id of started) if (!listed.has(id)) closed.add(id);
      }
      pendingCalls.delete(part.tool_use_id);
    }
  }

  return { open: [...started].filter((id) => !closed.has(id)), checkedThisTurn };
}

function main() {
  const input = readStdin();
  const { open, checkedThisTurn } = readChildChats(input.transcript_path);
  if (!open.length) return;

  const howTo = `Call ${LIST_TOOL} {"linked": true}; archive each one whose task is finished and checked `
    + `(mcp__ccd_session_mgmt__archive_session, reason "task done"). Leave chats that are still working or `
    + `waiting for the owner. Owner rule 2026-11-07: finished child chats clutter his sidebar.`;

  if (input.hook_event_name === 'UserPromptSubmit') {
    process.stdout.write(JSON.stringify({
      hookSpecificOutput: {
        hookEventName: 'UserPromptSubmit',
        additionalContext: `Child chats you started that are still open: ${open.join(', ')}. ${howTo}`,
      },
    }));
    return;
  }

  if (input.hook_event_name === 'Stop' && !input.stop_hook_active && !checkedThisTurn) {
    process.stdout.write(JSON.stringify({
      decision: 'block',
      reason: `Before ending the turn: child chats ${open.join(', ')} are still open. ${howTo} Then end the turn.`,
    }));
  }
}

main();
process.exit(0);
