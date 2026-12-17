// SPDX-License-Identifier: GPL-2.0-or-later
// The climber as the mod moves them today, to compare with: addons/climb/functions/fn_swingstep.sqf and
// fn_pushoff.sqf, line for line where they apply to a straight wall, and the posed rope of ROPE-01. The body
// is a point on a rope without weight that hangs from 0.71 m out from the lip, speeds and pushes are set at
// once, and the rope is drawn straight from the lip to the hip and straight down from there.
import { vectorAdd, vectorDiff, vectorMultiply, vectorDotProduct, vectorMagnitude, vectorNormalized } from "./vec.js";

const HANG_OUT = 0.71; // AGH_HANG_OUT
const KEEP_OUT = 0.7; // AGH_BODY_REACH + AGH_KEEP_OUT
const WALL_REACH = 1.4; // AGH_WALL_REACH from the front of the body, 0.4 m before the hip
const TOP_LEAST = 0.2; // the least rope above the hip (docs/climbing.md)

export function makeModClimb(sc) {
  const top = [0, HANG_OUT, sc.set.wallHeight];
  const hip = sc.climber.pos;
  return { top, len: Math.max(vectorMagnitude(vectorDiff(hip, top)), TOP_LEAST), most: sc.most };
}

export function modStep(m, c, input, set, blocks, dt) {
  const down = input.slide ? set.slide : input.down ? set.climbDown : input.up ? -set.climbUp : 0;
  const len = Math.min(Math.max(m.len + down * dt, TOP_LEAST), m.most);
  const rate = (len - m.len) / dt;
  let v = c.vel;
  const walled = blocks.length > 0;
  const near = walled && c.pos[1] <= WALL_REACH;

  if (input.push && near && v[1] <= 0.1) {
    const dir = input.side === 0 ? [0, 1, 0] : [input.side * Math.SQRT1_2, Math.SQRT1_2, 0];
    v = vectorAdd(v, vectorMultiply(dir, set.pushOff));
  }

  // Gravity along the swing's path on a taut rope, and the damping.
  let g = [0, 0, -9.81];
  const rh = vectorDiff(c.pos, m.top);
  const dh = vectorMagnitude(rh);
  if (dh > 0.001 && dh >= len - 0.001) {
    const rn = vectorMultiply(rh, 1 / dh);
    const gr = vectorDotProduct(g, rn);
    if (gr > 0) g = vectorDiff(g, vectorMultiply(rn, gr));
  }
  v = vectorAdd(v, vectorMultiply(vectorAdd(g, vectorMultiply(v, -set.damping)), dt));

  // The wall-walk push.
  if (input.side !== 0 && near && v[0] * input.side < set.walkSide) {
    const side = [input.side, 0, 0];
    let tan = side;
    if (dh > 0.01) {
      const rn = vectorNormalized(rh);
      tan = vectorDiff(side, vectorMultiply(rn, vectorDotProduct(side, rn)));
    }
    if (vectorMagnitude(tan) > 0.01) {
      tan = vectorNormalized(tan);
      const along = vectorDotProduct(tan, side);
      if (along > 0.01) v = vectorAdd(v, vectorMultiply(tan, Math.min(set.wallPush * dt, (set.walkSide - v[0] * input.side) / along)));
    }
  }

  // The keep-out, then the rope.
  let p = vectorAdd(c.pos, vectorMultiply(v, dt));
  if (walled && p[1] < KEEP_OUT && v[1] < 0) {
    p = [p[0], Math.min(c.pos[1], KEEP_OUT), p[2]];
    v = [v[0], 0, v[2]];
  }
  const r = vectorDiff(p, m.top);
  const d = vectorMagnitude(r);
  if (d > len && d > 0.001) {
    const rn = vectorMultiply(r, 1 / d);
    p = vectorAdd(m.top, vectorMultiply(rn, len));
    const vr = vectorDotProduct(v, rn);
    if (vr > rate) v = vectorDiff(v, vectorMultiply(rn, vr - rate));
  }
  if (p[2] > m.top[2] - TOP_LEAST) {
    p = [p[0], p[1], m.top[2] - TOP_LEAST];
    v = [v[0], v[1], Math.min(v[2], 0)];
  }
  // Reaching the ground ends the climb in the mod; here the climber stands there and can climb again.
  let feet = len;
  if (p[2] < 1) {
    p = [p[0], p[1], 1];
    v = [v[0], v[1], Math.max(v[2], 0)];
    feet = Math.min(len, vectorMagnitude(vectorDiff(p, m.top)) + 0.05);
  }
  m.len = feet;
  c.prev = c.pos;
  c.pos = p;
  c.vel = v;
  c.acc = [0, 0, 0];
  c.rate = rate;
  c.wall = near && p[1] < 1.05 ? p[1] : -1;
  c.legs = 0;
  c.side = 0;
  c.ground = 0;
  if (rate < 0) c.phase = (c.phase - (rate * dt) / 0.5) % 1;
  c.state = input.slide ? "SLIDING" : rate < 0 ? "CLIMBING_UP" : rate > 0 ? "CLIMBING_DOWN" : c.wall < 0 ? "PUSHING_OFF" : input.side !== 0 ? "MOVING_SIDEWAYS" : "HOLDING";
}

// The posed rope's points: lip to hip, straight down, and a fixed coil.
export function modRopePoints(sc) {
  const hip = sc.climber.pos;
  const pts = [[0, 0.02, sc.set.wallHeight], hip];
  const left = sc.set.ropeLength - vectorMagnitude(vectorDiff(hip, pts[0]));
  const down = Math.min(hip[2] - 0.02, left);
  pts.push([hip[0], hip[1], hip[2] - down]);
  for (let d = 0.1; d < left - down; d += 0.1) {
    const a = d / 0.35;
    const r = 0.35 + 0.02 * d;
    pts.push([hip[0] + r * Math.sin(a), hip[1] + 0.35 - r * Math.cos(a), 0.02]);
  }
  return pts;
}
