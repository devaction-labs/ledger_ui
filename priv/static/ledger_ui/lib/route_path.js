// Geometry of a route for `map_tracker`: distances along it in metres, the point and the direction of the road at a
// distance, and the nearest point to a GPS reading. Points are [lat, lng]; headings are degrees clockwise from north.
const R = 6371008.8
const RAD = Math.PI / 180

// metres east and north of `a` (a flat projection around it: exact enough between points of a route)
const delta = (a, b) => [(b[1] - a[1]) * RAD * R * Math.cos(((a[0] + b[0]) / 2) * RAD), (b[0] - a[0]) * RAD * R]

export const distance = (a, b) => Math.hypot(...delta(a, b))

export const bearing = (a, b) => {
  const [x, y] = delta(a, b)
  return (Math.atan2(x, y) / RAD + 360) % 360
}

// the shortest turn from one heading to another, -180 to 180
export const turn = (from, to) => ((((to - from) % 360) + 540) % 360) - 180

// {pts, cum, total, first, last}: the points without repetitions and the distance from the start to each one. `points`
// is a list of points or a list of lists (the parts of a MultiLineString): the jump from one part to the next is no
// road, it adds no distance. `first` and `last` give, for each point, the indexes of the ends of its part.
export function measure(points) {
  const parts = points.length && Array.isArray(points[0][0]) ? points : [points]
  const pts = []
  const cum = []
  const starts = []
  let total = 0
  for (const part of parts) {
    let open = false // false until the part has a point of its own
    for (const p of part) {
      const prev = pts[pts.length - 1]
      const step = prev ? distance(prev, p) : 0
      if (prev && step === 0) {
        open = true // a repeated point, or a part that starts where the last one ended
        continue
      }
      if (!open) {
        starts.push(pts.length)
        open = true
      } else total += step
      pts.push(p)
      cum.push(total)
    }
  }
  const first = []
  const last = []
  starts.forEach((s, k) => {
    const e = (k + 1 < starts.length ? starts[k + 1] : pts.length) - 1
    for (let i = s; i <= e; i++) [first[i], last[i]] = [s, e]
  })
  return {pts, cum, total, first, last}
}

// index of the segment that holds the distance `d`, within the points `a` to `b` (a part, by default all of them)
function segment(path, d, a = 0, b = path.pts.length - 1) {
  let lo = a
  let hi = b - 1
  while (lo < hi) {
    const mid = (lo + hi + 1) >> 1
    if (path.cum[mid] <= d) lo = mid
    else hi = mid - 1
  }
  // a segment of no length is the jump between two parts: the road is the one before it
  while (lo > a && path.cum[lo + 1] === path.cum[lo]) lo--
  return lo
}

function place(path, d, a, b) {
  const i = segment(path, d, a, b)
  const [p, q] = [path.pts[i], path.pts[i + 1] || path.pts[i]]
  const len = path.pts[i + 1] ? path.cum[i + 1] - path.cum[i] : 0
  const k = len > 0 ? Math.min(1, Math.max(0, (d - path.cum[i]) / len)) : 0
  return {i, at: [p[0] + (q[0] - p[0]) * k, p[1] + (q[1] - p[1]) * k]}
}

// The point at `d` metres and the direction there. The direction is taken between a point `look` metres behind and one
// ahead, so the vehicle turns through a corner instead of snapping from one segment to the next.
export function pointAt(path, d, look = 12) {
  const {i, at} = place(path, d)
  // the direction never looks across the jump between two parts
  const [a, b] = [path.first[i], path.last[i]]
  const back = place(path, Math.max(path.cum[a], d - look), a, b).at
  const front = place(path, Math.min(path.cum[b], d + look), a, b).at
  const flat = distance(back, front) < look / 4 // a U-turn: both ends meet, keep the segment's direction
  return {at, heading: flat ? bearing(path.pts[i], path.pts[i + 1]) : bearing(back, front)}
}

// {d, off}: the distance along the route of its point nearest to `at` and how far (m) it is. With `near` (the last known
// distance) a street the route uses twice resolves to the pass the vehicle is on.
export function project(path, at, near = null) {
  let best = {d: 0, off: Infinity}
  let cost = Infinity
  for (let i = 0; i < path.pts.length - 1; i++) {
    if (path.cum[i + 1] === path.cum[i]) continue // the jump between two parts is not road
    const [px, py] = delta(path.pts[i], at)
    const [sx, sy] = delta(path.pts[i], path.pts[i + 1])
    const len2 = sx * sx + sy * sy
    const k = Math.min(1, Math.max(0, (px * sx + py * sy) / len2))
    const off = Math.hypot(px - sx * k, py - sy * k)
    const d = path.cum[i] + Math.sqrt(len2) * k
    const c = off + (near == null ? 0 : Math.abs(d - near) * 0.02)
    if (c < cost) {
      cost = c
      best = {d, off}
    }
  }
  return best
}

// the points from the start to `d`; a route of several parts gives a list of lists, with no line between the parts
export function before(path, d) {
  if (d <= 0) return []
  const {i, at} = place(path, d)
  const from = path.first[i]
  const now = [...path.pts.slice(from, i + 1), at]
  if (from === 0 && path.last[0] === path.pts.length - 1) return now
  const done = []
  for (let j = 0; j < from; j = path.last[j] + 1) if (path.last[j] > j) done.push(path.pts.slice(j, path.last[j] + 1))
  return [...done, now]
}
