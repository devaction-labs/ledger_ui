// LedgerUI.Hotkey: a global keyboard shortcut.
//   data-lu-keys         combinations separated by commas: "Mod+j, Mod+Shift+k"
//   data-lu-on-press     LiveView event name pushed with {key}; data-lu-target its target
//   data-lu-on-press-js  encoded %JS{} executed on the element
//   data-lu-in-inputs    "true": also fires while the focus is in a field
// `Mod` is Cmd on macOS and Ctrl elsewhere. Modifiers must match exactly.
// A combination with spaces is a sequence, pressed one key after the other: "g c" (each step within
// SEQUENCE_TIMEOUT of the one before). `data-lu-on-press` gets the whole text ("g c") as {key}.
// `linkHotkeys(root)` is the same for links: any element with `data-lu-hotkey="g c"` inside `root` is
// clicked by its shortcut (the menu items of LedgerUI.Sidebar).
const ALIASES = {esc: "escape", space: " ", spacebar: " ", del: "delete", up: "arrowup", down: "arrowdown", left: "arrowleft", right: "arrowright", plus: "+", return: "enter"}
export const FIELD = "input, textarea, select, [contenteditable]:not([contenteditable=false])"

function isMac() {
  const p = (typeof navigator !== "undefined" && (navigator.userAgentData?.platform || navigator.platform || navigator.userAgent)) || ""
  return /mac|iphone|ipad|ipod/i.test(p)
}

export function parseKeys(spec, mac = isMac()) {
  const combos = []
  for (const raw of String(spec || "").split(",")) {
    const text = raw.trim()
    if (!text) continue
    const combo = {ctrl: false, meta: false, alt: false, shift: false, key: "", text}
    const plus = text.endsWith("++") || text === "+"
    const parts = (plus ? text.slice(0, -1) : text).split("+").map((p) => p.trim()).filter(Boolean)
    const key = plus ? "+" : parts.pop()
    if (!key) continue
    for (const m of parts.map((p) => p.toLowerCase())) {
      if (m === "mod") combo[mac ? "meta" : "ctrl"] = true
      else if (m === "ctrl" || m === "control") combo.ctrl = true
      else if (m === "cmd" || m === "meta" || m === "command") combo.meta = true
      else if (m === "alt" || m === "option") combo.alt = true
      else if (m === "shift") combo.shift = true
    }
    const k = key.toLowerCase()
    combo.key = ALIASES[k] || k
    combos.push(combo)
  }
  return combos
}

// With Alt (and Shift on some layouts) `e.key` is another character: fall back to the physical key.
function keyOf(e) {
  const k = (e.key || "").toLowerCase()
  const m = /^(?:Key|Digit)(.)$/.exec(e.code || "")
  return m && (e.altKey || e.key === "Dead") ? m[1].toLowerCase() : k
}

export function matches(combo, e) {
  return e.ctrlKey === combo.ctrl && e.metaKey === combo.meta && e.altKey === combo.alt &&
    e.shiftKey === combo.shift && keyOf(e) === combo.key
}

export const SEQUENCE_TIMEOUT = 1000
const MODIFIER = /^(shift|control|alt|altgraph|meta|os)$/i

// "g c, Mod+k" -> [[g, c], [Mod+k]]: each sequence is a list of combinations and carries its `text`.
export function parseSequences(spec, mac = isMac()) {
  const out = []
  for (const raw of String(spec || "").split(",")) {
    const text = raw.trim()
    if (!text) continue
    // "Mod + j" is one combination, as it always was: only a space between two keys starts a new step
    const steps = text.replace(/\s*\+\s*(?=\S)/g, "+").split(/\s+/).map((step) => parseKeys(step, mac)[0])
    if (!steps.length || steps.some((s) => !s)) continue
    steps.text = text
    out.push(steps)
  }
  return out
}

// Follows the keys pressed against a list of sequences. `step(e, sequences)` gives back the sequence
// this key completes (or null) and remembers the keys that may still be the start of one.
export function tracker(timeout = SEQUENCE_TIMEOUT) {
  let keys = []
  let last = 0
  return {
    reset() { keys = [] },
    step(e, sequences, now = Date.now()) {
      if (now - last > timeout) keys = []
      if (keys.length && MODIFIER.test(e.key || "")) return null // holding Shift between two steps is not a step
      last = now
      keys.push(e)
      // the longest run of the last keys that is, or starts, a sequence
      for (let from = 0; from < keys.length; from++) {
        const run = keys.slice(from)
        const fits = sequences.filter((seq) => seq.length >= run.length && run.every((k, i) => matches(seq[i], k)))
        if (!fits.length) continue
        const done = fits.find((seq) => seq.length === run.length)
        keys = done ? [] : run
        return done || null
      }
      keys = []
      return null
    },
  }
}

// Shortcuts of links: `data-lu-hotkey` on any element inside `root`. Gives back the `keydown` handler
// (the caller owns the listener); a completed shortcut clicks the element, unless it is the current
// page (`aria-current="page"`) or disabled. Keys typed in a field are ignored.
export function linkHotkeys(root, timeout = SEQUENCE_TIMEOUT) {
  const track = tracker(timeout)
  const cache = new Map()
  const parsed = (spec) => {
    if (!cache.has(spec)) cache.set(spec, parseSequences(spec))
    return cache.get(spec)
  }
  return (e, now = Date.now()) => {
    if (e.defaultPrevented || e.target?.closest?.(FIELD)) return track.reset()
    const owner = new Map()
    for (const node of root.querySelectorAll("[data-lu-hotkey]")) {
      for (const seq of parsed(node.getAttribute("data-lu-hotkey"))) if (!owner.has(seq)) owner.set(seq, node)
    }
    if (!owner.size) return
    const done = track.step(e, [...owner.keys()], now)
    if (!done) return
    const node = owner.get(done)
    e.preventDefault()
    if (node.getAttribute("aria-current") === "page" || node.getAttribute("aria-disabled") === "true" || node.disabled) return
    node.click()
  }
}

export default {
  mounted() {
    this.parsed = null
    this.parsedFrom = null
    this.track = tracker()
    this.onKey = (e) => {
      const el = this.el
      const spec = el.getAttribute("data-lu-keys")
      if (spec !== this.parsedFrom) { this.parsed = parseSequences(spec); this.parsedFrom = spec }
      if (el.getAttribute("data-lu-in-inputs") !== "true" && e.target?.closest?.(FIELD)) return this.track.reset()
      const seq = this.track.step(e, this.parsed)
      if (!seq) return
      e.preventDefault()
      this.fire(seq.text)
    }
    document.addEventListener("keydown", this.onKey)
  },

  fire(key) {
    const el = this.el
    const event = el.getAttribute("data-lu-on-press")
    const js = el.getAttribute("data-lu-on-press-js")
    if (event) {
      const target = el.getAttribute("data-lu-target")
      if (target) this.pushEventTo(/^\d+$/.test(target) ? `[data-phx-component="${target}"]` : target, event, {key})
      else this.pushEvent(event, {key})
    }
    if (js) this.liveSocket.execJS(el, js)
  },

  destroyed() {
    document.removeEventListener("keydown", this.onKey)
  },
}
