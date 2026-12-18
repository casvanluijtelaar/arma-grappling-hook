// SPDX-License-Identifier: GPL-2.0-or-later
// The rope: a chain of points with a length between each two, any of which may be heavy (the climber's hip,
// the hook). One step moves every point by its velocity, then finds the pull in every length that brings the
// chain back to its lengths, then takes the velocity from where the points ended.
//
// The pulls are found together and not one after the other. In a chain each length touches only the next, so
// the equations are a three-wide band that one walk down the rope and one back up solve exactly. That is what
// lets an 85 kg climber hang on points of 30 g without the rope stretching: a chain relaxed one length at a
// time, as DEF-03's was, needs hundreds of passes for that.
import { num, vectorAdd, vectorDiff, vectorMultiply, vectorDotProduct, vectorMagnitude, clamp } from "./vec.js";
import { touch, cutsLip } from "./world.js";

export const GRAVITY = 9.81;
export const ROPE_RADIUS = 0.02;
const ROPE_FRICTION = 0.6;
const FASTEST = 60; // no point of the rope or body goes faster, m/s
const LATE_LEFT = 0.8; // of a length's error left after a step
const REST_WAY = 0.03; // m
const REST_TIME = 0.5; // s
const LOOP_RADIUS = 0.3; // of the loops a rope let down on the ground falls into, m
const TAUT_TIME = 0.03; // how soon a rope pulled tight is straight, s

// What one point costs in SQF commands, counted by hand from the loops below: the parts done once a step,
// and the parts done in each pass.
const WORK_STEP = 95;
const WORK_PASS = 105;

// A rope of points at `pos`, `lengths` apart (one fewer), each weighing `pointMass` kg.
export function makeRope(pos, lengths, pointMass) {
  const n = pos.length;
  const r = { pos: [], prev: [], vel: [], acc: [], winv: [], rad: [], damp: [], len: [], pull: [], late: [], pointMass, taut: 0, work: 0, restFor: 0, restPos: [], asleep: false };
  for (let i = 0; i < n; i++) {
    r.pos.push(pos[i]);
    r.prev.push(pos[i]);
    r.vel.push([0, 0, 0]);
    r.acc.push([0, 0, 0]);
    r.winv.push(1 / pointMass);
    r.rad.push(ROPE_RADIUS);
    r.damp.push(0);
  }
  for (let i = 0; i < n - 1; i++) {
    r.len.push(lengths[i]);
    r.pull.push(0);
    r.late.push(0);
  }
  return r;
}

// One step of `dt` s. `stretch` is how much a metre of the rope gives for each newton, 1/N. The first `taut`
// points after the rope's first one ride on a straight, tight length between it and the point after them,
// which then counts as one length: so tight a rope is straight to the eye, and its light points would only
// ring. `taut` is 0 for a rope that is loose all along.
//
// For the points' places x the step looks for pulls L with
//   weight * (x - where it would fly) = the pulls on it,   and   each length = its own, plus its stretch,
// by Newton's method from a good first guess: every point flies on, and every pull is last step's.
export function ropeStep(r, blocks, dt, passes, stretch, taut = 0) {
  const light = 0.5 / r.pointMass;
  // A length that goes loose carries its own weight from now on, not the climber's.
  if (taut === 0 && r.taut > 0) {
    for (let i = 0; i <= r.taut; i++) r.pull[i] = Math.min(r.pull[i], r.pointMass * GRAVITY);
  }
  r.taut = taut;
  const at = [0];
  for (let i = taut + 1; i < r.pos.length; i++) at.push(i);
  const n = at.length;
  const x = [];
  const fly = [];
  const nrm = [];
  const pressed = [];
  const w = [];
  const len = [];
  const lam = [];
  const along = [];
  const fixed = [];
  const late = [];

  // 1. Where every point flies to if nothing holds it, and the first guess, the same without the new pull of
  // gravity. A point that would fly into something lies on it.
  for (let k = 0; k < n; k++) {
    const i = at[k];
    const p = r.pos[i];
    r.prev[i] = p;
    w.push(r.winv[i]);
    nrm.push([]);
    pressed.push(0);
    if (w[k] > 0) {
      const slow = 1 / (1 + r.damp[i] * dt);
      let q = vectorAdd(p, vectorMultiply(r.vel[i], dt * slow));
      const f = vectorAdd(q, vectorMultiply(vectorAdd(r.acc[i], [0, 0, -GRAVITY]), dt * dt));
      const hit = touch(blocks, f, p, r.rad[i]);
      if (hit.length > 0) {
        nrm[k] = hit[1];
        const into = vectorDotProduct(vectorDiff(hit[0], q), hit[1]);
        if (into > 0) q = vectorAdd(q, vectorMultiply(hit[1], into));
      }
      x.push(q);
      fly.push(f);
    } else {
      x.push(p);
      fly.push(p);
    }
  }
  for (let k = 0; k < n - 1; k++) {
    const i = at[k + 1] - 1;
    let l = r.len[i];
    if (k === 0) {
      for (let j = 0; j < taut; j++) l += r.len[j];
    }
    len.push(l);
    lam.push(r.pull[i] * dt * dt);
    // What the last step left too long is taken in over a few steps: taken in at once it would turn into
    // speed, and a rope at rest would hop.
    late.push(k === 0 && taut > 0 ? 0 : r.late[i] * LATE_LEFT);
    along.push([0, 0, 0]);
    fixed.push(false);
  }

  let work = n * WORK_STEP;
  for (let pass = 0; pass < passes; pass++) {
    // 2. A length that cuts a lip's corner is lifted over it, and its light ends are then held off the corner.
    for (let k = 0; k < n - 1 && blocks.length > 0; k++) {
      const cut = cutsLip(blocks, x[k], x[k + 1], ROPE_RADIUS);
      if (cut.length > 0) {
        const t = cut[2];
        const s = w[k] * (1 - t) * (1 - t) + w[k + 1] * t * t;
        if (s > 0) {
          const push = cut[1] / s;
          x[k] = vectorAdd(x[k], vectorMultiply(cut[0], push * w[k] * (1 - t)));
          x[k + 1] = vectorAdd(x[k + 1], vectorMultiply(cut[0], push * w[k + 1] * t));
          if (w[k] > light && nrm[k].length === 0) nrm[k] = cut[3];
          if (w[k + 1] > light && nrm[k + 1].length === 0) nrm[k + 1] = cut[3];
        }
      }
    }

    // 3. Each length's direction and how far it is over its own. One well short of itself is slack.
    const over = [];
    const side = [];
    for (let k = 0; k < n - 1; k++) {
      const d = vectorDiff(x[k + 1], x[k]);
      const l = vectorMagnitude(d);
      along[k] = l > 0.00001 ? vectorMultiply(d, 1 / l) : [0, 0, -1];
      over.push(num(l - len[k] - late[k]));
      fixed[k] = over[k] < -0.02 * len[k];
      if (fixed[k]) lam[k] = 0;
      // A pull also holds its ends against going sideways, the more so the shorter it is.
      side.push(((w[k] === 0 ? 1 : 2) * lam[k]) / len[k]);
    }

    // 4. What still pushes each point, and how readily it gives: its weight and that hold together.
    const give = [];
    const u = [];
    const rest = [];
    for (let k = 0; k < n; k++) {
      if (w[k] > 0) {
        const up = k > 0 ? side[k - 1] : 0;
        const down = k < n - 1 ? side[k] : 0;
        give.push(num(1 / (1 / w[k] + up + down)));
        let f = vectorMultiply(vectorDiff(fly[k], x[k]), 1 / w[k]);
        if (k < n - 1) f = vectorAdd(f, vectorMultiply(along[k], lam[k]));
        if (k > 0) f = vectorDiff(f, vectorMultiply(along[k - 1], lam[k - 1]));
        if (nrm[k].length > 0 && vectorDotProduct(f, nrm[k]) > 0) nrm[k] = [];
        rest.push(f);
        u.push(vectorMultiply(onSurface(f, nrm[k]), give[k]));
      } else {
        give.push(0);
        rest.push([0, 0, 0]);
        u.push([0, 0, 0]);
      }
    }

    // 5. The band of equations for the change of each pull.
    const diag = [];
    const off = [];
    const rhs = [];
    for (let k = 0; k < n - 1; k++) {
      const soft = (stretch * len[k]) / (dt * dt);
      const a = onSurface(along[k], nrm[k]);
      const b = onSurface(along[k], nrm[k + 1]);
      diag.push(num(give[k] * vectorDotProduct(a, a) + give[k + 1] * vectorDotProduct(b, b) + soft + 0.0000001));
      off.push(k < n - 2 ? num(-give[k + 1] * vectorDotProduct(b, along[k + 1])) : 0);
      rhs.push(num(over[k] - soft * lam[k] + vectorDotProduct(along[k], vectorDiff(u[k + 1], u[k]))));
    }
    let dl = solveBand(diag, off, rhs, lam, fixed, n - 1);
    // A rope cannot push: a length whose pull comes out under 0 is let go, and the rest is solved once more.
    let again = false;
    for (let k = 0; k < n - 1; k++) {
      if (!fixed[k] && lam[k] + dl[k] < 0) {
        fixed[k] = true;
        again = true;
      }
    }
    if (again) {
      dl = solveBand(diag, off, rhs, lam, fixed, n - 1);
      work += 18 * n;
    }

    // 6. Take the pulls on and move the points by them. A point on a surface stays on it unless it is pulled
    // off it.
    for (let k = 0; k < n - 1; k++) {
      if (lam[k] + dl[k] < 0) dl[k] = -lam[k];
      lam[k] += dl[k];
    }
    for (let k = 0; k < n; k++) {
      if (w[k] > 0) {
        let f = rest[k];
        if (k < n - 1) f = vectorAdd(f, vectorMultiply(along[k], dl[k]));
        if (k > 0) f = vectorDiff(f, vectorMultiply(along[k - 1], dl[k - 1]));
        if (nrm[k].length > 0) {
          const c = vectorDotProduct(f, nrm[k]);
          pressed[k] = Math.max(-c * w[k], 0);
          f = onSurface(f, nrm[k]);
          if (c > 0) nrm[k] = [];
        }
        let m = vectorMultiply(f, give[k]);
        // A light point is put right by no more than its own length at once: Newton's method oversteps where
        // few points and long steps leave it a poor first guess.
        const far = vectorMagnitude(m);
        const most = len[Math.min(k, n - 2)];
        if (w[k] > light && far > most) m = vectorMultiply(m, most / far);
        x[k] = vectorAdd(x[k], m);
      }
    }
    work += n * WORK_PASS;
  }

  // What few passes leave over is taken in from the heavy end outward, so no setting stretches the rope.
  for (let k = 1; k < n; k++) {
    if (w[k] > light) {
      const d = vectorDiff(x[k], x[k - 1]);
      const l = vectorMagnitude(d);
      const most = len[k - 1] * 1.02;
      if (l > most) x[k] = vectorAdd(x[k - 1], vectorMultiply(d, most / l));
    }
  }

  // 7. Slack rope keeps some of its length: two light points much nearer than their length are eased apart,
  // and on the ground each point leans its own way, so rope let down piles up in loops and not on one spot.
  for (let k = 0; k < n - 1; k++) {
    if (w[k] > light && w[k + 1] > light) {
      let d = vectorDiff(x[k + 1], x[k]);
      const lying = nrm[k].length > 0 && nrm[k + 1].length > 0 && nrm[k][2] > 0.9;
      if (lying) d = [d[0], d[1], 0];
      const l = vectorMagnitude(d);
      const want = len[k] * (lying ? 0.95 : 0.6);
      if (l < want) {
        let e = l > 0.1 * len[k] ? vectorMultiply(d, 1 / l) : [0, 0, 0];
        if (lying && l <= 0.1 * len[k]) {
          const turn = (at[k] * len[k]) / LOOP_RADIUS;
          e = [Math.sin(turn), Math.cos(turn), 0];
        }
        const m = vectorMultiply(e, Math.min(0.15 * (want - l), 0.5 * dt));
        x[k] = vectorDiff(x[k], m);
        x[k + 1] = vectorAdd(x[k + 1], m);
      }
    }
  }

  // 8. Nothing ends inside anything, friction holds back what presses on a surface, and the velocity is the
  // way gone over the time.
  for (let k = 0; k < n; k++) {
    if (w[k] > 0) {
      const i = at[k];
      const hit = touch(blocks, x[k], r.prev[i], r.rad[i]);
      if (hit.length > 0) {
        x[k] = hit[0];
        if (nrm[k].length === 0) nrm[k] = hit[1];
      }
      let gone = vectorDiff(x[k], r.prev[i]);
      if (nrm[k].length > 0 && w[k] > light) {
        const slid = onSurface(gone, nrm[k]);
        const l = vectorMagnitude(slid);
        if (l > 0.000001 && pressed[k] > 0) {
          gone = vectorDiff(gone, vectorMultiply(slid, Math.min((ROPE_FRICTION * pressed[k]) / l, 1)));
          // Held back on its way round a lip, a point can end inside the corner.
          const back = touch(blocks, vectorAdd(r.prev[i], gone), r.prev[i], r.rad[i]);
          if (back.length > 0) gone = vectorDiff(back[0], r.prev[i]);
        }
      }
      r.pos[i] = vectorAdd(r.prev[i], gone);
      r.vel[i] = vectorMultiply(gone, 1 / dt);
      const speed = vectorMagnitude(r.vel[i]);
      if (speed > FASTEST) r.vel[i] = vectorMultiply(r.vel[i], FASTEST / speed);
    }
  }
  for (let k = 0; k < n - 1; k++) {
    const i = at[k + 1] - 1;
    r.pull[i] = lam[k] / (dt * dt);
    r.late[i] = Math.max(vectorMagnitude(vectorDiff(r.pos[at[k + 1]], r.pos[at[k]])) - len[k] * (1 + stretch * r.pull[i]), 0);
  }

  // 9. The points of a tight length are drawn onto its line, quickly but not in one step.
  if (taut > 0) {
    const a = r.pos[0];
    const d = vectorDiff(r.pos[taut + 1], a);
    let s = 0;
    for (let i = 1; i <= taut; i++) {
      s += r.len[i - 1];
      const want = vectorAdd(a, vectorMultiply(d, s / len[0]));
      const p = r.pos[i];
      let q = vectorAdd(want, vectorMultiply(vectorDiff(vectorAdd(p, vectorMultiply(r.vel[i], dt)), want), Math.exp(-dt / TAUT_TIME)));
      const hit = touch(blocks, q, p, r.rad[i]);
      if (hit.length > 0) q = hit[0];
      r.prev[i] = p;
      r.pos[i] = q;
      r.vel[i] = vectorMultiply(vectorDiff(q, p), 1 / dt);
      r.pull[i - 1] = r.pull[taut];
    }
    work += 25 * taut;
  }
  r.work = work;
}

// The part of v along a surface with the normal n; v itself where there is none.
function onSurface(v, n) {
  if (n.length === 0) return v;
  return vectorDiff(v, vectorMultiply(n, vectorDotProduct(v, n)));
}

// The change of each pull: the band of equations diag, off, rhs solved with one walk down and one back up.
// A fixed pull goes to 0 whatever the others do.
function solveBand(diag, off, rhs, lam, fixed, n) {
  const c = [];
  const x = [];
  let cBefore = 0;
  let xBefore = 0;
  for (let i = 0; i < n; i++) {
    if (fixed[i]) {
      cBefore = 0;
      xBefore = -lam[i];
    } else {
      const o = i > 0 ? off[i - 1] : 0;
      let b = rhs[i] - o * xBefore;
      const k = num(diag[i] - o * cBefore);
      cBefore = i < n - 1 ? num(off[i] / k) : 0;
      if (i < n - 1 && fixed[i + 1]) {
        b += off[i] * lam[i + 1];
        cBefore = 0;
      }
      xBefore = num(b / k);
    }
    c.push(cBefore);
    x.push(xBefore);
  }
  for (let i = n - 2; i >= 0; i--) x[i] = num(x[i] - c[i] * x[i + 1]);
  return x;
}

// The heavy point `h` moves `ds` m down the rope (up when negative): the length above it grows and the one
// below shrinks. Once one is under half a point's spacing, the point beyond it changes sides, set on the
// straight line between its new neighbours, so the rope's shape and length stay as they were. Returns the
// heavy point's place in the list.
export function ropeFeed(r, h, ds, spacing) {
  r.len[h - 1] = num(r.len[h - 1] + ds);
  r.len[h] = num(r.len[h] - ds);
  if (r.len[h - 1] < 0.5 * spacing && h > 1) {
    const below = r.len[h];
    swap(r, h - 1, h);
    r.len[h - 2] += r.len[h - 1];
    r.len[h - 1] = below - spacing;
    r.len[h] = spacing;
    r.pull[h - 2] = r.pull[h - 1];
    r.pull[h - 1] = r.pull[h];
    r.late[h - 1] = 0;
    r.late[h] = 0;
    between(r, h, h - 1, h + 1, r.len[h - 1] / below);
    return h - 1;
  }
  if (r.len[h] < 0.5 * spacing && h < r.pos.length - 2) {
    const above = r.len[h - 1];
    swap(r, h, h + 1);
    r.len[h + 1] += r.len[h];
    r.len[h - 1] = spacing;
    r.len[h] = above - spacing;
    r.pull[h + 1] = r.pull[h];
    r.pull[h] = r.pull[h - 1];
    r.late[h - 1] = 0;
    r.late[h] = 0;
    r.late[h + 1] = 0;
    between(r, h, h - 1, h + 1, spacing / above);
    return h + 1;
  }
  return h;
}

function swap(r, a, b) {
  const lists = [r.pos, r.vel, r.acc, r.winv, r.rad, r.damp];
  for (let i = 0; i < lists.length; i++) {
    const x = lists[i][a];
    lists[i][a] = lists[i][b];
    lists[i][b] = x;
  }
}

function between(r, i, a, b, t) {
  const s = clamp(t, 0, 1);
  r.pos[i] = vectorAdd(r.pos[a], vectorMultiply(vectorDiff(r.pos[b], r.pos[a]), s));
  r.vel[i] = vectorAdd(r.vel[a], vectorMultiply(vectorDiff(r.vel[b], r.vel[a]), s));
}

// Whether the rope has come to rest: no point has gone further than REST_WAY in REST_TIME. Call it once a
// step while nobody holds the rope; once it is at rest the caller can stop stepping it (ROPE-09, PERF-01).
export function ropeAtRest(r, dt) {
  r.restFor += dt;
  // Within a microsecond, so that 15 steps of 1/30 s are half a second in 64-bit and 32-bit numbers alike.
  if (r.restFor < REST_TIME - 0.000001) return r.asleep;
  r.restFor = 0;
  let still = r.restPos.length > 0;
  for (let i = 0; i < r.pos.length && still; i++) {
    if (vectorMagnitude(vectorDiff(r.pos[i], r.restPos[i])) > REST_WAY) still = false;
  }
  r.restPos = r.pos.slice();
  r.asleep = still;
  return still;
}

// Wakes a rope at rest.
export function ropeWake(r) {
  r.restFor = 0;
  r.restPos = [];
  r.asleep = false;
}

// The energy of the rope and all that hangs on it, in joules, over the ground.
export function ropeEnergy(r) {
  let e = 0;
  for (let i = 0; i < r.pos.length; i++) {
    if (r.winv[i] > 0) e += (0.5 * vectorDotProduct(r.vel[i], r.vel[i]) + GRAVITY * r.pos[i][2]) / r.winv[i];
  }
  return e;
}
