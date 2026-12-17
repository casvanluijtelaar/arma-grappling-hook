// SPDX-License-Identifier: GPL-2.0-or-later
// A hook thrown with a loose rope tied to it. The rope starts in loops at the thrower's feet; the hook pulls
// it up and out by its own flight, and both lie where they come to rest. The same rope as the climber's.
import { makeRope, ropeStep, ropeAtRest, ROPE_RADIUS } from "./rope.js";
import { stretchOf } from "./climbscene.js";

const HAND = 1.7; // the hook leaves the hand at this height, m
const HOOK_RADIUS = 0.06;
const CATCH = 0.2; // a hook dragged to within this of a lip catches on it, m

// target: "roof" throws at the wall, "ground" away from it.
export function makeThrow(set, target) {
  const blocks = [[-9, 9, -8, 0, 0, set.roofHeight]];
  const way = target === "roof" ? -1 : 1;
  const foot = target === "roof" ? set.throwFrom : 2;
  const n = Math.max(Math.round(set.ropeLength * set.pointsPerMetre), 4);
  const spacing = set.ropeLength / n;
  const pos = [];
  const lengths = [];
  for (let i = 0; i <= n; i++) {
    const s = i * spacing;
    if (s < HAND) {
      pos.push([0.3, foot, HAND - s]);
    } else {
      // Loops of 0.35 m beside the thrower's feet.
      const a = (s - HAND) / 0.35;
      pos.push([0.3 + 0.35 * Math.sin(a), foot - way * 0.35 * (1 - Math.cos(a)), ROPE_RADIUS + 0.004 * a]);
    }
    if (i < n) lengths.push(spacing);
  }
  const rope = makeRope(pos, lengths, (set.ropeWeight / 1000) * spacing);
  for (let i = 0; i <= n; i++) rope.damp[i] = 0.3; // in flight only the air slows it
  rope.winv[0] = 1 / set.hookMass;
  rope.rad[0] = HOOK_RADIUS;
  rope.damp[0] = 0.02;
  const a = (set.throwAngle * Math.PI) / 180;
  rope.vel[0] = [0, way * set.throwSpeed * Math.cos(a), set.throwSpeed * Math.sin(a)];
  return { kind: "throw", set, blocks, rope, target, foot, way, caught: false, landed: false, time: 0 };
}

export function throwTune(sc, set) {
  sc.set = set;
}

export function throwStep(sc, dt) {
  const r = sc.rope;
  sc.time += dt;
  if (sc.landed && ropeAtRest(r, dt)) {
    r.work = 0;
    return;
  }
  ropeStep(r, sc.blocks, dt, sc.set.passes, stretchOf(sc.set));
  const p = r.pos[0];
  const b = sc.blocks[0];
  const onRoof = p[1] < b[3] && p[2] < b[5] + HOOK_RADIUS + 0.01 && p[2] > b[5] - 0.1;
  const onGround = p[2] < HOOK_RADIUS + 0.01;
  if (!sc.caught && (onRoof || onGround)) {
    if (!sc.landed) {
      sc.landed = true;
      for (let i = 1; i < r.pos.length; i++) r.damp[i] = sc.set.ropeDamping;
    }
    // The claws scrape: a hook slows as on any rough floor, whatever its rope pulls.
    const v = r.vel[0];
    const speed = Math.sqrt(v[0] * v[0] + v[1] * v[1]);
    const left = speed > 0 ? Math.max(1 - (0.6 * 9.81 * dt) / speed, 0) : 0;
    r.vel[0] = [v[0] * left, v[1] * left, v[2]];
    // Claws dragged to the lip hook over it and hold, as ROPE-03's catch; the mod's server decides that.
    if (onRoof && p[1] > b[3] - CATCH) {
      sc.caught = true;
      r.winv[0] = 0;
      r.vel[0] = [0, 0, 0];
    }
  }
}
