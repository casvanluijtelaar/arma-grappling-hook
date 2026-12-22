// SPDX-License-Identifier: GPL-2.0-or-later
import { test } from "node:test";
import assert from "node:assert/strict";
import { makeWorld, insideSolid } from "../src/trace/world.js";
import { flyHook } from "../src/trace/flight.js";
import { layRope, findClips, layLength } from "../src/trace/trace.js";
import { world as scene } from "../src/trace/scene.js";
import { randomThrows, bench } from "../src/trace/bench.js";

const box = (x, y, w, h) => ({ points: [[x, y], [x + w, y], [x + w, y + h], [x, y + h]] });
const ground = box(-100, -5, 200, 5);
const near = (a, b, tolerance, what) => assert.ok(Math.abs(a - b) <= tolerance, `${what}: ${a}, not ${b}`);
const arcOver = (x0, x1, top, y1 = 0.05, y0 = 1.6) => {
  // A parabola from (x0, y0) through a top height to (x1, y1), as a flight path.
  const up = Math.sqrt(top - y0), down = Math.sqrt(top - y1), peak = up / (up + down);
  return Array.from({ length: 201 }, (_, i) => {
    const t = i / 200, k = t < peak ? ((peak - t) / peak) ** 2 * (top - y0) : ((t - peak) / (1 - peak)) ** 2 * (top - y1);
    return { x: x0 + (x1 - x0) * t, y: top - k };
  });
};

test("a wall thinner than the spacing: both faces and the top, one climb on each side", () => {
  for (const width of [0.05, 0.1, 0.2]) {
    const w = makeWorld([ground, box(5.03, 0, width, 3)]);
    const r = layRope(w, arcOver(0, 10, 6), { spacing: 0.5 });
    assert.equal(r.climbs.length, 2, `${width} m thick`);
    near(Math.max(...r.rope.map((p) => p.y)), 3, 0.01, "top");
    assert.deepEqual(findClips(w, r.rope), []);
  }
});

test("without links the same wall is missed", () => {
  const w = makeWorld([ground, box(5.03, 0, 0.1, 3)]);
  const r = layRope(w, arcOver(0, 10, 6), { spacing: 0.5, link: false });
  assert.equal(r.climbs.length, 0);
  assert.ok(findClips(w, r.rope).length > 0);
});

test("a balcony: down from the roof, across the balcony, down to the ground", () => {
  const w = makeWorld([ground, box(8, 0, 6, 8), box(6.4, 4, 1.6, 0.2)]);
  const r = layRope(w, arcOver(0, 10, 11, 8.05));
  assert.equal(r.climbs.length, 2);
  const has = (x, y) => assert.ok(r.rope.some((p) => Math.hypot(p.x - x, p.y - y) < 0.03), `no corner at ${x}, ${y}: ${JSON.stringify(r.rope)}`);
  has(8, 8); has(8, 4.2); has(6.4, 4.2); has(6.4, 0);
});

test("a sill too shallow to stand on is passed in one climb", () => {
  const w = makeWorld([ground, box(8, 0, 6, 8), box(7.8, 4, 0.2, 0.1)]);
  const r = layRope(w, arcOver(0, 10, 11, 8.05));
  assert.equal(r.climbs.length, 1);
  assert.deepEqual(findClips(w, r.rope), []);
});

test("thrown to the left, it is the mirror image", () => {
  const right = layRope(makeWorld([ground, box(8, 0, 6, 8), box(6.4, 4, 1.6, 0.2)]), arcOver(0, 10, 11, 8.05));
  const left = layRope(makeWorld([ground, box(-14, 0, 6, 8), box(-8, 4, 1.6, 0.2)]), arcOver(0, -10, 11, 8.05));
  assert.equal(left.rope.length, right.rope.length);
  right.rope.forEach((p, i) => { near(left.rope[i].x, -p.x, 1e-6, "x"); near(left.rope[i].y, p.y, 1e-6, "y"); });
});

const house = [ground, box(8, 0, 20, 8)];
const thrown = (solids, vx, vy, options) => {
  const w = makeWorld(solids), r = layRope(w, flyHook(w, { x: 0, y: 1.6 }, { x: vx, y: vy }), options);
  assert.deepEqual(findClips(w, r.rope), []);
  return r;
};
// The speed up that brings a hook thrown at vx from (0, 1.6) to height y at x.
const upTo = (x, y, vx) => (y - 1.6) / (x / vx) + (9.81 * (x / vx)) / 2;

test("a hook that hits a wall within the catch height below its lip hooks on the lip", () => {
  for (const below of [0.1, 0.5, 0.9]) {
    const r = thrown(house, 8, upTo(8, 8 - below, 8));
    assert.ok(r.caught, `${below} m below`);
    near(r.rope[0].x, 8, 0.01, "lip x"); near(r.rope[0].y, 8, 0.01, "lip y");
    assert.equal(r.climbs.length, 1);
  }
});

test("a hook that hits a wall further below its lip falls to the foot of it", () => {
  const r = thrown(house, 8, upTo(8, 6, 8));
  assert.ok(!r.caught);
  assert.equal(r.climbs.length, 0);
  near(r.rope[0].y, 0, 0.01, "on the ground");
});

test("a hook that lands within the catch depth of the lip is dragged to it, and one further in lies where it stops", () => {
  const close = thrown(house, 8, upTo(10, 8, 8));
  assert.ok(close.caught);
  near(close.rope[0].x, 8, 0.02, "lip");
  const deep = thrown(house, 8, upTo(14, 8, 8));
  assert.ok(!deep.caught);
  assert.ok(deep.rope[0].x > 13);
  assert.equal(deep.climbs.length, 1);
});

test("a hook that lands behind a parapet hooks over it, from up to twice the depth", () => {
  const r = thrown([...house, box(8, 8, 0.3, 0.8)], 8, upTo(13, 8, 8));
  assert.ok(r.caught);
  near(r.rope[0].x, 8, 0.02, "outer edge"); near(r.rope[0].y, 8.8, 0.02, "top of the parapet");
});

test("a hook that hits a balcony's railing hooks on it; a low step is no edge", () => {
  const rail = thrown([...house, box(6.4, 4, 1.6, 0.2), box(6.4, 4.2, 0.08, 1)], 8, upTo(6.4, 4.8, 8));
  assert.ok(rail.caught);
  near(rail.rope[0].y, 5.2, 0.02, "top of the railing");
  assert.ok(!thrown([ground, box(8, 0, 20, 1)], 8, upTo(8, 0.5, 8)).caught);
});

test("a short rope hangs in the air, and one that cannot get up falls back", () => {
  const over = [{ s: 10, h: 0 }, { s: 5, h: 0 }, { s: 5, h: 4 }, { s: 5 - 0.2, h: 4 }, { s: 4.8, h: 0 }, { s: 0, h: 0 }];
  const hangs = layLength(over, 11);
  near(hangs.laid.at(-1).h, 2.2, 1e-9, "end of the hanging rope");
  assert.equal(hangs.spare, 0);
  const falls = layLength(over, 7);
  assert.equal(falls.laid.at(-1).h, 0);
  near(falls.spare, 2, 1e-9, "spare");
});

test("a hook comes to rest outside everything, wherever it is thrown", () => {
  for (const path of randomThrows(scene, 300, 7)) {
    const end = path.at(-1);
    assert.ok(path.length < 3600, `still moving at ${JSON.stringify(end)}`);
    for (const p of path) assert.ok(!insideSolid(scene, p.x, p.y), `inside at ${JSON.stringify(p)}`);
  }
});

test("a hook straight up comes down as a rope with no climb", () => {
  const w = makeWorld([ground]);
  const r = layRope(w, flyHook(w, { x: 0, y: 1.6 }, { x: 0, y: 10 }));
  assert.equal(r.climbs.length, 0);
  assert.equal(findClips(w, r.rope).length, 0);
});

test("over the scene, links and refining keep the rope out of what sampling alone runs through", () => {
  const flights = randomThrows(scene, 300);
  const full = bench(scene, flights, { spacing: 0.25 });
  const bare = bench(scene, flights, { spacing: 0.25, link: false, refine: false });
  assert.ok(full.through < bare.through, `${full.through} against ${bare.through}`);
  // What is left is thin things overhead, which pass between two rays.
  assert.ok(full.through <= 6, `${full.through} of 300 run through something`);
});
