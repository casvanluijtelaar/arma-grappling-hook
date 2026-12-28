// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, wantFree, to retrieve] call agh_fnc_ropeInReach, on a machine with a player: a listed rope the unit is in reach
// of, to get on or to retrieve (a free one, if wantFree), else objNull. The menu asks each frame; the answer is worked
// out at most five times a second (C6).
#include "..\script_component.hpp"

params ["_unit", "_wantFree", ["_retrieve", false]];

if (diag_tickTime - (agh_rope_cache select 0) >= 0.2 || { (agh_rope_cache select 1) isNotEqualTo _unit }) then {
    agh_rope_list = agh_rope_list select { !isNull _x };
    // Any and a free one to get on, any and a free one to retrieve.
    private _found = [objNull, objNull, objNull, objNull];
    {
        private _rope = _x;
        private _free = [_rope] call agh_fnc_ropeIsFree;
        {
            if (_x) then {
                private _i = 2 * _forEachIndex;
                if (isNull (_found select _i)) then { _found set [_i, _rope] };
                if (_free && { isNull (_found select (_i + 1)) }) then { _found set [_i + 1, _rope] };
            };
        } forEach [([_unit, _rope] call agh_fnc_ropeWayOn) isNotEqualTo [], [_unit, _rope] call agh_fnc_ropeReach];
    } forEach agh_rope_list;
    agh_rope_cache = [diag_tickTime, _unit] + _found;
};
agh_rope_cache select (2 + ([0, 1] select _wantFree) + ([0, 2] select _retrieve))
