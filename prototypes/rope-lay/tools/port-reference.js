// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-07's port check, made from the prototype: takes the profiles of random throws over the prototype's scene, runs
// its simplifying, look for a lip, pulling taut, laying to length and look for climbs on them, and writes the inputs
// and the outputs into the backend check tests/backend/spk/SPK-07-port.sqf, which gives the mod's SQF the same inputs
// in the game and holds every corner within 1 cm of these (plan/implementation-plan.md, section 4, SPK-07).
//   node tools/port-reference.js
import { writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { world } from "../src/trace/scene.js";
import { randomThrows } from "../src/trace/bench.js";
import { layRope, simplify, pullTaut, layLength, lipBehind, findClimbs, DEFAULTS } from "../src/trace/trace.js";

const here = dirname(fileURLToPath(import.meta.url));
const THROWS = 60;
const LENGTHS = [30, 15, 8];

// The inputs are written with 5 decimals, which the game's 32-bit numbers hold, and the prototype runs on what is
// written.
const r5 = (x) => Math.round(x * 1e5) / 1e5;
const num = (x) => (Object.is(r5(x), -0) ? "0" : String(r5(x)));
const pts = (list) => `[${list.map((p) => `[${num(p.s)},${num(p.h)}]`).join(",")}]`;

const cases = randomThrows(world, THROWS, 11).map((path, n) => {
  // The profile of the whole flight, before anything is caught, so the look for a lip has all of it.
  const { profile, dir } = layRope(world, path, { hookEdges: false });
  const input = profile.map((p) => ({ s: r5((p.x - path[0].x) * dir), h: r5(p.y) }))
    .filter((p, i, all) => i === 0 || p.s > all[i - 1].s);
  const length = LENGTHS[n % LENGTHS.length];
  const corners = simplify(input, DEFAULTS.tolerance);
  const taut = pullTaut(corners, DEFAULTS);
  const { laid, spare } = layLength(taut.slice().reverse(), length);
  const climbs = findClimbs(laid);
  return `    [${pts(input)},${length},${pts(corners)},${lipBehind(corners, DEFAULTS)},${pts(taut)},${pts(laid)},${num(spare)},${JSON.stringify(climbs)}]`;
});

const check = `// @check SPK-07 The port: the prototype's profiles simplified, looked at for a lip, pulled taut and laid to length by the mod's SQF, every corner within 1 cm of the prototype's
// @tags backend backend-m14 backend-rope SPK-07 ROPE-10
// @setups sp-cba dedicated-hc-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Made by prototypes/rope-lay/tools/port-reference.js; run it again after a change to the prototype's trace instead of
// editing this file. SPK-07 step 1 (plan/implementation-plan.md, section 4): the profiles of ${THROWS} random throws over the
// prototype's scene, with ropes of 30 m, 15 m and 8 m in turn. Each case is [profile, rope length, corners, index of the
// lip, corners pulled taut, corners laid, length left over, climbs], points as [metres along the throw, height].

private _cases = [
${cases.join(",\n")}
];
// The prototype's own values (trace.js, DEFAULTS).
private _set = createHashMapFromArray [["tolerance", ${DEFAULTS.tolerance}], ["standDepth", ${DEFAULTS.standDepth}], ["bridge", ${DEFAULTS.bridge}],
    ["catchHeight", ${DEFAULTS.catchHeight}], ["catchDepth", ${DEFAULTS.catchDepth}], ["drop", ${DEFAULTS.drop}]];
["the mod's SQF lays the prototype's profiles as the prototype does", {
    private _r = [_cases, _set] call (call skd_lib_backend_lay get "port");
    _r params ["_worst", "_wrong", "_ms"];
    ["the worst gap between corners, m, by step: simplified, taut, laid; and left over", _worst] call skd_fnc_evidence;
    ["cases with another lip, other climbs or another number of corners", _wrong] call skd_fnc_evidence;
    ["mean ms a case: simplify, lip, taut, length, climbs; and corners a case", _ms] call skd_fnc_evidence;
    [selectMax _worst, "<=", 0.01, "every corner and what is left over within 1 cm of the prototype's"] call skd_fnc_expect;
    [_wrong select { (_x select 1) isNotEqualTo "corners" }, "==", [], "the same lip and the same climbs in every case"] call skd_fnc_expect;
}] call skd_fnc_step;
`;
writeFileSync(join(here, "..", "..", "..", "tests", "backend", "spk", "SPK-07-port.sqf"), check);
console.log(`SPK-07-port.sqf: ${THROWS} cases, ${Math.round(check.length / 1024)} KB`);
