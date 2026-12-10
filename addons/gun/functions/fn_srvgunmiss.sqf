// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] remoteExecCall ["agh_fnc_srvGunMiss", 2]: the shooter's machine reports that the grapple gun's hook has
// flown further from the muzzle than the maximum range without touching anything (PR-03 step 4, GUN-06). It
// counts only for a shot the server saw that no report has answered yet, while the server has the hook out
// (agh_fnc_claimShot, AUTH-03). The miss is the reason outOfReach: agh_snd_miss plays once at the shooter, who
// is not moved, nothing is left anywhere, and the hook reels in over the maximum range (GUN-04).
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvGunMiss", _this, [objNull]] call agh_fnc_requestOk) exitWith {};
params ["_unit"];

[_unit, "agh_gun_hook", {
    params ["_unit", "_sender"];
    if ((_unit getVariable ["agh_gunState", ""]) isNotEqualTo "HOOK_OUT") exitWith {
        diag_log text format ["AGH|refused|agh_fnc_srvGunMiss|%1", _sender];
    };
    ["agh_snd_miss", getPosASL _unit] call agh_fnc_playSound;
    [_unit, agh_gunRange, objNull] call agh_fnc_gunReel;
    ["agh_decided", [_unit, "agh_gun_hook", "miss", "outOfReach"]] call CBA_fnc_localEvent;
}, [_unit, [remoteExecutedOwner, "local"] select !isRemoteExecuted], "agh_fnc_srvGunMiss"] call agh_fnc_claimShot;
