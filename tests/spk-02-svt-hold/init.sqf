// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-02: every machine compiles the functions; the server runs the spike; with -Manual each player
// gets the scroll actions of manual.sqf. See README.md.
call compile preprocessFileLineNumbers "spk_fn.sqf";
call compile preprocessFileLineNumbers "spk_climb.sqf";
if (isServer) then { [] execVM "spk_server.sqf" };
if (hasInterface) then {
    [] spawn {
        waitUntil { !isNull player };
        if ((call compile preprocessFileLineNumbers "aght_run.sqf") get "manual") then { [] execVM "manual.sqf" };
    };
};
