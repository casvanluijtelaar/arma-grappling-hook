// @check PERF-02 Among 20 ropes of 100 m down a drop of 99 m: what the ropes at rest, the held rope, the climb by hand, motor and slide, the swing and a hook in flight cost and how they go
// @tags backend backend-m07 backend-perf PERF-02 PERF-01 PERF-05 CLB-01 CLB-04 CLB-11 CLB-14 GUN-07 ROPE-11 AUTH-06
// @setups sp-cba
// @timeout 900

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// What no other test covers: a climb on more than 18 m of rope, and any hook in flight with a rope longer than 30 m. The
// other tests of PERF-02 and PERF-05 hang their ropes down a stack of containers 18.5 m high, where the held rope's hanging
// part is 18 m; here it is 99. Two towers of 53 m stand in one another, the upper one 46 m up, so that their
// north faces make one drop of 99 m. The cost of a flight is the length of its frames over that of the frames before it,
// each frame held 18 ms on top of what is done in it, so that a display's 60 frames a second hide none of it.
// The readings it was first run for are in docs/milestones/m07.md.

call skd_lib_backend_rope;
call skd_lib_backend_swing;
call skd_lib_backend_lay;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_swing get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
[{
    agh_ropeLengthRound = _this select 0;
    if (!isNil "bk_flyEh") then { removeMissionEventHandler ["EachFrame", bk_flyEh]; bk_flyEh = nil };
}, [agh_ropeLengthRound], "p1"] call skd_fnc_cleanup;
agh_ropeLengthRound = 100;

private _lip = [];
private _ground = 0;
["the two towers", {
    ["p1", { bk_life = environmentEnabled; enableEnvironment [false, bk_life select 1] }] call skd_fnc_on;
    [{ enableEnvironment bk_life }, [], "p1"] call skd_fnc_cleanup;
    // Three towers wide to the climber's left, for the walk along the wall.
    {
        _x params ["_dx", "_z"];
        private _o = ["Land_MultistoryBuilding_03_F", [1200 + _dx, 2600, _z], 0] call skd_fnc_create;
        _o enableSimulationGlobal false;
        _o setDir 0;
        _o setPosATL [1200 + _dx, 2600, _z];
    } forEach [[0, 0], [0, 46], [22.9, 0], [22.9, 46], [45.8, 0], [45.8, 46]];
    _ground = getTerrainHeightASL [1200, 2620];
    ["p1", { (([[1200, 2617.16, 130], [1200, 2617.16, 60]] call (bk_lay get "ray")) isNotEqualTo []) }, "the upper tower stands", 20] call skd_fnc_waitUntil;
    private _top = ([[1200, 2617.16, _ground + 130], [1200, 2617.16, _ground + 50]] call (bk_lay get "ray")) select 0;
    private _face = ([[1200, 2622, (_top select 2) - 0.1], [1200, 2610, (_top select 2) - 0.1]] call (bk_lay get "ray")) select 0;
    _lip = [1200, _face select 1, _top select 2];
    ["the lip", _lip] call skd_fnc_evidence;
    [(_lip select 2) - _ground, "~=", [99, 1], "the drop is 99 m"] call skd_fnc_expect;
}] call skd_fnc_step;

// Each frame on p1 is held 18 ms and its length kept, with what the loose ropes of this machine do in it: "" for nothing,
// else the state of the first.
private _logStart = {
    params ["_frames"];
    ["p1", {
        bk_flyLog = [];
        bk_flyRope = [];
        bk_flyAt = diag_tickTime;
        bk_flyEh = addMissionEventHandler ["EachFrame", {
            private _t = diag_tickTime;
            private _l = (values agh_loose) param [0, createHashMap];
            if (count _l > 0 && { bk_flyRope isEqualTo [] }) then { private _r = _l get "rope"; bk_flyRope = [ropeLength _r, count ropeSegments _r] };
            bk_flyLog pushBack [_l getOrDefault ["state", ""], 1000 * (_t - bk_flyAt)];
            bk_flyAt = _t;
            while { diag_tickTime - _t < 0.018 } do { for "_i" from 0 to 20 do {} };
        }];
        true
    }] call skd_fnc_on;
    ["p1", { count bk_flyLog > (_this select 0) }, "the frames are read", 60, [_frames]] call skd_fnc_waitUntil;
};
private _logStop = { ["p1", { removeMissionEventHandler ["EachFrame", bk_flyEh]; bk_flyEh = nil; [bk_flyLog, bk_flyRope] }] call skd_fnc_on };
// The mean of the middle half: a frame reads in whole milliseconds, too coarse for a median, and a stray long frame of the
// machine's is not the mod's.
private _middle = {
    params ["_a"];
    if (_a isEqualTo []) exitWith { -1 };
    _a = +_a;
    _a sort true;
    private _q = floor (count _a / 4);
    (_a select [_q, count _a - 2 * _q]) call BIS_fnc_arithmeticMean
};
private _frame = {
    params ["_what"];
    [150] call _logStart;
    private _ms = [((call _logStop) select 0) select [2] apply { _x select 1 }] call _middle;
    [_what + ": ms a frame, 18 of them held", _ms] call skd_fnc_evidence;
    _ms
};

// [rope] call _takeDown: takes the rope down and returns the longest frame after it, ms. The engine looks through every
// simple object near one it deletes, so that frame grows with the ropes beside it.
private _takeDown = {
    params ["_a"];
    bk_long = 0;
    private _eh = addMissionEventHandler ["EachFrame", { bk_long = bk_long max (1000 * diag_deltaTime) }];
    isNil { [_a, "retrieved"] call agh_fnc_ropeRemove };
    private _t = diag_tickTime;
    waitUntil { diag_tickTime > _t + 0.5 };
    removeMissionEventHandler ["EachFrame", _eh];
    round bk_long
};
private _ropes = [];
["20 ropes of 100 m go up along the lip, 0.25 m apart, and lie at rest", {
    ["p1", [1198, 2632, _ground], 180] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    private _was = ["no rope"] call _frame;
    for "_i" from 0 to 19 do { _ropes pushBack ([_lip vectorAdd [_i * 0.25 - 2.4, 0, 0], 0, 100, "agh_gunhook_long", "gun"] call (bk_rope get "put")) };
    ["p1", { count agh_rope_drawn == 20 }, "p1 draws the 20 ropes", 30] call skd_fnc_waitUntil;
    private _parts = _ropes apply { [_x] call { params ["_a"]; private _p = _a getVariable "agh_parts"; [count _p, ((_p select 0) select 0 select 2) - ((_p select 0) select 1 select 2)] } };
    ["each rope: parts, m of its first", _parts] call skd_fnc_evidence;
    private _objs = ["p1", { (values agh_rope_drawn) apply { count (_x get "laid") } }] call skd_fnc_on;
    ["objects of each rope", _objs] call skd_fnc_evidence;
    [selectMax _objs, "<=", 20, "objects of a rope that hangs straight (PERF-01)"] call skd_fnc_expect;
    ["p1", { [agh_rope_drawEh, agh_lay_eh, agh_loose_eh] }, "==", [-1, -1, -1], "no script runs for them (PERF-01)", 10] call skd_fnc_expectOn;
    private _with = ["20 ropes at rest"] call _frame;
    ["20 ropes at rest: ms a frame more than none", _with - _was] call skd_fnc_evidence;
    private _down = [_ropes deleteAt 19] call _takeDown;
    [_down, "<", 50, "one of the 20 taken down: the longest frame, ms (PERF-01)"] call skd_fnc_expect;
    _ropes pushBack ([_lip vectorAdd [2.35, 0, 0], 0, 100, "agh_gunhook_long", "gun"] call (bk_rope get "put"));
}] call skd_fnc_step;

["the entries of all 20 come in one frame, as to a player who joins", {
    isNil { { [_x] call agh_fnc_ropeUndraw } forEach _ropes; agh_rope_list = agh_rope_list - _ropes };
    ["p1", { count agh_rope_drawn == 0 && { diag_deltaTime < 0.05 } }, "p1 draws none", 20] call skd_fnc_waitUntil;
    bk_long = 0;
    bk_most = 0;
    bk_had = 0;
    private _eh = addMissionEventHandler ["EachFrame", {
        bk_long = bk_long max (1000 * diag_deltaTime);
        bk_most = bk_most max (count agh_rope_drawn - bk_had);
        bk_had = count agh_rope_drawn;
    }];
    isNil { { [_x] call agh_fnc_clRopeAppeared } forEach _ropes };
    ["p1", { count agh_rope_drawn == 20 }, "p1 draws the 20 ropes again", 20] call skd_fnc_waitUntil;
    private _f = diag_frameNo;
    waitUntil { diag_frameNo > _f + 3 };
    removeMissionEventHandler ["EachFrame", _eh];
    [bk_most, "==", 1, "ropes drawn in one frame, at most"] call skd_fnc_expect;
    [bk_long, "<", 50, "the longest frame while they are drawn, ms (PERF-01)"] call skd_fnc_expect;
}] call skd_fnc_step;

private _a = _ropes select 2;
// ms of a drawing of the held rope with all of it moved, on average over 40, as PERF-05-a-climb-among-twenty-ropes takes it,
// ms a frame of the swing with its keep-out and the look for what the body is in, and what p1 hangs on.
private _held = {
    params ["_what"];
    private _r = ["p1", {
        params ["_a"];
        private _key = netId _a;
        private _hang = ((agh_rope_drawn get _key) get "moving") - [objNull];
        private _n = 40;
        private _ms = 0;
        private _swing = 0;
        isNil {
            private _t = diag_tickTime;
            for "_i" from 1 to _n do { { _x setPosWorld ((getPosWorld _x) vectorAdd [0.03, 0, 0]) } forEach _hang };
            private _own = diag_tickTime - _t;
            _t = diag_tickTime;
            for "_i" from 1 to _n do {
                (agh_rope_drawn get _key) set ["hip", [0, 0, 0]];
                (agh_rope_drawn get _key) set ["at", -1];
                { _x setPosWorld ((getPosWorld _x) vectorAdd [0.03, 0, 0]) } forEach _hang;
                [_a] call agh_fnc_ropeDraw;
            };
            _ms = 1000 * (diag_tickTime - _t - _own) / _n;
            private _m = createHashMap;
            { _m set [_x, _y] } forEach agh_climb_hold;
            _m set ["passed", []];
            _m deleteAt "passLook";
            _m set ["lenRate", -agh_speedUp];
            _t = diag_tickTime;
            for "_i" from 1 to 200 do {
                [_m, 1 / 60] call agh_fnc_swingStep;
                [_m, (_m get "hang") vectorAdd [0, 0, -1]] call agh_fnc_bodyPass;
            };
            _swing = 1000 * (diag_tickTime - _t) / 200;
        };
        [agh_climb_hold get "len", count _hang, _ms, _swing]
    }, [_a], 40] call skd_fnc_on;
    [_r select 1, ">", 0, _what + ": the held part is drawn"] call skd_fnc_expect;
    [_r select 2, "<", 1.3, _what + ": ms a drawing of the held rope (PERF-02)"] call skd_fnc_expect;
    [format ["%1: m of rope above the hip, objects of the held part, ms a drawing of it (PERF-02: 1.30), ms a frame of the swing, its keep-out and what the body is in (0.3)", _what], _r] call skd_fnc_evidence;
    _r
};
// [input, metres] of a climb: [m of rope a second, stamina a second, load].
private _go = {
    params ["_input", "_metres"];
    ["p1", {
        params ["_input", "_metres"];
        player setStamina 60;
        // The engine cuts what is set to what the load leaves, some frames later.
        private _f = diag_frameNo;
        waitUntil { diag_frameNo > _f + 10 };
        private _s = getStamina player;
        private _l = agh_climb_hold get "len";
        private _t = time;
        bk_rangeOff = 0;
        [player, _input] call agh_fnc_setClimbInput;
        waitUntil {
            if (isNil "agh_climb_hold") exitWith { true };
            bk_rangeOff = bk_rangeOff max abs ((agh_climb_hold get "len") - ((agh_climb_hold get "anchor") getVariable ["agh_rope_above", -1]));
            abs ((agh_climb_hold get "len") - _l) >= _metres || { time - _t > 60 }
        };
        private _took = time - _t;
        private _gone = if (isNil "agh_climb_hold") then { -1 } else { abs ((agh_climb_hold get "len") - _l) };
        private _lost = _s - getStamina player;
        [player, "none"] call agh_fnc_setClimbInput;
        [_gone / _took, _lost / _took, _took, _gone, load player, _s, bk_rangeOff]
    }, [_input, _metres], 90] call skd_fnc_on
};

["p1 gets on at the foot with the gun in hand: the held rope at its bottom, middle and top", {
    ["p1", { [_this select 0] call (call skd_lib_backend_gun get "arm") }, [_p1], 30] call skd_fnc_on;
    ["p1", (_lip vectorAdd [0.2 - 2.4 + 0.3, 0.7, 0]) select [0, 2] vectorAdd [0, 0, _ground], 180] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    private _on = ["p1", { [player, _this select 0] call (call skd_lib_backend_swing get "getOn") }, [_a], 30] call skd_fnc_on;
    [_on, "==", true, "p1 is on its rope"] call skd_fnc_expect;
    ["m of rope above the hip at the top and at the bottom", ["p1", { [agh_climb_hold get "lenTop", agh_climb_hold get "lenMax"] }] call skd_fnc_on] call skd_fnc_evidence;
    ["at the bottom"] call _held;
    ["p1", { [player, (agh_climb_hold get "len") - 3, 10] call (call skd_lib_backend_swing get "toLen") }, [], 60] call skd_fnc_on;
    private _still = ["p1 holds still 3 m up"] call _frame;
    ["p1", { [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _climbing = ["p1 climbs by the motor, the rope above and below drawn in each frame"] call _frame;
    ["p1", { [player, "none"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    ["climbing: ms a frame more than holding still", _climbing - _still] call skd_fnc_evidence;
}] call skd_fnc_step;

["the climb by the motor, by hand and by a slide", {
    private _what = ": m a second, stamina a second, s, m, load, stamina at the start, the most the server's length of rope lay behind the climber's, m";
    ["motor, up" + _what, ["up", 15] call _go] call skd_fnc_evidence;
    ["motor, down" + _what, ["down", 5] call _go] call skd_fnc_evidence;
    ["p1", { player selectWeapon primaryWeapon player; true }] call skd_fnc_on;
    ["p1", { currentWeapon player isEqualTo primaryWeapon player && { !(agh_climb_hold get "motor") } }, "p1 holds the rifle", 15] call skd_fnc_waitUntil;
    ["by hand, up" + _what, ["up", 12] call _go] call skd_fnc_evidence;
    ["by hand, down" + _what, ["down", 5] call _go] call skd_fnc_evidence;
    // To the top, as fast as the tool takes a climber.
    ["p1", { [player, 50, 10] call (call skd_lib_backend_swing get "toLen") }, [], 60] call skd_fnc_on;
    ["in the middle"] call _held;
    ["p1", { [player, 3, 10] call (call skd_lib_backend_swing get "toLen") }, [], 60] call skd_fnc_on;
    ["near the top"] call _held;
    ["a slide" + _what, ["slide", 60] call _go] call skd_fnc_evidence;
}] call skd_fnc_step;

["the walk along the wall and the swing on 90 m of rope", {
    ["p1", { [player, 90, 10] call (call skd_lib_backend_swing get "toLen") }, [], 60] call skd_fnc_on;
    private _walk = ["p1", {
        player setStamina 60;
        private _top = (agh_climb_hold get "part") get "way" select 0;
        private _t = time;
        private _far = 0;
        private _farAt = 0;
        [player, "left"] call agh_fnc_setSideInput;
        waitUntil {
            if (isNil "agh_climb_hold") exitWith { true };
            private _d = (agh_climb_hold get "hang") distance2D _top;
            if (_d > _far + 0.05) then { _far = _d; _farAt = time - _t };
            time - _t > 45
        };
        private _lost = getStamina player;
        if (isNil "agh_climb_hold") exitWith { [_far, _farAt, _lost, "off the rope"] };
        [player, "none"] call agh_fnc_setSideInput;
        [_far, _farAt, _lost, agh_climb_hold get "wall"]
    }, [], 60] call skd_fnc_on;
    ["the walk: m to the side, at s, stamina left after 45 s, m to the wall at its end", _walk] call skd_fnc_evidence;
    private _on = ["p1", { !isNil "agh_climb_hold" }] call skd_fnc_on;
    [_on, "==", true, "p1 is still on the rope"] call skd_fnc_expect;
    private _back = ["p1", {
        private _top = (agh_climb_hold get "part") get "way" select 0;
        private _t = time;
        private _log = [];
        private _next = 0;
        waitUntil {
            if (time - _t >= _next) then { _next = _next + 2; _log pushBack [round (time - _t), (agh_climb_hold get "hang") distance2D _top] };
            agh_climb_hold get "atRest" || { time - _t > 20 }
        };
        [time - _t, _log]
    }, [], 60] call skd_fnc_on;
    ["let go of the walk: s until at rest, and every 2 s how far to the side", _back] call skd_fnc_evidence;
}] call skd_fnc_step;

["p1 lets go", {
    ["p1", { player call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 30] call skd_fnc_waitUntil;
    ["p1", { player call (call skd_lib_backend_rope get "stopKeepAlive"); player call (call skd_lib_backend_rope get "heal") }] call skd_fnc_on;
}] call skd_fnc_step;

// p1 fires the gun from back m off at the ropes' wall, up m above the ground, three times with the length given. Each shot
// is [frames in flight, ms a frame of them over the frames before, frames from the touch until its rope is up, ms a frame of
// them, m and segments of its loose rope].
private _shots = {
    params ["_what", "_length", "_back", "_up"];
    agh_ropeLengthRound = _length;
    ["p1", [1203, 2617.2 + _back, _ground], 180] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    private _out = [];
    for "_i" from 1 to 3 do {
        ["p1", { [_this select 0] call (call skd_lib_backend_gun get "arm") }, [_p1], 30] call skd_fnc_on;
        [60] call _logStart;
        (["p1", [1200, 2617, _ground + _up]] call (bk_gun get "shoot")) params ["", "", "_anchors"];
        ["p1", { count agh_loose == 0 }, "the loose rope has gone", 20] call skd_fnc_waitUntil;
        (call _logStop) params ["_log", "_rope"];
        private _first = _log findIf { (_x select 0) isNotEqualTo "" };
        private _before = [(_log select [(_first - 60) max 1, 59 min (_first - 1)]) apply { _x select 1 }] call _middle;
        // The first frame of a flight holds the making of its rope, and a frame's length is read in the one after it.
        private _late = _log select [_first + 2];
        private _fly = (_late select { (_x select 0) isEqualTo "flying" }) apply { _x select 1 };
        private _lie = (_late select { !((_x select 0) in ["", "flying"]) }) apply { _x select 1 };
        _out pushBack [count _fly, ([_fly] call _middle) - _before, count _lie, ([_lie] call _middle) - _before, _rope, (_log select (_first + 1)) select 1];
        ["server", { { [_x, "retrieved"] call agh_fnc_ropeRemove } forEach _this; true }, _anchors] call skd_fnc_on;
    };
    [_what + ": each shot: frames in flight, ms a frame more, frames until its rope is up, ms a frame more, [m, segments], ms of the frame that makes the rope", _out] call skd_fnc_evidence;
    private _mean = (_out apply { _x select 1 }) call BIS_fnc_arithmeticMean;
    [_mean, "<", 2, _what + ": ms a frame in flight, on average (PERF-02)"] call skd_fnc_expect;
};
["the gun's hook in flight beside the 20 ropes, with 30 m and 100 m of rope", {
    ["30 m of rope, from 12 m", 30, 12, 2] call _shots;
    ["100 m of rope, from 12 m", 100, 12, 2] call _shots;
    ["100 m of rope, from 55 m", 100, 55, 20] call _shots;
}] call skd_fnc_step;
["the same with no rope up beside it", {
    private _downs = _ropes apply { [_x] call _takeDown };
    ["each of the 20 taken down, one after the other: the longest frame, ms", _downs] call skd_fnc_evidence;
    [selectMax _downs, "<", 50, "the longest frame of any of them, ms (PERF-01)"] call skd_fnc_expect;
    ["p1", { count agh_rope_drawn == 0 }, "p1 draws none", 20] call skd_fnc_waitUntil;
    ["100 m of rope alone, from 55 m", 100, 55, 20] call _shots;
}] call skd_fnc_step;
