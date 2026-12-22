// SPDX-License-Identifier: GPL-2.0-or-later
// The hook's flight until it lies still. The game's engine flies the hook in the mod, so none of this counts
// toward what a trace costs. A hook that hits a wall falls down it; it lies still on anything it can lie on.
import { raycast } from "./world.js";

const GRAVITY = 9.81;
const STEP = 1 / 120;
const STAND_OFF = 0.05; // the hook's centre above what it touches
const LEVEL = 0.7; // a surface whose normal is this upright holds a hook

// Every point of the flight, { x, y }, STEP seconds apart. The last is where the hook lies.
export function flyHook(world, from, velocity) {
  let { x, y } = from, { x: vx, y: vy } = velocity;
  const path = [{ x, y }];
  let touches = 0; // path.touch is the first: where the hook may catch
  for (let i = 0; i < 30 / STEP; i++) {
    vy -= GRAVITY * STEP;
    const nx = x + vx * STEP, ny = y + vy * STEP;
    const reach = Math.hypot(nx - x, ny - y) || 1e-9;
    // Looked for a stand-off further on, so the hook's centre never enters a surface.
    const far = (reach + STAND_OFF) / reach;
    const hit = raycast(world, x, y, x + (nx - x) * far, y + (ny - y) * far);
    if (!hit) { x = nx; y = ny; path.push({ x, y }); continue; }
    x = hit.x + hit.nx * STAND_OFF;
    y = hit.y + hit.ny * STAND_OFF;
    path.push({ x, y });
    path.touch ??= { index: path.length - 1, x: hit.x, y: hit.y, nx: hit.nx, ny: hit.ny };
    const into = vx * hit.nx + vy * hit.ny;
    const level = hit.ny > LEVEL;
    if (++touches > 300 || (level && Math.hypot(vx, vy) < 2)) break;
    const slip = level ? 0.45 : 0.9;
    vx = (vx - hit.nx * into) * slip - hit.nx * into * 0.2;
    vy = (vy - hit.ny * into) * slip - hit.ny * into * 0.2;
  }
  return path;
}
