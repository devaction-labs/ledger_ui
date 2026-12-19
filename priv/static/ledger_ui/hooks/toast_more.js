import {bindMore, syncMore} from "../lib/toast_more.js"

// LedgerUI.ToastMore: the "Show more" button of `<.toast_card>` and `<.status_toast>` (`[data-part=toast-more]`).
// The text is cut by CSS (`data-clamp`); the click toggles `data-expanded` on the card and animates its height
// (160 ms; width never changes, the Toaster places its stacks again). The button hides when the text fits (measured on mount and on every update).
// An open card carries `data-lu-paused`: the Toaster stops its timers meanwhile (see lib/toast_more.js).
export default {
  mounted() {
    this.off = bindMore(this.el)
    syncMore(this.el)
  },
  updated() {
    syncMore(this.el)
  },
  destroyed() {
    if (this.off) this.off()
    const card = this.el.closest("[data-part=toast-card],[data-part=status-toast]")
    if (card) {
      card.removeAttribute("data-expanded")
      card.removeAttribute("data-lu-paused")
      card.removeAttribute("data-clamped")
    }
    this.el.__luOpen = false
    this.off = null
  },
}
