// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, holder] remoteExecCall ["agh_fnc_srvTaken", 2]: the taker's machine tells the server that its unit took the
// hook out of a missed hook's holder with the game's Take, and the server hides the emptied holder on every machine,
// so nobody sees it stand upright before the game deletes it (THR-03). A client never remote-executes a command of the
// game, so a server that whitelists remote execution or filters it with BattlEye lets this through (MP-05, AUTH-07).
// The request checks run first (AUTH-02, AUTH-03); the server hides only a holder of the mod's within reach of the
// unit, once the server's own copy of it is empty: the game empties it on the server as its own message arrives, so
// the server waits for that, at most AGH_TAKEN_WAIT, and hides nothing that still holds its hook or other gear.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvTaken", _this, [objNull, objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_holder"];
if (isNull _holder || { !(_holder isKindOf "agh_hook_holder") } || { (_unit distance _holder) > AGH_TAKEN_REACH }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvTaken|%1", [remoteExecutedOwner, "local"] select !isRemoteExecuted];
};
[
    { isNull (_this select 0) || { AGH_HOLDER_EMPTY((_this select 0)) } },
    { if (!isNull (_this select 0)) then { (_this select 0) hideObjectGlobal true } },
    [_holder],
    AGH_TAKEN_WAIT
] call CBA_fnc_waitUntilAndExecute;
