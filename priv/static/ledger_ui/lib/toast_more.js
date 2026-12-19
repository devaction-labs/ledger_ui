// The "Show more" button of a toast (`[data-part=toast-more]`), shared by the `LedgerUI.ToastMore` hook (cards the
// page renders) and the Toaster (cards it draws): the description is cut in `data-clamp` lines by CSS; this opens the
// card. Contract: the button is inside a `[data-part=toast-card]` or `[data-part=status-toast]`, the cut text is the
// `[data-clamp]` element, the button's `[data-part=toast-more-label]` holds its text and `data-more`/`data-less` the
// two labels. Open = `data-expanded` on the card (the CSS lets the text run free and shows the actions); the card
// also gets `data-lu-paused`, the Toaster's signal to stop the timers while it is open. `data-clamped` says the text
// really is cut (the actions wait only then).
import {reduced} from "./motion.js"

const CARD = "[data-part=toast-card],[data-part=status-toast]"
const DURATION = 160
const EASING = "cubic-bezier(.2,.8,.2,1)"

export const cardOf = (btn) => btn.closest(CARD)

function paint(btn, open) {
  btn.setAttribute("aria-expanded", open ? "true" : "false")
  const label = btn.querySelector("[data-part=toast-more-label]")
  const text = open ? btn.dataset.less : btn.dataset.more
  if (label && text != null && label.textContent !== text) label.textContent = text
}

// Puts the card in the state the button remembers (a LiveView patch can drop the attributes the hook set).
function apply(btn, card, open) {
  card.toggleAttribute("data-expanded", open)
  card.toggleAttribute("data-lu-paused", open)
  paint(btn, open)
}

// Hides the button when the text fits (it is shown when it is cut, and always while the card is open).
export function syncMore(btn) {
  const card = cardOf(btn)
  if (!card) return
  const open = !!btn.__luOpen
  apply(btn, card, open)
  const text = card.querySelector("[data-clamp]")
  // Not laid out yet (a stack that is moving in, a hidden panel): the measure would say "fits". Wait for the
  // observer in `bindMore`, which measures again when the text gets a size. (No ResizeObserver: decide now.)
  if (!open && text && typeof ResizeObserver !== "undefined" && text.clientWidth === 0) return
  const cut = open || (!!text && text.scrollHeight > text.clientHeight)
  btn.hidden = !cut
  card.toggleAttribute("data-clamped", cut)
}

export function toggleMore(btn) {
  const card = cardOf(btn)
  if (!card) return
  const open = !btn.__luOpen
  const from = card.offsetHeight
  btn.__luOpen = open
  apply(btn, card, open)
  const to = card.offsetHeight
  if (!reduced() && typeof card.animate === "function" && Math.abs(to - from) > 1) {
    const overflow = card.style.overflow
    card.style.overflow = "hidden"
    const anim = card.animate([{height: `${from}px`}, {height: `${to}px`}], {duration: DURATION, easing: EASING})
    const done = () => { card.style.overflow = overflow }
    anim.onfinish = done
    anim.oncancel = done
  }
  const Ev = (card.ownerDocument.defaultView || window).CustomEvent
  card.dispatchEvent(new Ev("ledger:toast-more", {bubbles: true, detail: {expanded: open}}))
}

// Listens to the button and watches the text: its size changing (the toast entering, the stack opening, a resize)
// measures again. Returns the function that stops both.
export function bindMore(btn) {
  const onClick = (e) => { e.preventDefault(); toggleMore(btn) }
  btn.addEventListener("click", onClick)
  let watcher = null
  const text = cardOf(btn) && cardOf(btn).querySelector("[data-clamp]")
  if (text && typeof ResizeObserver !== "undefined") {
    watcher = new ResizeObserver(() => syncMore(btn))
    watcher.observe(text)
  }
  return () => {
    btn.removeEventListener("click", onClick)
    if (watcher) watcher.disconnect()
  }
}
