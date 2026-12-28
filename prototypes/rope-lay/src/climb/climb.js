// SPDX-License-Identifier: GPL-2.0-or-later
// A player on foot and on the laid rope, one upright part at a time (CLB-13): on at the foot of a part or from its
// top, up to its edge and over it, down onto whatever is under the feet. Plain numbers, arrays and loops, as the
// trace, and its only question to the world is a ray. Positions are { x, y } in metres; a player's is their feet.
import { raycast } from "../trace/world.js";

export const CLIMB_DEFAULTS = {
  climbUp: 0.6, // m/s, the mod's own settings (spec/04-functional-requirements.md, section 1)
  climbDown: 0.5,
  slide: 3,
  walk: 2.5,
};

export const HIP = 1; // the hip above the feet
const HEAD = 0.8; // the top of the head above the hip
const OUT = 0.7; // the hip off the face, the keep-out
const TOP_LEAST = 0.2; // the least rope above the hip
const REACH = 2; // from the feet to the rope, to get on
const REACH_TOP = 1.5; // from the feet to an edge, to get on from the top
const ROOM = { height: 1.25, depth: 1.3 }; // to climb over
const OVER_BACK = 0.35 * ROOM.depth; // how far behind the edge a climb over ends
const WALK_NORMAL = 0.64; // the trace climbs what is steeper than 1.2 up for 1 along; what is flatter is walked
const STEP_UP = 0.5;
const BODY = 0.3; // half the body's width
const GRAVITY = 9.81;
const OVER_TIME = 0.4, DOWN_TIME = 1, ON_TIME = 0.5; // s: over an edge, onto the rope from the top, from its foot
const LONG = 500;

const mix = (a, b, t) => ({ x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t });
const clamp = (v, low, high) => Math.min(Math.max(v, low), high);
const clear = (world, a, b) => !raycast(world, a.x, a.y, b.x, b.y);

// The rope's parts to climb, each from its top down: its points, their distance from the top, which way is out from
// the face, and whether its lower end hangs in the air. `laid` is what layRope returned.
export function partsOf(world, laid) {
  return laid.climbs.map(([first, last]) => {
    const down = laid.rope[first].y > laid.rope[last].y;
    const points = laid.rope.slice(first, last + 1);
    if (!down) points.reverse();
    const along = [0];
    for (let i = 1; i < points.length; i++) {
      along.push(along[i - 1] + Math.hypot(points[i].x - points[i - 1].x, points[i].y - points[i - 1].y));
    }
    const foot = points[points.length - 1];
    // The rope runs from the hook back to the thrower, so a part that goes down along it faces the thrower.
    return {
      first, last, points, along,
      out: down ? -laid.dir : laid.dir,
      length: along[along.length - 1],
      hangs: last === laid.rope.length - 1 && down && clear(world, { x: foot.x, y: foot.y + 0.05 }, { x: foot.x, y: foot.y - 0.3 }),
    };
  });
}

// The point of a part this far down it.
export function pointAt(part, s) {
  const { points, along } = part;
  let i = 1;
  while (i < points.length - 1 && along[i] < s) i++;
  return mix(points[i - 1], points[i], clamp((s - along[i - 1]) / (along[i] - along[i - 1] || 1), 0, 1));
}

// The hip of a climber this far down a part: square off the rope, turned smoothly past a bend.
export function hipAt(part, s) {
  const p = pointAt(part, s);
  const a = pointAt(part, Math.max(0, s - 0.5)), b = pointAt(part, Math.min(part.length, s + 0.5));
  const dx = b.x - a.x, dy = b.y - a.y, len = Math.hypot(dx, dy) || 1;
  const side = -dy * part.out >= 0 ? 1 : -1;
  return { x: p.x + (side * -dy * OUT) / len, y: p.y + (side * dx * OUT) / len };
}

export function makePlayer(x, y) {
  return { state: "foot", x, y, vx: 0, vy: 0, facing: 1, part: null, s: 0, hip: { x, y: y + HIP }, move: null, atTop: false, atEnd: false, blocked: "", phase: 0, moving: "" };
}

const standing = (c, x, y) => Object.assign(c, { state: "foot", x, y, vx: 0, vy: 0, part: null, move: null, atTop: false, atEnd: false, blocked: "", moving: "" });

// What the feet find below the hip: "floor" with its height, "blocked" by something too narrow to stand on, or null.
// A face the rope lies along is neither.
function underFeet(world, hip) {
  const hit = raycast(world, hip.x, hip.y, hip.x, hip.y - HIP);
  if (!hit || hit.ny < WALK_NORMAL) return null;
  const goesOn = [-0.25, 0.25].some((d) => {
    const next = raycast(world, hip.x + d, hit.y + 0.35, hip.x + d, hit.y - 0.35);
    return next && next.ny >= WALK_NORMAL;
  });
  return goesOn ? { kind: "floor", y: hit.y } : { kind: "blocked" };
}

// The way onto the rope from where the player stands, or null: { part, s, from: "foot" | "top" }. With more than one
// in reach, as on a balcony or on top of a wall, it is the one the player faces.
export function wayOn(world, parts, c) {
  if (c.state !== "foot") return null;
  let best = null, bestScore = Infinity;
  const offer = (part, s, from, distance) => {
    // Down over an edge is the way out from its face, up from a foot the way toward it.
    const score = distance + ((from === "top" ? part.out : -part.out) === c.facing ? 0 : 100);
    if (score < bestScore) { bestScore = score; best = { part, s, from }; }
  };
  for (const part of parts) {
    const edge = part.points[0];
    const behind = (edge.x - c.x) * part.out;
    if (behind >= -0.05 && behind <= REACH_TOP && edge.y - c.y >= -STEP_UP && edge.y - c.y <= ROOM.height) {
      const over = Math.max(c.y + HIP, edge.y + 0.7);
      if (clear(world, { x: c.x, y: c.y + HIP }, { x: c.x, y: over }) && clear(world, { x: c.x, y: over }, { x: edge.x + part.out * OUT, y: over })) {
        offer(part, TOP_LEAST, "top", behind);
        continue;
      }
    }
    if (c.y > edge.y - ROOM.height) continue;
    // The nearest point of the part, and then the one that puts the hip a little above where it is now.
    let nearest = Infinity, s = 0, rise = Infinity;
    for (let at = 0; at <= part.length + 1e-9; at += 0.05) {
      const p = pointAt(part, at);
      nearest = Math.min(nearest, Math.hypot(p.x - c.x, p.y - c.y));
      const off = Math.abs(hipAt(part, at).y - (c.y + HIP + 0.05));
      if (off < rise) { rise = off; s = at; }
    }
    if (nearest > REACH) continue;
    s = clamp(s, TOP_LEAST, part.length);
    if (clear(world, { x: c.x, y: c.y + HIP }, hipAt(part, s))) offer(part, s, "foot", nearest);
  }
  return best;
}

export function getOn(world, parts, c) {
  const way = wayOn(world, parts, c);
  if (!way) return false;
  const { part, s, from } = way, edge = part.points[0], hip = { x: c.x, y: c.y + HIP }, end = hipAt(part, s);
  const over = Math.max(hip.y, edge.y + 0.7);
  const path = from === "top" ? [hip, { x: c.x, y: over }, { x: end.x, y: over }, end] : [hip, end];
  Object.assign(c, { state: "move", part, s, vx: 0, vy: 0, facing: -part.out, hip, blocked: "", moving: "" });
  c.move = { path, t: 0, time: from === "top" ? DOWN_TIME : ON_TIME, to: "rope" };
  return true;
}

// Where a climb over this part's edge ends, standing on top of it, or null without room for it (CLB-08).
export function roomOver(world, part) {
  const edge = part.points[0], high = edge.y + ROOM.height;
  if (!clear(world, { x: edge.x + part.out * OUT, y: edge.y }, { x: edge.x + part.out * OUT, y: high })) return null;
  if (!clear(world, { x: edge.x + part.out * OUT, y: high }, { x: edge.x - part.out * ROOM.depth, y: high })) return null;
  let at = null;
  for (const deep of [OVER_BACK, 0.85, ROOM.depth]) {
    const x = edge.x - part.out * deep;
    const floor = raycast(world, x, high, x, high - LONG);
    if (floor && floor.y > edge.y + 0.1 + 0.9 * deep) return null; // something stands on the top
    if (deep !== OVER_BACK) continue;
    if (floor && floor.y > edge.y - 0.1) { at = { x, y: floor.y }; continue; }
    // Not for the mod, from here to the end of the loop: it puts the climber on top as on any edge, and what happens
    // then is the game's (CLB-13). Here there is no game to do it, so a top narrower than that, as a thin wall's, a
    // railing's or a parapet's, is stood on in the middle.
    const far = raycast(world, x, edge.y - 0.02, edge.x, edge.y - 0.02);
    if (far) { at = { x: (far.x + edge.x) / 2, y: edge.y }; continue; }
    // A hook that bounced back onto a wall it had passed: the trace puts the rope's top just off the wall's other face.
    const face = raycast(world, edge.x, edge.y - 0.02, edge.x + part.out * 0.3, edge.y - 0.02);
    at = { x: face ? face.x + part.out * 0.02 : edge.x, y: edge.y };
  }
  return at;
}

export function climbOver(world, c) {
  if (c.state !== "rope" || !c.atTop) return false;
  const end = roomOver(world, c.part);
  if (!end) { c.blocked = "No room to climb over here."; return false; }
  const high = Math.max(end.y, c.part.points[0].y) + HIP;
  c.move = { path: [c.hip, { x: c.hip.x, y: high }, { x: end.x, y: high }], t: 0, time: OVER_TIME, to: "top", end };
  Object.assign(c, { state: "move", atTop: false, blocked: "", moving: "" });
  return true;
}

// Off the rope as they are: they fall from there, with the speed they had.
export function letGo(c, vy = 0) {
  if (c.state !== "rope" && c.state !== "move") return false;
  Object.assign(c, { state: "fall", x: c.hip.x, y: c.hip.y - HIP, vx: 0, vy, part: null, move: null, atTop: false, atEnd: false, blocked: "", moving: "" });
  return true;
}

function alongPath(path, t) {
  const lengths = path.slice(1).map((p, i) => Math.hypot(p.x - path[i].x, p.y - path[i].y));
  let left = t * lengths.reduce((a, b) => a + b, 0);
  for (let i = 0; i < lengths.length; i++) {
    if (left <= lengths[i]) return mix(path[i], path[i + 1], lengths[i] ? left / lengths[i] : 1);
    left -= lengths[i];
  }
  return path[path.length - 1];
}

// One step of dt seconds. input: { up, down, slide, left, right }, the keys held.
export function stepPlayer(world, c, input, set, dt) {
  if (c.state === "move") {
    const { path, time, to } = c.move;
    c.move.t = Math.min(1, c.move.t + dt / time);
    c.hip = { ...alongPath(path, c.move.t) };
    if (c.move.t >= 1) {
      if (to === "rope") { c.state = "rope"; c.move = null; c.atTop = c.s <= TOP_LEAST + 1e-6; } else standing(c, c.move.end.x, c.move.end.y);
    }
  } else if (c.state === "rope") stepRope(world, c, input, set, dt);
  else stepFoot(world, c, input, set, dt);
  if (c.state === "foot" || c.state === "fall") c.hip = { x: c.x, y: c.y + HIP };
  else { c.x = c.hip.x; c.y = c.hip.y - HIP; }
}

function stepRope(world, c, input, set, dt) {
  const { part } = c, foot = part.points[part.points.length - 1];
  const speed = input.slide ? set.slide : input.down ? set.climbDown : input.up ? -set.climbUp : 0;
  c.moving = "";
  if (!speed) return;
  c.blocked = "";
  const s = clamp(c.s + speed * dt, TOP_LEAST, part.length), hip = hipAt(part, s);
  if (speed < 0) {
    const over = HEAD + 0.1;
    if (!clear(world, hip, { x: hip.x, y: hip.y + over })) { c.blocked = "Something is in the way overhead."; return; }
  } else {
    const under = underFeet(world, hip);
    if (under?.kind === "floor") { standing(c, hip.x, under.y); return; }
    if (under) { c.blocked = "Something is in the way below."; return; }
    // The foot of a part on a ledge so narrow that the hip hangs out past it.
    if (!part.hangs && hip.y - foot.y <= HIP) {
      const x = foot.x + part.out * BODY;
      const floor = raycast(world, x, foot.y + HIP, x, foot.y - 0.5);
      if (floor && floor.ny >= WALK_NORMAL) { standing(c, x, floor.y); return; }
      if (s >= part.length) { c.hip = hip; letGo(c); return; }
    }
  }
  if (s !== c.s) c.moving = speed < 0 ? "up" : input.slide ? "slide" : "down";
  c.phase = (c.phase + Math.abs(s - c.s)) % 1;
  c.s = s;
  c.hip = hip;
  c.atTop = s <= TOP_LEAST + 1e-6;
  c.atEnd = part.hangs && s >= part.length - 1e-6;
}

function stepFoot(world, c, input, set, dt) {
  const way = (input.right ? 1 : 0) - (input.left ? 1 : 0);
  if (way) c.facing = way;
  let x = c.x;
  c.moving = "";
  if (c.state === "foot" && way) {
    const next = c.x + way * set.walk * dt;
    const free = [STEP_UP, 1.1, 1.6].every((h) => clear(world, { x: c.x, y: c.y + h }, { x: next + way * BODY, y: c.y + h }));
    if (free) { x = next; c.moving = "walk"; c.phase = (c.phase + set.walk * dt) % 1; }
  }
  if (c.state === "foot") {
    const floor = raycast(world, x, c.y + STEP_UP, x, c.y - 0.3);
    if (floor && floor.ny >= WALK_NORMAL) { c.x = x; c.y = floor.y; return; }
    if (floor && floor.y > c.y) { c.moving = ""; return; } // too steep to walk up
    Object.assign(c, { state: "fall", x, vx: 0, vy: 0 });
    return;
  }
  c.vy -= GRAVITY * dt;
  const y = c.y + c.vy * dt;
  const hit = raycast(world, c.x, c.y + STEP_UP, c.x, y);
  if (!hit) { c.y = y; return; }
  c.y = hit.y;
  if (hit.ny >= WALK_NORMAL) { standing(c, c.x, hit.y); return; }
  // On something too steep to stand on they slip down it.
  const slip = Math.sign(hit.nx) * 2 * dt;
  if (clear(world, { x: c.x, y: c.y + STEP_UP }, { x: c.x + slip, y: c.y + STEP_UP })) c.x += slip;
  c.vy = Math.max(c.vy, -4);
}

// The rope as it runs with a climber on it: down the part to them, to their hip, and on down to the part's foot.
export function heldRope(c) {
  const { points, along } = c.part;
  const above = points.filter((_, i) => i === 0 || along[i] < c.s - 0.3);
  const below = points.filter((_, i) => along[i] > c.s + 0.3 && i > 0 && i < points.length - 1);
  const foot = points[points.length - 1], straight = c.part.length - c.s;
  if (c.part.hangs) return [...above, c.hip, ...below, { x: below.length ? foot.x : c.hip.x, y: c.hip.y - Math.max(0, straight) }];
  if (below.length) return [...above, c.hip, ...below, foot];
  return [...above, c.hip, { x: c.hip.x, y: foot.y }, foot];
}
