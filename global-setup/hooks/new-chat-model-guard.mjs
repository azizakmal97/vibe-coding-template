#!/usr/bin/env node
// Owner rule 2026-11-27: a chat started with start_session must run on the model and
// effort its task is tagged for, even when that model is bigger than this chat's.
// start_session cannot start a bigger model, so set_session_model must follow it.
//
// PostToolUse (start_session): tells Claude to switch the new chat now.
// Stop: blocks the end of the turn while any chat started in this conversation
// has had no set_session_model call.
import { readFileSync } from 'node:fs';

const SESSION_ID = /session_id: (local_[0-9a-f-]+)/;
const START_TOOL = 'mcp__ccd_session__start_session';
const MODEL_TOOL = 'mcp__ccd_session_mgmt__set_session_model';

function readStdin() {
  try { return JSON.parse(readFileSync(0, 'utf8') || '{}'); } catch { return {}; }
}

function resultText(content) {
  if (typeof content === 'string') return content;
  if (Array.isArray(content)) return content.map((part) => part?.text ?? '').join('\n');
  return '';
}

function chatsWithoutModelSwitch(transcriptPath) {
  let lines;
  try { lines = readFileSync(transcriptPath, 'utf8').split('\n'); } catch { return []; }
  const startCallIds = new Set();
  const started = new Set();
  const switched = new Set();
  for (const line of lines) {
    let entry;
    try { entry = JSON.parse(line); } catch { continue; }
    const parts = entry?.message?.content;
    if (!Array.isArray(parts)) continue;
    for (const part of parts) {
      if (part?.type === 'tool_use' && part.name === START_TOOL) startCallIds.add(part.id);
      if (part?.type === 'tool_use' && part.name === MODEL_TOOL && part.input?.session_id) {
        switched.add(part.input.session_id);
      }
      if (part?.type === 'tool_result' && startCallIds.has(part.tool_use_id)) {
        const match = resultText(part.content).match(SESSION_ID);
        if (match) started.add(match[1]);
      }
    }
  }
  return [...started].filter((id) => !switched.has(id));
}

const input = readStdin();

if (input.hook_event_name === 'PostToolUse' && input.tool_name === START_TOOL) {
  const match = resultText(input.tool_response?.content ?? input.tool_response).match(SESSION_ID)
    ?? JSON.stringify(input.tool_response ?? '').match(SESSION_ID);
  if (match) {
    process.stdout.write(JSON.stringify({
      hookSpecificOutput: {
        hookEventName: 'PostToolUse',
        additionalContext: `New chat ${match[1]} started on THIS chat's model. Now, in this same turn, call ${MODEL_TOOL} and mcp__ccd_session_mgmt__set_session_effort on ${match[1]} with the model and effort its task is tagged for (rig, animation, design: claude-fable-5-2 · high). Owner rule 2026-11-27.`,
      },
    }));
  }
  process.exit(0);
}

if (input.hook_event_name === 'Stop' && !input.stop_hook_active) {
  const missing = chatsWithoutModelSwitch(input.transcript_path);
  if (missing.length) {
    process.stdout.write(JSON.stringify({
      decision: 'block',
      reason: `Chat(s) ${missing.join(', ')} were started but never switched to their task's model. Call ${MODEL_TOOL} and mcp__ccd_session_mgmt__set_session_effort on each now (owner rule 2026-11-27), then end the turn.`,
    }));
  }
}
process.exit(0);
