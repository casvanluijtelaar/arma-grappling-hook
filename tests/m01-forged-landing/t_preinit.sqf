// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Pre-init on every machine: the test's functions, and on the server the record of the mod's decisions and
// sounds (07-tech-stack.md, section 6.6).
call compile preprocessFileLineNumbers "t_fn.sqf";

T_reports = createHashMap;
T_allOk = true;
T_decided = [];
T_sounds = [];
if (isServer) then {
    ["agh_decided", { T_decided pushBack _this }] call CBA_fnc_addEventHandler;
    ["agh_soundPlayed", { T_sounds pushBack _this }] call CBA_fnc_addEventHandler;
};
