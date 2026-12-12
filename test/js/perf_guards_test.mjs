// Perf guards: a closed select does not scroll on highlight; scrollspy marks only when the section changes.
import {test} from "node:test"
import assert from "node:assert/strict"
import {join, dirname} from "node:path"
import {fileURLToPath, pathToFileURL} from "node:url"

const here = dirname(fileURLToPath(import.meta.url))
const load = async (n) => (await import(pathToFileURL(join(here, `../../priv/static/ledger_ui/hooks/${n}.js`)))).default

test("select: highlight scrolls only while open", async () => {
  const select = await load("select")
  const calls = []
  const item = {setAttribute() {}, removeAttribute() {}, scrollIntoView: () => calls.push(1)}
  const inst = Object.assign(Object.create(select), {describe() {}, isOpen: false})
  inst.highlight(item)
  assert.equal(calls.length, 0)
  inst.isOpen = true
  inst.highlight(item)
  assert.equal(calls.length, 1)
})

test("scrollspy: mark returns early when the section did not change", async () => {
  const spy = await load("scrollspy")
  let writes = 0
  const link = {setAttribute() { writes++ }, removeAttribute() { writes++ }, offsetTop: 0, offsetHeight: 1}
  const el = {querySelectorAll: () => [link], style: {setProperty() {}}}
  const inst = Object.assign(Object.create(spy), {el})
  inst.mark(link)
  inst.mark(link)
  assert.equal(writes, 1)
})
