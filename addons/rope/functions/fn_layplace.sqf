// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [landing] call agh_fnc_layPlace, on the server: puts the rope of a landing that is done up (ROPE-10): an agh_anchor at
// the hook with the rope's state as public variables (07-tech-stack.md, section 6.4), agh_facing last, which a machine
// waits for (agh_fnc_clRopeAppeared). The rope is counted already, since the server took its hook (CFG-03). For the
// machines that draw it, agh_rope_from holds [unit, where the hook touched, the hook that fell or objNull, the way up
// off what the hook lies on, the way up off what the rope's end lies on], and agh_rope_hangs whether that end hangs in the
// air, or on something too steep to stand on. The hook that fell stays AGH_LAY_FELL_GONE s,
// so that each machine takes it and its loose rope away in the frame it shows the laid rope (ROPE-11). Raises on
// the server agh_decided, [unit, itemClass, "catch" | "rest", ""], a catch where it holds on an edge and a rest where it
// lies with none (THR-03), for a hook thrown or fired, and agh_ropeLaid, [anchor, seconds since the hook caught or lay
// still]. Returns the anchor.
#include "..\script_component.hpp"

params ["_l"];
(_l get "result") params ["_corners", "_spare", "_parts"];
private _caught = _l get "caught";
private _hook = _corners select 0;
private _end = _corners select -1;
// The way up off what lies under a point of the rope, straight up where nothing does.
private _upAt = {
    private _hit = [_this vectorAdd [0, 0, 0.3], _this vectorAdd [0, 0, -0.5], _l get "ign", _l get "solid", _l get "past"] call agh_fnc_layPast;
    if (_hit isEqualTo [] || { ((_hit select 1) select 2) < 0.5 }) then { [0, 0, 1] } else { _hit select 1 }
};
// From a lip, out from the wall its first part hangs on; else the way the rope goes, or the thrower was.
private _facing = if (_caught && { _parts isNotEqualTo [] } && { ((_parts select 0) select 0) < 2 }) then { (_parts select 0) select 2 } else {
    private _way = _end vectorDiff _hook;
    if (_hook distance2D _end < 0.05) then { _way = (_l get "origin") vectorDiff _hook };
    (((_way select 0) atan2 (_way select 1)) + 360) mod 360
};
private _fell = _l get "holder";
private _foot = [_end vectorAdd [0, 0, 0.1], _end vectorAdd [0, 0, -0.3], _l get "ign", _l get "solid", _l get "past"] call agh_fnc_layPast;

private _anchor = createVehicle ["agh_anchor", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_anchor setDir _facing;
_anchor setPosASL _hook;
{
    _x params ["_name", "_value"];
    _anchor setVariable [_name, _value, true];
} forEach [
    ["agh_holder", objNull], ["agh_holderPart", -1], ["agh_length", (_l get "opts") get "length"],
    ["agh_caught", _caught], ["agh_corners", _corners], ["agh_spare", _spare], ["agh_bottomASL", _end],
    ["agh_parts", _parts apply {
        _x params ["_i", "_j", "_out"];
        private _a = _corners select _i;
        private _b = _corners select _j;
        if ((_a select 2) > (_b select 2)) then { [_a, _b, _out] } else { [_b, _a, _out] }
    }],
    ["agh_item", _l get "item"], ["agh_source", _l get "source"],
    ["agh_rope_from", [_l get "unit", _l get "touched", _fell,
        if (_caught) then { [0, 0, 1] } else { _hook call _upAt }, if (_spare < AGH_ROPE_SEG) then { [0, 0, 1] } else { _end call _upAt }]],
    ["agh_rope_hangs", _foot isEqualTo [] || { (_foot select 1) select 2 < agh_edgeTopNormal }],
    ["agh_facing", _facing]
];
_l set ["anchor", _anchor];
_l set ["laidAt", time];
[_anchor] call agh_fnc_anchorUp;
if (!isNull _fell) then { [{ deleteVehicle (_this select 0) }, [_fell], AGH_LAY_FELL_GONE] call CBA_fnc_waitAndExecute };
if ((_l get "source") isNotEqualTo "placed") then {
    ["agh_decided", [_l get "unit", _l get "item", ["rest", "catch"] select _caught, ""]] call CBA_fnc_localEvent;
};
["agh_ropeLaid", [_anchor, time - (_l get (["landedAt", "stillAt"] select (_l getOrDefault ["dropped", false])))]] call CBA_fnc_localEvent;
_anchor
