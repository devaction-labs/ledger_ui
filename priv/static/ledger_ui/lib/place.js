// Positioning shared by the dropdown hook and the floating panels of the pickers (lib/popfloat.js),
// so a lazy picker chunk does not pull the whole Dropdown hook.

const MARGIN = 8

export function clamp(v, min, max) {
  return Math.max(min, Math.min(v, max))
}

// Places the fixed element `floating` next to `rect` (placement "bottom-start", "top-end"...),
// flipping to the opposite side when it does not fit and keeping it inside the window.
export function place(floating, rect, placement, offset) {
  const [side0, align = "center"] = placement.split("-")
  const vw = document.documentElement.clientWidth
  const vh = document.documentElement.clientHeight
  floating.style.transform = "none"
  floating.style.right = "auto"
  floating.style.bottom = "auto"
  const w = floating.offsetWidth
  const h = floating.offsetHeight
  const fits = {
    bottom: rect.bottom + offset + h <= vh - MARGIN,
    top: rect.top - offset - h >= MARGIN,
    right: rect.right + offset + w <= vw - MARGIN,
    left: rect.left - offset - w >= MARGIN,
  }
  const opposite = {bottom: "top", top: "bottom", left: "right", right: "left"}
  let side = side0
  if (!fits[side] && fits[opposite[side]]) side = opposite[side]
  let top, left
  if (side === "bottom" || side === "top") {
    top = side === "bottom" ? rect.bottom + offset : rect.top - offset - h
    left = align === "start" ? rect.left : align === "end" ? rect.right - w : rect.left + rect.width / 2 - w / 2
  } else {
    left = side === "right" ? rect.right + offset : rect.left - offset - w
    top = align === "start" ? rect.top : align === "end" ? rect.bottom - h : rect.top + rect.height / 2 - h / 2
  }
  floating.style.left = clamp(left, MARGIN, Math.max(MARGIN, vw - w - MARGIN)) + "px"
  floating.style.top = clamp(top, MARGIN, Math.max(MARGIN, vh - h - MARGIN)) + "px"
  floating.dataset.side = side
}

// Places the fixed option list `pop` (select, autocomplete, tags_input) under the control rectangle `r`,
// as wide as it, with a 6px gap and at most `max` px tall. With `flip` it goes above the control when it
// does not fit below (content height + `pad`) and there is more room above.
export function placeList(pop, r, pad = 0, max = 320, flip = true) {
  const s = pop.style
  s.position = "fixed"
  s.zIndex = "80"
  s.margin = "0"
  s.right = "auto"
  s.color = "inherit" // the UA popover style sets CanvasText
  s.boxSizing = "border-box"
  s.overflowY = "auto"
  s.left = r.left + "px"
  s.width = Math.max(r.width, 0) + "px"
  const room = window.innerHeight - r.bottom - 14
  const above = r.top - 14
  if (flip && pop.scrollHeight + pad > room && above > room) {
    s.top = "auto"
    pop.dataset.side = "top"
    s.bottom = window.innerHeight - r.top + 6 + "px"
    s.maxHeight = Math.min(above, max) + "px"
  } else {
    s.bottom = "auto"
    pop.dataset.side = "bottom"
    s.top = r.bottom + 6 + "px"
    s.maxHeight = Math.min(Math.max(room, 120), max) + "px"
  }
}
