// SPDX-License-Identifier: GPL-2.0-or-later
// Many throws over the scene, the same ones each time, to compare ways of tracing.
import { flyHook } from "./flight.js";
import { insideSolid } from "./world.js";
import { layRope, findClips } from "./trace.js";
import { WIDTH } from "./scene.js";

function randomFrom(seed) {
  return () => {
    seed = (seed + 0x6d2b79f5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

// Throws from a standing height at 12 to 24 m/s, 25 to 75 degrees up, either way.
export function randomThrows(world, count, seed = 1) {
  const random = randomFrom(seed), flights = [];
  while (flights.length < count) {
    const from = { x: random() * WIDTH, y: 1.6 };
    const speed = 12 + random() * 12, angle = ((25 + random() * 50) * Math.PI) / 180, way = random() < 0.5 ? -1 : 1;
    if (insideSolid(world, from.x, from.y)) continue;
    flights.push(flyHook(world, from, { x: Math.cos(angle) * speed * way, y: Math.sin(angle) * speed }));
  }
  return flights;
}

export function bench(world, flights, options) {
  const counts = [];
  let through = 0, corners = 0, time = 0;
  for (const path of flights) {
    const before = performance.now();
    const result = layRope(world, path, options);
    time += performance.now() - before;
    counts.push(result.rays.length);
    corners += result.rope.length;
    if (findClips(world, result.rope).length) through++;
  }
  counts.sort((a, b) => a - b);
  return {
    mean: counts.reduce((a, b) => a + b, 0) / counts.length,
    p95: counts[Math.floor(counts.length * 0.95)],
    max: counts[counts.length - 1],
    through,
    corners: corners / flights.length,
    browserMs: time / flights.length,
  };
}
