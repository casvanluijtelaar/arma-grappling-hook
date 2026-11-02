// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Pre-init on every machine, so a late joiner records the rope events its join brings: the test's
// functions, and the record of the mod's events on each machine with a player.
call compile preprocessFileLineNumbers "t_fn.sqf";

T_ev = createHashMap;
T_reports = createHashMap;
T_allOk = true;

if (hasInterface) then {
    ["agh_ropeUp", {
        params ["_a"];
        private _k = "up|" + netId _a;
        T_ev set [_k, (T_ev getOrDefault [_k, 0]) + 1];
    }] call CBA_fnc_addEventHandler;
    ["agh_ropeDown", {
        params ["_a", "_reason"];
        (T_ev getOrDefault ["down", [], true]) pushBack [netId _a, _reason];
    }] call CBA_fnc_addEventHandler;
    ["agh_holderChanged", {
        params ["_a", "_u"];
        (T_ev getOrDefault ["holder", [], true]) pushBack [netId _a, [name _u, ""] select isNull _u];
    }] call CBA_fnc_addEventHandler;
    ["agh_refused", {
        params ["_u", "_reason"];
        (T_ev getOrDefault ["refused", [], true]) pushBack [name _u, _reason];
    }] call CBA_fnc_addEventHandler;
};
