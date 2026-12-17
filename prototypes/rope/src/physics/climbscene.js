// SPDX-License-Identifier: GPL-2.0-or-later
// A climber on a rope that hangs over a wall: the rope's first point is fixed at the lip, the climber is the
// heavy point part of the way down it, and the rest hangs from the hip to the ground and lies there.
// One call of climbStep is one fixed step; the same inputs give the same run.
import { vectorAdd, vectorDiff, vectorMultiply, vectorMagnitude } from "./vec.js";
import { makeRope, ropeStep, ropeFeed, ropeAtRest, ropeWake, ROPE_RADIUS } from "./rope.js";
import { makeClimber, climberForces, climberFeed, climberFree, climbState, BODY_REACH } from "./climber.js";
import { makeModClimb, modStep } from "./modclimb.js";

export const TOP_LEAST = 1.1; // the rope left above the hip at the top, m
const END_LEFT = 1.0; // and below it at the rope's end: the feet reach the end
const GRAB_REACH = 1.2; // how far a climber reaches for the rope, m
const SETTLE = 3; // s the rope is let hang before the scene starts

export const NO_INPUT = { up: false, down: false, slide: false, side: 0, run: false, push: false, letGo: false, grab: false };

// options: above, the rope above the hip at the start; wall: false for a rope in the open air.
export function makeClimb(set, options = {}) {
  const top = [0, ROPE_RADIUS, set.wallHeight];
  const blocks = options.wall === false ? [] : [[-9, 9, -8, 0, 0, set.wallHeight]];
  const n = Math.max(Math.round(set.ropeLength * set.pointsPerMetre), 4);
  const spacing = set.ropeLength / n;
  const most = set.ropeLength - END_LEFT;
  const above = Math.min(Math.max(options.above ?? set.wallHeight / 2, TOP_LEAST), most, set.wallHeight + 0.3);

  // The hip below the lip at the legs' length from the wall; n - 1 light points and the hip, n lengths.
  const off = options.wall === false ? 0 : Math.min(set.standOff, above * 0.9);
  const drop = Math.sqrt(above * above - off * off);
  const hip = [0, ROPE_RADIUS + off, set.wallHeight - drop];
  const over = Math.min(Math.max(Math.round(above / spacing - 1), 0), n - 2);
  const lengths = [];
  for (let i = 0; i < n; i++) lengths.push(spacing);
  lengths[over] = above - over * spacing;
  lengths[over + 1] = 2 * spacing - lengths[over];
  const pos = [top];
  let s = 0;
  for (let i = 0; i < n; i++) {
    s += lengths[i];
    if (s <= above + 0.0001) pos.push(vectorAdd(top, vectorMultiply(vectorDiff(hip, top), s / above)));
    else pos.push(lying(hip, s - above, options.wall === false));
  }

  const mass = (set.ropeWeight / 1000) * spacing;
  const rope = makeRope(pos, lengths, mass);
  rope.winv[0] = 0;
  const sc = { kind: "new", set, blocks, rope, top, spacing, most, hip: over + 1, above, climber: makeClimber(hip), mod: null, time: 0, time0: 0 };
  holdHip(sc, true);
  const dt = 1 / set.stepRate;
  if (options.settle !== false) {
    for (let t = 0; t < SETTLE; t += dt) climbStep(sc, NO_INPUT, dt);
    sc.time = 0;
  }
  return sc;
}

// The rope below the hip: straight down, and what reaches the ground in a coil out from the wall.
function lying(hip, d, inAir) {
  const down = hip[2] - ROPE_RADIUS;
  if (inAir || d <= down) return [hip[0], hip[1], hip[2] - d];
  const r = 0.35 + 0.02 * (d - down);
  const a = (d - down) / 0.35;
  return [hip[0] + r * Math.sin(a), hip[1] + 0.35 - r * Math.cos(a), ROPE_RADIUS];
}

// Ties the climber into the rope at sc.hip, or leaves a light point of rope there.
function holdHip(sc, on) {
  const r = sc.rope;
  for (let i = 1; i < r.pos.length; i++) {
    r.winv[i] = 1 / r.pointMass;
    r.rad[i] = ROPE_RADIUS;
    r.damp[i] = sc.set.ropeDamping;
    r.acc[i] = [0, 0, 0];
  }
  sc.climber.onRope = on;
  ropeWake(r);
  if (on) {
    r.winv[sc.hip] = 1 / sc.set.mass;
    r.rad[sc.hip] = BODY_REACH;
    r.damp[sc.hip] = sc.set.damping;
  }
}

// Takes over settings that can change while the scene runs. Lengths and the wall need a new scene.
export function climbTune(sc, set) {
  sc.set = set;
  sc.rope.pointMass = (set.ropeWeight / 1000) * sc.spacing;
  if (sc.climber.onRope && sc.kind === "new") holdHip(sc, true);
  else {
    for (let i = 1; i < sc.rope.pos.length; i++) {
      sc.rope.winv[i] = 1 / sc.rope.pointMass;
      sc.rope.damp[i] = set.ropeDamping;
    }
  }
}

// The stretch of a metre of rope for each newton on it.
export const stretchOf = (set) => set.ropeStretch / 100 / (85 * 9.81);

export function climbStep(sc, input, dt) {
  const c = sc.climber;
  const set = sc.set;
  if (sc.kind === "mod") {
    modStep(sc.mod, c, input, set, sc.blocks, dt);
    sc.above = sc.mod.len;
    sc.time += dt;
    return;
  }
  if (input.letGo && c.onRope) letGo(sc);
  else if (input.grab && !c.onRope) grab(sc);

  const standing = climberForces(c, input, set, sc.blocks, dt);
  if (c.onRope) {
    const slack = sc.above - vectorMagnitude(vectorDiff(c.pos, sc.top));
    const ds = climberFeed(c, input, set, sc.above, TOP_LEAST, sc.most, slack, standing, dt);
    sc.above += ds;
    sc.hip = ropeFeed(sc.rope, sc.hip, ds, sc.spacing);
    sc.rope.acc[sc.hip] = c.acc;
  }
  // Tight above the hip, or about to be: that part is one straight length.
  const next = vectorAdd(c.pos, vectorMultiply(c.vel, dt));
  const tight = c.onRope && vectorMagnitude(vectorDiff(next, sc.top)) > sc.above * 0.999;
  if (c.onRope || !ropeAtRest(sc.rope, dt)) ropeStep(sc.rope, sc.blocks, dt, set.passes, stretchOf(set), tight ? sc.hip - 1 : 0);
  else sc.rope.work = 0;
  if (c.onRope) {
    c.prev = c.pos;
    c.pos = sc.rope.pos[sc.hip];
    c.vel = sc.rope.vel[sc.hip];
  } else {
    climberFree(c, sc.blocks, dt);
  }
  c.state = climbState(c, input, sc.above, TOP_LEAST, sc.most);
  sc.time += dt;
}

// The hip's point turns into a point of rope like the others, half way between them.
function letGo(sc) {
  const r = sc.rope;
  const h = sc.hip;
  const c = sc.climber;
  c.vel = r.vel[h];
  c.hit = 0;
  c.pushLeft = 0;
  c.rate = 0;
  const both = r.len[h - 1] + r.len[h];
  const at = r.pos[h];
  if (r.len[h - 1] > r.len[h]) {
    r.pos[h] = vectorAdd(at, vectorMultiply(vectorDiff(r.pos[h - 1], at), (r.len[h - 1] - both / 2) / r.len[h - 1]));
  } else {
    r.pos[h] = vectorAdd(at, vectorMultiply(vectorDiff(r.pos[h + 1], at), (r.len[h] - both / 2) / r.len[h]));
  }
  r.len[h - 1] = both / 2;
  r.len[h] = both / 2;
  holdHip(sc, false);
}

// Takes hold of the nearest point of the rope in reach, with enough rope above it to be where the hip is.
function grab(sc) {
  const r = sc.rope;
  const c = sc.climber;
  let best = -1;
  let near = GRAB_REACH;
  for (let i = 1; i < r.pos.length - 1; i++) {
    const d = vectorMagnitude(vectorDiff(r.pos[i], c.pos));
    if (d < near) {
      near = d;
      best = i;
    }
  }
  if (best < 0) return;
  const need = vectorMagnitude(vectorDiff(c.pos, sc.top));
  while (best * sc.spacing < need && best < r.pos.length - 2) best++;
  if (best * sc.spacing < need || best * sc.spacing > sc.most) return;
  sc.hip = best;
  sc.above = best * sc.spacing;
  holdHip(sc, true);
  // The rope in reach is drawn to the hip by hand: it takes its new shape with no speed of its own.
  for (let k = 0; k < 15; k++) {
    for (let i = 1; i < r.pos.length; i++) r.vel[i] = [0, 0, 0];
    r.pos[best] = c.pos;
    ropeStep(r, sc.blocks, 1 / sc.set.stepRate, 2, stretchOf(sc.set));
  }
  for (let i = 1; i < r.pos.length; i++) r.vel[i] = [0, 0, 0];
  r.pos[best] = c.pos;
  r.vel[best] = c.vel;
}

// Changes between the new physics and the mod's climber of today, from the same place at the same speed.
export function climbSwitch(sc) {
  const c = sc.climber;
  if (sc.kind === "mod") {
    const next = makeClimb(sc.set, { above: c.onRope ? sc.above : undefined });
    Object.assign(sc, next);
    return;
  }
  sc.kind = "mod";
  c.onRope = true;
  c.pushLeft = 0;
  sc.mod = makeModClimb(sc);
}
