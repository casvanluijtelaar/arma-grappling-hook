// @check THR-03 A hook thrown into the sea sinks to the bed and leaves its rope from there over the bed back to the shore, and a report from the sea beyond the throw's reach is a miss
// @tags backend backend-m14 backend-throw THR-03 ROPE-10 ROPE-11 AUTH-03
// @setups sp-altis-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// Step 3 of M14's build (plan/milestones/m14.md), with agh_lay_live on. No other test has water in it, which slows a hook
// to about 5 m/s and takes nearly all its way across the ground, so that the velocity it touches the bed with is of no
// flight (agh_fnc_seaTop): thrown from the shores north of Molos into 4 m and 7 m of water, and from a container out at
// sea into 80 m.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_lay;
call (bk_rope get "cleanup");
{ ["server", _x] call skd_fnc_record } forEach ["agh_decided", "agh_ropeLaid"];
[{ agh_lay_live = false; publicVariable "agh_lay_live"; call (bk_lay get "clear"); { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;
private _p1 = ["p1"] call skd_fnc_player;
agh_lay_live = true;
publicVariable "agh_lay_live";
["p1", { agh_lay_live }, "p1 has the switch on", 10] call skd_fnc_waitUntil;

{
    _x params ["_name", "_at", "_top"];
    [_name, {
        private _z = getTerrainHeightASL _at;
        if (_top > 0) then {
            private _box = ["Land_Cargo20_military_green_F", [_at select 0, _at select 1, 0], 0] call skd_fnc_create;
            _box enableSimulationGlobal false;
            (boundingBoxReal _box) params ["_mn"];
            _box setPosASL [_at select 0, _at select 1, _top - 2.6];
            ["p1", { ([[(_this select 0) select 0, (_this select 0) select 1, 20], [(_this select 0) select 0, (_this select 0) select 1, 0]] call ((call skd_lib_backend_lay) get "ray")) isNotEqualTo [] }, "p1 has the container", 20, [_at]] call skd_fnc_waitUntil;
            _z = ((([[_at select 0, _at select 1, 20], [_at select 0, _at select 1, 0]] call (bk_lay get "ray")) select 0) select 2);
        };
        private _n = ["agh_decided", "agh_ropeLaid"] apply { count (["server", _x] call skd_fnc_events) };
        [[_at select 0, _at select 1, _z], 0] call (bk_throw get "stand");
        ["p1", { call (call skd_lib_backend_lay get "seenStart") }] call skd_fnc_on;
        private _t = createHashMapFromArray (["p1", { _this call (call skd_lib_backend_throw get "throw") }, [_p1, "agh_hook_long", [_at select 0, (_at select 1) + 16, 0], 45], 60] call skd_fnc_on);
        private _laid = ["server", "agh_ropeLaid", 40, _n select 1] call skd_fnc_waitEvent;
        bk_a = _laid select 0;
        ["p1", { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } && { count agh_loose == 0 } }, "p1 shows the rope and nothing of the hook in flight", 5, [bk_a]] call skd_fnc_waitUntil;
        private _seen = ["p1", { call (call skd_lib_backend_lay get "seenStop") }] call skd_fnc_on;
        private _c = bk_a getVariable "agh_corners";
        // The throw's own watch ends after 15 s, before a hook is down in 80 m; its rope starts where it sank.
        private _touched = (_t get "report") param [3, _c select 0];
        ["touched, corners, their height over the bed, left over, parts, s from lying still", [_touched, _c, _c apply { (_x select 2) - getTerrainHeightASL _x }, bk_a getVariable "agh_spare", bk_a getVariable "agh_parts", _laid select 1]] call skd_fnc_evidence;
        ["loose ropes, laid ropes and hooks p1 shows, and for how many frames", _seen] call skd_fnc_evidence;
        [((["server", "agh_decided"] call skd_fnc_events) select [_n select 0]) apply { (_x get "args") select 2 }, "==", ["rest"], "decided once, a hook that lies with no edge"] call skd_fnc_expect;
        [(_touched select 2) < 0 && { abs ((_touched select 2) - getTerrainHeightASL _touched) < 0.5 }, "==", true, "it touched the bed"] call skd_fnc_expect;
        [(_c select 0) distance2D _touched, "<", 2, "its rope starts where it sank"] call skd_fnc_expect;
        [_c findIf { abs ((_x select 2) - getTerrainHeightASL _x) > 0.3 && { _x distance2D _at > 5 } }, "==", -1, "and lies on the bed"] call skd_fnc_expect;
        [_seen select { ((_x select 0) select 0) + ((_x select 0) select 1) != 1 }, "==", [], "one rope in every frame"] call skd_fnc_expect;
        [_seen select { ((_x select 0) select 2) != 1 }, "==", [], "one hook in every frame"] call skd_fnc_expect;
        if (_top == 0) then { [(_c select -1) distance2D _at, "<", 3, "it ends at the shore, by where the hook left"] call skd_fnc_expect };
        call (bk_lay get "clear");
    }] call skd_fnc_step;
} forEach [
    ["into 4 m of water", [27080, 25160], 0],
    ["into 7 m of water", [26480, 24640], 0],
    ["into 80 m of water", [26480, 25400], 2.5]
];

["the bed 60 m out is no landing of a throw", {
    private _at = [26480, 24640];
    private _n = count (["server", "agh_decided"] call skd_fnc_events);
    private _o = [26480, 24640, (getTerrainHeightASL _at) + 1.6];
    private _far = [26480, 24700, getTerrainHeightASL [26480, 24700]];
    // The arrival a throw at the surface above it would have at 14 m/s along the ground.
    private _tt = 60 / 14;
    private _v = [0, 14, -(_o select 2) / _tt - 4.9033 * _tt];
    [[_at select 0, _at select 1, getTerrainHeightASL _at], 0] call (bk_throw get "stand");
    isNil { [_p1, "agh_hook_long", _o, _far, [0, 0, 1], _v, _o, objNull, "thrown"] call agh_fnc_layDecide };
    private _d = ["server", "agh_decided", 10, _n] call skd_fnc_waitEvent;
    [_d select [2, 2], "==", ["miss", "outOfReach"], "a miss"] call skd_fnc_expect;
    [agh_lay_queue, "==", [], "no rope is laid for it"] call skd_fnc_expect;
}] call skd_fnc_step;
