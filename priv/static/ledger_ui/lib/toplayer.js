// Top layer for the floating boxes of the Float and Tip hooks (not a hook: lives outside hooks/).
//
// A box with `popover="manual"` shown with `showPopover()` is drawn in the browser's top layer, above
// every stacking context of the page (#192): an absolute box inside the trigger would lose to the cards that come
// after its ancestor in the DOM. The box stays where it is in the DOM (no node moves, so the LiveView patch
// is unaffected) and is placed with viewport coordinates (`position: fixed`) from the trigger's rectangle.
// Without the Popover API every function here is a no-op and the caller keeps the CSS placement.

const GAP_MARGIN = 0

// True when `el` can go in the top layer: the browser has the Popover API and the markup asks for it.
export function topSupported(el) {
  return !!el && typeof el.showPopover === "function" && el.hasAttribute("popover")
}

function isOpen(el) {
  try {
    return el.matches(":popover-open")
  } catch (_) {
    return false
  }
}

// Puts `el` in the top layer (once). Returns whether it is there now.
export function topShow(el) {
  if (!topSupported(el) || !el.isConnected) return false
  if (isOpen(el)) return true
  try {
    el.showPopover()
    return true
  } catch (_) {
    return false
  }
}

export function topHide(el) {
  if (!topSupported(el) || !isOpen(el)) return
  try {
    el.hidePopover()
  } catch (_) {
    /* already hidden */
  }
}

// Places the fixed box `el` (side[-align], e.g. "bottom-end") next to `rect`, `offset` px away. It
// overrides the CSS placement of the utilities (inline style wins) and the UA style of [popover].
// Does not flip nor clamp: the caller flips by trying the fallbacks (it needs the box's rectangle).
export function topPlace(el, rect, placement, offset) {
  const [side, align = "center"] = placement.split("-")
  const s = el.style
  s.position = "fixed"
  s.margin = GAP_MARGIN + "px"
  s.right = "auto"
  s.bottom = "auto"
  s.transform = "none"
  const b = el.getBoundingClientRect()
  const w = b.width
  const h = b.height
  let left, top
  if (side === "top" || side === "bottom") {
    top = side === "bottom" ? rect.bottom + offset : rect.top - offset - h
    left = align === "start" ? rect.left : align === "end" ? rect.right - w : rect.left + (rect.right - rect.left) / 2 - w / 2
  } else {
    left = side === "right" ? rect.right + offset : rect.left - offset - w
    top = align === "start" ? rect.top : align === "end" ? rect.bottom - h : rect.top + (rect.bottom - rect.top) / 2 - h / 2
  }
  s.left = Math.round(left * 100) / 100 + "px"
  s.top = Math.round(top * 100) / 100 + "px"
}
