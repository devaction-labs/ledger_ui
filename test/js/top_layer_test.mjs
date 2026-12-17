// Floating boxes in the top layer (#192): Float and Tip use showPopover/hidePopover and viewport coordinates
// when the browser has the Popover API, and keep the CSS placement when it does not.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/top_layer_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {createRequire} from "node:module"
import {readFileSync, writeFileSync, mkdtempSync} from "node:fs"
import {tmpdir} from "node:os"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const require = createRequire(import.meta.url)

let JSDOM
for (const p of [process.env.JSDOM_PATH, "jsdom"].filter(Boolean)) {
  try { ({JSDOM} = require(p)); break } catch (_) { /* try the next */ }
}
const skip = JSDOM ? false : (process.env.CI === "true" || process.env.CI === "1" ? (() => { throw new Error("jsdom not found and CI is set: run `npm install` (or set JSDOM_PATH)") })() : "jsdom not found (run `npm install` or set JSDOM_PATH)")

let float, tip, w
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true, url: "https://example.test/"})
  w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, Node: w.Node, MutationObserver: w.MutationObserver, getComputedStyle: w.getComputedStyle.bind(w)})
  float = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/float.js")))).default
  const dir = mkdtempSync(join(tmpdir(), "lu-top-"))
  const lib = (n) => pathToFileURL(join(here, "../../priv/static/ledger_ui/lib/" + n)).href
  writeFileSync(join(dir, "tip.mjs"), readFileSync(join(here, "../../priv/static/ledger_ui/hooks/tip.js"), "utf8").replace("../lib/motion.js", lib("motion.js")).replace("../lib/toplayer.js", lib("toplayer.js")))
  tip = (await import(pathToFileURL(join(dir, "tip.mjs")))).default
}

// A fake Popover API (jsdom has none): showPopover/hidePopover flip a flag that `:popover-open` reads.
function withPopoverApi(on, fn) {
  const proto = w.HTMLElement.prototype
  const log = []
  const open = new WeakSet()
  const matches = proto.matches
  if (on) {
    proto.showPopover = function () { log.push("show"); open.add(this) }
    proto.hidePopover = function () { log.push("hide"); open.delete(this) }
    proto.matches = function (sel) { return sel === ":popover-open" ? open.has(this) : matches.call(this, sel) }
  }
  try {
    return fn(log)
  } finally {
    delete proto.showPopover
    delete proto.hidePopover
    proto.matches = matches
  }
}

const rect = (left, top, right, bottom) => ({left, top, right, bottom, width: right - left, height: bottom - top, x: left, y: top})

function mount(data = {}, {popover = true, root = rect(300, 200, 400, 230), box = rect(0, 0, 120, 50)} = {}) {
  const attrs = Object.entries({"data-lu-kind": "popover", "data-lu-placement": "bottom-end", "data-lu-trigger": "click", ...data}).map(([k, v]) => `${k}="${v}"`).join(" ")
  document.body.innerHTML = `<div id="root" ${attrs}><button id="trig">Open</button><div data-lu-fl id="fl" ${popover ? 'popover="manual"' : ""} hidden><div id="box">x</div></div></div>`
  const el = document.getElementById("root")
  const fl = document.getElementById("fl")
  el.getBoundingClientRect = () => ({...root})
  fl.getBoundingClientRect = () => ({...box})
  const hook = Object.assign(Object.create(float), {el, pushEvent() {}, pushEventTo() {}, liveSocket: {execJS() {}}})
  hook.mounted()
  return {hook, el, fl, trig: document.getElementById("trig")}
}

test("opens in the top layer (showPopover) and places the box with viewport coordinates", {skip}, () => {
  withPopoverApi(true, (log) => {
    const t = mount()
    t.trig.click()
    assert.deepEqual(log, ["show"])
    assert.equal(t.fl.hidden, false)
    assert.equal(t.fl.style.position, "fixed")
    // bottom-end: right edge of the box on the right edge of the root (400 - 120), 8px under it (230 + 8)
    assert.equal(t.fl.style.left, "280px")
    assert.equal(t.fl.style.top, "238px")
    assert.equal(t.fl.style.right, "auto")
    t.hook.destroyed()
  })
})

test("closing calls hidePopover and hides the box", {skip}, () => {
  withPopoverApi(true, (log) => {
    const t = mount()
    t.trig.click()
    t.trig.click()
    assert.deepEqual(log, ["show", "hide"])
    assert.equal(t.fl.hidden, true)
    t.hook.destroyed()
  })
})

test("Escape closes it and leaves the top layer", {skip}, () => {
  withPopoverApi(true, (log) => {
    const t = mount()
    t.trig.click()
    document.dispatchEvent(new w.KeyboardEvent("keydown", {key: "Escape", bubbles: true}))
    assert.deepEqual(log, ["show", "hide"])
    t.hook.destroyed()
  })
})

test("scroll and resize place it again from the new rectangle of the root", {skip}, () => {
  withPopoverApi(true, () => {
    const t = mount()
    t.trig.click()
    assert.equal(t.fl.style.top, "238px")
    t.el.getBoundingClientRect = () => rect(300, 120, 400, 150)
    window.dispatchEvent(new w.Event("scroll"))
    assert.equal(t.fl.style.top, "158px")
    t.el.getBoundingClientRect = () => rect(100, 120, 200, 150)
    window.dispatchEvent(new w.Event("resize"))
    assert.equal(t.fl.style.left, "80px")
    t.hook.destroyed()
  })
})

test("a patch while open puts it back in the top layer and places it again", {skip}, () => {
  withPopoverApi(true, (log) => {
    const t = mount()
    t.trig.click()
    t.fl.hidePopover() // as if a re-render had lost it
    t.fl.style.top = ""
    t.hook.updated()
    assert.deepEqual(log, ["show", "hide", "show"])
    assert.equal(t.fl.style.top, "238px")
    t.hook.destroyed()
  })
})

test("flips to the fallback placement when the box does not fit", {skip}, () => {
  withPopoverApi(true, () => {
    const t = mount({"data-lu-placement": "bottom", "data-lu-fallbacks": "top"}, {root: rect(300, 700, 400, 740)})
    t.fl.getBoundingClientRect = () => {
      const top = parseFloat(t.fl.style.top) || 0
      const left = parseFloat(t.fl.style.left) || 0
      return rect(left, top, left + 120, top + 50)
    }
    t.trig.click()
    assert.equal(t.fl.getAttribute("data-lu-placement"), "top")
    assert.equal(t.fl.style.top, "642px") // 700 - 8 - 50
    t.hook.destroyed()
  })
})

test("without the Popover API it keeps the CSS placement (no inline coordinates)", {skip}, () => {
  withPopoverApi(false, () => {
    const t = mount()
    t.trig.click()
    assert.equal(t.fl.hidden, false)
    assert.equal(t.fl.style.position, "")
    assert.equal(t.fl.style.left, "")
    t.trig.click()
    assert.equal(t.fl.hidden, true)
    t.hook.destroyed()
  })
})

test("a box without the popover attribute is not put in the top layer even with the API", {skip}, () => {
  withPopoverApi(true, (log) => {
    const t = mount({}, {popover: false})
    t.trig.click()
    assert.deepEqual(log, [])
    assert.equal(t.fl.style.position, "")
    t.hook.destroyed()
  })
})

test("tip: the hint is a manual popover shown in the top layer and placed from the trigger", {skip}, () => {
  withPopoverApi(true, (log) => {
    document.body.innerHTML = '<div id="h" data-lu-float-class="F" data-lu-tip-classes="{}"><span id="t" data-lu-tip="Hi"><button>b</button></span></div>'
    const h = Object.assign(Object.create(tip), {el: document.getElementById("h")})
    h.mounted()
    const t = document.getElementById("t")
    t.getBoundingClientRect = () => rect(100, 200, 160, 230)
    const orig = w.HTMLElement.prototype.getBoundingClientRect
    w.HTMLElement.prototype.getBoundingClientRect = function () { return this.matches("[role=tooltip]") ? rect(0, 0, 40, 20) : orig.call(this) }
    try {
      t.dispatchEvent(new w.MouseEvent("mouseover", {bubbles: true, relatedTarget: document.body}))
      const p = t.querySelector("[role=tooltip]")
      assert.equal(p.getAttribute("popover"), "manual")
      assert.deepEqual(log, ["show"])
      assert.equal(p.style.position, "fixed")
      assert.equal(p.style.left, "110px") // centered on 100..160
      assert.equal(p.style.top, "172px") // 200 - 8 - 20
      t.getBoundingClientRect = () => rect(100, 100, 160, 130)
      window.dispatchEvent(new w.Event("scroll"))
      assert.equal(p.style.top, "72px")
      t.dispatchEvent(new w.MouseEvent("mouseout", {bubbles: true, relatedTarget: document.body}))
      assert.equal(t.querySelector("[role=tooltip]"), null)
    } finally {
      w.HTMLElement.prototype.getBoundingClientRect = orig
      h.destroyed()
    }
  })
})
