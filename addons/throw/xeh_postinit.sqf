// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Post-init on every machine (ROPE-11, C18): a rope that goes up where a hook this machine draws or made a loose rope
// for touched shows, with its bare hook on the lip, once the drawn hook has come to where it touched, in the frame the
// loose rope goes, so there is one hook and one rope in every frame, within FB-01's second; a missed hook a player of this machine
// takes goes from sight with its loose rope in the frame it is taken, on every machine; and once a second, a loose
// rope laid at rest whose missed hook has gone goes too.
#include "script_component.hpp"

["agh_ropeUp", {
    params ["_anchor"];
    [_anchor] call agh_fnc_looseLaid;
}] call CBA_fnc_addEventHandler;

// The server makes the missed hook after this machine has placed the drawn hook for the frame: hidden at once, so the two
// never show together, until the drawn hook has come to it (agh_fnc_looseShow), or no hook here takes it as its own.
["agh_rope_missed", {
    params [["_holder", objNull, [objNull]]];
    if (isNull _holder || { (values agh_loose) findIf { (_x get "state") in ["flying", "landed"] && { !isNull (_x get "hook") } && { ((_x get "eye") distance (getPosASL _holder)) < 4 } } < 0 }) exitWith {};
    _holder hideObject true;
    [{
        params ["_holder"];
        if (isNull _holder || { _holder getVariable ["agh_taken", false] } || { (values agh_loose) findIf { (_x get "shows") isEqualTo _holder } >= 0 }) exitWith {};
        _holder hideObject false;
    }, [_holder], AGH_LOOSE_CLAIM] call CBA_fnc_waitAndExecute;
}] call CBA_fnc_addEventHandler;

// The game's Take empties the holder and stands it upright in the same frame, and deletes it a frame or more later:
// hidden at once, here and through the server on every machine (agh_fnc_srvTaken), so the hook goes into the inventory
// from where it lies and is never seen upright (THR-03); its loose rope goes with it from every machine. A holder still has
// its hook while a hook is among what is in it, and one with other gear in it stays, so that the gear can be taken.
["CAManBase", "Take", {
    params ["_unit", "_container"];
    if (!local _unit || { isNull _container } || { !(_container isKindOf "agh_hook_holder") } || { (magazineCargo _container) findIf { (([_x] call agh_fnc_hookItem) select 0) isNotEqualTo "" } >= 0 }) exitWith {};
    _container setVariable ["agh_taken", true];
    if (AGH_HOLDER_EMPTY(_container)) then {
        _container hideObject true;
        [_unit, _container] remoteExecCall ["agh_fnc_srvTaken", 2];
    };
    [_container getVariable ["agh_loose_key", -1]] call agh_fnc_looseRemove;
    private _rope = _container getVariable ["agh_looseRope", objNull];
    if (!isNull _rope) then { ropeDestroy _rope };
    private _end = _container getVariable ["agh_loose_end", objNull];
    if (!isNull _end) then { deleteVehicle _end };
}] call CBA_fnc_addClassEventHandler;

[{
    { if ((_y get "state") isEqualTo "lying" && { isNull (_y get "holder") }) then { [_x] call agh_fnc_looseRemove } } forEach +agh_loose;
}, 1] call CBA_fnc_addPerFrameHandler;
