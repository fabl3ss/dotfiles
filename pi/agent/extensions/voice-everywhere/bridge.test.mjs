import { test } from 'node:test';
import assert from 'node:assert/strict';
import { installVoiceEverywhere } from './bridge.mjs';

function setup({ delayed = false, mode = 'tui' } = {}) {
  const events = new Map(), shortcuts = new Map(), commands = new Map();
  const listeners = new Set(), pastes = [], notices = [], received = [];
  let focus = { handleInput: data => received.push(data) }, finish, calls = 0, renders = 0;
  const renderer = { getFocusedComponent: () => focus, requestRender: () => renders++ };
  const ctx = { mode, hasUI: true, ui: {
    setWidget(_key, factory) { if (typeof factory === 'function') factory(renderer); },
    onTerminalInput(fn) { listeners.add(fn); return () => listeners.delete(fn); },
    pasteToEditor: text => pastes.push(text),
    notify: (...args) => notices.push(args),
  } };
  const pi = {
    on(event, handler) { const list = events.get(event) ?? []; list.push(handler); events.set(event, list); },
    registerShortcut(key, options) { shortcuts.set(key, options); },
    registerCommand(name, options) { commands.set(name, options); },
  };
  installVoiceEverywhere(pi, adapter => {
    const handler = async context => {
      calls++;
      if (delayed) await new Promise(resolve => finish = resolve);
      context.ui.pasteToEditor('spoken words');
    };
    adapter.registerShortcut('ctrl+alt+v', { handler });
    adapter.registerCommand('voice', { handler: (_args, context) => handler(context) });
  }, (data, shortcut) => data === shortcut);
  const emit = async event => { for (const fn of events.get(event) ?? []) await fn({}, ctx); };
  const input = data => { for (const fn of listeners) if (fn(data)?.consume) return true; return false; };
  const flush = () => new Promise(resolve => setImmediate(resolve));
  return { ctx, shortcuts, commands, listeners, received, pastes, notices, emit, input, flush,
    changeFocus() { focus = { handleInput() {} }; }, finish: () => finish(),
    get calls() { return calls; }, get renders() { return renders; } };
}

test('shortcut runs once globally and sends bracketed paste to focused dialog', async () => {
  const s = setup(); await s.emit('session_start');
  assert.equal(s.input('ctrl+alt+v'), true); await s.flush();
  assert.equal(s.calls, 1);
  assert.deepEqual(s.received, ['\x1b[200~spoken words\x1b[201~']);
  assert.deepEqual(s.pastes, []); assert.equal(s.renders, 1);
});
test('unrelated keys pass through unchanged', async () => {
  const s = setup(); await s.emit('session_start');
  assert.equal(s.input('hello'), false); await s.flush(); assert.equal(s.calls, 0);
});
test('focus changes preserve transcript in main editor with a warning', async () => {
  const s = setup({ delayed: true }); await s.emit('session_start');
  s.input('ctrl+alt+v'); await s.flush(); s.changeFocus(); s.finish(); await s.flush();
  assert.deepEqual(s.received, []); assert.deepEqual(s.pastes, ['spoken words']);
  assert.equal(s.notices[0][1], 'warning');
});
test('voice command uses focused input too', async () => {
  const s = setup(); await s.emit('session_start');
  await s.commands.get('voice').handler('', s.ctx);
  assert.deepEqual(s.received, ['\x1b[200~spoken words\x1b[201~']);
});
test('session start replaces listener; shutdown removes it', async () => {
  const s = setup(); await s.emit('session_start'); await s.emit('session_start');
  assert.equal(s.listeners.size, 1); await s.emit('session_shutdown');
  assert.equal(s.listeners.size, 0); assert.equal(s.input('ctrl+alt+v'), false);
});
test('non-TUI mode does not install terminal hooks', async () => {
  const s = setup({ mode: 'rpc' }); await s.emit('session_start');
  assert.equal(s.listeners.size, 0);
});
