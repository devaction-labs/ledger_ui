// The package entries: "." (every hook), "ledger_ui/core" (without the heavy ones), "ledger_ui/lazy-hooks"
// (every hook, most of them behind lazyHook) and "hooks/*".
//   node --test test/js/entries_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {cpSync, mkdtempSync, readFileSync, readdirSync, rmSync} from "node:fs"
import {spawnSync} from "node:child_process"
import {tmpdir} from "node:os"
import {dirname, join} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..")
const entry = (rel) => import(pathToFileURL(join(root, rel)).href)
const camel = (base) => base.split(/[_-]/).filter(Boolean).map((w) => w[0].toUpperCase() + w.slice(1)).join("")
const files = readdirSync(join(root, "priv/static/ledger_ui/hooks")).filter((f) => f.endsWith(".js")).map((f) => f.slice(0, -3))
const HEAVY = ["chart", "donut_chart", "text_editor", "flow", "signature_pad", "phone_input", "color_picker", "code_block", "calendar"]

test("package.json exports the entries", async () => {
  const pkg = JSON.parse(await import("node:fs").then((fs) => fs.readFileSync(join(root, "package.json"), "utf8")))
  assert.equal(pkg.exports["."].import, "./priv/static/ledger_ui.esm.js")
  assert.equal(pkg.exports["./core"].import, "./priv/static/ledger_ui_core.esm.js")
  assert.equal(pkg.exports["./hooks/*"].import, "./priv/static/ledger_ui/hooks/*.js")
})

test(`"." registers one hook per file in hooks/`, async () => {
  const {Hooks, DOM, default: def} = await entry("priv/static/ledger_ui.esm.js")
  assert.deepEqual(Object.keys(Hooks).sort(), files.map((f) => `LedgerUI.${camel(f)}`).sort())
  assert.equal(typeof DOM.onBeforeElUpdated, "function")
  assert.equal(def.Hooks, Hooks)
})

test(`"core" is a subset of "." without the heavy hooks, same DOM`, async () => {
  const all = await entry("priv/static/ledger_ui.esm.js")
  const core = await entry("priv/static/ledger_ui_core.esm.js")
  assert.equal(core.DOM, all.DOM)
  const names = Object.keys(core.Hooks)
  assert.ok(names.length > 30 && names.length < Object.keys(all.Hooks).length)
  for (const n of names) assert.equal(core.Hooks[n], all.Hooks[n], n)
  for (const h of HEAVY) assert.ok(!(`LedgerUI.${camel(h)}` in core.Hooks), h)
  for (const h of ["dropdown", "select", "toaster", "shell", "sidebar"]) assert.ok(`LedgerUI.${camel(h)}` in core.Hooks, h)
})

test("hooks/* are importable alone and are the same objects as in Hooks", async () => {
  const {Hooks} = await entry("priv/static/ledger_ui.esm.js")
  for (const h of ["chart", "phone_input", "text_editor", "dropdown"]) {
    const mod = await entry(`priv/static/ledger_ui/hooks/${h}.js`)
    assert.equal(mod.default, Hooks[`LedgerUI.${camel(h)}`], h)
  }
})

test("lazyHook mounts the real hook once loaded and replays disconnected", async () => {
  const {lazyHook} = await entry("priv/static/ledger_ui_core.esm.js")
  const calls = []
  let resolve
  const real = {mounted() { calls.push("mounted") }, destroyed() { calls.push("destroyed") }, disconnected() { calls.push("disconnected") }, extra() { return 1 }}
  const hook = lazyHook(() => new Promise((r) => (resolve = r)))
  const inst = Object.assign(Object.create(null), hook)
  inst.mounted()
  inst.updated()
  inst.disconnected()
  await new Promise((r) => setTimeout(r, 1))
  resolve({default: real})
  await new Promise((r) => setTimeout(r, 5))
  assert.deepEqual(calls, ["mounted", "disconnected"])
  assert.equal(inst.extra(), 1)
  inst.destroyed()
  assert.deepEqual(calls, ["mounted", "disconnected", "destroyed"])

  const early = Object.assign({}, lazyHook(() => Promise.resolve({default: real})))
  calls.length = 0
  early.mounted()
  early.destroyed()
  await new Promise((r) => setTimeout(r, 5))
  assert.deepEqual(calls, [])
})

test(`"ledger_ui/hooks/upload" still resolves through package.json exports (no-op kept for compatibility)`, async () => {
  const resolved = import.meta.resolve("ledger_ui/hooks/upload")
  assert.ok(resolved.endsWith("/priv/static/ledger_ui/hooks/upload.js"), resolved)
  const mod = await import("ledger_ui/hooks/upload")
  const {Hooks} = await entry("priv/static/ledger_ui.esm.js")
  assert.equal(mod.default, Hooks["LedgerUI.Upload"])
  const hook = Object.create(mod.default)
  assert.doesNotThrow(() => hook.mounted())
  assert.equal(Object.keys(mod.default).join(), "mounted")
})

// ---------------------------------------------------------------------------------------------------
// "ledger_ui/lazy-hooks" (priv/static/ledger_ui_lazy.esm.js)

// the `eager = ~w(...)` list of the generator
const eagerList = () => {
  const src = readFileSync(join(root, "scripts/gen_hooks_index.exs"), "utf8")
  const m = src.match(/^eager =\s*~w\(([^)]*)\)/m)
  assert.ok(m, "eager list not found in scripts/gen_hooks_index.exs")
  return m[1].split(/\s+/).filter(Boolean)
}

test(`package.json exports "./lazy-hooks", inside "files", and keeps "./lazy" for the helper`, () => {
  const pkg = JSON.parse(readFileSync(join(root, "package.json"), "utf8"))
  assert.equal(pkg.exports["./lazy-hooks"].import, "./priv/static/ledger_ui_lazy.esm.js")
  assert.equal(pkg.exports["./lazy"].import, "./priv/static/ledger_ui/lazy.js")
  assert.ok(pkg.files.includes("priv/static/*"))
  assert.ok(import.meta.resolve("ledger_ui/lazy-hooks").endsWith("/priv/static/ledger_ui_lazy.esm.js"))
})

test(`"lazy-hooks" has exactly the keys of ".", the same DOM and lazyHook`, async () => {
  const all = await entry("priv/static/ledger_ui.esm.js")
  const lazy = await entry("priv/static/ledger_ui_lazy.esm.js")
  assert.deepEqual(Object.keys(lazy.Hooks), Object.keys(all.Hooks))
  assert.equal(lazy.DOM, all.DOM)
  assert.equal(lazy.lazyHook, all.lazyHook)
  assert.equal(lazy.default.Hooks, lazy.Hooks)
  assert.equal(lazy.default.DOM, lazy.DOM)
})

test(`"lazy-hooks": the eager list holds the real hooks, every other one is a lazyHook`, async () => {
  const all = await entry("priv/static/ledger_ui.esm.js")
  const lazy = await entry("priv/static/ledger_ui_lazy.esm.js")
  const eager = eagerList()
  for (const h of eager) assert.ok(files.includes(h), `eager hook without a file: ${h}`)
  for (const h of ["shell", "sidebar", "active_link", "toaster", "persist", "scroll_memory", "focus_on_patch"]) assert.ok(eager.includes(h), h)
  for (const h of [...HEAVY, "landing_nav", "carousel", "placement_stage", "fab", "fab_dial"]) assert.ok(!eager.includes(h), h)

  const real = Object.keys(lazy.Hooks).filter((k) => lazy.Hooks[k] === all.Hooks[k])
  assert.deepEqual(real.sort(), eager.map((h) => `LedgerUI.${camel(h)}`).sort())
  for (const k of Object.keys(lazy.Hooks)) {
    if (real.includes(k)) continue
    const hook = lazy.Hooks[k]
    assert.deepEqual(Object.keys(hook).sort(), ["destroyed", "disconnected", "mounted", "reconnected", "updated"], k)
  }
  const wrappers = Object.keys(lazy.Hooks).filter((k) => !real.includes(k)).map((k) => lazy.Hooks[k])
  assert.equal(new Set(wrappers).size, wrappers.length) // one wrapper per hook
  assert.equal(wrappers.length, files.length - eager.length)

  // the source: a relative import() per lazy hook, so a bundler with splitting makes one chunk of each
  const src = readFileSync(join(root, "priv/static/ledger_ui_lazy.esm.js"), "utf8")
  for (const f of files) {
    const dynamic = src.includes(`lazyHook(() => import("./ledger_ui/hooks/${f}.js"))`)
    const fixed = src.includes(`from "./ledger_ui/hooks/${f}.js"`)
    assert.equal(dynamic, !eager.includes(f), f)
    assert.equal(fixed, eager.includes(f), f)
  }
})

test(`"lazy-hooks": a lazy hook mounts the real one once its module is imported (jsdom)`, async () => {
  const {JSDOM} = await import("jsdom")
  const dom = new JSDOM(`<!doctype html><body><span id="s" data-offset="-1"></span><span id="e" data-offset="-1"></span></body>`)
  const saved = {}
  for (const k of ["window", "document"]) { saved[k] = Object.getOwnPropertyDescriptor(globalThis, k); Object.defineProperty(globalThis, k, {value: k === "window" ? dom.window : dom.window.document, configurable: true, writable: true}) }
  try {
    const all = await entry("priv/static/ledger_ui.esm.js")
    const lazy = await entry("priv/static/ledger_ui_lazy.esm.js")
    const name = "LedgerUI.Sticky"
    const real = all.Hooks[name]
    assert.notEqual(lazy.Hooks[name], real)
    assert.equal((await entry("priv/static/ledger_ui/hooks/sticky.js")).default, real)

    // what LiveView does: the callbacks of the registered object are copied to the hook instance
    const inst = Object.assign({el: dom.window.document.getElementById("s")}, lazy.Hooks[name])
    inst.mounted()
    assert.ok(inst.__lazy, "still loading right after mounted()")
    assert.equal(inst.mounted, lazy.Hooks[name].mounted)
    inst.updated() // ignored while loading
    assert.ok(!inst.el.hasAttribute("data-stuck"))
    for (let i = 0; i < 50 && inst.__lazy; i++) await new Promise((r) => setTimeout(r, 2))
    assert.equal(inst.__lazy, null)
    for (const key of Object.keys(real)) assert.equal(inst[key], real[key], key)
    assert.ok(inst.el.hasAttribute("data-stuck"), "the real mounted() ran on the element") // scrollY 0 > offset -1
    assert.doesNotThrow(() => inst.updated && inst.updated())
    assert.doesNotThrow(() => inst.destroyed && inst.destroyed())

    // destroyed before the module arrives: the real hook never mounts
    const early = Object.assign({el: dom.window.document.getElementById("e")}, lazy.Hooks[name])
    early.mounted()
    early.destroyed()
    await new Promise((r) => setTimeout(r, 10))
    assert.equal(early.mounted, lazy.Hooks[name].mounted)
    assert.ok(!early.el.hasAttribute("data-stuck"))
  } finally {
    for (const k of Object.keys(saved)) { if (saved[k]) Object.defineProperty(globalThis, k, saved[k]); else delete globalThis[k] }
    dom.window.close()
  }
})

test("the generator is idempotent and the three generated entries are up to date", (t) => {
  if (spawnSync("elixir", ["--version"]).status !== 0) return t.skip("elixir not available")
  // a copy of the generator and of priv/static: the generator writes next to itself, the repository is not touched
  const tmp = mkdtempSync(join(tmpdir(), "ledger-ui-gen-"))
  try {
    cpSync(join(root, "scripts/gen_hooks_index.exs"), join(tmp, "scripts/gen_hooks_index.exs"), {recursive: true})
    cpSync(join(root, "priv/static"), join(tmp, "priv/static"), {recursive: true})
    const outs = ["ledger_ui.esm.js", "ledger_ui_core.esm.js", "ledger_ui_lazy.esm.js"]
    const read = (dir) => outs.map((f) => readFileSync(join(dir, "priv/static", f), "utf8"))
    const run = () => {
      const r = spawnSync("elixir", [join(tmp, "scripts/gen_hooks_index.exs")], {encoding: "utf8"})
      assert.equal(r.status, 0, r.stderr)
      return read(tmp)
    }
    const committed = read(root)
    const first = run()
    const second = run()
    outs.forEach((f, i) => {
      assert.equal(first[i], committed[i], `${f} is stale: run \`elixir scripts/gen_hooks_index.exs\``)
      assert.equal(second[i], first[i], `${f} changed on the second run`)
    })
  } finally {
    rmSync(tmp, {recursive: true, force: true})
  }
})
