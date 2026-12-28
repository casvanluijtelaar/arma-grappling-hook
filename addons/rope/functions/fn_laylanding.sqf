// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [originASL, touchedASL, normal, arrival, object, options, ignore] call agh_fnc_layLanding: a hook's landing for the
// laid rope (SPK-07), a HashMap for agh_fnc_layAdvance to go on with, and nothing done yet. Its stage is:
//   touch   the surface is to be found again and judged: a top, a face or neither
//   above   on a face: a lip is looked for over it
//   try     on a top: traced only as far back as a lip may lie, for a catch where the hook touched
//   fall    no lip near: the hook falls or slides until it lies still; whoever runs it sets rest, the ASL position it
//           lies at, and the stage trace
//   trace   traced as far back as the rope is long
//   done    result holds the rope (agh_fnc_layStep), caught whether it hooks on an edge
#include "..\script_component.hpp"

params ["_origin", "_touched", "_normal", "_arrival", ["_object", objNull], ["_o", []], ["_ign", objNull]];
if (_o isEqualTo []) then { _o = [agh_lay_spacing] call agh_fnc_layOptions };
// A report may leave the arrival out: the hook then came against the surface.
private _toward = if (_arrival isNotEqualTo []) then { _arrival } else {
    if (vectorMagnitude _normal > 0.5) then { _normal vectorMultiply -1 } else { _touched vectorDiff _origin }
};
createHashMapFromArray [
    ["stage", "touch"], ["origin", _origin], ["touched", _touched], ["normal", _normal], ["toward", _toward],
    ["object", _object], ["opts", _o], ["ign", _ign], ["arc", [_origin, [_touched] call agh_fnc_seaTop, _arrival] call agh_fnc_layArc],
    ["solid", []], ["past", []], ["trace", createHashMap], ["rest", []], ["rays", 0], ["units", 0],
    ["caught", false], ["result", []]
]
