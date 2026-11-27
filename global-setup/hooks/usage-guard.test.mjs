import assert from 'node:assert/strict';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { lastContextTokens, shouldBlock } from './usage-guard.mjs';

test('shouldBlock always returns false (night block removed)', () => {
  assert.equal(shouldBlock(), false);
});

test('reads the latest context size and survives a broken or missing transcript', () => {
  const path = join(mkdtempSync(join(tmpdir(), 'guard-')), 'chat.jsonl');
  const reply = (tokens) => JSON.stringify({ type: 'assistant', message: { usage: { input_tokens: 1, cache_read_input_tokens: tokens } } });
  writeFileSync(path, `${reply(1000)}\n${reply(250000)}\n{"type":"assistant","usage" broken\n`);
  assert.equal(lastContextTokens(path), 250001);
  assert.equal(lastContextTokens('missing.jsonl'), 0);
  assert.equal(lastContextTokens(undefined), 0);
});
