// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-01: every machine compiles the functions; the server runs the spike; with -Manual each player
// gets the scroll actions of manual.sqf. See README.md.
call compile preprocessFileLineNumbers "spk_fn.sqf";
call compile preprocessFileLineNumbers "spk_fn2.sqf";
call compile preprocessFileLineNumbers "spk_chain.sqf";
if (isServer) then { [] execVM (["spk_server.sqf", "spk_follow.sqf"] select (getMissionConfigValue ["spkFollow", 0] == 1)) };
if (hasInterface) then {
    [] spawn {
        waitUntil { !isNull player };
        if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") then { [] execVM "manual.sqf" };
    };
};
// The follow-up: every machine, a joining one included, builds its own ropes once the server's inputs
// have arrived.
if (getMissionConfigValue ["spkFollow", 0] == 1) then {
    [] spawn {
        private _t = diag_tickTime;
        waitUntil { sleep 0.2; !isNil "SPK_defs" || { diag_tickTime - _t > 300 } };
        if (!isNil "SPK_defs") then { [SPK_defs] call SPK_fnc_buildLocal; [SPK_defs] call SPK_fnc_buildChains };
    };
};
