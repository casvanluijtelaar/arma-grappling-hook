// SPDX-License-Identifier: GPL-2.0-or-later
// The world as closed polygons, and the one question the trace asks of it: what does a ray hit first?
// x runs along the ground, y is up, in metres.

export function makeWorld(solids) {
  const edges = [];
  for (const { points } of solids) {
    points.forEach(([ax, ay], i) => {
      const [bx, by] = points[(i + 1) % points.length];
      edges.push([ax, ay, bx, by, Math.min(ax, bx), Math.max(ax, bx), Math.min(ay, by), Math.max(ay, by)]);
    });
  }
  const bounds = solids.map(({ points }) => {
    const xs = points.map((p) => p[0]), ys = points.map((p) => p[1]);
    return [Math.min(...xs), Math.max(...xs), Math.min(...ys), Math.max(...ys)];
  });
  return { solids, edges, bounds };
}

// The first surface from a to b: { x, y, nx, ny, t }, or null. The normal faces the ray's start.
export function raycast(world, ax, ay, bx, by) {
  const dx = bx - ax, dy = by - ay;
  const x0 = Math.min(ax, bx) - 1e-9, x1 = Math.max(ax, bx) + 1e-9;
  const y0 = Math.min(ay, by) - 1e-9, y1 = Math.max(ay, by) + 1e-9;
  let best = null, bestT = Infinity;
  for (const e of world.edges) {
    if (e[5] < x0 || e[4] > x1 || e[7] < y0 || e[6] > y1) continue;
    const ex = e[2] - e[0], ey = e[3] - e[1];
    const det = dx * ey - dy * ex;
    if (Math.abs(det) < 1e-12) continue;
    const t = ((e[0] - ax) * ey - (e[1] - ay) * ex) / det;
    const u = ((e[0] - ax) * dy - (e[1] - ay) * dx) / det;
    if (t >= 0 && t <= 1 && u >= -1e-9 && u <= 1 + 1e-9 && t < bestT) { bestT = t; best = e; }
  }
  if (!best) return null;
  const ex = best[2] - best[0], ey = best[3] - best[1];
  const len = Math.hypot(ex, ey);
  let nx = -ey / len, ny = ex / len;
  if (nx * dx + ny * dy > 0) { nx = -nx; ny = -ny; }
  return { x: ax + dx * bestT, y: ay + dy * bestT, nx, ny, t: bestT };
}

export function insideSolid(world, x, y) {
  return world.solids.some(({ points }, n) => {
    const [x0, x1, y0, y1] = world.bounds[n];
    if (x < x0 || x > x1 || y < y0 || y > y1) return false;
    let inside = false;
    for (let i = 0, j = points.length - 1; i < points.length; j = i++) {
      const [ax, ay] = points[i], [bx, by] = points[j];
      if (ay > y !== by > y && x < ((bx - ax) * (y - ay)) / (by - ay) + ax) inside = !inside;
    }
    return inside;
  });
}

export function distanceToSurface(world, x, y) {
  let best = Infinity;
  for (const [ax, ay, bx, by] of world.edges) {
    const ex = bx - ax, ey = by - ay;
    const u = Math.max(0, Math.min(1, ((x - ax) * ex + (y - ay) * ey) / (ex * ex + ey * ey)));
    best = Math.min(best, Math.hypot(x - ax - ex * u, y - ay - ey * u));
  }
  return best;
}
