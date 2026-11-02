// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, wantFree] call agh_fnc_ropeInReach, on a machine with a player: a listed rope the unit is in reach
// of (a free one, if wantFree), else objNull. The menu asks each frame; the answer is worked out at most five
// times a second (C6).
#include "..\script_component.hpp"

params ["_unit", "_wantFree"];

if (diag_tickTime - (agh_rope_cache select 0) >= 0.2 || { (agh_rope_cache select 3) isNotEqualTo _unit }) then {
    agh_rope_list = agh_rope_list select { !isNull _x };
    private _any = objNull;
    private _free = objNull;
    {
        if (([_unit, _x] call agh_fnc_ropeReach) isNotEqualTo "") then {
            if (isNull _any) then { _any = _x };
            if (isNull _free && {[_x] call agh_fnc_ropeIsFree}) then { _free = _x };
        };
    } forEach agh_rope_list;
    agh_rope_cache = [diag_tickTime, _any, _free, _unit];
};
agh_rope_cache select ([1, 2] select _wantFree)
