// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_looseLaid, on every machine, in the frame a laid rope shows there (agh_ropeUp): takes away what
// showed its hook until then, so a player sees one hook and one rope in every frame (ROPE-11, FB-01). Of a hook that fell,
// the hook and its loose rope go from sight at once; the machine that made the loose rope takes it down, and the server
// deletes the hook a moment later (agh_fnc_layPlace). Of one that caught where it touched, the laid rope waits for the
// drawn hook to come in (agh_fnc_looseShow): of the hooks of that thrower still waiting here
// within AGH_LOOSE_MINE m of the touched point, the nearest, so no other hook thrown near it loses its rope.
#include "..\script_component.hpp"

params ["_anchor"];
(_anchor getVariable ["agh_rope_from", []]) params [["_unit", objNull], ["_touched", [0, 0, 0]], ["_fell", objNull]];
if (!isNull _fell) exitWith {
    private _rope = _fell getVariable ["agh_looseRope", objNull];
    { if ((_y getOrDefault ["holder", objNull]) isEqualTo _fell || { (_y get "shows") isEqualTo _fell }) then { [_x] call agh_fnc_looseRemove } } forEach +agh_loose;
    // Marked as a taken hook is, so nothing that waited for it to show brings it back (agh_rope_missed).
    _fell setVariable ["agh_taken", true];
    _fell hideObject true;
    if (!isNull _rope) then { { _x hideObject true } forEach (ropeSegments _rope) };
};
private _best = -1;
private _near = AGH_LOOSE_MINE;
{
    private _d = (_y get "eye") distance _touched;
    if ((_y get "state") in ["flying", "landed"] && { (_y get "by") isEqualTo _unit } && { _d < _near }) then { _best = _x; _near = _d };
} forEach agh_loose;
if (_best isEqualTo -1) exitWith {};
private _l = agh_loose get _best;
[_l, objNull, _anchor] call agh_fnc_looseShow;
// A machine without a player draws no hook to wait for.
if ((_l get "state") isNotEqualTo "joining") then { _l set ["anchor", _anchor]; [_best] call agh_fnc_looseRemove };
