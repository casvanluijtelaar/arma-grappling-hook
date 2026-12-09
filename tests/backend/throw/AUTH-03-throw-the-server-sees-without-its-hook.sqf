// @check AUTH-03 A throw whose fired event reaches the server with no projectile still answers its landing report, which is decided
// @tags backend backend-m01 backend-throw AUTH-03 THR-03 US-025 M01-006
// @setups dedicated-hc-cba
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Finding M01-006 (docs/thrown-hook.md, "Finding the throw"). For a remote thrower whose hook touches within a
// frame or two of leaving the hand, the dedicated server's fired event comes with a null projectile: in run
// r-20261209-100430-13 the server logged such a throw of p1's and then refused its landing report. Here the
// server's fired handler is called as the engine called it then, with no projectile, for p1's throw of the
// short hook, and p1 sends the landing report its machine sends at the hook's contact, on open ground. The
// server ties the report to that throw and decides it, a miss with noEdge, and the missed hook lies there; a
// second report of the same throw is dropped with no decision (AUTH-03).

private _p1 = ["p1"] call skd_fnc_player;
private _ground = [2000, 2000, getTerrainHeightASL [2000, 2000]];
["p1", _ground, 90] call skd_fnc_place;
["server", { ((getPosASL (_this select 0)) distance2D [2000, 2000]) < 1 }, "the server has p1 where p1 stands", 10, [_p1]] call skd_fnc_waitUntil;
[{ { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;
["server", "agh_decided"] call skd_fnc_record;

private _origin = _ground vectorAdd [0, 0, 1.5];
private _touched = [2004, 2000, getTerrainHeightASL [2004, 2000]];
private _report = [_p1, "agh_hook_short", _origin, _touched, [0, 0, 1], objNull, [5, 0, -5]];

["the server's fired event with no projectile notes p1's throw", {
    [_p1, "Throw", "agh_muzzle_hook_short", "agh_muzzle_hook_short", "agh_ammo_hook", "agh_hook_short", objNull, objNull] call agh_fnc_thrown;
    private _seen = (_p1 getVariable ["agh_throw_seen", []]) select { (_x select 2) == "agh_hook_short" && { time - (_x select 0) < 5 } };
    [count _seen, "==", 1, "the server notes one throw of the short hook by p1"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1's landing report answers that throw and is decided, a miss on open ground", {
    ["p1", { _this remoteExecCall ["agh_fnc_srvLanding", 2]; true }, _report] call skd_fnc_on;
    private _args = ["server", "agh_decided", 8] call skd_fnc_waitEvent;
    [_args, "==", [_p1, "agh_hook_short", "miss", "noEdge"], "agh_decided names p1, the short hook, a miss and noEdge"] call skd_fnc_expect;
    ["server", { count ((allMissionObjects "agh_hook_holder") select { "agh_hook_short" in magazineCargo _x }) }, "==", 1,
        "one missed short hook lies on the ground", 10, []] call skd_fnc_expectOn;
}] call skd_fnc_step;

["a second report of the same throw is dropped with no decision", {
    private _t0 = time;
    ["p1", { _this remoteExecCall ["agh_fnc_srvLanding", 2]; true }, _report] call skd_fnc_on;
    // A report with no throw waits up to 2 s for one: the outcome is in once that wait is over.
    ["server", { time > (_this select 0) + 3 }, "the server's wait for a throw is over", 10, [_t0]] call skd_fnc_waitUntil;
    [count (allMissionObjects "agh_hook_holder"), "==", 1, "no second missed hook appeared"] call skd_fnc_expect;
    [count (["server", "agh_decided"] call skd_fnc_events), "==", 1, "the server decided once"] call skd_fnc_expect;
}] call skd_fnc_step;
