// SPDX-License-Identifier: GPL-2.0-or-later
// Vectors as SQF has them: an array [x, y, z], and the commands of the same names. z is up, in metres.
// SQF numbers are 32-bit floats; setSinglePrecision(true) rounds every result to one, so a test can show
// that the physics still holds with the game's numbers.

let round = (x) => x;

export function setSinglePrecision(on) {
  round = on ? Math.fround : (x) => x;
}

export const num = (x) => round(x);

export const vectorAdd = (a, b) => [round(a[0] + b[0]), round(a[1] + b[1]), round(a[2] + b[2])];
export const vectorDiff = (a, b) => [round(a[0] - b[0]), round(a[1] - b[1]), round(a[2] - b[2])];
export const vectorMultiply = (a, s) => [round(a[0] * s), round(a[1] * s), round(a[2] * s)];
export const vectorDotProduct = (a, b) => round(a[0] * b[0] + a[1] * b[1] + a[2] * b[2]);
export const vectorMagnitude = (a) => round(Math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]));

export function vectorNormalized(a) {
  const l = vectorMagnitude(a);
  return l > 0 ? vectorMultiply(a, 1 / l) : [0, 0, 0];
}

export const clamp = (x, lo, hi) => Math.min(Math.max(x, lo), hi);
