// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M02, compiled on every machine as skd_lib_acceptance_m02.
// `call skd_lib_acceptance_m02` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/climbing.md, docs/placed-rope.md and the stories
// (tests/acceptance/docs/m02-suite.md says how the suite climbs, swings and reads a swing).
//
// The scene is M00's (skd_lib_acceptance_m00): two VR blocks stacked into a face 18 m high at
// [100, 130], its south face the plane y = FY. A climber faces north, at the face; their right is
// east. Keys marked (body) run in a check's body; (p1) on p1's machine; (any) on any machine.

private _m = createHashMap;

_m set ["FY", 124.75];

// (any) How far a point lies out from the face of M00's scene, m.
_m set ["out", { 124.75 - (_this select 1) }];

// (p1) Starts logging p1 each frame, in acc_m02_log, at most 20000 rows: [tick, climb state,
// position ASL (the unit's feet), stamina, frame, on rope (agh_onRope not null)]. Also keeps
// acc_m02_moved, the tick p1 last moved faster than 0.05 m/s, so "still" can tell rest.
_m set ["log", {
    acc_m02_log = [];
    acc_m02_moved = diag_tickTime;
    if (!isNil "acc_m02_logEh") then { removeMissionEventHandler ["EachFrame", acc_m02_logEh] };
    acc_m02_logEh = addMissionEventHandler ["EachFrame", {
        private _p = getPosASL player;
        private _t = diag_tickTime;
        if (count acc_m02_log > 0) then {
            private _l = acc_m02_log select (count acc_m02_log - 1);
            private _dt = _t - (_l select 0);
            if (_dt > 0 && { ((_p distance (_l select 2)) / _dt) > 0.05 }) then { acc_m02_moved = _t };
        };
        if (count acc_m02_log < 20000) then {
            acc_m02_log pushBack [_t, player getVariable ["agh_climbState", "OFF"], _p, getStamina player, diag_frameNo, !isNull (player getVariable ["agh_onRope", objNull])];
        };
    }];
    true
}];

// (p1) Ends the log.
_m set ["logStop", {
    if (!isNil "acc_m02_logEh") then { removeMissionEventHandler ["EachFrame", acc_m02_logEh] };
    acc_m02_logEh = nil;
    true
}];

// (p1) Whether p1 has been at rest for 1 s: its speed under 0.05 m/s (CLB-14). Needs "log".
_m set ["still", { diag_tickTime - acc_m02_moved > 1 }];

// (p1) The rows of the log from tick _t0 on.
_m set ["since", {
    params ["_t0", ["_t1", 1e12]];
    acc_m02_log select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } }
}];

// (p1) Climbs, as the climb and slide keys do (agh_fnc_setClimbInput), until p1's feet are at
// _z ASL, and stops there: an EachFrame handler sets the input to none in the frame they pass it,
// or when the climb stops at the top, the end or the ground. _how is "up", "down" or "slide";
// "" picks up or slide.
_m set ["feetTo", {
    params ["_z", ["_how", ""]];
    private _now = (getPosASL player) select 2;
    private _up = _z > _now;
    if (_how isEqualTo "") then { _how = ["slide", "up"] select _up };
    acc_m02_goal = [_z, _up];
    if (!isNil "acc_m02_goEh") then { removeMissionEventHandler ["EachFrame", acc_m02_goEh] };
    acc_m02_goEh = addMissionEventHandler ["EachFrame", {
        acc_m02_goal params ["_z", "_up"];
        private _f = (getPosASL player) select 2;
        private _s = player getVariable ["agh_climbState", "OFF"];
        if ([_f <= _z, _f >= _z] select _up || { _s in ["AT_TOP", "AT_END", "OFF"] }) then {
            if (_s isNotEqualTo "OFF") then { [player, "none"] call agh_fnc_setClimbInput };
            removeMissionEventHandler ["EachFrame", _thisEventHandler];
            acc_m02_goEh = nil;
        };
    }];
    [player, _how] call agh_fnc_setClimbInput;
    true
}];

// (body) p1, on the rope, climbs or slides until its feet are at _z ASL, and comes to rest there.
_m set ["holdAt", {
    params ["_z", ["_how", ""]];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { _this call ((call skd_lib_acceptance_m02) get "feetTo") }, [_z, _how]] call skd_fnc_on;
    ["p1", { isNil "acc_m02_goEh" }, format ["p1 climbs to feet at %1 m ASL", _z], 90] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest on the rope", 20] call skd_fnc_waitUntil;
    ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on
}];

// (body) The scene, the long rope placed from the top and p1 on it from the top, AT_TOP. Returns
// [top, anchor]. Registers M00's cleanup, which lets go and retrieves every rope after the check.
_m set ["onRope", {
    private _m0 = call skd_lib_acceptance_m00;
    call (_m0 get "cleanup");
    private _top = call (_m0 get "scene");
    private _anchor = [_top] call (_m0 get "putUp");
    [_top] call (_m0 get "getOnTop");
    [_top, _anchor]
}];

// (body) Registers the cleanup on p1 that retrieves every rope left from the top of M00's face,
// _top ASL, within the reach to get on from the top, for a rope whose foot is out of reach of
// the ground, once p1 is off any rope. M00's "cleanup" retrieves from the foot of the face.
_m set ["cleanupTop", {
    params ["_top"];
    [{
        params ["_top"];
        // M00's cleanup puts p1 at the foot of the face in the same moment; this one goes after
        // it, and tries again until the ropes are down, at most five times.
        [_top] spawn {
            params ["_top"];
            private _t = diag_tickTime;
            waitUntil { isNull (player getVariable ["agh_onRope", objNull]) || { diag_tickTime - _t > 6 } };
            for "_i" from 1 to 5 do {
                if (allMissionObjects "agh_anchor" isNotEqualTo []) then {
                    private _w = diag_tickTime;
                    waitUntil { diag_tickTime - _w > 0.6 };
                    {
                        player setPosASL [100, 125.6, _top];
                        [player, _x] call agh_fnc_retrieve;
                    } forEach (allMissionObjects "agh_anchor");
                };
            };
        };
    }, [_top], "p1"] call skd_fnc_cleanup;
}];

// (p1) The push off or swing in the log from _t0 to _t1, read against the face of M00's scene:
// [out at the start (m, the feet from the face), the farthest out beyond that, s from _t0 to the
// farthest, s from _t0 until back within 0.05 m of the start, the nearest the feet came to the
// face, the most along the face from the start (m, signed by the larger side), the feet's height
// at the start and at the end, the fastest away from the face over 0.2 s after they were back,
// rows]. "back" is -1 when they did not come back.
_m set ["swing", {
    params ["_t0", ["_t1", 1e12]];
    private _rows = acc_m02_log select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } };
    if (count _rows < 3) exitWith { [0, 0, 0, -1, 0, 0, 0, 0, 0, count _rows] };
    private _o = { 124.75 - ((_this select 2) select 1) };
    private _d0 = (_rows select 0) call _o;
    private _x0 = ((_rows select 0) select 2) select 0;
    private _peak = _d0; private _ip = 0; private _min = 1e9; private _side = 0;
    {
        private _d = _x call _o;
        if (_d > _peak) then { _peak = _d; _ip = _forEachIndex };
        _min = _min min _d;
        private _s = ((_x select 2) select 0) - _x0;
        if (abs _s > abs _side) then { _side = _s };
    } forEach _rows;
    private _ib = -1;
    for "_i" from _ip to (count _rows - 1) do { if (_ib < 0 && { ((_rows select _i) call _o) <= _d0 + 0.05 }) then { _ib = _i } };
    private _away = 0;
    if (_ib >= 0) then {
        for "_i" from _ib to (count _rows - 1) do {
            private _j = _i;
            while { _j < count _rows - 1 && { ((_rows select _j) select 0) - ((_rows select _i) select 0) < 0.2 } } do { _j = _j + 1 };
            private _dt = ((_rows select _j) select 0) - ((_rows select _i) select 0);
            if (_dt >= 0.15) then { _away = _away max ((((_rows select _j) call _o) - ((_rows select _i) call _o)) / _dt) };
        };
    };
    [_d0, _peak - _d0, ((_rows select _ip) select 0) - _t0, if (_ib < 0) then { -1 } else { ((_rows select _ib) select 0) - _t0 }, _min, _side, ((_rows select 0) select 2) select 2, ((_rows select (count _rows - 1)) select 2) select 2, _away, count _rows]
}];

// (p1) The largest change of a frame's step, m, in the log from _t0 to _t1 (MP-06's "no jump",
// as SPK-08 reads it): |step(n) - step(n-1)| over consecutive frames, and the largest step.
_m set ["jumps", {
    params ["_t0", ["_t1", 1e12]];
    private _rows = acc_m02_log select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } };
    private _big = 0; private _step = 0;
    for "_i" from 2 to (count _rows - 1) do {
        private _a = ((_rows select (_i - 1)) select 2) vectorDiff ((_rows select (_i - 2)) select 2);
        private _b = ((_rows select _i) select 2) vectorDiff ((_rows select (_i - 1)) select 2);
        _big = _big max (vectorMagnitude (_b vectorDiff _a));
        _step = _step max (vectorMagnitude _b);
    };
    [_big, _step, count _rows]
}];

// (any) Starts logging, each frame on this machine, where it draws p1's unit: in acc_m02_seen,
// [tick, position ASL (visual)], at most 20000 rows. A watcher's view (MP-06).
_m set ["watch", {
    params ["_unit"];
    acc_m02_seen = [];
    acc_m02_seenUnit = _unit;
    if (!isNil "acc_m02_seenEh") then { removeMissionEventHandler ["EachFrame", acc_m02_seenEh] };
    acc_m02_seenEh = addMissionEventHandler ["EachFrame", {
        if (count acc_m02_seen < 20000) then { acc_m02_seen pushBack [diag_tickTime, getPosASLVisual acc_m02_seenUnit] };
    }];
    true
}];

// (any) Ends "watch" and returns, over the frames logged while the unit moved faster than
// 0.3 m/s, [the largest change of a frame's step, the largest step, frames, fps].
_m set ["watchStop", {
    if (!isNil "acc_m02_seenEh") then { removeMissionEventHandler ["EachFrame", acc_m02_seenEh] };
    acc_m02_seenEh = nil;
    private _r = acc_m02_seen;
    private _big = 0; private _step = 0; private _n = 0;
    for "_i" from 2 to (count _r - 1) do {
        private _dt = ((_r select _i) select 0) - ((_r select (_i - 1)) select 0);
        private _b = ((_r select _i) select 1) vectorDiff ((_r select (_i - 1)) select 1);
        if (_dt > 0 && { (vectorMagnitude _b) / _dt > 0.3 }) then {
            private _a = ((_r select (_i - 1)) select 1) vectorDiff ((_r select (_i - 2)) select 1);
            _big = _big max (vectorMagnitude (_b vectorDiff _a));
            _step = _step max (vectorMagnitude _b);
            _n = _n + 1;
        };
    };
    private _span = if (count _r > 1) then { ((_r select (count _r - 1)) select 0) - ((_r select 0) select 0) } else { 0 };
    [_big, _step, _n, if (_span > 0) then { (count _r) / _span } else { 0 }]
}];

// (any) How far the rope this machine draws for _anchor lies from the server's rope _pose: the
// largest distance from a drawn point to the nearest posed point and back (MP-01).
_m set ["apart", {
    params ["_anchor", "_pose"];
    private _pts = _anchor getVariable ["agh_ropeDrawn", []];
    if (_pts isEqualTo [] || { _pose isEqualTo [] }) exitWith { 1e9 };
    private _far = 0;
    { private _p = _x; private _d = 1e9; { _d = _d min (_p distance _x) } forEach _pose; _far = _far max _d } forEach _pts;
    { private _p = _x; private _d = 1e9; { _d = _d min (_p distance _x) } forEach _pts; _far = _far max _d } forEach _pose;
    _far
}];

// (p1) Whether the scroll-menu action _title is offered to p1 now, as M00's "offered" reads it.
_m set ["offered", { _this call ((call skd_lib_acceptance_m00) get "offered") }];

// (any) Listens to agh_refused on this machine, as another mod may: acc_m02_refused holds
// [tick, arguments] for each raise, until "unlisten".
_m set ["listen", {
    acc_m02_refused = [];
    if (isNil "acc_m02_refusedEh") then {
        acc_m02_refusedEh = ["agh_refused", { acc_m02_refused pushBack [diag_tickTime, _this] }] call CBA_fnc_addEventHandler;
    };
    true
}];
_m set ["unlisten", {
    if (!isNil "acc_m02_refusedEh") then { ["agh_refused", acc_m02_refusedEh] call CBA_fnc_removeEventHandler; acc_m02_refusedEh = nil };
    true
}];

// (body) Sets the CBA setting _name to _value on the server for the check, and registers the
// cleanup that puts it back. Waits until p1 reads the new value.
_m set ["setting", {
    params ["_name", "_value"];
    private _was = ["server", { missionNamespace getVariable (_this select 0) }, [_name]] call skd_fnc_on;
    ["server", { [_this select 0, _this select 1, 1, "server"] call CBA_settings_fnc_set; true }, [_name, _value]] call skd_fnc_on;
    [{ [_this select 0, _this select 1, 1, "server"] call CBA_settings_fnc_set }, [_name, _was], "server"] call skd_fnc_cleanup;
    ["p1", { missionNamespace getVariable (_this select 0) }, "==", _value, format ["p1 reads %1 as %2", _name, _value], 5, [_name]] call skd_fnc_expectOn;
    _was
}];

// (p1) Gives p1 a load: empties the inventory but the uniform, then fills a backpack with
// magazines until `load player` reaches _target or nothing more fits. Returns `load player`.
_m set ["load", {
    params ["_target"];
    removeBackpack player;
    if (_target <= 0) exitWith { load player };
    player addBackpack "B_Carryall_mcamo";
    private _n = 0;
    while { load player < _target && { _n < 200 } && { player canAddItemToBackpack "130Rnd_338_Mag" } } do { player addItemToBackpack "130Rnd_338_Mag"; _n = _n + 1 };
    while { load player < _target && { _n < 400 } && { player canAddItemToVest "30Rnd_65x39_caseless_mag" } } do { player addItemToVest "30Rnd_65x39_caseless_mag"; _n = _n + 1 };
    load player
}];

// (body) Builds _class at _pos ASL facing _dir, made on the server with skd_fnc_create, and
// waits until p1's machine has it in place. Returns the object.
_m set ["make", {
    params ["_class", "_pos", ["_dir", 0]];
    private _o = [_class, _pos, _dir] call skd_fnc_create;
    ["p1", {
        params ["_id", "_pos"];
        private _o = _id call BIS_fnc_objectFromNetId;
        !isNull _o && { ((getPosASL _o) distance _pos) < 0.3 }
    }, format ["p1 has the %1 in place", _class], 15, [_o call BIS_fnc_netId, getPosASL _o]] call skd_fnc_waitUntil;
    _o
}];

_m
