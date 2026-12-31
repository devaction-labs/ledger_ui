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

// {pts, cum, total}: the points without repetitions and the distance from the start to each one
export function measure(points) {
  const pts = []
  const cum = []
  let total = 0
  for (const p of points) {
    const last = pts[pts.length - 1]
    if (last) {
      const step = distance(last, p)
      if (step === 0) continue
      total += step
    }
    pts.push(p)
    cum.push(total)
  }
  return {pts, cum, total}
}

// index of the segment that holds the distance `d`
function segment(path, d) {
  let lo = 0
  let hi = path.pts.length - 2
  while (lo < hi) {
    const mid = (lo + hi + 1) >> 1
    if (path.cum[mid] <= d) lo = mid
    else hi = mid - 1
  }
  return lo
}

function place(path, d) {
  const i = segment(path, d)
  const [a, b] = [path.pts[i], path.pts[i + 1]]
  const k = Math.min(1, Math.max(0, (d - path.cum[i]) / (path.cum[i + 1] - path.cum[i])))
  return {i, at: [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k]}
}

// The point at `d` metres and the direction there. The direction is taken between a point `look` metres behind and one
// ahead, so the vehicle turns through a corner instead of snapping from one segment to the next.
export function pointAt(path, d, look = 12) {
  const {i, at} = place(path, d)
  const back = place(path, Math.max(0, d - look)).at
  const front = place(path, Math.min(path.total, d + look)).at
  const flat = distance(back, front) < look / 4 // a U-turn: both ends meet, keep the segment's direction
  return {at, heading: flat ? bearing(path.pts[i], path.pts[i + 1]) : bearing(back, front)}
}

// {d, off}: the distance along the route of its point nearest to `at` and how far (m) it is. With `near` (the last known
// distance) a street the route uses twice resolves to the pass the vehicle is on.
export function project(path, at, near = null) {
  let best = {d: 0, off: Infinity}
  let cost = Infinity
  for (let i = 0; i < path.pts.length - 1; i++) {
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

// the points from the start to `d`
export function before(path, d) {
  if (d <= 0) return []
  const {i, at} = place(path, d)
  return [...path.pts.slice(0, i + 1), at]
}
