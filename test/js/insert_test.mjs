// lu:insert (LedgerUI.JS.insert_at_cursor/1) in jsdom.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/insert_test.mjs
// jsdom is not a dependency of the package: the tests are skipped when it cannot be found.
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : "jsdom not found (set JSDOM_PATH)"

let w
const live = new Map()
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, Event: w.Event})
  const add = w.document.addEventListener.bind(w.document)
  w.document.addEventListener = (type, fn, ...rest) => {
    live.set(type, (live.get(type) || 0) + 1)
    add(type, fn, ...rest)
  }
  await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/insert.js")))
}

function setup(html) {
  document.body.innerHTML = html
  const el = document.getElementById("t")
  const inputs = []
  el.addEventListener("input", () => inputs.push(el.value))
  return {el, inputs}
}
const insert = (el, text) => el.dispatchEvent(new w.CustomEvent("lu:insert", {bubbles: true, detail: {text}}))

test("a single focusin listener on document", {skip}, () => {
  assert.equal(live.get("focusin"), 1)
  assert.equal(live.size, 1)
})

test("inserts in the middle, keeps focus, cursor after the text, one input event", {skip}, () => {
  const {el, inputs} = setup(`<textarea id="t">A  C</textarea><button id="b">x</button>`)
  el.focus()
  el.setSelectionRange(2, 2)
  document.getElementById("b").focus()
  insert(el, "B")
  assert.equal(el.value, "A B C")
  assert.equal(document.activeElement, el)
  assert.equal(el.selectionStart, 3)
  assert.equal(el.selectionEnd, 3)
  assert.deepEqual(inputs, ["A B C"])
})

test("replaces the selection", {skip}, () => {
  const {el} = setup(`<textarea id="t">hello world</textarea>`)
  el.focus()
  el.setSelectionRange(6, 11)
  insert(el, "{{x}}")
  assert.equal(el.value, "hello {{x}}")
  assert.equal(el.selectionStart, 11)
})

test("a focused field keeps cursor 0", {skip}, () => {
  const {el} = setup(`<textarea id="t">abc</textarea><button id="b"></button>`)
  el.focus()
  el.setSelectionRange(0, 0)
  document.getElementById("b").focus()
  insert(el, "Z")
  assert.equal(el.value, "Zabc")
})

test("a field never focused gets the text at the end", {skip}, () => {
  const {el, inputs} = setup(`<textarea id="t">abc</textarea>`)
  insert(el, "Z")
  assert.equal(el.value, "abcZ")
  assert.equal(el.selectionStart, 4)
  assert.equal(inputs.length, 1)
})

test("two inserts in a row follow the cursor", {skip}, () => {
  const {el} = setup(`<textarea id="t">A  C</textarea>`)
  el.focus()
  el.setSelectionRange(2, 2)
  insert(el, "B")
  insert(el, "D")
  assert.equal(el.value, "A BD C")
})

test("an input text works and email (no selection) appends", {skip}, () => {
  let r = setup(`<input id="t" type="text" value="ab">`)
  r.el.focus()
  r.el.setSelectionRange(1, 1)
  insert(r.el, "-")
  assert.equal(r.el.value, "a-b")
  r = setup(`<input id="t" type="email" value="ab">`)
  insert(r.el, "@x")
  assert.equal(r.el.value, "ab@x")
  assert.equal(r.inputs.length, 1)
  assert.equal(document.activeElement, r.el)
})

test("disabled, readonly and other elements are left alone", {skip}, () => {
  for (const html of [`<textarea id="t" disabled>a</textarea>`, `<textarea id="t" readonly>a</textarea>`, `<input id="t" type="checkbox">`, `<div id="t">a</div>`]) {
    const {el, inputs} = setup(html)
    insert(el, "Z")
    assert.equal(inputs.length, 0, html)
    assert.ok(el.value === undefined || el.value === "a" || el.value === "on", html)
    assert.notEqual(document.activeElement, el)
  }
})

test("a field disabled by its fieldset is left alone", {skip}, () => {
  const {el, inputs} = setup(`<fieldset disabled><textarea id="t">abc</textarea></fieldset>`)
  insert(el, "Z")
  assert.equal(el.value, "abc")
  assert.equal(inputs.length, 0)
})

test("a number field appends digits and ignores a text that leaves no number", {skip}, () => {
  const {el, inputs} = setup(`<input id="t" type="number" value="12">`)
  insert(el, "3")
  assert.equal(el.value, "123")
  insert(el, "x")
  assert.equal(el.value, "123")
  assert.deepEqual(inputs, ["123"])
})
