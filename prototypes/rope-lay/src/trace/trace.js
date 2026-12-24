// SPDX-License-Identifier: GPL-2.0-or-later
// The rope laid once over what is under a hook's arc (research/16-laying-a-rope-over-obstacles.md): catch on an
// edge near where the hook touches down, else where it lies still; sample, link, refine, simplify, pull taut, lay to length. Plain numbers, arrays and loops, so that SQF can take it over.
// Points of the profile are { s, h }: metres along the throw from the thrower, and height.
import { raycast, insideSolid, distanceToSurface } from "./world.js";

export const DEFAULTS = {
  spacing: 0.25, // between two rays down
  link: true, // rays from hit to hit, which find walls thinner than the spacing
  refine: true, // halve the gap at a jump in height until the edge is exact
  edge: 0.01, // how exact
  jump: 0.3, // a height difference that is an edge
  tolerance: 0.02, // how far simplifying may move the rope
  standDepth: 0.6, // a top this deep is stood on; the rope is pulled taut over a shallower one
  bridge: 0.6, // the deepest dip the rope is pulled straight across
  ropeLength: 30,
  hookEdges: true, // a hook that touches down near an edge catches on it; the next three are ROPE-03's settings
  catchHeight: 1, // how far above a face it hits the lip may be, and how high a railing it is dragged over
  catchDepth: 3, // how far back across a top it touches the lip may be, and twice that behind a railing
  drop: 1.5, // what must be under a lip
};

const STEEP = 1.2; // rise over run, about 50 degrees: steeper is climbed, flatter is lain on
const LIFT = 0.1; // a link runs this far above the surface, so it meets a sheet that stands clear of the ground
const NUDGE = 0.002; // to either side of a wall's face
const DROP = 500;
const LEVEL = 0.7; // a normal this upright is a top
export const CLIMB_MIN = 1.5; // the least height that counts as a climb

export function layRope(world, path, options = {}) {
  const o = { ...DEFAULTS, ...options };
  const rays = []; // every ray cast, in order, for drawing and counting
  const touch = o.hookEdges ? path.touch : null;
  if (touch) {
    const flown = path.slice(0, touch.index + 1);
    if (touch.ny > LEVEL) {
      const rope = layAlong(world, flown, o, rays, { mustCatch: true });
      if (rope) return rope;
    } else if (touch.ny > -0.5) {
      const lip = lipAbove(world, touch, o, rays);
      if (lip) return layAlong(world, flown, o, rays, { lip });
    }
  }
  return layAlong(world, path, o, rays, {});
}

const caster = (world, rays) => (kind, ax, ay, bx, by) => {
  const hit = raycast(world, ax, ay, bx, by);
  rays.push({ kind, ax, ay, bx: hit ? hit.x : bx, by: hit ? hit.y : by, hit: !!hit });
  return hit;
};

// The lip above a face the hook hit, no higher than the catch height, or null. The arc never passes over it, so the
// trace does not see it, and it takes rays of its own.
function lipAbove(world, touch, o, rays) {
  const cast = caster(world, rays);
  const inward = touch.nx > 0 ? -1 : 1;
  const out = touch.x - inward * LIFT, high = touch.y + o.catchHeight;
  if (cast("catch", out, touch.y, out, high)) return null; // something leans out over the hook
  for (const deep of [0.03, 0.3, 0.6]) {
    const x = touch.x + inward * deep;
    if (cast("catch", out, high, x, high)) return null; // the face runs on higher than the hook reaches
    const top = cast("catch", x, high, x, touch.y);
    if (!top || top.ny < LEVEL) continue; // a face that leans back: look further in
    const face = cast("catch", out, top.y - 0.02, x, top.y - 0.02);
    const below = cast("catch", out, touch.y, out, touch.y - o.drop);
    if (below && top.y - below.y < o.drop) return null; // a step, not an edge
    return { x: face ? face.x : x, y: top.y };
  }
  return null;
}

// The lip a hook lying at the end of these corners is dragged back to, as an index into them, or -1.
export function lipBehind(points, o) {
  const end = points[points.length - 1];
  const steep = (i) => Math.abs(points[i].h - points[i - 1].h) > STEEP * (points[i].s - points[i - 1].s);
  for (let i = points.length - 1; i > 0; i--) {
    if (points[i - 1].h > end.h + o.catchHeight || end.s - points[i].s > 2 * o.catchDepth) return -1;
    if (!steep(i) || points[i - 1].h > points[i].h) continue;
    let foot = i - 1;
    while (foot > 0 && steep(foot) && points[foot - 1].h < points[foot].h) foot--;
    if (points[i].h - points[foot].h < o.drop) continue;
    const railing = points[i].h > end.h + 0.3;
    return end.s - points[i].s <= o.catchDepth * (railing ? 2 : 1) ? i : -1;
  }
  return -1;
}

// Lays the rope along one flight. `lip` is one already found above the flight's end; with `mustCatch` there is a
// rope only if an edge lies behind that end, and only that far back is looked at until one does.
function layAlong(world, path, o, rays, { lip = null, mustCatch = false }) {
  const from = path[0], rest = path[path.length - 1];
  const dir = rest.x < from.x ? -1 : 1;
  const span = Math.abs(rest.x - from.x);
  const cast = caster(world, rays);

  // The arc's height at s, the first time the hook passed it.
  const arc = [{ s: 0, h: from.y }];
  for (const p of path) {
    const s = (p.x - from.x) * dir;
    if (s > arc[arc.length - 1].s + 1e-6) arc.push({ s, h: p.y });
  }
  const arcAt = (s) => {
    let lo = 0, hi = arc.length - 1;
    if (s >= arc[hi].s) return arc[hi].h;
    while (hi - lo > 1) { const mid = (lo + hi) >> 1; if (arc[mid].s <= s) lo = mid; else hi = mid; }
    return arc[lo].h + ((arc[hi].h - arc[lo].h) * (s - arc[lo].s)) / (arc[hi].s - arc[lo].s);
  };
  const down = (s, kind = "down") => {
    const x = from.x + dir * s, y = arcAt(s);
    const hit = cast(kind, x, y, x, y - DROP);
    return { s, h: hit ? hit.y : y - DROP };
  };
  const linkHit = (a, b) => {
    const hit = cast("link", from.x + dir * a.s, a.h + LIFT, from.x + dir * b.s, b.h + LIFT);
    return hit ? (hit.x - from.x) * dir : null;
  };

  // The points that belong between two neighbours.
  const between = (a, b, depth) => {
    const ds = b.s - a.s, dh = Math.abs(b.h - a.h);
    if (ds <= o.edge || depth > 24) return [];
    if (dh > o.jump && dh > STEEP * ds) {
      if (!o.refine) return [];
      const m = down((a.s + b.s) / 2, "refine");
      return [...between(a, m, depth + 1), m, ...between(m, b, depth + 1)];
    }
    if (!o.link) return [];
    const near = linkHit(a, b);
    if (near === null) return [];
    // Something stands between them. Its near face is where this link stopped, its far face where the one back does.
    const far = linkHit(b, a) ?? near;
    const at = [near - NUDGE, near + NUDGE, far - NUDGE, far + NUDGE];
    const found = [];
    let last = a.s;
    for (const s of at) {
      if (s <= last + NUDGE / 2 || s >= b.s) continue;
      found.push(down(s, "refine"));
      last = s;
    }
    const inner = found.findIndex((p) => p.s >= near);
    if (inner >= 0 && found[inner + 1] && found[inner + 1].s <= far) {
      found.splice(inner + 1, 0, ...between(found[inner], found[inner + 1], depth + 1));
    }
    return found;
  };

  // 1, 2 and 3. Sample a stretch of the throw, then link and refine it. `end` is the point it runs up to.
  const stretch = (start, end) => {
    const n = Math.max(1, Math.ceil((end.s - start) / o.spacing));
    const profile = [down(start)];
    for (let i = 1; i <= n; i++) {
      const next = i < n ? down(start + ((end.s - start) * i) / n) : end;
      profile.push(...between(profile[profile.length - 1], next, 0), next);
    }
    return profile;
  };
  // Ground further back from the hook than the rope is long is never reached, so it is not looked at.
  const first = Math.max(0, span - o.ropeLength - 1);
  const under = cast("down", rest.x, rest.y, rest.x, rest.y - DROP);
  const end = { s: span, h: under ? under.y : rest.y };
  const near = mustCatch ? Math.max(first, span - 2 * o.catchDepth - 0.5) : first;
  let profile = stretch(near, end);
  let caught = !!lip;
  const catchBehind = () => {
    const corners = simplify(profile, o.tolerance), at = lipBehind(corners, o);
    if (at < 0) return false;
    profile = profile.slice(0, profile.indexOf(corners[at]) + 1);
    return true;
  };
  if (lip) profile.push({ s: Math.max(span + NUDGE, (lip.x - from.x) * dir), h: lip.y });
  else if (o.hookEdges) caught = catchBehind();
  if (mustCatch && !caught) return null;
  if (near > first) profile = [...stretch(first, profile[0]).slice(0, -1), ...profile];

  // 4 and 5. Simplify, then pull taut.
  const corners = pullTaut(simplify(profile, o.tolerance), o);

  // 6. Lay the rope from the hook back toward the thrower until its length runs out.
  const { laid, spare } = layLength(corners.slice().reverse(), o.ropeLength);
  const toWorld = (p) => ({ x: from.x + dir * p.s, y: p.h });
  return {
    rope: laid.map(toWorld),
    spare,
    climbs: findClimbs(laid),
    profile: profile.map(toWorld),
    rays,
    caught,
    dir,
    flown: path.length, // how much of the flight there was before the hook caught or lay still
  };
}

const offLine = (p, a, b) => {
  const dx = b.s - a.s, dy = b.h - a.h, len = Math.hypot(dx, dy);
  if (len < 1e-9) return Math.hypot(p.s - a.s, p.h - a.h);
  const u = Math.max(0, Math.min(1, ((p.s - a.s) * dx + (p.h - a.h) * dy) / (len * len)));
  return Math.hypot(p.s - a.s - dx * u, p.h - a.h - dy * u);
};
const furthest = (points, i, j) => {
  let at = -1, off = 0;
  for (let k = i + 1; k < j; k++) {
    const d = offLine(points[k], points[i], points[j]);
    if (d > off) { off = d; at = k; }
  }
  return { at, off };
};

// Ramer-Douglas-Peucker, with a stack of its own.
export function simplify(points, tolerance) {
  const keep = points.map((_, i) => i === 0 || i === points.length - 1);
  const stack = [[0, points.length - 1]];
  while (stack.length) {
    const [i, j] = stack.pop();
    const { at, off } = furthest(points, i, j);
    if (off > tolerance) { keep[at] = true; stack.push([i, at], [at, j]); }
  }
  return points.filter((_, i) => keep[i]);
}

// Between two tops deep enough to stand on, the upper hull (the monotone chain), which passes a sill or a small dip.
// A gap no wider than the stand depth is passed however deep, as the slit between a wall and a ramp against it. Any
// other dip deeper than the bridge is not passed: the hull is taken on both sides of its deepest point.
export function pullTaut(all, { standDepth, bridge }) {
  const points = all.filter((p, i) => {
    for (let a = i - 1; a >= 0 && p.s - all[a].s <= standDepth; a--) {
      if (all[a].h <= p.h + 0.01) continue;
      for (let b = i + 1; b < all.length && all[b].s - all[a].s <= standDepth; b++) if (all[b].h > p.h + 0.01) return false;
    }
    return true;
  });
  const hull = (part) => {
    if (part.length < 3) return part;
    const up = [];
    part.forEach((p, i) => {
      while (up.length > 1) {
        const a = part[up[up.length - 2]], b = part[up[up.length - 1]];
        if ((b.s - a.s) * (p.h - a.h) - (b.h - a.h) * (p.s - a.s) < 0) break;
        up.pop();
      }
      up.push(i);
    });
    const out = [part[0]];
    for (let k = 1; k < up.length; k++) {
      const { at, off } = furthest(part, up[k - 1], up[k]);
      if (off > bridge) {
        out.push(...hull(part.slice(up[k - 1], at + 1)).slice(1), ...hull(part.slice(at, up[k] + 1)).slice(1));
      } else out.push(part[up[k]]);
    }
    return out;
  };

  const out = [points[0]];
  let loose = 0; // where the part since the last top began
  let i = 0;
  const flat = (k) => Math.abs(points[k + 1].h - points[k].h) <= STEEP * (points[k + 1].s - points[k].s);
  while (i < points.length - 1) {
    let j = i;
    while (j < points.length - 1 && flat(j)) j++;
    if (j > i && points[j].s - points[i].s >= standDepth) {
      out.push(...hull(points.slice(loose, i + 1)).slice(1), ...points.slice(i + 1, j + 1));
      loose = j;
    }
    i = Math.max(j, i + 1);
  }
  out.push(...hull(points.slice(loose)).slice(1));
  return out;
}

// Points from the hook on. A rope that runs out on its way up something falls back to the foot of it.
export function layLength(points, length) {
  const laid = [points[0]];
  let left = length;
  for (let i = 1; i < points.length; i++) {
    const a = points[i - 1], b = points[i];
    const d = Math.hypot(b.s - a.s, b.h - a.h);
    if (d <= left) { laid.push(b); left -= d; continue; }
    const steepUp = (p, q) => q.h > p.h && q.h - p.h > STEEP * Math.abs(q.s - p.s);
    if (!steepUp(a, b)) {
      laid.push({ s: a.s + ((b.s - a.s) * left) / d, h: a.h + ((b.h - a.h) * left) / d });
      return { laid, spare: 0 };
    }
    while (laid.length > 1 && steepUp(laid[laid.length - 2], laid[laid.length - 1])) {
      const p = laid.pop(), q = laid[laid.length - 1];
      left += Math.hypot(p.s - q.s, p.h - q.h);
    }
    return { laid, spare: left };
  }
  return { laid, spare: left };
}

// The steep runs of the rope that are high enough to climb, as [first, last] indexes into it.
export function findClimbs(points) {
  const climbs = [];
  let start = 0, sign = 0;
  const close = (end) => {
    if (sign && Math.abs(points[end].h - points[start].h) >= CLIMB_MIN) climbs.push([start, end]);
  };
  for (let i = 1; i < points.length; i++) {
    const dh = points[i].h - points[i - 1].h, ds = Math.abs(points[i].s - points[i - 1].s);
    const now = Math.abs(dh) > STEEP * ds ? Math.sign(dh) : 0;
    if (now !== sign) { close(i - 1); start = i - 1; sign = now; }
  }
  close(points.length - 1);
  return climbs;
}

// Where the rope runs through something: the proof that the trace missed it. Not part of the trace and not in its
// cost. It counts a point deeper than `slack`, or one in the middle of a thing too thin to be that deep in,
// and looks 0.1 m above the rope, since a rope on the ground runs along the foot of a wall and not inside it.
export function findClips(world, rope, slack = 0.06) {
  const clips = [];
  const thickness = (x, y) => {
    const reach = (dx, dy) => raycast(world, x, y, x + dx, y + dy)?.t ?? 1;
    return Math.min(reach(1, 0) + reach(-1, 0), reach(0, 1) + reach(0, -1));
  };
  for (let i = 1; i < rope.length; i++) {
    const a = rope[i - 1], b = rope[i];
    const n = Math.max(1, Math.ceil(Math.hypot(b.x - a.x, b.y - a.y) / 0.02));
    for (let k = 0; k <= n; k++) {
      const x = a.x + ((b.x - a.x) * k) / n, y = a.y + ((b.y - a.y) * k) / n + 0.1;
      if (!insideSolid(world, x, y)) continue;
      const depth = distanceToSurface(world, x, y);
      if (depth < 0.005 || (depth <= slack && depth < 0.4 * thickness(x, y))) continue;
      const last = clips[clips.length - 1];
      if (!last || Math.hypot(last.x - x, last.y - y) > 0.5) clips.push({ x, y });
    }
  }
  return clips;
}
