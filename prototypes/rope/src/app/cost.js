// SPDX-License-Identifier: GPL-2.0-or-later
// What a step would cost in the game, guessed from what the game has measured: SPK-01's chain, 75 points on
// average at 50 steps a second with three passes, ran about 3,900 SQF commands a frame at 60 frames a second
// and took 2.0 ms (docs/milestones/m00.md; the chain is in git at 0709033). Good to about a factor of two.
const MS_PER_COMMAND = 2.0 / 3900;
export const BUDGET = 1.3; // ms a frame that SPK-07 allows a held rope, the user's budget when SPK-09 passed

export const sqfPerFrame = (work, stepRate) => (work * MS_PER_COMMAND * stepRate) / 60;
