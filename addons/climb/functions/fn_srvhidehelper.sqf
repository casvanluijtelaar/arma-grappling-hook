// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, helper] remoteExecCall ["agh_fnc_srvHideHelper", 2]: the climber's machine asks the server to hide
// the helper it hangs the climber from (C3), on every machine and for those who join later. Only a helper of
// the mod's own class that the climber's own machine holds is hidden. The server marks it with its climber,
// so that it goes when the climber's player leaves the game.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvHideHelper", _this, [objNull, objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_helper"];

if (isNull _helper || { typeOf _helper isNotEqualTo "agh_climbHelper" } || { owner _helper != owner _unit }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvHideHelper|%1", remoteExecutedOwner];
};
_helper hideObjectGlobal true;
_helper setVariable ["agh_climber", _unit];
