// SPDX-License-Identifier: GPL-2.0-or-later
// The physics without a screen, against what is known from physics.  node --test
import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { SETTINGS, defaults, readSettings } from "../src/physics/settings.js";
import { vectorDiff, vectorMagnitude, setSinglePrecision } from "../src/physics/vec.js";
import { ropeEnergy, ROPE_RADIUS } from "../src/physics/rope.js";
import { makeClimb, climbStep, climbSwitch, NO_INPUT, TOP_LEAST } from "../src/physics/climbscene.js";
import { makeThrow, throwStep } from "../src/physics/throwscene.js";

const G = 9.81;
const gap = (a, b) => vectorMagnitude(vectorDiff(a, b));

// A climber in the open air, `above` m of rope above the hip, held `angle` radians to the side and let go.
function pendulum(above, angle, over = {}) {
  const set = readSettings({ damping: 0, wallHeight: 28, ropeLength: above + 2, ...over });
  const sc = makeClimb(set, { above, wall: false, settle: false });
  const r = sc.rope;
  for (let i = 1; i < r.pos.length; i++) {
    const d = Math.min(sc.top[2] - r.pos[i][2], above);
    const under = sc.top[2] - r.pos[i][2] - d;
    r.pos[i] = [d * Math.sin(angle), r.pos[i][1], sc.top[2] - d * Math.cos(angle) - under];
  }
  sc.climber.pos = r.pos[sc.hip];
  return sc;
}

// Runs [seconds, input] parts; push, letGo and grab are pressed once, at the start of their part.
function run(sc, parts, each = () => {}) {
  const dt = 1 / sc.set.stepRate;
  for (const [seconds, input] of parts) {
    for (let k = 0; k < Math.round(seconds / dt); k++) {
      const once = k === 0 ? {} : { push: false, letGo: false, grab: false };
      climbStep(sc, { ...NO_INPUT, ...input, ...once }, dt);
      each(sc);
    }
  }
  return sc;
}

// The longest any length of the rope is over its own, as a part of it.
function stretched(r, taut = 0) {
  let worst = 0;
  for (let i = taut; i < r.len.length; i++) worst = Math.max(worst, gap(r.pos[i], r.pos[i + 1]) - r.len[i]);
  return worst;
}

const busy = [
  [0.4, {}],
  [1.6, { push: true }],
  [1, { slide: true }],
  [1.2, { push: true, side: 1 }],
  [2, { up: true, side: -1, run: true }],
  [1.5, { push: true, down: true }],
  [1.5, { side: 1 }],
  [1.5, { letGo: true }],
  [1.5, { up: true }],
  [1, { grab: true }],
  [1, { up: true }],
];

test("a small swing takes 2 pi sqrt(L / g), at every length", () => {
  for (const above of [3, 6, 10, 20]) {
    const sc = pendulum(above, 0.08);
    const crossings = [];
    let before = sc.climber.pos[0];
    run(sc, [[30, {}]], () => {
      const x = sc.climber.pos[0];
      if (before > 0 && x <= 0) crossings.push(sc.time - (1 / sc.set.stepRate) * (x / (x - before)));
      before = x;
    });
    const period = (crossings.at(-1) - crossings[0]) / (crossings.length - 1);
    const want = 2 * Math.PI * Math.sqrt(above / G);
    assert.ok(Math.abs(period / want - 1) < 0.01, `${above} m: ${period.toFixed(3)} s, not ${want.toFixed(3)} s`);
  }
});

test("a rope hanging still carries the weight on it", () => {
  for (const mass of [60, 85, 130]) {
    const sc = run(makeClimb(readSettings({ mass, wallHeight: 28, ropeLength: 20 }), { above: 10, wall: false }), [[8, {}]]);
    const r = sc.rope;
    const below = 10 * 0.074 * G;
    assert.ok(Math.abs(r.pull[sc.hip - 1] - r.pull[sc.hip] - mass * G) < 0.005 * mass * G, `${mass} kg: ${r.pull[sc.hip - 1]} N`);
    assert.ok(Math.abs(r.pull[sc.hip] - below) < 0.08 * below, `the rope below: ${r.pull[sc.hip]} N, not ${below} N`);
  }
});

test("against the wall the legs carry what the slanting rope pulls in", () => {
  const sc = run(makeClimb(defaults()), [[2, {}]]);
  const c = sc.climber;
  const slant = Math.atan2(c.pos[1] - sc.top[1], sc.top[2] - c.pos[2]);
  const want = (85 * G + sc.rope.pull[sc.hip]) * Math.tan(slant);
  assert.ok(Math.abs(c.legs - want) < 0.03 * want, `${c.legs} N, not ${want} N`);
});

test("a climber who lets go falls freely", () => {
  const sc = makeClimb(readSettings({ wallHeight: 28, ropeLength: 30 }), { above: 4 });
  const from = sc.climber.pos[2];
  run(sc, [[1, { letGo: true }]]);
  const fallen = from - sc.climber.pos[2];
  // g t² / 2 and half a step more, less the air's 0.5 % at these speeds.
  assert.ok(Math.abs(fallen - 0.5 * G * 1 * 1.02) < 0.06, `${fallen} m in 1 s`);
  assert.ok(Math.abs(-sc.climber.vel[2] - G) < 0.2);
});

test("a swing of a minute gains no energy", () => {
  for (const stepRate of [20, 50, 120]) {
    const sc = pendulum(8, 0.9, { stepRate, ropeDamping: 0 });
    const start = ropeEnergy(sc.rope);
    let most = start;
    run(sc, [[60, {}]], () => {
      most = Math.max(most, ropeEnergy(sc.rope));
    });
    // Of the swing's own energy, m g L (1 - cos), no more than 1 % may come from nowhere, at the first pull.
    const swing = 85 * G * 8 * (1 - Math.cos(0.9));
    assert.ok(most - start < 0.01 * swing, `${stepRate} Hz gained ${most - start} J of ${swing} J`);
  }
});

test("the climber's weight stretches the rope no more than its setting", () => {
  for (const ropeStretch of [0, 0.5, 2]) {
    for (const mass of [60, 130]) {
      const sc = run(makeClimb(readSettings({ mass, ropeStretch, wallHeight: 28, ropeLength: 30 }), { above: 20 }), [[1, {}], [3, { push: true }], [4, {}]]);
      const stretch = gap(sc.climber.pos, sc.top) / 20 - 1;
      const want = ((ropeStretch / 100) * mass) / 85;
      assert.ok(stretch < want + 0.002, `${mass} kg at ${ropeStretch} %: ${(stretch * 100).toFixed(2)} %`);
    }
  }
});

test("a climber at rest does not shake", () => {
  for (const [pointsPerMetre, stepRate] of [[0.5, 20], [1.5, 30], [2, 50], [4, 20], [4, 120]]) {
    const sc = run(makeClimb(readSettings({ pointsPerMetre, stepRate })), [[2, {}]]);
    const at = sc.climber.pos;
    let worst = 0;
    run(sc, [[3, {}]], () => {
      worst = Math.max(worst, gap(sc.climber.pos, at));
    });
    assert.ok(worst < 0.002, `${pointsPerMetre}/m at ${stepRate} Hz: ${worst} m`);
  }
});

test("the keys move the climber at their speeds", () => {
  const up = run(makeClimb(readSettings({ rhythm: 0 })), [[1, { up: true }]]);
  const from = up.climber.pos[2];
  run(up, [[2, { up: true }]]);
  assert.ok(Math.abs((up.climber.pos[2] - from) / 2 - 0.6) < 0.03);

  const slide = run(makeClimb(readSettings({ wallHeight: 28, ropeLength: 30 }), { above: 5 }), [[1.5, { slide: true }]]);
  assert.ok(Math.abs(-slide.climber.vel[2] - 3) < 0.15);

  const top = run(makeClimb(defaults()), [[15, { up: true }]]);
  assert.ok(Math.abs(top.above - TOP_LEAST) < 0.01);
  assert.equal(top.climber.state, "AT_TOP");
});

test("a push off goes out and comes back to rest on the wall without a bounce", () => {
  const sc = makeClimb(readSettings({ wallHeight: 20, ropeLength: 22 }), { above: 10 });
  let out = 0;
  let back = 0;
  let bounce = 0;
  run(sc, [[0.2, {}], [6, { push: true }]], () => {
    const y = sc.climber.pos[1] - ROPE_RADIUS;
    out = Math.max(out, y);
    if (out > 1.5 && y < 0.8 && back === 0) back = sc.time;
    if (back > 0) bounce = Math.max(bounce, y);
  });
  // The mod's push off goes about 2 m further out and is back in about 3.5 s (section 1 of the requirements).
  assert.ok(out > 2 && out < 3.2, `${out} m out`);
  assert.ok(back > 2.5 && back < 4.2, `back after ${back} s`);
  assert.ok(bounce < 0.9, `back out to ${bounce} m`);
});

test("the feet hold a walk along the wall by their grip, and by the mod's push with no limit on it", () => {
  const angle = (feetGrip) => {
    const sc = run(makeClimb(readSettings({ feetGrip, wallHeight: 14, ropeLength: 15 }), { above: 10 }), [[25, { side: 1 }]]);
    return (Math.atan2(sc.climber.pos[0], sc.top[2] - sc.climber.pos[2]) * 180) / Math.PI;
  };
  const real = angle(0.9);
  assert.ok(real > 2 && real < 8, `${real} degrees`);
  const free = angle(8);
  assert.ok(free > 24 && free < 33, `${free} degrees`);
});

test("rope and body never pass into the wall or the ground, at every end of the sliders", () => {
  const ends = [];
  for (const [key, , , min, max, , , group] of SETTINGS) if (group !== "Throw") ends.push({ [key]: min }, { [key]: max });
  for (const pointsPerMetre of [0.5, 4]) for (const stepRate of [20, 120]) for (const passes of [2, 6]) {
    for (const [ropeLength, wallHeight] of [[5, 5], [40, 28], [40, 5]]) ends.push({ pointsPerMetre, stepRate, passes, ropeLength, wallHeight, mass: 130 });
  }
  for (const over of ends) {
    const sc = makeClimb(readSettings(over));
    let worst = 0;
    run(sc, busy, () => {
      for (const p of sc.rope.pos) {
        assert.ok(p[2] > ROPE_RADIUS - 0.001, `${JSON.stringify(over)} at ${sc.time}: rope at ${p}`);
        assert.ok(Math.abs(p[0]) > 9 || p[1] > ROPE_RADIUS - 0.001, `${JSON.stringify(over)} at ${sc.time}: rope at ${p}`);
      }
      const b = sc.climber.pos;
      assert.ok(b[1] > 0.29 && b[2] > 0.29, `${JSON.stringify(over)} at ${sc.time}: body at ${b}`);
      worst = Math.max(worst, stretched(sc.rope));
    });
    assert.ok(worst < 0.25, `${JSON.stringify(over)}: a length ${worst} m too long`);
  }
});

test("the same keys give the same run", () => {
  const a = run(makeClimb(defaults()), busy);
  const b = run(makeClimb(defaults()), busy);
  assert.deepEqual(a.rope.pos, b.rope.pos);
  assert.deepEqual(a.climber.pos, b.climber.pos);
});

test("it holds in the 32-bit numbers SQF has", () => {
  const plan = busy.slice(0, 7);
  const exact = run(makeClimb(defaults()), plan);
  setSinglePrecision(true);
  try {
    const game = run(makeClimb(defaults()), plan);
    assert.ok(gap(game.climber.pos, exact.climber.pos) < 0.05, `${gap(game.climber.pos, exact.climber.pos)} m apart`);
  } finally {
    setSinglePrecision(false);
  }
});

test("a rope nobody is on comes to rest and then costs nothing", () => {
  const sc = run(makeClimb(defaults()), [[0.5, {}], [0.5, { push: true }], [8, { letGo: true }]]);
  assert.equal(sc.rope.asleep, true);
  assert.equal(sc.rope.work, 0);
});

test("a thrown hook trails its rope, lands and lies still, on the ground and over a roof's edge", () => {
  for (const target of ["ground", "roof"]) {
    for (const [pointsPerMetre, stepRate] of [[1, 20], [1.5, 30], [1, 50], [2, 50], [4, 120]]) {
      const sc = makeThrow(readSettings({ pointsPerMetre, stepRate, throwSpeed: 23 }), target);
      let worst = 0;
      while (sc.time < 14 && !sc.rope.asleep) {
        throwStep(sc, 1 / stepRate);
        if (sc.time > 0.5) worst = Math.max(worst, stretched(sc.rope));
        for (const p of sc.rope.pos) {
          const inside = Math.abs(p[0]) < 9 && p[1] > -8 && p[1] < 0.019 && p[2] < sc.set.roofHeight + 0.019;
          assert.ok(p[2] > 0.019 && !inside, `${target} at ${sc.time}: rope at ${p}`);
        }
      }
      const name = `${target}, ${pointsPerMetre}/m at ${stepRate} Hz`;
      assert.ok(sc.rope.asleep, `${name}: still moving after 14 s`);
      assert.ok(worst < 0.35, `${name}: a length ${worst} m too long`);
      const hook = sc.rope.pos[0];
      if (target === "roof") assert.ok(hook[2] > sc.set.roofHeight && hook[1] < 0, `${name}: the hook ended at ${hook}`);
      else assert.ok(hook[1] > 8 && hook[2] < 0.1, `${name}: the hook ended at ${hook}`);
    }
  }
});

test("the mod's own swing runs beside it with the mod's numbers", () => {
  const sc = makeClimb(readSettings({ wallHeight: 20, ropeLength: 22 }), { above: 10 });
  climbSwitch(sc);
  let out = 0;
  let back = 0;
  run(sc, [[2, {}], [5, { push: true }]], () => {
    const y = sc.climber.pos[1] - 0.71;
    out = Math.max(out, y);
    if (out > 1.5 && y < 0.01 && back === 0) back = sc.time - 2;
  });
  assert.ok(Math.abs(out - 2) < 0.3, `${out} m out`);
  assert.ok(Math.abs(back - 3.5) < 0.5, `back after ${back} s`);
});

test("settings read from a file are brought into range, and what is no setting is left out", () => {
  const s = readSettings({ mass: 500, ropeLength: "long", passes: 3, other: 1 });
  assert.equal(s.mass, 130);
  assert.equal(s.ropeLength, 15);
  assert.equal(s.passes, 3);
  assert.equal("other" in s, false);
  assert.deepEqual(readSettings(null), defaults());
});

test("the prototype opens with the settings the user passed SPK-09 at", () => {
  const saved = JSON.parse(readFileSync(new URL("../rope-settings.json", import.meta.url), "utf8"));
  assert.deepEqual(saved, defaults());
});
