// Motion preference shared by the hooks (not a hook: lives outside hooks/).

// true under `prefers-reduced-motion: reduce`. Read on every call (the user can change it while the page
// is open); false where there is no `matchMedia`.
export function reduced() {
  try { return !!window.matchMedia("(prefers-reduced-motion: reduce)").matches } catch (_e) { return false }
}
