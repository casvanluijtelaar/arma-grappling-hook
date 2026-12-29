// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [loose] call agh_fnc_looseShown: the drawn hook of a hook that touched goes, and what took its place shows on this
// machine (agh_fnc_looseShow). A holder its taker emptied stays hidden (THR-03). Where a laid rope shows, a loose rope another
// machine made goes from sight here in the same frame: its maker takes it down, which reaches this machine some frames later.
#include "..\script_component.hpp"

params ["_l"];
private _hook = _l get "hook";
// A deleted object is drawn for one frame more, beside what took its place, unless it is hidden.
if (!isNull _hook) then {
    _hook hideObject true;
    deleteVehicle _hook;
};
private _object = _l get "shows";
_l set ["shows", objNull];
if (!isNull (_l get "anchor")) then {
    { { _x hideObject true } forEach (ropeSegments _x) } forEach (ropes (_l get "far"));
};
[_l get "anchor", true] call agh_fnc_ropeShow;
_l set ["anchor", objNull];
_l set ["showAt", -1];
if (!isNull _object && { !(_object getVariable ["agh_taken", false]) }) then { _object hideObject false };
