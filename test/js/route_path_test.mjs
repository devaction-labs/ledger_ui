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

// a MultiLineString: two roads of 1111.95 m each, 1 degree of longitude apart (the jump is no road)
const A = [[0, 0], [0.01, 0]]
const B = [[0, 1], [0.01, 1]]
const MULTI = measure([A, B])

test("measure: the jump between the parts of a MultiLineString adds no distance", () => {
  near(MULTI.total, 2 * 1111.95, 1)
  assert.equal(MULTI.pts.length, 4)
  near(MULTI.cum[2], MULTI.cum[1], 1e-9)
  assert.deepEqual(measure(A).pts, measure([A]).pts)
  assert.equal(measure([A, [[0.01, 0], [0.02, 0]]]).pts.length, 3) // a part that starts where the last ended
})

test("pointAt and project never use the jump", () => {
  assert.deepEqual(pointAt(MULTI, 1111.95 + 10).at.map((v) => Math.round(v * 1e4) / 1e4), [0.0001, 1])
  near(pointAt(MULTI, 1111.95 + 10).heading, 0, 0.1)
  assert.deepEqual(pointAt(MULTI, MULTI.total).at, [0.01, 1])
  // a reading half way between the parts snaps to an end, not to the middle of the jump
  const p = project(MULTI, [0.005, 0.5])
  assert.ok(p.off > 50000)
  near(project(MULTI, [0.005, 1.0002]).d, 1111.95 + 555.97, 1)
})

test("the direction does not look across the jump", () => {
  // 3 m from the end of A the look of 12 m would reach the start of B
  const short = measure([[[0, 0], [0.01, 0]], [[0.5, 0.5], [0.51, 0.5]]])
  near(pointAt(short, 1111.95 - 3).heading, 0, 0.1)
  near(pointAt(short, 1111.95 + 3).heading, 0, 0.1)
  const tiny = measure([[[0, 0], [0, 0.0001]], [[1, 1], [1.01, 1]]]) // a part of 11 m
  assert.ok(Number.isFinite(pointAt(tiny, 5).heading))
})

test("place never divides by zero at the end of a part or of the route", () => {
  const end = measure([A, [[1, 1]]]) // the last part is a single point
  for (const d of [0, 500, MULTI.total, end.total]) assert.ok(pointAt(end, d).at.every(Number.isFinite))
  const one = measure([[[1, 1]], A])
  assert.ok(pointAt(one, 0).at.every(Number.isFinite))
})

test("before: a route of several parts gives the parts, with no line between them", () => {
  const pts = before(MULTI, 1111.95 + 556)
  assert.equal(pts.length, 2)
  assert.deepEqual(pts[0], A)
  assert.equal(pts[1].length, 2)
  near(pts[1][1][0], 0.005, 1e-4)
  const first = before(MULTI, 500)
  assert.equal(first.length, 1)
  assert.equal(first[0].length, 2)
  // one part: the list of points, as it was
  assert.equal(before(measure(A), 500).length, 2)
  assert.ok(Array.isArray(before(measure(A), 500)[0]) && typeof before(measure(A), 500)[0][0] === "number")
})
