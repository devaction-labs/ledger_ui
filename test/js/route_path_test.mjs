// Geometry of `lib/route_path.js` (used by `map_tracker`).   node --test test/js/route_path_test.mjs
import {test} from "node:test"
import assert from "node:assert/strict"
import {measure, pointAt, project, bearing, distance, before, turn} from "../../priv/static/ledger_ui/lib/route_path.js"

const near = (a, b, tol, what) => assert.ok(Math.abs(a - b) <= tol, `${what || ""} ${a} != ${b}`)
// an L: 0.01 degree north, then 0.01 degree east
const L = measure([[0, 0], [0.01, 0], [0.01, 0.01]])

test("measure: metres along the route, repeated points dropped", () => {
  near(L.total, 2 * 1111.95, 1)
  assert.equal(measure([[0, 0], [0, 0], [0.01, 0]]).pts.length, 2)
  assert.equal(measure([[1, 1]]).total, 0)
})

test("bearing is clockwise from north; turn is the shortest way round", () => {
  near(bearing([0, 0], [1, 0]), 0, 0.01)
  near(bearing([0, 0], [0, 1]), 90, 0.01)
  near(bearing([0, 0], [-1, 0]), 180, 0.01)
  near(bearing([0, 0], [0, -1]), 270, 0.01)
  assert.equal(turn(350, 10), 20)
  assert.equal(turn(10, 350), -20)
})

test("pointAt points down the road and turns through the corner", () => {
  near(pointAt(L, 500).heading, 0, 0.1)
  near(pointAt(L, 1700).heading, 90, 0.1)
  near(pointAt(L, 1111.95).heading, 45, 1)
  assert.deepEqual(pointAt(L, 0).at, [0, 0])
  near(pointAt(L, L.total).at[1], 0.01, 1e-9)
  near(pointAt(L, L.total).heading, 90, 0.1)
})

test("project: the nearest point of the route and how far the reading is", () => {
  const p = project(L, [0.005, 0.0003])
  near(p.d, 556, 1)
  near(p.off, 33.4, 0.2)
  assert.ok(project(L, [0.005, 0.005]).off > 500)
})

test("a street used twice resolves to the pass the vehicle is on", () => {
  const back = measure([[0, 0], [0.01, 0], [0, 0]])
  near(project(back, [0.004, 0], 400).d, 445, 1)
  near(project(back, [0.004, 0], 1700).d, 1779, 1)
})

test("a U-turn keeps a direction of the road", () => {
  const back = measure([[0, 0], [0.01, 0], [0, 0]])
  const h = pointAt(back, 1111.95).heading
  assert.ok(Math.abs(turn(h, 0)) < 1 || Math.abs(turn(h, 180)) < 1, String(h))
})

test("before: the stretch already covered ends where the vehicle is", () => {
  const pts = before(L, 1500)
  assert.equal(pts.length, 3)
  near(distance([0.01, 0], pts[2]), 388, 1)
  assert.deepEqual(before(L, 0), [])
})
