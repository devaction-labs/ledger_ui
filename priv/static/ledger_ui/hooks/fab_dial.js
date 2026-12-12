// LedgerUI.FabDial: speed-dial. Click toggles; Escape closes and returns focus to the button;
// with the dial open ArrowUp/ArrowDown walk the actions (wrapping), Home/End go to the ends;
// the arrows on the closed button open it; a click on an action, a click outside or focus
// leaving close it. data-state and the button's aria-expanded survive a patch (sticky, see lib/keep.js).
import {stickAttr} from "../lib/keep.js"

export default {
  mounted() {
    const el = this.el
    this.button = () => el.querySelector('[data-part="fab-dial-button"]')
    this.items = () =>
      Array.from(el.querySelectorAll('[role="menuitem"]:not([disabled]):not([aria-disabled="true"])'))
    this.isOpen = () => el.getAttribute("data-state") === "open"

    this.setOpen = (open) => {
      stickAttr(this, el, "data-state", open ? "open" : "closed")
      stickAttr(this, this.button(), "aria-expanded", String(open))
      this.syncOutside()
    }

    // The `pointerdown` on `document` that closes the dial is there only while it is open (#131).
    this.syncOutside = () => {
      const on = this.isOpen()
      if (on === !!this.docOn) return
      this.docOn = on
      if (on) document.addEventListener("pointerdown", this.onOutside)
      else document.removeEventListener("pointerdown", this.onOutside)
    }

    // The server renders aria-controls, the menu id and tabindex="-1" on the actions (closed actions
    // are out of the tab order; open ones are reached with the arrows); the hook only flips aria-expanded.

    const focusItem = (items, i) => items[(i + items.length) % items.length]?.focus()

    this.onClick = (e) => {
      if (e.target.closest('[data-part="fab-dial-button"]')) this.setOpen(!this.isOpen())
      else if (e.target.closest('[role="menuitem"]')) this.setOpen(false)
    }

    this.onKeydown = (e) => {
      const items = this.items()
      const current = items.indexOf(document.activeElement)
      const onButton = document.activeElement === this.button()

      if (e.key === "Escape" && this.isOpen()) {
        e.preventDefault()
        this.setOpen(false)
        this.button()?.focus()
      } else if (e.key === "ArrowDown" || e.key === "ArrowUp") {
        e.preventDefault()
        const down = e.key === "ArrowDown"
        if (!this.isOpen()) this.setOpen(true)
        if (onButton || current < 0) focusItem(items, down ? 0 : items.length - 1)
        else focusItem(items, current + (down ? 1 : -1))
      } else if (this.isOpen() && (e.key === "Home" || e.key === "End")) {
        e.preventDefault()
        focusItem(items, e.key === "Home" ? 0 : items.length - 1)
      }
    }

    this.onOutside = (e) => {
      if (this.isOpen() && !el.contains(e.target)) this.setOpen(false)
    }

    this.onFocusout = (e) => {
      if (this.isOpen() && e.relatedTarget && !el.contains(e.relatedTarget)) this.setOpen(false)
    }

    el.addEventListener("click", this.onClick)
    el.addEventListener("keydown", this.onKeydown)
    el.addEventListener("focusout", this.onFocusout)
    // Rendered open by the server (`open`), or `data-state` written from outside the hook (a `JS`
    // command, a patch): the observer sees only this one attribute of the root.
    this.syncOutside()
    if (typeof MutationObserver !== "undefined") {
      this.stateObs = new MutationObserver(this.syncOutside)
      this.stateObs.observe(el, {attributes: true, attributeFilter: ["data-state"]})
    }
  },

  updated() {
    this.syncOutside()
  },

  destroyed() {
    this.el.removeEventListener("click", this.onClick)
    this.el.removeEventListener("keydown", this.onKeydown)
    this.el.removeEventListener("focusout", this.onFocusout)
    if (this.stateObs) this.stateObs.disconnect()
    if (this.docOn) document.removeEventListener("pointerdown", this.onOutside)
    this.docOn = false
  },
}
