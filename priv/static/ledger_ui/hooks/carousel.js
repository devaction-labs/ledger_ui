// LedgerUI.Carousel: arrows, pagination, autoplay, keyboard, swipe, effects and zoom for the track
// (`[data-part=carousel-track]`) rendered by `<.carousel>`. The server's slide is `data-index`; the
// person moves freely and their slide survives patches (the server wins only when it changes).
// The hook reads `data-lu-effect` / `data-lu-direction` and writes only `aria-*` (the bullets and thumbnails
// are styled by the server's utilities from `aria-current`) and the inline transforms of the slides.
import {reduced} from "../lib/motion.js"
import {keep} from "../lib/keep.js"

const EASE = "cubic-bezier(.2,.8,.2,1)";
const MOVE = `.45s ${EASE}`;

const STACKED = {
  fade: (d) => ({ opacity: d === 0 ? 1 : 0 }),
  flip: (d) => ({ transform: `rotateY(${d * 180}deg)`, opacity: d === 0 ? 1 : 0, backfaceVisibility: "hidden" }),
  cube: (d) => ({ transform: `rotateY(${d * 90}deg) translateZ(0)`, opacity: Math.abs(d) > 1 ? 0 : 1 }),
  cards: (d) => ({
    transform: `translate(${d * 8}%, ${Math.abs(d) * 4}%) scale(${1 - Math.abs(d) * 0.06}) rotate(${d * 3}deg)`,
    opacity: Math.abs(d) > 2 ? 0 : 1,
    zIndex: String(10 - Math.abs(d)),
  }),
  coverflow: (d) => ({
    transform: `translateX(${d * 55}%) rotateY(${-d * 40}deg) scale(${d === 0 ? 1 : 0.8})`,
    opacity: Math.abs(d) > 2 ? 0 : 1,
    zIndex: String(10 - Math.abs(d)),
  }),
  creative: (d) => ({ transform: `translateX(${d * 100}%) rotate(${d * 8}deg)`, opacity: Math.abs(d) > 1 ? 0 : 1 }),
};

export default {
  mounted() {
    this.k = this.num("index", 0);
    this.timer = null;
    this.setup();
    this.bind();
    // The first placement is not a move: a carousel that starts on slide 3 is drawn there.
    this.go(this.k, false, false);
    this.watchSize();
    this.autoplay();
    this.handleEvent("ledger:carousel", ({ id, index }) => {
      if (id === this.el.id) this.go(index, true);
    });
  },

  updated() {
    const server = this.num("index", 0);
    if (server !== this.lastServer) this.k = server;
    this.setup();
    this.go(this.k, false);
  },

  destroyed() {
    clearInterval(this.timer);
    this.sizes && this.sizes.disconnect();
    this.unbind && this.unbind();
  },

  num(name, fallback) {
    const v = this.el.dataset[name];
    return v === undefined || v === "" ? fallback : parseInt(v, 10);
  },

  effect() {
    return this.el.dataset.luEffect || "slide";
  },

  vertical() {
    return this.el.dataset.luDirection === "vertical";
  },

  track() {
    return this.el.querySelector(':scope > [data-part="carousel-track"]');
  },

  slides() {
    return Array.from(this.track().children);
  },

  dots() {
    return this.el.parentNode.querySelector(`#${CSS.escape(this.el.id)}-dots`);
  },

  thumbs() {
    return this.el.parentNode.querySelector(`#${CSS.escape(this.el.id)}-thumbs`);
  },

  bar() {
    return this.el.querySelector("[data-carousel-bar]");
  },

  // The slides' inline styles are re-applied after every patch (the server render has none of them, and
  // may change its own). The position of the track, the bar and the current bullet stay as the client
  // has them, so a patch in the middle of a move (`on_change` answers with one) does not restart it.
  setup() {
    keep(this, this.track(), "style");
    keep(this, this.bar(), "style");
    for (const holder of [this.dots(), this.thumbs()]) if (holder) keep(this, holder.children, "aria-current");
    this.lastServer = this.num("index", 0);
    const el = this.el;
    const tr = this.track();
    const gap = this.num("gap", null);
    // role="region", aria-roledescription, tabindex and the bullets' role/label are server-rendered.
    if (this.effect() === "slide") {
      tr.style.display = "flex";
      tr.style.flexDirection = this.vertical() ? "column" : "row";
      tr.style.gap = gap === null ? "" : gap + "px"; // the kept style may hold a gap the server dropped
      this.slides().forEach((s) => {
        s.style.flex = "0 0 100%";
        s.style.width = this.vertical() ? "" : "100%";
        s.style.opacity = "1";
      });
    } else {
      tr.style.display = "grid";
      // the kept style of a carousel that was a `slide` before this patch
      for (const p of ["transform", "transition", "gap", "flexDirection"]) tr.style[p] = "";
      el.style.perspective = "1200px";
      this.slides().forEach((s) => {
        s.style.gridArea = "1 / 1";
        s.style.width = "100%";
      });
    }
  },

  // The track's transform for the current slide, in pixels of the current size.
  offset() {
    const size = this.vertical() ? this.slides()[0].offsetHeight : this.track().offsetWidth;
    return `translate${this.vertical() ? "Y" : "X"}(${-this.k * (size + this.num("gap", 0))}px)`;
  },

  // The offset is in pixels: when the carousel changes size, the slide is put back in place at once.
  watchSize() {
    if (this.effect() !== "slide" || typeof ResizeObserver === "undefined") return;
    this.sizes = new ResizeObserver(() => {
      if (this.effect() !== "slide" || this.slides().length === 0) return;
      const at = this.offset();
      const tr = this.track();
      if (tr.style.transform === at) return;
      tr.style.transition = "none";
      tr.style.transform = at;
    });
    this.sizes.observe(this.track());
  },

  go(index, notify, animate = true) {
    const n = this.slides().length;
    if (n === 0) return;
    const loop = this.el.dataset.loop === "true";
    let k = index;
    if (loop) k = ((k % n) + n) % n;
    else k = Math.max(0, Math.min(n - 1, k));
    const changed = k !== this.k;
    this.k = k;
    const move = animate && !reduced();
    if (this.effect() === "slide") {
      const tr = this.track();
      const at = this.offset();
      tr.style.transition = move ? `transform ${MOVE}` : "none";
      tr.style.transform = at;
    } else {
      const fx = STACKED[this.effect()] || STACKED.fade;
      this.slides().forEach((s, i) => {
        s.style.transition = move ? `transform ${MOVE}, opacity ${MOVE}` : "none";
        s.style.transform = "";
        s.style.zIndex = "";
        Object.assign(s.style, fx(i - k));
        s.style.pointerEvents = i === k ? "auto" : "none";
      });
    }
    this.slides().forEach((s, i) => s.setAttribute("aria-hidden", i === k ? "false" : "true"));
    this.sync(move);
    if (notify && changed) this.notify();
  },

  sync(move) {
    const k = this.k;
    const n = this.slides().length;
    const dots = this.dots();
    if (dots) {
      Array.from(dots.children).forEach((d, i) => {
        d.setAttribute("aria-current", i === k ? "true" : "false");
      });
    }
    const thumbs = this.thumbs();
    if (thumbs) {
      Array.from(thumbs.children).forEach((t, i) => {
        t.setAttribute("aria-current", i === k ? "true" : "false");
      });
    }
    const frac = this.el.querySelector("[data-carousel-fraction]");
    if (frac) frac.textContent = `${k + 1}/${n}`;
    const bar = this.bar();
    if (bar) {
      bar.style.transition = move ? `width ${MOVE}` : "none";
      bar.style.width = ((k + 1) / n) * 100 + "%";
    }
  },

  // The index a bullet or thumbnail stands for, or null.
  pickIndex(target) {
    const id = CSS.escape(this.el.id);
    const holder = target.closest(`#${id}-dots > *, #${id}-thumbs > *`);
    if (!holder) return null;
    return Array.prototype.indexOf.call(holder.parentNode.children, holder);
  },

  notify() {
    const handler = this.el.dataset.onChange;
    if (!handler) return;
    if (handler.startsWith("[")) {
      this.liveSocket.execJS(this.el, handler);
    } else {
      const payload = { id: this.el.id, index: this.k };
      const target = this.el.dataset.target;
      if (target) this.pushEventTo(target, handler, payload);
      else this.pushEvent(handler, payload);
    }
  },

  autoplay() {
    clearInterval(this.timer);
    const ms = this.num("autoplay", 0);
    if (!ms || reduced()) return;
    this.timer = setInterval(() => {
      if (this.paused || document.hidden) return;
      const last = this.k >= this.slides().length - 1;
      this.go(last && this.el.dataset.loop !== "true" ? 0 : this.k + 1, true);
    }, ms);
  },

  bind() {
    const el = this.el;
    const root = el.parentNode;
    const onClick = (e) => {
      if (e.target.closest("[data-carousel-prev]") && el.contains(e.target)) return this.go(this.k - 1, true);
      if (e.target.closest("[data-carousel-next]") && el.contains(e.target)) return this.go(this.k + 1, true);
      const idx = this.pickIndex(e.target);
      if (idx !== null) this.go(idx, true);
    };
    const onKey = (e) => {
      const inside = el.contains(e.target) || this.pickIndex(e.target) !== null;
      if (!inside) return;
      if (e.key === "ArrowLeft" || (this.vertical() && e.key === "ArrowUp")) this.go(this.k - 1, true);
      else if (e.key === "ArrowRight" || (this.vertical() && e.key === "ArrowDown")) this.go(this.k + 1, true);
      else if ((e.key === "Enter" || e.key === " ") && this.pickIndex(e.target) !== null) {
        e.preventDefault();
        this.go(this.pickIndex(e.target), true);
      } else return;
      if (e.key.startsWith("Arrow")) e.preventDefault();
    };
    let x0 = null;
    const pos = (e) => (this.vertical() ? e.clientY : e.clientX);
    const down = (e) => (x0 = pos(e));
    const up = (e) => {
      if (x0 === null) return;
      const dx = pos(e) - x0;
      x0 = null;
      if (Math.abs(dx) > 40) this.go(this.k + (dx < 0 ? 1 : -1), true);
    };
    const enter = () => (this.paused = true);
    const leave = () => (this.paused = false);
    const dbl = () => {
      const ratio = this.num("zoom", 0);
      const child = this.slides()[this.k] && this.slides()[this.k].firstElementChild;
      if (!ratio || !child) return;
      const on = child.style.transform.startsWith("scale");
      child.style.transition = `transform .26s ${EASE}`;
      child.style.transform = on ? "" : `scale(${ratio})`;
    };
    root.addEventListener("click", onClick);
    root.addEventListener("keydown", onKey);
    el.addEventListener("pointerdown", down);
    el.addEventListener("pointerup", up);
    const cancel = () => (x0 = null);
    el.addEventListener("pointerleave", cancel);
    el.addEventListener("mouseenter", enter);
    el.addEventListener("mouseleave", leave);
    el.addEventListener("dblclick", dbl);
    this.unbind = () => {
      root.removeEventListener("click", onClick);
      root.removeEventListener("keydown", onKey);
      el.removeEventListener("pointerdown", down);
      el.removeEventListener("pointerup", up);
      el.removeEventListener("pointerleave", cancel);
      el.removeEventListener("mouseenter", enter);
      el.removeEventListener("mouseleave", leave);
      el.removeEventListener("dblclick", dbl);
    };
  },
};
