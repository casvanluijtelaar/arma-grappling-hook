// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-10's port check, made from the prototype: runs the prototype's own scenes at the user's settings
// (rope-settings.json) in 64-bit numbers and writes them, with their start and their inputs, into the backend
// check tests/backend/spk/SPK-10-port.sqf, which steps the same scenes with the mod's SQF physics in the game
// and holds every point within 5 cm of these at every step (plan/implementation-plan.md, section 4, SPK-10).
//   node tools/port-reference.js
// Scenes: a climber on a 15 m rope down a 12 m wall, holding still, 10 s after the scene's own 3 s of settling,
// the hip's forces and the taut length of each step as the climber gives them; and a hook thrown onto the
// 5 m roof from 8 m and onto the ground, 10 s each.
import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { readSettings } from "../src/physics/settings.js";
import { vectorAdd, vectorDiff, vectorMultiply, vectorMagnitude } from "../src/physics/vec.js";
import { makeClimb, climbStep, NO_INPUT, stretchOf } from "../src/physics/climbscene.js";
import { makeThrow, throwStep } from "../src/physics/throwscene.js";

const here = dirname(fileURLToPath(import.meta.url));
const set = readSettings(JSON.parse(readFileSync(join(here, "..", "rope-settings.json"), "utf8")));
const dt = 1 / set.stepRate;
const STEPS = Math.round(10 / dt);

const n4 = (x) => {
  const v = Math.round(x * 10000) / 10000;
  return Object.is(v, -0) ? "0" : String(v);
};
const vec = (v) => `[${v.map(n4).join(",")}]`;
const full = (x) => (Object.is(x, -0) ? "0" : String(x));
const vecFull = (v) => `[${v.map(full).join(",")}]`;
const list = (a, f) => `[${a.map(f).join(",")}]`;

function state(r) {
  return `createHashMapFromArray [["pos",${list(r.pos, vecFull)}],["vel",${list(r.vel, vecFull)}],["len",${list(r.len, full)}],` +
    `["pull",${list(r.pull, full)}],["late",${list(r.late, full)}],["winv",${list(r.winv, full)}],["rad",${list(r.rad, full)}],` +
    `["damp",${list(r.damp, full)}],["pointMass",${full(r.pointMass)}],["taut",${r.taut}]]`;
}

// The climber: its start after settling, then each step's hip forces and taut length, and the points after it.
const climb = makeClimb(set);
const climbStart = state(climb.rope);
const climbInputs = [];
const climbPoints = [];
for (let k = 0; k < STEPS; k++) {
  const c = climb.climber;
  const next = vectorAdd(c.pos, vectorMultiply(c.vel, dt));
  const tight = c.onRope && vectorMagnitude(vectorDiff(next, climb.top)) > climb.above * 0.999;
  climbStep(climb, NO_INPUT, dt);
  climbInputs.push(`[${vec(climb.rope.acc[climb.hip])},${tight ? climb.hip - 1 : 0}]`);
  climbPoints.push(list(climb.rope.pos, vec));
}

function throwRun(target) {
  const sc = makeThrow(set, target);
  const start = state(sc.rope);
  const points = [];
  for (let k = 0; k < STEPS; k++) {
    throwStep(sc, dt);
    points.push(list(sc.rope.pos, vec));
  }
  return { start, points };
}
const roof = throwRun("roof");
const ground = throwRun("ground");

const settings = `createHashMapFromArray [["dt",${full(dt)}],["passes",${set.passes}],["stretch",${full(stretchOf(set))}],` +
  `["ropeDamping",${full(set.ropeDamping)}],["roofHeight",${full(set.roofHeight)}],["wallHeight",${full(set.wallHeight)}],["hip",${climb.hip}]]`;

const check = `// @check SPK-10 The port: the prototype's own scenes stepped by the mod's SQF physics, every point within 5 cm of the prototype's at every step of 10 s
// @tags backend backend-m17 backend-rope SPK-10 ROPE-09 ROPE-11
// @setups sp-cba dedicated-hc-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Made by prototypes/rope/tools/port-reference.js from the prototype at rope-settings.json; run it again
// after a change to the prototype's physics or settings instead of editing this file. SPK-10 step 1
// (plan/implementation-plan.md, section 4): the climber on a 15 m rope down a 12 m wall, holding still, and
// a hook thrown onto a 5 m roof from 8 m and onto the ground, each from the same start with the same inputs,
// stepped 10 s by agh_fnc_physStep on every machine of the setup, and every point compared with the
// prototype's 64-bit run at every step. The pass is SPK-10's: within 5 cm.

private _set = ${settings};
private _scenes = [
    ["climb", ${climbStart}, ${list(climbInputs, (x) => x)}, ${list(climbPoints, (x) => x)}],
    ["throw roof", ${roof.start}, [], ${list(roof.points, (x) => x)}],
    ["throw ground", ${ground.start}, [], ${list(ground.points, (x) => x)}]
];
call skd_lib_backend_spk10;
{
    private _machine = _x;
    {
        _x params ["_name", "_start", "_inputs", "_want"];
        [format ["%1 on %2: every point within 5 cm of the prototype's at every step", _name, _machine], {
            private _r = [_machine, {
                params ["_name", "_start", "_inputs", "_want", "_set"];
                [_name, _start, _inputs, _want, _set] call ((call skd_lib_backend_spk10) get "port")
            }, [_name, _start, _inputs, _want, _set], 200] call skd_fnc_on;
            _r params ["_worst", "_atStep", "_atPoint", "_ms"];
            [format ["%1 on %2: the worst gap (m), its step and point, and ms a step", _name, _machine], _r] call skd_fnc_evidence;
            [_worst, "<=", 0.05, format ["%1: every point within 5 cm of the prototype's", _name]] call skd_fnc_expect;
        }] call skd_fnc_step;
    } forEach _scenes;
} forEach ((call skd_fnc_machines) select { _x isNotEqualTo "hc1" });
`;
writeFileSync(join(here, "..", "..", "..", "tests", "backend", "spk", "SPK-10-port.sqf"), check);
console.log(`SPK-10-port.sqf: ${STEPS} steps a scene, ${climb.rope.pos.length} points on the climber's rope, ${Math.round(check.length / 1024)} KB`);
