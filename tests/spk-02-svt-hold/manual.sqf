// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-02, the scroll actions of a manual run (run-test.ps1 -Manual). See README.md.
// The wall is the cargo tower 30 m north of where the players start; the climb runs up its south face.
call compile preprocessFileLineNumbers "aght_manual.sqf";
waitUntil { sleep 0.5; !isNil "SPK_scene" };

// [noState] spawn SPK_fnc_manualClimb: climbs from 1 m to 9 m at 0.3 m/s past the ledge, holds 20 s, slides
// to 1 m at 3 m/s and lets go. The direction the player faces at the start and the end of the hold is logged,
// so whether the player turned while held is in the log as well as on the screen.
SPK_fnc_manualClimb = {
    params ["_noState"];
    SPK_scene params ["_bottom", "_dir"];
    private _at = { _bottom vectorAdd [0, 0, _this] };
    private _anim = { if (!_noState) then { [_this] call SPK_fnc_anim } };
    [""] call SPK_fnc_release;
    player switchMove [""];
    player setPosASL _bottom; player setDir _dir;
    sleep 1.5;
    [getPosASL player] call SPK_fnc_grab;
    "up" call _anim;
    [1 call _at, 1] call SPK_fnc_moveTo;
    [9 call _at, 0.3, 60] call SPK_fnc_moveTo;
    "hold" call _anim;
    private _d0 = getDir player;
    systemChat "SPK-02: held for 20 s. Try to turn with the mouse, and look for the scroll menu.";
    private _letGo = if (_noState) then { player addAction ["SPK-02: let go", { SPK_manualLetGo = true }] } else { -1 };
    SPK_manualLetGo = false;
    private _t = diag_tickTime;
    waitUntil { sleep 0.1; SPK_manualLetGo || { diag_tickTime - _t > 20 } };
    if (_letGo >= 0) then { player removeAction _letGo };
    diag_log format ["AGHT_SPK|manual|%1|held|noState=%2|dirStart=%3|dirEnd=%4|letGoFromMenu=%5", name player, _noState, round _d0, round getDir player, SPK_manualLetGo];
    if (!SPK_manualLetGo) then { [1 call _at, 3] call SPK_fnc_moveTo };
    ["letgo"] call SPK_fnc_release;
};

if (!isMultiplayer || { name player == "p1" }) then {
    if (isMultiplayer) then {
        ["SPK-02: start the late client p3", { [[], { diag_log "AGHT_TEST|START|p3" }] call AGHT_fnc_onServer }] call AGHT_fnc_manualAction;
    };
    ["SPK-02: climb 9 m past the ledge, hold 20 s, slide and let go", { [false] call SPK_fnc_manualClimb }] call AGHT_fnc_manualAction;
    ["SPK-02: the same with no animation state (scroll menu, turning)", { [true] call SPK_fnc_manualClimb }] call AGHT_fnc_manualAction;
} else {
    ["SPK-02: watch: stand 15 m from the climb", {
        SPK_scene params ["_bottom"];
        player setPosASL (_bottom vectorAdd [2 * (random 2 - 1), -15, 0]); player setDir 0;
    }] call AGHT_fnc_manualAction;
};
