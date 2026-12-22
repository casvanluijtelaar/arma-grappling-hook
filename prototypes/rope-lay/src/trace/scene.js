// SPDX-License-Identifier: GPL-2.0-or-later
// What stands in the scene, left to right. A kind is only its colour.
import { makeWorld } from "./world.js";

const box = (kind, x, y, w, h) => ({ kind, points: [[x, y], [x + w, y], [x + w, y + h], [x, y + h]] });
const shape = (kind, ...points) => ({ kind, points });

export const WIDTH = 130;
export const solids = [
  // The ground, with a ditch and a mound.
  shape("ground", [-200, -30], [330, -30], [330, 0], [68, 0], [66, -0.6], [64.6, -0.6], [63, 0], [-200, 0]),

  // Walls, from thick to thinner than any spacing of the rays.
  box("wall", 8, 0, 0.6, 3),
  box("wall", 12, 0, 0.2, 2.5),
  box("wall", 15, 0, 0.05, 2.5),

  // A house of two floors with a balcony on each side and sills too shallow to stand on.
  box("building", 23, 0, 9, 8),
  box("building", 21.2, 3.6, 1.8, 0.2),
  box("building", 21.2, 3.8, 0.08, 1),
  box("building", 32, 3.6, 1.5, 0.2),
  box("building", 22.8, 1.4, 0.2, 0.1),
  box("building", 22.8, 6, 0.2, 0.1),

  // Thin things overhead: a pipe and a cable between the house and the flats.
  box("thin", 36, 5, 0.12, 0.12),
  box("thin", 38, 4, 0.3, 0.3),

  // Flats with a parapet, balconies one over the other and a lower annex.
  shape("building", [42, 0], [52, 0], [52, 14.8], [51.7, 14.8], [51.7, 14], [42.3, 14], [42.3, 14.8], [42, 14.8]),
  box("building", 40.4, 4, 1.6, 0.2),
  box("building", 40.8, 8, 1.2, 0.2),
  box("building", 40.4, 11, 1.6, 0.2),
  box("building", 52, 0, 5, 5),

  // A house with a pitched roof and eaves.
  shape("building", [70, 0], [77, 0], [77, 3.4], [77.6, 3.4], [73.5, 6.6], [69.4, 3.4], [70, 3.4]),

  // A guard tower: a platform on legs, open underneath, with a roof.
  box("building", 82, 0, 0.25, 6),
  box("building", 85.75, 0, 0.25, 6),
  box("building", 81.5, 6, 5, 0.2),
  box("building", 81.5, 6.2, 0.1, 1),
  box("building", 86.4, 6.2, 0.1, 1),
  box("building", 81.7, 8.6, 4.6, 0.2),
  box("building", 81.75, 6.2, 0.1, 2.4),
  box("building", 86.15, 6.2, 0.1, 2.4),

  // Containers, stacked.
  box("wall", 90, 0, 6, 2.6),
  box("wall", 91.5, 2.6, 4.5, 2.6),

  // Rocks: a boulder, a stepped cliff and one that leans out over its foot.
  shape("rock", [100, 0], [103.6, 0], [103.4, 1.1], [102.6, 2], [101.6, 2.2], [100.6, 1.6], [100.1, 0.7]),
  shape("rock", [107, 0], [120, 0], [120, 12], [113.6, 12.2], [113.1, 11.2], [112.2, 10.8], [111.8, 8.6], [110.4, 8.1],
    [110.2, 6.1], [109.2, 5.7], [109, 3.6], [107.8, 3], [107.5, 1.2]),
  shape("rock", [120, 0], [130, 0], [130.6, 3], [131.4, 5.5], [132.6, 8.2], [132.4, 9.6], [130, 10.4], [126, 11.4], [120, 12]),
];

export const world = makeWorld(solids);
