// SPDX-License-Identifier: GPL-2.0-or-later
// The climber: one heavy point at the hip on the rope (CLB-14), moved only by forces. The legs push on the
// wall and the ground and cannot pull; the feet hold along a surface by friction, so no harder than the legs
// press; the hands and the hip take rope in and pay it out. Nothing here sets a velocity or a place.
import { vectorAdd, vectorDiff, vectorMultiply, vectorMagnitude, clamp } from "./vec.js";
import { touch, groundUnder, faceDist } from "./world.js";
import { GRAVITY } from "./rope.js";

export const HIP_UP = 1.0; // mod: AGH_HIP_UP, the hip over the soles when standing, m
export const BODY_REACH = 0.3; // the hip comes no nearer than this to anything, m
export const LEG_REACH = 1.05; // mod: AGH_FEET_NEAR, the furthest the legs reach the wall from the hip, m
const LEAN = 0.15; // how much further out a climber leans to walk the wall, m
const LEAN_SPEED = 0.8; // m/s
const WALL_LEGS = 8; // stiffness of the legs on the wall, as 1/s: they give 1/8 s
const GROUND_LEGS = 9; // and under the body on the ground
const LAND_MOST = 3.5; // the most the legs brake a landing, in body weights
const CLIMB_PULL = 2.5; // how fast a climber's speed on the rope changes, m/s²: 1.25 times body weight on the rope
const SLIDE_BRAKE = 5; // the same for a slide and its stop, m/s²
const STRIDE = 0.5; // rope taken in by each pull up, m
const FEET_FOLLOW = 1.5; // how readily the feet walk after the hip when no key is held, 1/s
const STEER_TIME = 0.08; // how quickly the legs bring the body to the speed wanted, s
const PUSH_WAIT = 0.25; // a press waits this long for the feet to be on the wall, s
const JUMP = 2.7; // take-off speed of a jump from the ground, m/s
const AIR = 0.42; // half the air's weight times a person's drag area: 0.5 x 1.2 kg/m³ x 0.7 m²

export function makeClimber(pos) {
  return {
    pos,
    prev: pos,
    vel: [0, 0, 0],
    acc: [0, 0, 0],
    onRope: true,
    rate: 0, // the speed the rope above the hip grows at, m/s
    phase: 0, // of the pull up, in strides
    lean: 0, // how far the climber leans out to walk the wall, m
    pushLeft: 0, // what is left to give of a push off, m/s
    pushDir: [0, 1, 0],
    pushAsked: 0, // s left of a press that waits for the feet
    jumpLeft: 0,
    wall: -1, // the hip from the wall, -1 with none in reach of the legs
    legs: 0, // the legs' push on the wall, N
    side: 0, // the feet's push along the wall, N
    ground: 0, // the legs' push on the ground, N
    hit: 0, // the speed of the last landing, m/s
    state: "HOLDING",
  };
}

// The forces of the body for the next step, as accelerations in c.acc. `input` is
// { up, down, slide, side: -1 | 0 | 1 toward +x, run, push }, the first four and run held, push a press.
export function climberForces(c, input, set, blocks, dt) {
  const v = c.vel;
  const m = set.mass;
  const most = set.legForce / m;
  let acc = [0, 0, 0];
  c.legs = 0;
  c.side = 0;
  c.ground = 0;
  if (input.push) c.pushAsked = PUSH_WAIT;

  const height = c.pos[2] - groundUnder(blocks, c.pos);
  const stand = HIP_UP + GRAVITY / (GROUND_LEGS * GROUND_LEGS);
  const standing = height < stand;
  let out = faceDist(blocks, vectorAdd(c.pos, [0, 0, -0.5]));
  if (out > LEG_REACH) out = -1;
  c.wall = out;

  // The legs against the wall: a push off, a landing, or holding the hip off it.
  if (out >= 0 && c.onRope) {
    const lean = input.side !== 0 && !standing ? LEAN : 0;
    c.lean += clamp(lean - c.lean, -LEAN_SPEED * dt, LEAN_SPEED * dt);
    const want = set.standOff + c.lean;
    if (c.pushAsked > 0 && c.pushLeft <= 0 && v[1] < 0.1 && !standing) {
      c.pushAsked = 0;
      c.pushLeft = set.pushOff;
      c.pushDir = input.side === 0 ? [0, 1, 0] : [input.side * Math.SQRT1_2, Math.SQRT1_2, 0];
    }
    let press = 0;
    if (c.pushLeft > 0) {
      const a = Math.min(most, c.pushLeft / dt);
      c.pushLeft -= a * dt;
      if (c.pushLeft < 0.000001) c.pushLeft = 0;
      press = a * c.pushDir[1];
      const slip = clamp(a * c.pushDir[0], -set.feetGrip * press, set.feetGrip * press);
      acc = [slip, press, 0];
      c.side = slip * m;
    } else {
      if (out > want && v[1] < 0) {
        // Landing: the legs give way evenly over what is left of their reach.
        press = Math.min((v[1] * v[1]) / (2 * Math.max(out - want, 0.03)), -v[1] / dt);
      } else if (out <= want) {
        press = spring(want - out, v[1], WALL_LEGS, dt);
      }
      press = clamp(press, 0, most);
      // The feet along the wall: they walk it at the speed wanted, or follow the hip back under the rope.
      let walk = 0;
      if (!standing) {
        const speed = input.run ? set.runSide : set.walkSide;
        if (input.side === 0) walk = -v[0] * FEET_FOLLOW;
        else if (v[0] * input.side < speed) walk = clamp((input.side * speed - v[0]) / STEER_TIME, -set.wallPush, set.wallPush);
        walk = clamp(walk, -set.feetGrip * press, set.feetGrip * press);
      }
      acc = [walk, press, 0];
      c.side = walk * m;
    }
    c.legs = press * m;
  } else {
    c.pushLeft = 0;
  }
  if (c.pushAsked > 0) c.pushAsked -= dt;

  // The legs on the ground carry the body, walk it and jump.
  if (standing) {
    let press = clamp(spring(stand - height, v[2], GROUND_LEGS, dt), 0, LAND_MOST * GRAVITY);
    if (c.pushAsked > 0 && c.jumpLeft <= 0 && height < HIP_UP + 0.03 && v[2] < 0.1) {
      c.pushAsked = 0;
      c.jumpLeft = JUMP;
    }
    if (c.jumpLeft > 0) {
      const a = Math.min(most, c.jumpLeft / dt);
      c.jumpLeft -= a * dt;
      press = a + GRAVITY;
    }
    const speed = input.run ? set.runSide : 1.4;
    const wantX = input.side * speed;
    const wantY = c.onRope ? 0 : ((input.down ? 1 : 0) - (input.up ? 1 : 0)) * 1.4;
    const grip = 0.8 * press;
    acc = vectorAdd(acc, [clamp((wantX - v[0]) / STEER_TIME, -grip, grip), clamp((wantY - v[1]) / STEER_TIME, -grip, grip), press]);
    c.ground = press * m;
  } else {
    c.jumpLeft = 0;
  }

  // The air.
  c.acc = vectorAdd(acc, vectorMultiply(v, -(AIR * vectorMagnitude(v)) / m));
  return standing;
}

// How far the hip moves down the rope in the next step, m. `s` is the rope above the hip, between `least` and
// `most`; `slack` is how much of it hangs loose.
export function climberFeed(c, input, set, s, least, most, slack, standing, dt) {
  let want = 0;
  let quick = CLIMB_PULL;
  if (input.slide) {
    want = set.slide;
    quick = SLIDE_BRAKE;
  } else if (input.down) {
    want = set.climbDown;
  } else if (input.up) {
    want = -set.climbUp * (1 + set.rhythm * Math.sin(c.phase * 2 * Math.PI));
  }
  if (c.rate > set.climbDown) quick = SLIDE_BRAKE;
  // On the ground no more rope is paid out than lets the climber stand.
  if (want > 0 && standing && slack > 0.2) want = 0;
  // Come to a stop before the ends of the way, as a climber who sees them does.
  want = clamp(want, -Math.sqrt(2 * quick * Math.max(s - least, 0)), Math.sqrt(2 * quick * Math.max(most - s, 0)));
  c.rate = clamp(want, c.rate - quick * dt, c.rate + quick * dt);
  let ds = c.rate * dt;
  if (s + ds < least && ds < 0) ds = Math.min(least - s, 0);
  if (s + ds > most && ds > 0) ds = Math.max(most - s, 0);
  c.rate = ds / dt;
  if (ds < 0) c.phase = (c.phase - ds / STRIDE) % 1;
  return ds;
}

// A climber who is off the rope falls, lands and walks by the same forces.
export function climberFree(c, blocks, dt) {
  c.prev = c.pos;
  const before = c.vel;
  c.vel = vectorAdd(c.vel, vectorMultiply(vectorAdd(c.acc, [0, 0, -GRAVITY]), dt));
  let p = vectorAdd(c.pos, vectorMultiply(c.vel, dt));
  const hit = touch(blocks, p, c.pos, BODY_REACH);
  if (hit.length > 0) p = hit[0];
  c.vel = vectorMultiply(vectorDiff(p, c.pos), 1 / dt);
  c.pos = p;
  if (before[2] < -0.5 && c.ground > 0 && -before[2] > c.hit) c.hit = -before[2];
}

// A damped spring that does not ring, taken at the end of the step so no step rate makes it shake.
function spring(x, v, w, dt) {
  return (w * w * x - (2 * w + w * w * dt) * v) / (1 + 2 * w * dt + w * w * dt * dt);
}

// The climb state as the mod names it (docs/climbing.md).
export function climbState(c, input, s, least, most) {
  if (!c.onRope) return c.ground > 0 ? "STANDING" : "FALLING";
  if (c.pushLeft > 0 || (c.state === "PUSHING_OFF" && c.wall < 0)) return "PUSHING_OFF";
  if (c.ground > 0) return "STANDING";
  if (c.rate > 0.7 && input.slide) return "SLIDING";
  if (c.rate < -0.02) return "CLIMBING_UP";
  if (c.rate > 0.02) return "CLIMBING_DOWN";
  if (input.side !== 0 && c.wall >= 0) return "MOVING_SIDEWAYS";
  if (s <= least + 0.01) return "AT_TOP";
  if (s >= most - 0.01) return "AT_END";
  return "HOLDING";
}
