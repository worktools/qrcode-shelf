import assert from 'node:assert/strict';
import JsBarcode from 'jsbarcode';

test('updated barcode package still produces CODE128 binary encoding', () => {
  const host = {};
  JsBarcode(host, '1234567890', { format: 'CODE128' });
  assert.equal(host.encodings[0].text, '1234567890');
  assert.match(host.encodings[0].data, /^[01]+$/);
});
import test from 'node:test';
import * as clt from '../js-out/calcit.core.mjs';
import { store, read_codes, parse_store, Op, BarcodeFormat, plugin_state_op, legacy_truthy_$q_ } from '../js-out/app.schema.mjs';
import { updater } from '../js-out/app.updater.mjs';
import { comp_container } from '../js-out/app.comp.container.mjs';
import { new_reel, Control } from '../js-out/reel.typed.mjs';
import { make_string } from '../js-out/respo.render.html.mjs';
import { with_memo_frame } from '../js-out/respo.memo.mjs';
import { event__GT_edn } from '../js-out/respo.util.format.mjs';

const tag = (name) => Symbol.for(`:${name}`);
const tagName = (sym) => typeof sym === 'symbol' ? Symbol.keyFor(sym).slice(1) : sym?.value;
const tags = Object.fromEntries(['add-code', 'touch-code', 'toggle-barcode', 'note-code', 'code-format', 'remove-code', 'id', 'note', 'format', 'gs1-128', 'codes', 'code', 'pointer', 'time', 'barcode?', 'barcode-format'].map((k) => [k, tag(k)]));
const op = (name, ...payload) => ({ __enum: 'app.schema/Op', tag: name, fields: payload });
const some = (v) => ({ __enum: 'calcit.core/Option', tag: 'some', fields: [v] });
const none = () => ({ __enum: 'calcit.core/Option', tag: 'none', fields: [] });
const isNone = (v) => v?.__enum === 'calcit.core/Option' && v.tag === 'none';
const unwrapOpt = (v) => v?.tag === 'some' ? v.fields[0] : null;
const unwrapOk = (v) => {
  assert.equal(v?.tag, 'ok', `expected :ok Result, got ${JSON.stringify(v)}`);
  return v.fields[0];
};
const get = (value, key) => unwrapOpt(clt.get(value, tags[key]));
const apply = (value, name, payload, id = 'code-a', time = 100) => updater(value, op(name, payload), id, time);

test('new codes preserve the original map storage shape and selection', () => {
  const next = apply(store, 'add-code', '1234567890');
  const code = unwrapOpt(clt.get(read_codes(next), 'code-a'));
  assert.equal(get(next, 'pointer'), 'code-a');
  assert.equal(get(code, 'id'), 'code-a');
  assert.equal(get(code, 'code'), '1234567890');
  assert.equal(get(code, 'time'), 100);
  assert.equal(get(code, 'barcode?'), false);
});

test('Enum dispatch updates notes, barcode format, toggles and ordering time', () => {
  let next = apply(store, 'add-code', '1234567890');
  next = updater(next, op('note-code', 'code-a', some('saved-note')), 'note', 100);
  next = updater(next, op('code-format', 'code-a', { __enum: 'app.schema/BarcodeFormat', tag: 'gs1-128', fields: [] }), 'format', 100);
  next = apply(next, 'toggle-barcode', 'code-a');
  next = apply(next, 'touch-code', 'code-a', 'event-b', 200);
  const code = unwrapOpt(clt.get(read_codes(next), 'code-a'));
  assert.equal(get(code, 'note'), 'saved-note');
  assert.equal(get(code, 'barcode-format'), tags['gs1-128']);
  assert.equal(get(code, 'barcode?'), true);
  assert.equal(get(code, 'time'), 200);
  next = apply(next, 'toggle-barcode', 'code-a');
  assert.equal(get(unwrapOpt(clt.get(read_codes(next), 'code-a')), 'barcode?'), false);
});

test('deleting the last code restores empty selection with Option None', () => {
  const next = apply(apply(store, 'add-code', '1234567890'), 'remove-code', 'code-a');
  assert.ok(isNone(get(next, 'pointer')), 'pointer should be None');
  assert.equal(clt.count(read_codes(next)), 0);
});

test('existing map-shaped saved data survives a Cirru EDN round trip', () => {
  const next = apply(store, 'add-code', 'legacy-code');
  const restored = unwrapOk(parse_store(clt.format_cirru_edn(next)));
  assert.equal(get(restored, 'pointer'), 'code-a');
  assert.equal(get(unwrapOpt(clt.get(read_codes(restored), 'code-a')), 'code'), 'legacy-code');
});

test('typed Reel rendering supports both empty and selected shelves', async () => {
  assert.match(with_memo_frame(() => make_string(comp_container(new_reel(store), () => {}))), /No selection/);
  const next = apply(store, 'add-code', '1234567890');
  const html = with_memo_frame(() => make_string(comp_container(new_reel(next), () => {})));
  assert.match(html, /1234567890/);
  assert.match(html, /<img\b/);
  assert.doesNotMatch(html, /No icon:/);
  // The dedicated application callback must apply controls without recording a business op.
  const main = await import('../js-out/app.main.mjs');
  const before = clt.deref(main._$s_reel);
  const toggle = { __enum: 'reel.typed/Control', tag: 'toggle', fields: [] };
  main.on_control_$x_(toggle);
  const after = clt.deref(main._$s_reel);
  assert.equal(after['display?'], !before['display?']);
  assert.equal(clt.count(after.records), clt.count(before.records));
  assert.ok(clt._$e_(after.store, before.store));
  main.on_control_$x_(toggle);
});

test('clearing a note keeps the saved :note None shape', () => {
  let next = apply(store, 'add-code', '1234567890');
  next = updater(next, op('note-code', 'code-a', some('saved-note')), 'note', 100);
  next = updater(next, op('note-code', 'code-a', none()), 'note', 100);
  const code = unwrapOpt(clt.get(read_codes(next), 'code-a'));
  assert.ok(isNone(get(code, 'note')), 'cleared note should be None');
  const restored = unwrapOk(parse_store(clt.format_cirru_edn(next)));
  assert.ok(isNone(get(unwrapOpt(clt.get(read_codes(restored), 'code-a')), 'note')), 'restored cleared note should be None');
});


test('plugin state keeps Option None, replacement semantics and EDN replay', () => {
  const cursor = [tag('create')];
  const payload = clt._$n__$M_(tag('show?'), true, tag('legacy'), none(), tag('nested'), clt._$n__$M_(tag('saved'), none()));
  const stale = clt._$n__$M_(tag('newer'), 'discarded');
  const initial = updater(store, plugin_state_op(cursor, stale), 'seed', 99);
  const operation = plugin_state_op(cursor, payload);
  const updated = updater(initial, operation, 'plugin', 100);
  const read = (v, key) => unwrapOpt(clt.get(v, tag(key)));
  const state = read(read(read(updated, 'states'), 'create'), 'data');
  assert.ok(clt._$e_(state, payload), 'update must replace the previous state');
  assert.ok(isNone(read(state, 'legacy')));
  assert.ok(isNone(read(read(state, 'nested'), 'saved')));
  const restored = unwrapOk(parse_store(clt.format_cirru_edn(updated)));
  assert.ok(clt._$e_(read(read(read(restored, 'states'), 'create'), 'data'), payload));
  const cleared = updater(updated, plugin_state_op(cursor, clt._$n__$M_()), 'clear', 101);
  assert.equal(clt.count(read(read(read(cleared, 'states'), 'create'), 'data')), 0);
});

test('legacy field truthiness keeps falsey values distinct from zero and empty text', () => {
  for (const value of [null, undefined, false]) assert.equal(legacy_truthy_$q_(value), false);
  for (const value of [true, 0, '']) assert.equal(legacy_truthy_$q_(value), true);
});

test('typed plugins create, annotate, select barcode format and remove a code', () => {
  let current = store;
  const operations = [];
  const dispatch = (operation) => {
    operations.push(operation);
    current = updater(current, operation, 'synthetic', 100);
  };
  const render = () => with_memo_frame(() => comp_container(new_reel(current), () => {}));
  const elements = (root) => {
    const found = [], seen = new WeakSet();
    const visit = (node) => {
      if (!node || typeof node !== 'object' || seen.has(node)) return;
      seen.add(node);
      if (node.__struct === 'respo.schema/Element') found.push(node);
      if (Array.isArray(node)) {
        node.forEach(visit);
        return;
      }
      if (typeof node.toArray === 'function') {
        node.toArray().forEach(visit);
        return;
      }
      for (const value of Object.values(node)) visit(value);
    };
    visit(root);
    return found;
  };
  const handler = (element, name) => unwrapOpt(clt.get(element.event, tag(name)));
  const click = (text) => {
    const element = elements(render()).findLast((node) => handler(node, 'click') && make_string({ __enum: 'respo.schema/RenderNode', tag: 'element', fields: [node] }).includes(text));
    assert.ok(element, `missing action ${text}`);
    handler(element, 'click')(event__GT_edn(new Event('click')), dispatch);
  };
  const submit = (value) => {
    const input = elements(render()).find((node) => handler(node, 'input'));
    assert.ok(input, 'prompt input is visible');
    handler(input, 'input')(event__GT_edn({ type: 'input', target: { value } }), dispatch);
    const button = elements(render()).find((node) => tagName(node.name) === 'button' && handler(node, 'click'));
    assert.ok(button, 'prompt submit is visible');
    handler(button, 'click')(event__GT_edn(new Event('click')), dispatch);
  };
  click('feather-plus-square');
  submit('1234567890');
  click('feather-edit');
  submit('synthetic-note');
  click('feather-toggle-right');
  dispatch(op('states', [tag('barcode'), tag('codes')], clt._$n__$M_(tag('show?'), true)));
  click('GS1-128');
  click('feather-x-circle');
  const confirm = elements(render()).find((node) => tagName(node.name) === 'button' && handler(node, 'click'));
  assert.ok(confirm, 'confirmation button is visible');
  handler(confirm, 'click')(event__GT_edn(new Event('click')), dispatch);
  for (const name of ['add-code', 'note-code', 'code-format', 'remove-code']) {
    assert.ok(operations.some((operation) => operation.tag === name), `${name} was dispatched`);
  }
  assert.equal(clt.count(read_codes(current)), 0);
});
