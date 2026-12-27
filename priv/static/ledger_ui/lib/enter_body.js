// What a click has just opened (the body of an accordion item, the children of a branch) comes in from above: a short
// fade and 4px. Closing is immediate. Nothing under `prefers-reduced-motion`.
import {reduced} from "./motion.js"

export function enterBody(el) {
  if (!el || typeof el.animate !== "function" || reduced()) return
  el.animate([{opacity: 0, translate: "0 -4px"}, {opacity: 1, translate: "0 0"}], {duration: 180, easing: "cubic-bezier(.2,.8,.2,1)"})
}
