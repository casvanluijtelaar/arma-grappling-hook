// SPDX-License-Identifier: GPL-2.0-or-later
// The player's body as lines round the hip. Drawing only: it reads the player and changes nothing of them. Joints
// ease toward where they belong, so stepping on and off the rope and each step on the wall reads as a movement.
import { raycast } from "../trace/world.js";
import { pointAt } from "../climb/climb.js";

const LEG = 0.5, ARM = 0.36; // each of the two bones
const EASE = 16; // per second

const joint = (a, b, bone, bend) => {
  const dx = b.x - a.x, dy = b.y - a.y, d = Math.min(Math.hypot(dx, dy) || 1e-6, bone * 2);
  const off = Math.sqrt(Math.max(0, bone * bone - (d * d) / 4)) * bend, len = Math.hypot(dx, dy) || 1e-6;
  return { x: a.x + dx / 2 - (dy / len) * off, y: a.y + dy / 2 + (dx / len) * off };
};

// Where hip, shoulders, head, hands and feet belong, as [x, y] pairs from the hip.
function pose(world, c) {
  const f = c.facing, swing = Math.sin(c.phase * Math.PI * 2);
  if (c.state === "rope" || (c.state === "move" && c.move.to === "rope" && c.move.t > 0.6)) {
    const up = pointAt(c.part, Math.max(0, c.s - 0.65)), above = pointAt(c.part, Math.max(0, c.s - 0.2));
    // The hands are on the rope where it runs from the part above to the hip.
    const grip = (p, k) => [(p.x - c.hip.x) * k, (p.y - c.hip.y) * k + (1 - k) * 0.35];
    const upper = c.atTop ? [above.x - c.hip.x, above.y - c.hip.y] : grip(up, 0.55 + 0.12 * swing);
    const lower = c.atTop ? [above.x - c.hip.x - f * 0.04, above.y - c.hip.y - 0.05] : grip(above, 0.45 - 0.12 * swing);
    const foot = (k) => {
      const drop = c.moving === "slide" ? null : 0.4 + 0.18 * k * swing + 0.08 * k;
      const wall = drop && raycast(world, c.hip.x, c.hip.y - drop, c.hip.x + f, c.hip.y - drop);
      return wall ? [wall.x - c.hip.x - f * 0.04, -drop] : [f * 0.12 + 0.05 * k, -0.92];
    };
    const lean = c.moving === "slide" ? 0 : 0.14;
    return { chest: [-f * lean, 0.5], head: [-f * lean * 0.9, 0.7], hands: [upper, lower], feet: [foot(1), foot(-1)] };
  }
  const air = c.state !== "foot", stride = c.moving === "walk" ? 0.32 * swing : 0.07;
  const lift = (k) => (c.moving === "walk" ? Math.max(0, k * Math.cos(c.phase * Math.PI * 2)) * 0.12 : 0);
  return {
    chest: [f * 0.03, 0.5],
    head: [f * 0.05, 0.7],
    hands: air ? [[f * 0.4, 0.35], [f * 0.3, 0.55]] : [[f * (0.1 - stride * 0.7), -0.05], [f * (0.1 + stride * 0.7), -0.05]],
    feet: air ? [[f * 0.2, -0.75], [-f * 0.05, -0.9]] : [[f * stride, -1 + lift(1)], [-f * stride, -1 + lift(-1)]],
  };
}

export function makeFigure() {
  let now = null;
  return {
    reset() { now = null; },
    // The body's lines, each a list of points, and its head. dt: s since the last call.
    lines(world, c, dt) {
      const want = pose(world, c), flat = [want.chest, want.head, ...want.hands, ...want.feet].flat();
      const k = 1 - Math.exp(-dt * EASE);
      now = now ? now.map((v, i) => v + (flat[i] - v) * k) : flat;
      const p = (i) => ({ x: c.hip.x + now[i * 2], y: c.hip.y + now[i * 2 + 1] });
      const hip = { x: c.hip.x, y: c.hip.y }, chest = p(0), f = c.facing;
      const leg = (foot) => [hip, joint(hip, foot, LEG, f), foot];
      const arm = (hand) => [chest, joint(chest, hand, ARM, -f), hand];
      return { back: [arm(p(3)), leg(p(5))], front: [[hip, chest], leg(p(4)), arm(p(2))], head: p(1), settled: now.every((v, i) => Math.abs(v - flat[i]) < 1e-3) };
    },
  };
}
