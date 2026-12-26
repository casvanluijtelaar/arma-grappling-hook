// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init on every machine (ROPE-11, C18): a rope that goes up where a hook this machine draws or made a loose rope
// for touched takes the loose rope's place in the frame it is listed (FB-01); a missed hook a player of this machine
// takes goes from sight with its loose rope in the frame it is taken, on every machine; and once a second, a loose
// rope laid at rest whose missed hook has gone goes too.
#include "script_component.hpp"

["agh_ropeUp", {
    params ["_anchor"];
    private _lip = getPosASL _anchor;
    {
        if ((_y get "state") in ["flying", "landed"] && { ((_y get "eye") distance _lip) < 4 }) then { [_x] call agh_fnc_looseRemove };
    } forEach +agh_loose;
}] call CBA_fnc_addEventHandler;

// The game's Take empties the holder and stands it upright in the same frame, and deletes it a frame or more later:
// hidden at once, here and through the server on every machine (agh_fnc_srvTaken), so the hook goes into the inventory
// from where it lies and is never seen upright (THR-03); its loose rope goes with it from every machine.
["CAManBase", "Take", {
    params ["_unit", "_container"];
    if (!local _unit || { isNull _container } || { !(_container isKindOf "agh_hook_holder") } || { magazineCargo _container isNotEqualTo [] }) exitWith {};
    _container hideObject true;
    [_unit, _container] remoteExecCall ["agh_fnc_srvTaken", 2];
    [_container getVariable ["agh_loose_key", -1]] call agh_fnc_looseRemove;
    private _rope = _container getVariable ["agh_looseRope", objNull];
    if (!isNull _rope) then { ropeDestroy _rope };
    private _end = _container getVariable ["agh_loose_end", objNull];
    if (!isNull _end) then { deleteVehicle _end };
}] call CBA_fnc_addClassEventHandler;

[{
    { if ((_y get "state") isEqualTo "lying" && { isNull (_y get "holder") }) then { [_x] call agh_fnc_looseRemove } } forEach +agh_loose;
}, 1] call CBA_fnc_addPerFrameHandler;
