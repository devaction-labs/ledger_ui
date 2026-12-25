// Global listener of `lu:insert`: dispatch it on a `<textarea>` or text `<input>`
// (`LedgerUI.JS.insert_at_cursor(to: "#msg", text: "{{x}}")`) to insert `detail.text` at the cursor.
// Imported for its side effect by ledger_ui.esm.js. The text replaces the selection, the cursor ends
// after it, the field gets the focus back and one bubbling `input` event goes out (phx-change and the
// hooks react to it). Types with no selection (email, number) get the text appended. A field never
// focused is reported by the browser with the cursor at 0: the text goes at the end then; once it
// was focused (a single `focusin` listener keeps them in a WeakSet) position 0 is respected.
// `disabled`/`readOnly` fields and other elements are ignored. `maxlength` does not limit the insertion.
const focused = new WeakSet()

export function onFocusin(e) {
  if (e.target && typeof e.target === "object") focused.add(e.target)
}

export function onInsert(e) {
  const el = e.target
  const text = e.detail && e.detail.text
  if (typeof text !== "string" || !el || !el.tagName) return
  const tag = el.tagName
  if (tag !== "TEXTAREA" && tag !== "INPUT") return
  if (el.matches(":disabled") || el.readOnly) return // `:disabled` also covers a `<fieldset disabled>`
  if (tag === "INPUT" && !["text", "search", "url", "tel", "password", "email", "number"].includes(el.type)) return

  const was = focused.has(el) || el.ownerDocument.activeElement === el
  let start = null
  let end = null
  try { start = el.selectionStart; end = el.selectionEnd } catch (_) { /* number/email: no selection */ }
  const len = el.value.length
  if (start == null || end == null) { start = end = len }
  else if (!was && start === 0 && end === 0) { start = end = len }

  try {
    el.setRangeText(text, start, end, "end")
  } catch (_) {
    const before = el.value
    el.value = before + text
    // a number field empties itself when the result is not a number: keep what was there
    if (el.value === "" && before + text !== "") {
      el.value = before
      return
    }
  }
  el.focus()
  el.dispatchEvent(new Event("input", {bubbles: true}))
}

if (typeof window !== "undefined") {
  window.addEventListener("lu:insert", onInsert)
  document.addEventListener("focusin", onFocusin)
}
