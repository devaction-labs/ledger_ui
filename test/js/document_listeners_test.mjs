// filter_menu, avatar_more, fab_dial, card_table, phone_input and tip follow the same rule (further down): their
// listeners on `document` and `window` are there only while the panel (or the hint) of that instance is open.
// select, autocomplete and tags_input do not leave a listener on `document` per instance (#131): the
// `pointerdown` that closes a list is there only while that list is open, and a form reset reaches all the
// selects through one listener, which goes when the last select is destroyed.
//   JSDOM_PATH=/path/to/node_modules/jsdom node --test test/js/document_listeners_test.mjs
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

// The listeners on `document` and on `window`, by type (what is added minus what is removed).
const live = new Map()
const liveWin = new Map()
let select, autocomplete, tags
let filterMenu, avatarMore, fabDial, cardTable, phoneInput, tip
// Wraps add/removeEventListener of `target`; returns the count of live listeners of a type.
function track(target) {
  const add = target.addEventListener.bind(target)
  const remove = target.removeEventListener.bind(target)
  const fns = new Map()
  target.addEventListener = (type, fn, ...rest) => {
    const set = fns.get(type) || new Set()
    if (!set.has(fn)) { set.add(fn); fns.set(type, set) }
    add(type, fn, ...rest)
  }
  target.removeEventListener = (type, fn, ...rest) => {
    const set = fns.get(type)
    if (set) set.delete(fn)
    remove(type, fn, ...rest)
  }
  return (type) => (fns.get(type) || new Set()).size
}
if (JSDOM) {
  const dom = new JSDOM("<!doctype html><body></body>", {pretendToBeVisual: true})
  const w = dom.window
  Object.assign(globalThis, {window: w, document: w.document, MutationObserver: w.MutationObserver, Event: w.Event, CSS: {escape: (s) => s}})
  Object.assign(globalThis, {
    Node: w.Node, HTMLElement: w.HTMLElement, CustomEvent: w.CustomEvent, getComputedStyle: w.getComputedStyle.bind(w),
    requestAnimationFrame: w.requestAnimationFrame.bind(w), cancelAnimationFrame: w.cancelAnimationFrame.bind(w),
  })
  globalThis.ResizeObserver = class { observe() {} unobserve() {} disconnect() {} }
  w.Element.prototype.scrollIntoView = function () {}
  live.get = track(w.document)
  liveWin.get = track(w)
  const load = async (name) => (await import(pathToFileURL(join(here, `../../priv/static/ledger_ui/hooks/${name}.js`)))).default
  filterMenu = await load("filter_menu")
  avatarMore = await load("avatar_more")
  fabDial = await load("fab_dial")
  cardTable = await load("card_table")
  phoneInput = await load("phone_input")
  tip = await load("tip")
  select = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/select.js")))).default
  autocomplete = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/autocomplete.js")))).default
  tags = (await import(pathToFileURL(join(here, "../../priv/static/ledger_ui/hooks/tags_input.js")))).default
}

const CLS = {chip: "chip", remove: "rm", icon: "ic", right: "rt", ck: "ck", more: "mr"}
const press = (target, k) => target.dispatchEvent(new window.KeyboardEvent("keydown", {key: k, bubbles: true, cancelable: true}))
const hook = (def, el) => Object.assign(Object.create(def), {el, pushEvent() {}, pushEventTo() {}})

function selectEl(i) {
  const el = document.createElement("div")
  el.id = `s${i}`
  el.dataset.luCls = JSON.stringify(CLS)
  el.innerHTML =
    `<span data-part="select-control" tabindex="0"><span data-part="select-value" data-ph>Pick</span></span>` +
    `<div data-part="select-panel" hidden><div data-lu-list><button type="button" data-part="listbox-option" data-lu-value="a">A</button></div><div data-lu-empty hidden></div></div>` +
    `<select name="f[v]" hidden><option value="" selected></option></select>`
  return el
}
function autoEl(i) {
  const el = document.createElement("div")
  el.id = `a${i}`
  el.innerHTML =
    `<span data-part="autocomplete-control"><input type="text" data-lu-q><input type="hidden" data-lu-v value=""></span>` +
    `<div data-part="autocomplete-panel" hidden><div data-lu-list><button type="button" data-part="listbox-option" data-lu-value="a" data-lu-label="A"><span data-lu-lbl>A</span></button></div><div data-lu-empty hidden></div></div>`
  return el
}
function tagsEl(i) {
  const el = document.createElement("span")
  el.id = `t${i}`
  el.dataset.luCls = JSON.stringify({tag: "tag", remove: "rm", right: "rt", icon: "ic"})
  el.innerHTML =
    `<input data-part="tags-input-control">` +
    `<div data-part="tags-input-panel" hidden><div data-lu-list><button type="button" data-part="listbox-option" data-lu-value="a" data-lu-label="A">A</button></div><div data-lu-empty hidden></div></div>` +
    `<select name="t[]" multiple hidden><option value="" selected></option></select>`
  return el
}

const KINDS = [
  ["select", () => select, selectEl, (el) => el.querySelector('[data-part="select-control"]')],
  ["autocomplete", () => autocomplete, autoEl, (el) => el.querySelector("input[data-lu-q]")],
  ["tags_input", () => tags, tagsEl, (el) => el.querySelector("input")],
]

for (const [name, def, make, opener] of KINDS) {
  test(`${name}: ten closed instances leave no pointerdown on document; one open leaves one`, {skip}, () => {
    document.body.innerHTML = ""
    const before = live.get("pointerdown")
    const hooks = []
    for (let i = 0; i < 10; i++) {
      const el = make(i)
      document.body.appendChild(el)
      const h = hook(def(), el)
      h.mounted()
      hooks.push(h)
    }
    assert.equal(live.get("pointerdown"), before, "closed: none")
    press(opener(hooks[3].el), "ArrowDown")
    assert.equal(live.get("pointerdown"), before + 1, "open: one")
    // A pointerdown outside closes it and takes the listener off.
    document.body.dispatchEvent(new window.Event("pointerdown", {bubbles: true}))
    assert.equal(live.get("pointerdown"), before, "closed again: none")
    press(opener(hooks[3].el), "ArrowDown")
    assert.equal(live.get("pointerdown"), before + 1)
    hooks[3].destroyed()
    assert.equal(live.get("pointerdown"), before, "destroyed while open: none")
    for (const h of hooks) h.destroyed()
  })

  test(`${name}: a pointerdown inside does not close it`, {skip}, () => {
    document.body.innerHTML = ""
    const el = make(0)
    document.body.appendChild(el)
    const h = hook(def(), el)
    h.mounted()
    press(opener(el), "ArrowDown")
    assert.equal(h.isOpen, true)
    el.dispatchEvent(new window.Event("pointerdown", {bubbles: true}))
    assert.equal(h.isOpen, true)
    document.body.dispatchEvent(new window.Event("pointerdown", {bubbles: true}))
    assert.equal(h.isOpen, false)
    h.destroyed()
  })
}

test("select: one reset listener for all the selects, removed with the last", {skip}, async () => {
  document.body.innerHTML = ""
  const before = live.get("reset")
  const form = document.createElement("form")
  document.body.appendChild(form)
  const hooks = []
  for (let i = 0; i < 12; i++) {
    const el = selectEl(i)
    form.appendChild(el)
    const h = hook(select, el)
    h.mounted()
    hooks.push(h)
  }
  assert.equal(live.get("reset"), before + 1)
  // The reset still reaches each of them (the browser fires `reset` on the form, bubbling to document).
  let reset = 0
  for (const h of hooks) { const f = h.reset; h.reset = function () { reset++; return f.call(this) } }
  form.dispatchEvent(new window.Event("reset", {bubbles: true}))
  await new Promise((r) => setTimeout(r, 5))
  assert.equal(reset, 12)
  for (const h of hooks.slice(0, 11)) h.destroyed()
  assert.equal(live.get("reset"), before + 1, "one is left")
  hooks[11].destroyed()
  assert.equal(live.get("reset"), before, "none is left")
})

// ---- filter_menu, avatar_more, fab_dial, card_table, phone_input, tip ---------------------------------------
// Every type any of these hooks puts on `document` or `window` (popfloat's scroll/resize included).
const TYPES = [
  ["document", "pointerdown"], ["document", "mousedown"], ["document", "click"], ["document", "keydown"],
  ["window", "scroll"], ["window", "resize"],
]
const counts = () => TYPES.map(([t, type]) => (t === "document" ? live : liveWin).get(type))
const plus = (base, on) => base.map((n, i) => n + (on.includes(TYPES[i].join(":")) ? 1 : 0))
const fire = (target, type, init = {}) => target.dispatchEvent(new window.MouseEvent(type, {bubbles: true, cancelable: true, ...init}))
const tickMO = () => new Promise((r) => setTimeout(r, 0))

function filterEl(i, open = false) {
  const el = document.createElement("span")
  el.id = `fm${i}`
  el.innerHTML =
    `<button data-lu-trigger aria-expanded="${open}">Filters</button><span data-lu-count hidden>0</span>` +
    `<span data-part="filter-popup"${open ? "" : " hidden"}><div data-lu-group="s[]" data-lu-type="multiple">` +
    `<button data-lu-row aria-expanded="false">S</button><div data-lu-sub hidden><input type="checkbox" name="s[]" value="a"></div></div>` +
    `<button data-lu-clear>Clear</button><button data-lu-apply>Apply</button></span>`
  return el
}
function avatarEl(i) {
  const el = document.createElement("span")
  el.id = `av${i}-wrap`
  el.setAttribute("data-part", "avatar-more-wrap")
  el.innerHTML =
    `<button type="button" data-part="avatar-more" aria-expanded="false">+3</button>` +
    `<span id="av${i}" data-part="avatar-more-menu" hidden popover="manual" data-lu-placement="bottom-start">x</span>`
  return el
}
function dialEl(i, state = "closed") {
  const el = document.createElement("div")
  el.id = `fd${i}`
  el.setAttribute("data-state", state)
  el.innerHTML = `<button data-part="fab-dial-button" aria-expanded="${state === "open"}"></button><a role="menuitem" tabindex="-1" href="#">a</a>`
  return el
}
function tableEl(i) {
  const table = document.createElement("table")
  table.innerHTML =
    `<tbody id="ct${i}"><tr id="ct${i}-r1" data-ct-row tabindex="0" aria-expanded="false"><td>1</td></tr>` +
    `<tr data-part="table-panel-row" hidden><td><div data-part="table-panel"><span data-part="table-panel-item">x</span></div></td></tr>` +
    `<tr id="ct${i}-r2" data-ct-row tabindex="0" aria-expanded="false"><td>2</td></tr></tbody>`
  // jsdom has no layout: the item of the panel counts as rendered
  Object.defineProperty(table.querySelector("[data-part=table-panel-item]"), "offsetParent", {value: document.body, configurable: true})
  return table
}
function phoneEl(i) {
  const el = document.createElement("div")
  el.id = `ph${i}`
  el.dataset.luCountry = "BR"
  el.dataset.luCountries = "BR,PT"
  el.innerHTML =
    `<span data-lu-phone-picker tabindex="0"><b data-lu-phone-iso></b><span data-lu-phone-dial></span></span>` +
    `<input data-lu-phone-number><input type="hidden" data-lu-phone-value>` +
    `<div data-lu-phone-pop hidden popover="manual"><input data-lu-phone-search>` +
    `<div role="listbox" data-lu-phone-list data-lu-row-class="row" data-lu-right-class="right"></div>` +
    `<div data-lu-phone-empty hidden></div></div>`
  return el
}
function tipEl(i) {
  const el = document.createElement("div")
  el.id = `tips${i}`
  el.dataset.luTipClasses = JSON.stringify({neutral: "n"})
  el.innerHTML = `<span data-lu-tip="Save the draft"><button>Save</button></span>`
  return el
}

// name, hook, element (appended to the body; the hook element is `root(el)`), how a person opens it, is it open,
// the event outside that closes it, the listeners it has while open.
const PANELS = [
  {
    name: "filter_menu", def: () => filterMenu, make: filterEl, root: (el) => el,
    open: (h) => h.el.querySelector("[data-lu-trigger]").click(),
    isOpen: (h) => !h.el.querySelector('[data-part="filter-popup"]').hidden,
    outside: "pointerdown", inside: (h) => h.el.querySelector("[data-lu-apply]"),
    on: ["document:pointerdown"],
  },
  {
    name: "avatar_more", def: () => avatarMore, make: avatarEl, root: (el) => el,
    open: (h) => h.el.querySelector("[data-part=avatar-more]").click(),
    isOpen: (h) => !h.el.querySelector("[data-part=avatar-more-menu]").hidden,
    outside: "mousedown", inside: (h) => h.el.querySelector("[data-part=avatar-more-menu]"),
    on: ["document:mousedown", "window:scroll", "window:resize"],
  },
  {
    name: "fab_dial", def: () => fabDial, make: dialEl, root: (el) => el,
    open: (h) => h.el.querySelector("button").click(),
    isOpen: (h) => h.el.getAttribute("data-state") === "open",
    outside: "pointerdown", inside: (h) => h.el.querySelector("button"),
    on: ["document:pointerdown"],
  },
  {
    name: "card_table", def: () => cardTable, make: tableEl, root: (el) => el.querySelector("tbody"),
    open: (h) => h.el.querySelector("tr[data-ct-row] td").click(),
    isOpen: (h) => !h.el.querySelector("[data-part=table-panel-row]").hidden,
    outside: "click", inside: (h) => h.el.querySelector("[data-part=table-panel-item]"),
    exclusive: true,
    on: ["document:click", "document:keydown"],
  },
  {
    name: "phone_input", def: () => phoneInput, make: phoneEl, root: (el) => el,
    open: (h) => h.el.querySelector("[data-lu-phone-picker]").click(),
    isOpen: (h) => !h.el.querySelector("[data-lu-phone-pop]").hidden,
    outside: "mousedown", inside: (h) => h.el.querySelector("[data-lu-phone-search]"),
    on: ["document:mousedown", "window:scroll", "window:resize"],
  },
  {
    name: "tip", def: () => tip, make: tipEl, root: (el) => el,
    open: (h) => fire(h.el.querySelector("button"), "mouseover", {relatedTarget: document.body}),
    isOpen: (h) => !!h.el.querySelector("[role=tooltip]"),
    // a hint has no "outside": the pointer leaving the trigger takes it away
    close: (h) => fire(h.el.querySelector("button"), "mouseout", {relatedTarget: document.body}),
    inside: null,
    on: ["document:keydown", "window:scroll", "window:resize"],
  },
]

function mountMany(p, n) {
  document.body.innerHTML = ""
  const hooks = []
  for (let i = 0; i < n; i++) {
    const el = p.make(i)
    document.body.appendChild(el)
    const h = hook(p.def(), p.root(el))
    h.mounted()
    hooks.push(h)
  }
  return hooks
}

for (const p of PANELS) {
  const shut = (h) => (p.close ? p.close(h) : fire(document.body, p.outside))

  test(`${p.name}: ten closed instances leave nothing on document or window; one open leaves its own`, {skip}, () => {
    document.body.innerHTML = ""
    const before = counts()
    const hooks = mountMany(p, 10)
    assert.deepEqual(counts(), before, "closed: none")
    p.open(hooks[3])
    assert.equal(p.isOpen(hooks[3]), true)
    assert.deepEqual(counts(), plus(before, p.on), "open: one of each")
    shut(hooks[3])
    assert.equal(p.isOpen(hooks[3]), false, "closed from outside")
    assert.deepEqual(counts(), before, "closed again: none")
    // open, close, open: no listener piles up
    p.open(hooks[3])
    p.open(hooks[5])
    // card_table: the click that opens a row of another table is a click outside this one, which closes
    if (p.exclusive) assert.equal(p.isOpen(hooks[3]), false, "one panel at a time")
    assert.deepEqual(counts(), p.exclusive ? plus(before, p.on) : plus(plus(before, p.on), p.on), "one of each per open instance")
    shut(hooks[5])
    if (!p.close) assert.equal(p.isOpen(hooks[3]), false, "the event outside closes every open one")
    p.open(hooks[3])
    assert.equal(p.isOpen(hooks[3]), true)
    assert.deepEqual(counts(), plus(before, p.on))
    hooks[3].destroyed()
    assert.deepEqual(counts(), before, "destroyed while open: none")
    for (const h of hooks) if (h !== hooks[3]) h.destroyed()
    assert.deepEqual(counts(), before)
  })

  if (p.inside) {
    test(`${p.name}: the event inside does not close it, the one outside does`, {skip}, () => {
      const [h] = mountMany(p, 1)
      p.open(h)
      fire(p.inside(h), p.outside)
      assert.equal(p.isOpen(h), true)
      fire(document.body, p.outside)
      assert.equal(p.isOpen(h), false)
      h.destroyed()
    })
  }
}

test("filter_menu: rendered open by the server, it has the listener from the mount; Esc and Apply take it off", {skip}, () => {
  document.body.innerHTML = ""
  const before = live.get("pointerdown")
  const el = filterEl(0, true)
  document.body.appendChild(el)
  const h = hook(filterMenu, el)
  h.mounted()
  assert.equal(h.isOpen, true)
  assert.equal(live.get("pointerdown"), before + 1)
  h.updated()
  assert.equal(live.get("pointerdown"), before + 1, "a patch keeps it")
  press(el.querySelector("[data-lu-clear]"), "Escape")
  assert.equal(h.isOpen, false)
  assert.equal(live.get("pointerdown"), before)
  el.querySelector("[data-lu-trigger]").click()
  assert.equal(live.get("pointerdown"), before + 1)
  el.querySelector("[data-lu-trigger]").click()
  assert.equal(live.get("pointerdown"), before, "the trigger closes it")
  el.querySelector("[data-lu-trigger]").click()
  h.pushEvent = () => {}
  el.dataset.luOnApply = "apply"
  el.querySelector("[data-lu-apply]").click()
  assert.equal(h.isOpen, false)
  assert.equal(live.get("pointerdown"), before, "Apply closes it")
  h.destroyed()
})

test("fab_dial: open from the server, from the keyboard or from outside the hook; every close takes the listener off", {skip}, async () => {
  document.body.innerHTML = ""
  const before = live.get("pointerdown")
  const el = dialEl(0, "open")
  document.body.appendChild(el)
  const h = hook(fabDial, el)
  h.mounted()
  assert.equal(live.get("pointerdown"), before + 1, "rendered open")
  press(el, "Escape")
  assert.equal(el.getAttribute("data-state"), "closed")
  assert.equal(live.get("pointerdown"), before)
  press(el.querySelector("button"), "ArrowDown")
  assert.equal(el.getAttribute("data-state"), "open")
  assert.equal(live.get("pointerdown"), before + 1, "the arrows open it")
  el.querySelector("[role=menuitem]").addEventListener("click", (e) => e.preventDefault())
  el.querySelector("[role=menuitem]").click()
  assert.equal(live.get("pointerdown"), before, "an action closes it")
  // `data-state` written by something else (a JS command, a patch): the hook follows the attribute
  el.setAttribute("data-state", "open")
  await tickMO()
  assert.equal(live.get("pointerdown"), before + 1)
  fire(document.body, "pointerdown")
  assert.equal(el.getAttribute("data-state"), "closed")
  assert.equal(live.get("pointerdown"), before)
  el.setAttribute("data-state", "open")
  await tickMO()
  el.setAttribute("data-state", "closed")
  await tickMO()
  assert.equal(live.get("pointerdown"), before)
  el.setAttribute("data-state", "open")
  h.updated()
  assert.equal(live.get("pointerdown"), before + 1, "a patch that opens it")
  h.destroyed()
  assert.equal(live.get("pointerdown"), before)
  el.setAttribute("data-state", "closed")
  el.setAttribute("data-state", "open")
  await tickMO()
  assert.equal(live.get("pointerdown"), before, "nothing comes back after destroyed")
})

test("card_table: Esc, a second click, another row, a control and a patch that drops the row take the listeners off", {skip}, () => {
  document.body.innerHTML = ""
  const before = counts()
  const open = plus(before, ["document:click", "document:keydown"])
  const table = tableEl(0)
  document.body.appendChild(table)
  const body = table.querySelector("tbody")
  const h = hook(cardTable, body)
  h.mounted()
  const [r1, r2] = body.querySelectorAll("tr[data-ct-row]")
  const panel = body.querySelector("[data-part=table-panel-row]")

  r1.firstElementChild.click()
  assert.equal(panel.hidden, false)
  assert.deepEqual(counts(), open)
  press(document.body, "Escape")
  assert.equal(panel.hidden, true, "Esc anywhere closes it")
  assert.deepEqual(counts(), before)

  press(r1, "Enter")
  assert.equal(panel.hidden, false, "Enter on the row opens it")
  assert.deepEqual(counts(), open)
  r1.firstElementChild.click()
  assert.equal(panel.hidden, true, "a second click closes it")
  assert.deepEqual(counts(), before)

  r1.firstElementChild.click()
  r2.firstElementChild.click() // a row with no panel: the open one closes, nothing opens
  assert.equal(panel.hidden, true)
  assert.deepEqual(counts(), before)

  r1.firstElementChild.click()
  h.updated()
  assert.equal(panel.hidden, false, "a patch keeps it open")
  assert.deepEqual(counts(), open)
  r1.remove()
  h.updated()
  assert.equal(h.state, null)
  assert.deepEqual(counts(), before, "the row is gone: no listener")
  h.destroyed()
  assert.deepEqual(counts(), before)
})

test("phone_input: Esc, the picker and a choice take the listeners off", {skip}, () => {
  document.body.innerHTML = ""
  const before = counts()
  const open = plus(before, ["document:mousedown", "window:scroll", "window:resize"])
  const el = phoneEl(0)
  document.body.appendChild(el)
  const h = hook(phoneInput, el)
  h.mounted()
  const picker = el.querySelector("[data-lu-phone-picker]")
  const pop = el.querySelector("[data-lu-phone-pop]")

  press(picker, "ArrowDown")
  assert.equal(pop.hidden, false)
  assert.deepEqual(counts(), open)
  press(picker, "Enter") // already open: still one of each
  assert.deepEqual(counts(), open)
  press(el.querySelector("[data-lu-phone-search]"), "Escape")
  assert.equal(pop.hidden, true)
  assert.deepEqual(counts(), before)

  picker.click()
  assert.deepEqual(counts(), open)
  h.updated()
  assert.deepEqual(counts(), open, "a patch keeps them")
  picker.click()
  assert.equal(pop.hidden, true, "the picker toggles")
  assert.deepEqual(counts(), before)

  picker.click()
  el.querySelector('[data-lu-iso="PT"]').click()
  assert.equal(pop.hidden, true)
  assert.equal(el.dataset.luCountry, "PT")
  assert.deepEqual(counts(), before, "a choice closes it")
  h.destroyed()
  assert.deepEqual(counts(), before)
})

test("tip: Esc, a scroll that takes the trigger out of the window, the focus and a patch take the listeners off", {skip}, async () => {
  document.body.innerHTML = ""
  const before = counts()
  const shown = plus(before, ["document:keydown", "window:scroll", "window:resize"])
  const el = tipEl(0)
  document.body.appendChild(el)
  const h = hook(tip, el)
  h.mounted()
  const b = el.querySelector("button")
  const hint = () => el.querySelector("[role=tooltip]")
  const over = () => fire(b, "mouseover", {relatedTarget: document.body})

  over()
  assert.deepEqual(counts(), shown)
  press(document.body, "Escape")
  assert.equal(hint(), null, "Esc anywhere hides it")
  assert.deepEqual(counts(), before)

  over()
  window.dispatchEvent(new window.Event("scroll"))
  assert.ok(hint(), "a scroll with the trigger in the window keeps it")
  assert.deepEqual(counts(), shown)
  b.parentNode.getBoundingClientRect = () => ({top: -50, bottom: -10, left: 0, right: 10})
  window.dispatchEvent(new window.Event("resize"))
  assert.equal(hint(), null, "the trigger left the window")
  assert.deepEqual(counts(), before)
  delete b.parentNode.getBoundingClientRect

  b.dispatchEvent(new window.FocusEvent("focusin", {bubbles: true}))
  assert.ok(hint())
  assert.deepEqual(counts(), shown)
  b.dispatchEvent(new window.FocusEvent("focusout", {bubbles: true}))
  assert.equal(hint(), null)
  assert.deepEqual(counts(), before)

  // a hint that waits for its delay has no listener yet
  b.parentNode.setAttribute("data-lu-tip-delay", "5")
  over()
  assert.deepEqual(counts(), before)
  await new Promise((r) => setTimeout(r, 15))
  assert.ok(hint())
  assert.deepEqual(counts(), shown)
  // the patch removed the trigger
  b.parentNode.remove()
  h.updated()
  assert.deepEqual(counts(), before)
  h.destroyed()
  assert.deepEqual(counts(), before)
})

test("avatar_more: Esc and the button take the listeners off", {skip}, () => {
  document.body.innerHTML = ""
  const before = counts()
  const open = plus(before, ["document:mousedown", "window:scroll", "window:resize"])
  const el = avatarEl(0)
  document.body.appendChild(el)
  const h = hook(avatarMore, el)
  h.mounted()
  const btn = el.querySelector("[data-part=avatar-more]")
  btn.click()
  assert.equal(btn.getAttribute("aria-expanded"), "true")
  assert.deepEqual(counts(), open)
  h.updated()
  assert.deepEqual(counts(), open, "a patch keeps them")
  press(btn, "Escape")
  assert.equal(btn.getAttribute("aria-expanded"), "false")
  assert.deepEqual(counts(), before)
  btn.click()
  btn.click()
  assert.deepEqual(counts(), before, "the button toggles")
  h.destroyed()
})
