// Shared helpers of the date/time pickers (not a hook: lives outside hooks/).
export const pad = (n) => String(n).padStart(2, "0")
export const iso = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`
export const parse = (s) => {
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(s || "")
  return m ? new Date(+m[1], +m[2] - 1, +m[3]) : null
}
export const addDays = (d, n) => new Date(d.getFullYear(), d.getMonth(), d.getDate() + n)
export const addMonths = (d, n) => new Date(d.getFullYear(), d.getMonth() + n, 1)
export const same = (a, b) => !!a && !!b && iso(a) === iso(b)
export const esc = (s) =>
  String(s ?? "").replace(/[&<>"']/g, (c) => ({"&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"}[c]))

// flatpickr-like tokens: Y y m n d j F M l D H G h i K
export function fmt(d, f, months, weekdays, time) {
  if (!d) return ""
  const h = time ? time.h : 0
  const mi = time ? time.m : 0
  return f
    .split("")
    .map((c) => {
      switch (c) {
        case "Y": return d.getFullYear()
        case "y": return pad(d.getFullYear() % 100)
        case "m": return pad(d.getMonth() + 1)
        case "n": return d.getMonth() + 1
        case "d": return pad(d.getDate())
        case "j": return d.getDate()
        case "F": return months[d.getMonth()]
        case "M": return months[d.getMonth()].slice(0, 3)
        case "l": return weekdays[d.getDay()]
        case "D": return weekdays[d.getDay()].slice(0, 3)
        case "H": return pad(h)
        case "G": return h
        case "h": return pad(h % 12 || 12)
        case "i": return pad(mi)
        case "K": return h < 12 ? "AM" : "PM"
        default: return c
      }
    })
    .join("")
}

// Whole weeks of a month: [{d: Date, out: bool}]
export function gridDays(view, weekStart) {
  const first = new Date(view.getFullYear(), view.getMonth(), 1)
  const last = new Date(view.getFullYear(), view.getMonth() + 1, 0)
  const lead = (first.getDay() - weekStart + 7) % 7
  const trail = (weekStart - 1 - last.getDay() + 14) % 7
  const out = []
  for (let d = addDays(first, -lead); d <= addDays(last, trail); d = addDays(d, 1))
    out.push({d, out: d.getMonth() !== view.getMonth()})
  return out
}

export const rotate = (list, n) => list.slice(n).concat(list.slice(0, n))

// Pushes to the LiveView (or `target`) when `event` is set.
export function push(hook, event, target, payload) {
  if (!event) return
  // a `%JS{}` arrives as the JSON of its commands: run in the browser, no payload
  if (event.startsWith("[")) return hook.js ? hook.js().exec(event) : hook.liveSocket.execJS(hook.el, event)
  if (target) hook.pushEventTo(target, event, payload)
  else hook.pushEvent(event, payload)
}

// The config of a picker hook: the JSON of `data-lu-config`, with `classes` taken from `data-lu-cls` (a
// literal of the template: it comes in the first render only). HTML from before the attribute existed
// has the classes inside the config, and they are kept. Each string is parsed again only when it changed,
// so an `updated()` whose patch did not touch them gets the same object back.
export function readConfig(hook) {
  const {luConfig, luCls} = hook.el.dataset
  if (hook.cfgRaw === luConfig && hook.clsRaw === luCls) return hook.cfgObj
  if (hook.clsRaw !== luCls || !("clsObj" in hook)) hook.clsObj = luCls ? JSON.parse(luCls) : null
  const cfg = JSON.parse(luConfig)
  if (hook.clsObj) cfg.classes = hook.clsObj
  hook.cfgRaw = luConfig
  hook.clsRaw = luCls
  hook.cfgObj = cfg
  return cfg
}

// Closes `close()` on Escape/outside click; returns a cleanup function.
// The `mousedown` listener on `document` is there only while the picker is open: the cleanup function
// has a `sync()` that reads `isOpen()` and puts the listener on or takes it off. The hook calls it after
// every change of the open state (open, close, and `updated()`); the cleanup takes it off for good.
export function dismiss(root, isOpen, close) {
  let armed = false
  const onDoc = (e) => { if (isOpen() && !root.contains(e.target)) close() }
  const onKey = (e) => { if (e.key === "Escape" && isOpen() && root.contains(document.activeElement)) { close(true); e.stopPropagation() } }
  const arm = (on) => {
    if (on === armed) return
    armed = on
    if (on) document.addEventListener("mousedown", onDoc)
    else document.removeEventListener("mousedown", onDoc)
  }
  root.addEventListener("keydown", onKey)
  const off = () => { arm(false); root.removeEventListener("keydown", onKey) }
  off.sync = () => arm(!!isOpen())
  off.sync()
  return off
}

export function emitInput(el) {
  if (el) el.dispatchEvent(new Event("input", {bubbles: true}))
}
