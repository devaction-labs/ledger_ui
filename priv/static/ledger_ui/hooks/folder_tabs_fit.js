// LedgerUI.FolderTabsFit: `<.folder_tabs max={:auto}>`. Fits the tabs to the width of the strip, in two steps:
//   1. shrink: every tab gets the same width (`--ft-w` on the tab list), from the full one down to a minimum;
//   2. overflow: when even the minimum does not fit, the last tabs are hidden (`hidden`) and their entries in
//      the "+N" menu are shown. The active tab always stays visible (it takes the place of the last visible one).
// The server renders every tab and one (hidden) menu entry per tab; the hook only toggles `hidden`, sets the
// variable and writes the N of "+N". Root: the bar (`data-lu-fit="min full overlap"`, in px) that holds the
// tab list and the "+N" dropdown (`[data-fit-more]`, entries `[data-fit-tab=<id>]`).
// One layout read per run (plus the width of the "+N" button when it is shown); it runs on mount, on patch and
// when the bar is resized (ResizeObserver, one run per frame). No animation.
export default {
  mounted() {
    this.run = () => { this.raf = 0; this.fit() }
    this.schedule = () => { if (!this.raf) this.raf = requestAnimationFrame(this.run) }
    if (typeof ResizeObserver === "function") {
      this.ro = new ResizeObserver(this.schedule)
      this.ro.observe(this.el)
    }
    this.fit()
  },
  updated() { this.fit() },
  destroyed() {
    if (this.ro) this.ro.disconnect()
    if (this.raf) cancelAnimationFrame(this.raf)
  },
  fit() {
    const bar = this.el
    const list = bar.querySelector('[data-part="folder-tabs-list"]')
    if (!list) return
    const tabs = Array.from(list.querySelectorAll(':scope > [data-part="folder-tab"]'))
    const n = tabs.length
    if (n === 0) return
    const [min, full, ov] = (bar.dataset.luFit || "140 220 38").split(" ").map(Number)
    const more = bar.querySelector("[data-fit-more]")
    // the width a tab can have when k of them share `room` (the right edge of a tab sits over the next one)
    const wFor = (k, room) => (room + (k - 1) * ov) / k
    const avail = bar.clientWidth

    let k = n
    let w = Math.min(full, wFor(n, avail))
    if (w < min) {
      if (more) {
        const r = more.getBoundingClientRect().width
        if (r > 0) this.moreW = Math.max(this.moreW || 0, r + (parseFloat(getComputedStyle(more).marginLeft) || 0))
      }
      const room = avail - (this.moreW || 110)
      k = 1
      for (let j = n - 1; j >= 1; j--) if (wFor(j, room) >= min) { k = j; break }
      w = Math.max(min, Math.min(full, wFor(k, room)))
    }
    w = Math.floor(w)

    let act = tabs.findIndex((t) => t.getAttribute("data-state") === "on")
    if (act < 0) act = 0
    const show = tabs.map((_, i) => (act >= k ? i < k - 1 || i === act : i < k))

    const wv = `${w}px`
    if (list.style.getPropertyValue("--ft-w") !== wv) list.style.setProperty("--ft-w", wv)
    tabs.forEach((t, i) => { if (t.hidden === show[i]) t.hidden = !show[i] })
    if (more) {
      const hiddenN = show.filter((s) => !s).length
      if (more.hidden !== (hiddenN === 0)) more.hidden = hiddenN === 0
      const count = more.querySelector('[data-part="folder-tabs-more-count"]')
      if (count && count.textContent !== String(hiddenN)) count.textContent = String(hiddenN)
      more.querySelectorAll("[data-fit-tab]").forEach((item) => {
        const i = tabs.findIndex((t) => t.id.endsWith(`-tab-${item.dataset.fitTab}`))
        const hide = i < 0 ? true : show[i]
        if (item.hidden !== hide) item.hidden = hide
      })
    }
  },
}
