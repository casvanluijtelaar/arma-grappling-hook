// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Gate G5's mission (spec/07-tech-stack.md, section 5): the server loads it, and each game client reports
// that it is in with the mod loaded. harness/gates.ps1 reads every machine's log for warnings and errors.
G5_fnc_in = { if (isServer) then { G5_in pushBack _this } };
if (isServer) then {
    G5_in = [];
    [] spawn {
        private _run = call compile preprocessFileLineNumbers "agh_run.sqf";
        private _want = _run get "clients";
        diag_log text format ["AGH_CHECK|g5-server-loaded|PASS|agh=%1", isClass (configFile >> "CfgPatches" >> "agh_main")];
        private _t = diag_tickTime;
        waitUntil { sleep 0.5; count G5_in >= _want || { diag_tickTime - _t > 180 } };
        private _ok = count G5_in >= _want && { (G5_in findIf { !(_x select 1) }) == -1 };
        diag_log text format ["AGH_CHECK|g5-clients-in|%1|%2", ["FAIL", "PASS"] select _ok, G5_in];
        [_ok] call compile preprocessFileLineNumbers "agh_done.sqf";
    };
};
if (hasInterface) then {
    [] spawn {
        waitUntil { sleep 0.1; !isNull player };
        [profileName, isClass (configFile >> "CfgPatches" >> "agh_main") && { !isNil "agh_fnc_getOn" }] remoteExecCall ["G5_fnc_in", 2];
    };
};
