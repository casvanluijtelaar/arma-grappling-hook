// SPDX-License-Identifier: GPL-2.0-or-later
import { test } from "node:test";
import assert from "node:assert/strict";
import { makeWorld, insideSolid } from "../src/trace/world.js";
import { flyHook } from "../src/trace/flight.js";
import { layRope } from "../src/trace/trace.js";
import { world as scene } from "../src/trace/scene.js";
import { randomThrows } from "../src/trace/bench.js";
import { CLIMB_DEFAULTS, HIP, partsOf, makePlayer, wayOn, getOn, climbOver, letGo, stepPlayer, heldRope } from "../src/climb/climb.js";

const DT = 1 / 60;
const box = (x, y, w, h) => ({ points: [[x, y], [x + w, y], [x + w, y + h], [x, y + h]] });
const ground = box(-100, -5, 200, 5);
const near = (a, b, tolerance, what) => assert.ok(Math.abs(a - b) <= tolerance, `${what}: ${a}, not ${b}`);
const upTo = (x, y, vx) => (y - 1.6) / (x / vx) + (9.81 * (x / vx)) / 2;

// A rope thrown from (0, 1.6) toward (x, y), and a player at the thrower's feet.
function setUp(solids, x, y, options, speed = 8) {
  const world = makeWorld(solids), vx = speed * Math.sign(x);
  const laid = layRope(world, flyHook(world, { x: 0, y: 1.6 }, { x: vx, y: upTo(x, y, vx) }), options);
  return { world, laid, parts: partsOf(world, laid), c: makePlayer(0, 0) };
}
// Holds keys until `until` is so, and gives the seconds it took.
function hold(g, input, until, most = 120) {
  for (let t = 0; t < most; t += DT) {
    if (until(g.c)) return t;
    stepPlayer(g.world, g.c, input, CLIMB_DEFAULTS, DT);
    assert.ok(!insideSolid(g.world, g.c.hip.x, g.c.hip.y), `hip inside something at ${JSON.stringify(g.c.hip)}`);
  }
  assert.fail(`still waiting after ${most} s: ${JSON.stringify({ ...g.c, part: undefined })}`);
}
const onFoot = (c) => c.state === "foot", onRope = (c) => c.state === "rope", atTop = (c) => c.atTop;
const walkToRope = (g, key = "right") => {
  hold(g, { [key]: true }, () => wayOn(g.world, g.parts, g.c));
  assert.ok(getOn(g.world, g.parts, g.c));
  hold(g, {}, onRope);
};

for (const side of [1, -1]) {
  const at = (x, y, w, h) => box(side > 0 ? x : -x - w, y, w, h);
  const [ahead, back] = side > 0 ? ["right", "left"] : ["left", "right"];
  const name = side > 0 ? "" : ", thrown to the left";

  test(`up a wall, over the edge at the top, and down again off the bottom${name}`, () => {
    const g = setUp([ground, at(8, 0, 20, 8)], side * 8, 7.6);
    walkToRope(g, ahead);
    const took = hold(g, { up: true }, atTop);
    near(took, (8 - 0.2 - 1) / CLIMB_DEFAULTS.climbUp, 0.5, "seconds up");
    assert.ok(climbOver(g.world, g.c));
    hold(g, {}, onFoot);
    near(g.c.y, 8, 0.01, "on the roof");
    assert.ok(g.c.x * side > 8);

    g.c.facing = -side;
    assert.equal(wayOn(g.world, g.parts, g.c).from, "top");
    getOn(g.world, g.parts, g.c);
    hold(g, {}, onRope);
    assert.ok(g.c.atTop);
    hold(g, { down: true }, onFoot);
    near(g.c.y, 0, 0.01, "on the ground");
    assert.ok(g.c.x * side < 8);
    hold(g, { [back]: true }, (c) => c.x * side < 2, 10);
  });

  test(`a balcony ends the climb: over its edge, on again, up to the roof, and down onto it${name}`, () => {
    const g = setUp([ground, at(8, 0, 20, 8), at(6.4, 4, 1.6, 0.2)], side * 8, 7.6);
    assert.equal(g.parts.length, 2);
    walkToRope(g, ahead);
    hold(g, { up: true }, atTop);
    near(g.c.hip.y, 4, 0.05, "hip just below the balcony's edge");
    assert.ok(climbOver(g.world, g.c));
    hold(g, {}, onFoot);
    near(g.c.y, 4.2, 0.01, "on the balcony");

    assert.equal(wayOn(g.world, g.parts, g.c).from, "foot"); // they face the wall, so up it is
    getOn(g.world, g.parts, g.c);
    hold(g, {}, onRope);
    hold(g, { up: true }, atTop);
    climbOver(g.world, g.c);
    hold(g, {}, onFoot);
    near(g.c.y, 8, 0.01, "on the roof");

    g.c.facing = -side;
    getOn(g.world, g.parts, g.c);
    hold(g, {}, onRope);
    hold(g, { slide: true }, onFoot);
    near(g.c.y, 4.2, 0.01, "slid down onto the balcony");
    g.c.facing = -side;
    assert.equal(wayOn(g.world, g.parts, g.c).from, "top"); // turned round, the way down
  });
}

test("a wall is climbed on both sides: up, onto it, and down the far side", () => {
  const g = setUp([ground, box(8, 0, 0.6, 3)], 14, 0.1, {}, 6);
  assert.equal(g.parts.length, 2);
  walkToRope(g);
  hold(g, { up: true }, atTop);
  assert.ok(climbOver(g.world, g.c));
  hold(g, {}, onFoot);
  near(g.c.y, 3, 0.01, "on the wall");
  assert.ok(getOn(g.world, g.parts, g.c));
  hold(g, {}, onRope);
  hold(g, { down: true }, onFoot);
  near(g.c.y, 0, 0.01, "on the ground");
  assert.ok(g.c.x > 8.6);
});

for (const thick of [0.05, 0.1, 0.2]) test(`climbing over a wall ${thick} m thick stands the player on it until they choose where to go`, () => {
  const g = setUp([ground, box(8, 0, thick, 3)], 14, 0.1, {}, 6);
  assert.equal(g.parts.length, 2);
  walkToRope(g);
  hold(g, { up: true }, atTop);
  assert.ok(climbOver(g.world, g.c));
  assert.ok(hold(g, {}, onFoot) < 0.5, "the controls are back at once");
  for (let i = 0; i < 120; i++) stepPlayer(g.world, g.c, {}, CLIMB_DEFAULTS, DT);
  assert.equal(g.c.state, "foot");
  near(g.c.y, 3, 0.01, "still on the wall");
  assert.equal(wayOn(g.world, g.parts, g.c).part.out, 1, "facing on, the far side");
  g.c.facing = -1;
  assert.equal(wayOn(g.world, g.parts, g.c).part.out, -1, "turned round, the side they came from");
  g.c.facing = 1;
  getOn(g.world, g.parts, g.c);
  hold(g, {}, onRope);
  hold(g, { down: true }, onFoot);
  near(g.c.y, 0, 0.01, "on the ground");
  assert.ok(g.c.x > 8 + thick);
});

test("a sill is climbed past without stopping", () => {
  const g = setUp([ground, box(8, 0, 20, 8), box(7.8, 4, 0.2, 0.1)], 8, 7.6);
  assert.equal(g.parts.length, 1);
  walkToRope(g);
  hold(g, { up: true }, atTop, 14);
  hold(g, { down: true }, onFoot, 16);
});

test("climbing over a parapet stands on it, a step on is the roof, and the edge is reached from there", () => {
  const g = setUp([ground, box(8, 0, 20, 8), box(8, 8, 0.3, 0.8)], 8, 8.4);
  walkToRope(g);
  hold(g, { up: true }, atTop);
  assert.ok(climbOver(g.world, g.c));
  hold(g, {}, onFoot);
  near(g.c.y, 8.8, 0.01, "on the parapet");
  hold(g, { right: true }, (c) => c.y < 8.01 && c.state === "foot", 2);
  assert.equal(wayOn(g.world, g.parts, g.c).from, "top");
});

test("no room above the edge refuses the climb over and keeps the climber on", () => {
  const g = setUp([ground, box(8, 0, 20, 8), box(8.2, 8, 20, 3)], 8, 7.6);
  assert.ok(g.parts.length);
  walkToRope(g);
  hold(g, { up: true }, atTop);
  assert.ok(!climbOver(g.world, g.c));
  assert.equal(g.c.state, "rope");
  assert.match(g.c.blocked, /No room/);
});

test("a rope that ends in the air: the climber stops at its end, and drops when they let go", () => {
  const g = setUp([ground, box(8, 0, 20, 8)], 8, 7.6, { ropeLength: 5 });
  assert.ok(g.parts[0].hangs);
  hold(g, { right: true }, (c) => c.x > 7.2);
  assert.equal(wayOn(g.world, g.parts, g.c), null, "out of reach from the ground");
  Object.assign(g.c, { x: 8.4, y: 8, facing: -1 });
  getOn(g.world, g.parts, g.c);
  hold(g, {}, onRope);
  hold(g, { down: true }, (c) => c.atEnd);
  near(g.c.hip.y, 3, 0.05, "the rope's end");
  letGo(g.c);
  hold(g, {}, onFoot, 3);
  near(g.c.y, 0, 0.01, "on the ground");
});

test("the rope is not reached through a wall", () => {
  const g = setUp([ground, box(8, 0, 20, 8), box(6.5, 0, 0.1, 3)], 8, 7.6);
  Object.assign(g.c, { x: 6.1, y: 0 });
  const way = wayOn(g.world, g.parts, g.c);
  assert.ok(!way || way.part.points[0].x < 7, "only the near side of the thin wall");
});

test("the held rope runs from the edge to the hip and down to its foot", () => {
  const g = setUp([ground, box(8, 0, 20, 8)], 8, 7.6);
  walkToRope(g);
  hold(g, { up: true }, (c) => c.hip.y > 4);
  const rope = heldRope(g.c);
  assert.deepEqual(rope[0], g.parts[0].points[0]);
  assert.ok(rope.includes(g.c.hip));
  near(rope.at(-1).y, 0, 0.01, "foot");
});

test("on the ropes of 300 random throws every part is climbed to its edge and down off its foot", () => {
  const seen = { parts: 0, stuckUp: [], stuckDown: [], inside: [] };
  randomThrows(scene, 300).forEach((path, n) => {
    const laid = layRope(scene, path);
    partsOf(scene, laid).forEach((part, k) => {
      const which = `throw ${n}, part ${k}, edge ${part.points[0].x.toFixed(1)},${part.points[0].y.toFixed(1)}`;
      seen.parts++;
      const run = (s, input, done) => {
        const c = Object.assign(makePlayer(0, 0), { state: "rope", part, s });
        for (let t = 0; t < 60; t += DT) {
          if (done(c)) return null;
          stepPlayer(scene, c, input, CLIMB_DEFAULTS, DT);
          if (insideSolid(scene, c.hip.x, c.hip.y)) { seen.inside.push(`${which} at ${c.hip.x.toFixed(2)},${c.hip.y.toFixed(2)}`); return null; }
        }
        return `${which}: ${c.blocked} hip ${c.hip.x.toFixed(2)},${c.hip.y.toFixed(2)}`;
      };
      const up = run(Math.max(0.2, part.length - HIP - 0.1), { up: true }, (c) => c.atTop);
      const c = Object.assign(makePlayer(0, 0), { state: "rope", part, s: 0.2, atTop: true });
      if (climbOver(scene, c)) {
        for (let i = 0; i < 60; i++) stepPlayer(scene, c, {}, CLIMB_DEFAULTS, DT);
        if (c.state !== "foot" || c.y < part.points[0].y - 0.1) seen.stuckUp.push(`${which}: not left on top, ${c.state} at ${c.x.toFixed(2)},${c.y.toFixed(2)}`);
      }
      const down = run(0.2, { down: true }, (c) => c.state === "foot" || c.atEnd);
      if (up) seen.stuckUp.push(up);
      if (down) seen.stuckDown.push(down);
    });
  });
  assert.ok(seen.parts > 150, `${seen.parts} parts`);
  assert.deepEqual({ up: seen.stuckUp, down: seen.stuckDown, inside: seen.inside }, { up: [], down: [], inside: [] });
});
