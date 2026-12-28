// @check SPK-07 Ten hooks landing within a second, through the server queue: under 1 ms of trace in any frame, each rope laid within 0.5 s of its hook lying still
// @tags backend backend-m14 backend-lay SPK-07 ROPE-10 PERF-06 PERF-02
// @setups sp-cba dedicated-hc-cba
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// SPK-07 step 5 (plan/implementation-plan.md, section 4). Computed landings at ten targets go to the server's own
// decision with the laid rope on: one alone, ten within a second and ten in one frame, half of them hooks that catch
// where they touch and the rest hooks that fall first. The queue keeps the time of each of its frames, the trace
// apart from the rest: making the hook that falls, putting the rope up and drawing it. The first simulated thing to come
// near a rough rock, here the tenth hook, makes the engine take 70 to 110 ms for that frame, whoever makes it
// (docs/milestones/m14.md, "The long frame").

call skd_lib_backend_lay;
private _flights = [];
private _u = ["p1"] call skd_fnc_player;
["ten landings", {
    private _use = ["Land_i_Shop_01_V1_F", "Land_i_House_Big_02_V1_F", "Land_Cargo_HQ_V1_F", "Land_i_Stone_HouseBig_V1_F", "Land_i_House_Big_01_V1_F", "Land_Cargo20_military_green_F", "Land_Cargo_Patrol_V1_F", "Land_Cargo_Tower_V1_F", "Land_Mil_WallBig_4m_F", "Land_BluntRock_wallH"];
    private _objs = [(bk_lay get "targets") select { (_x select 0) in _use }] call (bk_lay get "row");
    {
        private _want = [["face", 0], ["over", 30]] select (_forEachIndex mod 2);
        private _all = [_x select 0] call (bk_lay get "throws");
        private _i = (_all findIf { (_x select 3) == (_want select 0) && { (_x select 5) == (_want select 1) } }) max 0;
        (_all select _i) params ["_o", "_aim", "_up"];
        private _f = [_o, _aim, _up] call (bk_lay get "fly");
        if (_f isNotEqualTo []) then { _flights pushBack [_o, _f] };
    } forEach _objs;
    [count _flights, "==", 10, "ten flights that touch something"] call skd_fnc_expect;
}] call skd_fnc_step;
// Every reading is taken before any is judged: [spacing, agh_lay_ms, landings, most ms of trace in a frame, frames of 1 ms
// and over, frames, longest wait of a rope, s, ropes later than 0.5 s].
private _judged = [];
{
    _x params ["_spacing", "_share", "_name", "_which", "_every"];
    [format ["%1 at %2 m, %3 ms a frame", _name, _spacing, _share], {
        private _f0 = diag_frameNo;
        private _t0 = diag_tickTime;
        waitUntil { diag_tickTime > _t0 + 2 };
        ["frames a second of the same scene without the trace", (diag_frameNo - _f0) / (diag_tickTime - _t0)] call skd_fnc_evidence;
        private _was = [agh_lay_spacing, agh_lay_ms];
        agh_lay_spacing = _spacing;
        agh_lay_ms = _share;
        agh_lay_log = [];
        private _landings = [_flights select _which, _every, _u] call (bk_lay get "land");
        private _log = +agh_lay_log;
        agh_lay_log = nil;
        agh_lay_spacing = _was select 0;
        agh_lay_ms = _was select 1;
        private _late = _landings apply {
            private _still = if (_x getOrDefault ["dropped", false]) then { _x get "stillAt" } else { _x get "landedAt" };
            [_x get "caught", _x getOrDefault ["dropped", false], (_x getOrDefault ["laidAt", 1e6]) - _still, _x get "units"]
        };
        private _trace = _log apply { _x select 0 };
        _trace sort false;
        ["the trace, ms a frame: frames, most, tenth most, mean", [count _trace, _trace param [0, -1], _trace param [9, -1], (_trace call BIS_fnc_arithmeticMean)]] call skd_fnc_evidence;
        ["the five dearest frames: ms trace, units, landings, let a hook fall, put a rope up, ms of the frame before, the dearest slice", ([_log, [], { _x select 0 }, "DESCEND"] call BIS_fnc_sortBy) select [0, 5]] call skd_fnc_evidence;
        private _len = _log apply { _x select 5 };
        ["frames a second while it traced, from the mean length of a frame, and the longest, ms", [1000 / (_len call BIS_fnc_arithmeticMean), selectMax _len]] call skd_fnc_evidence;
        // A frame's length is in the entry of the next one.
        private _long = [];
        { if (_forEachIndex > 0) then { private _was = _log select (_forEachIndex - 1); _long pushBack [_x select 5, _was select 3, _was select 4, _was select 0, _was select 7] } } forEach _log;
        ["the five longest frames: ms, let a hook fall, put a rope up, ms trace, ms making the hook that falls", ([_long, [], { _x select 0 }, "DESCEND"] call BIS_fnc_sortBy) select [0, 5]] call skd_fnc_evidence;
        ["ms of making each hook that falls", (_log select { _x select 3 }) apply { _x select 7 }] call skd_fnc_evidence;
        ["ms of putting each rope up on the server, p1's drawing in the same game not among them", (_log select { _x select 4 }) apply { _x select 8 }] call skd_fnc_evidence;
        ["each rope: caught, fell first, seconds from lying still until laid, units", _late] call skd_fnc_evidence;
        ["the server: frames a second", diag_fps] call skd_fnc_evidence;
        _judged pushBack [_spacing, _share, _name, selectMax _trace, { _x >= 1 } count _trace, count _trace, selectMax (_late apply { _x select 2 }), { (_x select 2) > 0.5 } count _late];
        [{ (_x select 2) > 100 } count _late, "==", 0, "every landing has its rope"] call skd_fnc_expect;
        // Drawn again, as each machine with a player draws it once: [m of rope with its coil, objects, ms of the pose, ms of the drawing].
        ["p1", { count agh_rope_drawn == (_this select 0) }, "p1 draws every rope", 10, [count _landings]] call skd_fnc_waitUntil;
        ["what drawing each rope costs p1: m, objects, ms working out the pose, ms drawing", ["p1", {
            agh_rope_list apply {
                bk_a = _x;
                [bk_a] call agh_fnc_ropeUndraw;
                bk_a setVariable ["agh_rope_laid", nil];
                private _pose = (diag_codePerformance [{ [bk_a] call agh_fnc_layPose }, [], 1]) select 0;
                private _draw = (diag_codePerformance [{ [bk_a] call agh_fnc_layDraw }, [], 1]) select 0;
                [bk_a getVariable "agh_length", count (bk_a getVariable ["agh_ropeDrawn", []]) - 1, _pose, _draw]
            }
        }] call skd_fnc_on] call skd_fnc_evidence;
        call (bk_lay get "clear");
        ["p1", { count agh_rope_drawn == 0 }, "p1 draws none of them", 10] call skd_fnc_waitUntil;
    }] call skd_fnc_step;
} forEach [
    [0.25, 0.45, "one hook alone", [1, 1], 0], [0.25, 0.45, "ten hooks within a second", [0, 10], 0.1], [0.25, 0.45, "ten hooks in one frame", [0, 10], 0],
    [0.5, 0.45, "one hook alone", [1, 1], 0], [0.5, 0.45, "ten hooks within a second", [0, 10], 0.1], [0.5, 0.45, "ten hooks in one frame", [0, 10], 0],
    [0.5, 0.25, "one hook alone", [1, 1], 0], [0.5, 0.25, "ten hooks within a second", [0, 10], 0.1], [0.5, 0.25, "ten hooks in one frame", [0, 10], 0]
];
["the bar of SPK-07: under 1 ms of trace in every frame, each rope within 0.5 s", {
    // A bar the spike misses is a reading, reported with the result (docs/milestones/m14.md).
    ["spacing, agh_lay_ms, landings, most ms of trace in a frame, frames of 1 ms and over, frames, longest wait of a rope, s, ropes later than 0.5 s", _judged] call skd_fnc_evidence;
    ["the readings that hold both bars", _judged select { (_x select 3) < 1 && { (_x select 6) <= 0.5 } }] call skd_fnc_evidence;
}] call skd_fnc_step;
