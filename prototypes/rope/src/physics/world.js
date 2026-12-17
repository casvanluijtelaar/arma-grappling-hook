// SPDX-License-Identifier: GPL-2.0-or-later
// What the rope and the body can touch: flat ground at z = 0 and upright blocks, each
// [x0, x1, y0, y1, z0, z1], whose climbed face is y = y1 and whose top is z = z1. The edge between the two
// is the block's lip. In the mod this is the short list of planes and lips that SPK-07 finds once per rope
// with rays; nothing here casts a ray per step.
import { clamp } from "./vec.js";

const CORNER = 0.1; // a point this near a lip's corner bends on it, m

// Where a point of radius r stands against the world: [] when it touches nothing, else
// [new position, normal]. `from` is where it was a step ago, which tells the side it came from.
export function touch(blocks, p, from, r) {
  const hit = touchBlock(blocks, p, from, r);
  if (hit.length > 0) {
    if (hit[0][2] < r) hit[0][2] = r;
    return hit;
  }
  if (p[2] < r) return [[p[0], p[1], r], [0, 0, 1]];
  return [];
}

function touchBlock(blocks, p, from, r) {
  for (let i = 0; i < blocks.length; i++) {
    const b = blocks[i];
    if (p[0] > b[0] - r && p[0] < b[1] + r && p[1] > b[2] - r && p[1] < b[3] + r && p[2] < b[5] + r && p[2] > b[4] - r) {
      const out = b[3] + r - p[1];
      const up = b[5] + r - p[2];
      const left = p[0] - (b[0] - r);
      const right = b[1] + r - p[0];
      // The face it came from, else the nearest one.
      if (from[1] >= b[3] + r - 0.001) return [[p[0], b[3] + r, p[2]], [0, 1, 0]];
      if (from[2] >= b[5] + r - 0.001) return [[p[0], p[1], b[5] + r], [0, 0, 1]];
      const least = Math.min(out, up, left, right);
      if (least === out) return [[p[0], b[3] + r, p[2]], [0, 1, 0]];
      if (least === up) return [[p[0], p[1], b[5] + r], [0, 0, 1]];
      if (least === left) return [[b[0] - r, p[1], p[2]], [-1, 0, 0]];
      return [[b[1] + r, p[1], p[2]], [1, 0, 0]];
    }
  }
  return [];
}

// Where a piece of rope from a to b cuts the corner of a lip: [] or [the way out, depth, share of b,
// the normal the corner holds the rope's ends by].
export function cutsLip(blocks, a, b, r) {
  for (let i = 0; i < blocks.length; i++) {
    const k = blocks[i];
    const cy = k[3] + r;
    const cz = k[5] + r;
    const aOver = a[1] < cy && a[2] >= cz - 0.02;
    const bOver = b[1] < cy && b[2] >= cz - 0.02;
    const aDown = a[2] < cz && a[1] >= cy - 0.02;
    const bDown = b[2] < cz && b[1] >= cy - 0.02;
    if (((aOver && bDown) || (bOver && aDown)) && Math.min(a[0], b[0]) < k[1] && Math.max(a[0], b[0]) > k[0]) {
      const uy = b[1] - a[1];
      const uz = b[2] - a[2];
      const l = Math.sqrt(uy * uy + uz * uz);
      if (l > 0.0001) {
        let ny = -uz / l;
        let nz = uy / l;
        if (ny + nz < 0) {
          ny = -ny;
          nz = -nz;
        }
        const depth = (cy - a[1]) * ny + (cz - a[2]) * nz;
        if (depth > 0) {
          const t = clamp(((cy - a[1]) * uy + (cz - a[2]) * uz) / (l * l), 0, 1);
          // Rope that bends right at the corner presses on it half way between the top and the face.
          const near = Math.min(t, 1 - t) * l < CORNER;
          return [[0, ny, nz], depth, t, near ? [0, Math.SQRT1_2, Math.SQRT1_2] : [0, ny, nz]];
        }
      }
    }
  }
  return [];
}

// The height of the top under a point, 0 for the ground.
export function groundUnder(blocks, p) {
  let z = 0;
  for (let i = 0; i < blocks.length; i++) {
    const b = blocks[i];
    if (p[0] > b[0] && p[0] < b[1] && p[1] > b[2] && p[1] < b[3] && p[2] > b[5] && b[5] > z) z = b[5];
  }
  return z;
}

// How far a point is out from the face in front of it, or -1 with no face there.
export function faceDist(blocks, p) {
  for (let i = 0; i < blocks.length; i++) {
    const b = blocks[i];
    if (p[0] > b[0] && p[0] < b[1] && p[2] > b[4] && p[2] < b[5] && p[1] >= b[3]) return p[1] - b[3];
  }
  return -1;
}
