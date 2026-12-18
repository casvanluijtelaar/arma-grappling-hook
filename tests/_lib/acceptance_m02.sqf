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
// position ASL (the unit's feet), stamina, frame, on rope (agh_onRope not null), mission time].
// The mission time is the game's own, in which its stamina runs: a stutter hardly moves it. Also keeps
// acc_m02_moved, the tick p1 last moved faster than 0.05 m/s, and acc_m02_restT, the swing's
// time since then, so "still" can tell rest. Both read time as the swing does: a frame longer
// than 0.05 s counts as 0.05 s (spec/04-functional-requirements.md, section 1, "The climber's
// swing"), so a stutter of p1's machine is neither read as rest nor as a slow move. Every frame
// longer than 0.05 s goes into acc_m02_longs as [tick at its end, its time], for evidence.
_m set ["log", {
    acc_m02_log = [];
    acc_m02_longs = [];
    acc_m02_moved = diag_tickTime;
    acc_m02_restT = 0;
    if (!isNil "acc_m02_logEh") then { removeMissionEventHandler ["EachFrame", acc_m02_logEh] };
    acc_m02_logEh = addMissionEventHandler ["EachFrame", {
        private _p = getPosASL player;
        private _t = diag_tickTime;
        if (count acc_m02_log > 0) then {
            private _l = acc_m02_log select (count acc_m02_log - 1);
            private _dt = _t - (_l select 0);
            if (_dt > 0) then {
                private _f = _dt min 0.05;
                if (_dt > 0.05) then { acc_m02_longs pushBack [_t, _dt] };
                if (((_p distance (_l select 2)) / _f) > 0.05) then {
                    acc_m02_moved = _t;
                    acc_m02_restT = 0;
                } else {
                    acc_m02_restT = acc_m02_restT + _f;
                };
            };
        };
        if (count acc_m02_log < 20000) then {
            acc_m02_log pushBack [_t, player getVariable ["agh_climbState", "OFF"], _p, getStamina player, diag_frameNo, !isNull (player getVariable ["agh_onRope", objNull]), time];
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

// (p1) Gives p1 back the stamina of a rested soldier: a session's reset does not, and a check
// before may have climbed it out of breath. Stamina on a rope is the game's own (CLB-04), so it
// may be set on the rope or off it. Returns the stamina.
_m set ["rested", {
    player setFatigue 0;
    player setStamina 60;
    getStamina player
}];

// (p1) Whether p1 has been at rest for 1 s of the swing's time: its speed under 0.05 m/s (CLB-14).
// Needs "log".
_m set ["still", { acc_m02_restT > 1 }];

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
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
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
    [[100, 125.6, _top]] call ((call skd_lib_acceptance_m02) get "cleanupAt");
}];

// (body) Registers the cleanup on p1 that, once p1 is off any rope, retrieves every rope left
// from _pos ASL, a point within the reach of them.
_m set ["cleanupAt", {
    params ["_pos"];
    [{
        params ["_pos"];
        // M00's cleanup puts p1 at the foot of the face in the same moment; this one goes after
        // it, and tries again until the ropes are down, at most five times. It takes down only
        // the ropes up as the check ends: it runs on for seconds, into the next check, whose
        // ropes and p1 it must leave alone.
        [_pos, allMissionObjects "agh_anchor"] spawn {
            params ["_pos", "_ropes"];
            private _t = diag_tickTime;
            waitUntil { isNull (player getVariable ["agh_onRope", objNull]) || { diag_tickTime - _t > 6 } };
            for "_i" from 1 to 5 do {
                _ropes = _ropes select { !isNull _x };
                if (_ropes isNotEqualTo []) then {
                    private _w = diag_tickTime;
                    waitUntil { diag_tickTime - _w > 0.6 };
                    {
                        if (!isNull _x) then {
                            player setPosASL _pos;
                            [player, _x] call agh_fnc_retrieve;
                        };
                    } forEach _ropes;
                };
            };
        };
    }, [_pos], "p1"] call skd_fnc_cleanup;
}];

// (body) The free hang: at [130, 140] a VR block on the ground and on it another, 3 m further
// south, so the upper 9 m of a rope placed on the upper block's south lip hangs down its face,
// and the lower 9 m hangs 3.4 m out from the lower block's face, with no wall within the wall
// reach. p1 places the long hook there and gets on from the top, AT_TOP. Registers the
// cleanups. Returns [top ASL, anchor, ground ASL].
_m set ["freeHang", {
    private _acc = call skd_lib_acceptance_m02;
    private _g = getTerrainHeightASL [130, 128];
    ["Land_VR_Block_04_F", [130, 140, _g]] call (_acc get "make");
    ["Land_VR_Block_04_F", [130, 137, _g + 9]] call (_acc get "make");
    private _top = _g + 18;
    call ((call skd_lib_acceptance_m00) get "cleanup");
    [[130, 130.4, _g]] call (_acc get "cleanupAt");
    private _anchor = [[130, 132.6, _top], 180, "agh_placed_long", "Place hook (30 m)"] call (_acc get "putUpAt");
    [[130, 132.6, _top], 180] call (_acc get "getOnAt");
    [_top, _anchor, _g]
}];

// (body) p1, at _pos ASL facing _dir with the placed hook _item, chooses the place action
// _title. Returns the anchor once p1 has the rope's state.
_m set ["putUpAt", {
    params ["_pos", "_dir", "_item", "_title"];
    private _unit = ["p1"] call skd_fnc_player;
    ["p1", { call ((call skd_lib_acceptance_m00) get "kit"); player removeItems "agh_placed_long"; player removeItems "agh_placed_short"; player addItem (_this select 0); (_this select 0) in items player }, "==", true, format ["p1 carries %1", _item], 10, [_item]] call skd_fnc_expectOn;
    private _n = ["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on;
    ["p1", _pos, _dir] call skd_fnc_place;
    ["p1", _unit, _title, 10] call skd_fnc_useAction;
    ["server", { count (allMissionObjects "agh_anchor") > (_this select 0) }, "the server has the rope up", 10, [_n]] call skd_fnc_waitUntil;
    private _anchor = ["server", { private _a = allMissionObjects "agh_anchor"; _a select (count _a - 1) }] call skd_fnc_on;
    ["p1", { !isNil {(_this select 0) getVariable "agh_holder"} }, "p1 has the rope's state", 10, [_anchor]] call skd_fnc_waitUntil;
    _anchor
}];

// (body) p1, healed and standing still, is put at _pos facing _dir and chooses "Get on rope".
_m set ["getOnAt", {
    params ["_pos", "_dir"];
    private _unit = ["p1"] call skd_fnc_player;
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands still before it is put at the rope", 15] call skd_fnc_waitUntil;
    ["p1", _pos, _dir] call skd_fnc_place;
    // The menu works out the rope in reach at most five times a second (docs/placed-rope.md). Put
    // there from another rope in one frame, as no player moves, p1 waits out that 0.2 s and more,
    // so the menu asks for the rope p1 stands at: asked within it, the menu asked for the rope p1
    // was put away from, 30 m off, and was refused outOfReach (r-20261218-140214-27).
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 0.5 }, "the menu has worked out the rope in reach since p1 was put there", 3, [_t]] call skd_fnc_waitUntil;
    // Each change of p1's climb state, rope, state and place from the action on, and the mod's
    // refusals and holder changes, for the evidence when p1 does not get on.
    ["p1", {
        acc_m02_getOn = [];
        if (!isNil "acc_m02_getOnEvs") then { { _x call CBA_fnc_removeEventHandler } forEach acc_m02_getOnEvs };
        acc_m02_getOnEvs = ["agh_refused", "agh_holderChanged"] apply { [_x, [_x, compile format ["acc_m02_getOn pushBack [diag_tickTime, '%1', _this]", _x]] call CBA_fnc_addEventHandler] };
        if (!isNil "acc_m02_getOnEh") then { removeMissionEventHandler ["EachFrame", acc_m02_getOnEh] };
        acc_m02_getOnEh = addMissionEventHandler ["EachFrame", {
            private _r = [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull]), animationState player];
            if (count acc_m02_getOn < 200 && { acc_m02_getOn isEqualTo [] || { ((acc_m02_getOn select (count acc_m02_getOn - 1)) select 1) isNotEqualTo _r } }) then { acc_m02_getOn pushBack [diag_tickTime, _r, getPosASL player] };
        }];
        true
    }] call skd_fnc_on;
    ["p1", _unit, "Get on rope", 10] call skd_fnc_useAction;
    private _on = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" }, "p1 is on the rope", 10] call skd_fnc_tryWaitUntil;
    private _log = ["p1", {
        removeMissionEventHandler ["EachFrame", acc_m02_getOnEh];
        acc_m02_getOnEh = nil;
        { _x call CBA_fnc_removeEventHandler } forEach acc_m02_getOnEvs;
        acc_m02_getOnEvs = nil;
        acc_m02_getOn
    }] call skd_fnc_on;
    if (!_on) then {
        ["get on: from the action on, [tick, [climb state, on a rope, state], feet ASL] at each change, and [tick, event, arguments] for each agh_refused and agh_holderChanged", _log] call skd_fnc_evidence;
        ["get on: the ropes up, [anchor ASL, holder]", ["server", { (allMissionObjects "agh_anchor") apply { [getPosASL _x, _x getVariable "agh_holder"] } }] call skd_fnc_on] call skd_fnc_evidence;
        // The same ask made by the function the action calls (6.5), for the rope nearest p1: whether
        // the server refuses the rope p1 stands at, or the action asked for another.
        ["p1", {
            acc_m02_direct = [];
            acc_m02_directEv = ["agh_refused", { acc_m02_direct pushBack _this }] call CBA_fnc_addEventHandler;
            private _a = (allMissionObjects "agh_anchor") apply { [(getPosASL _x) distance (getPosASL player), _x] };
            _a sort true;
            [player, (_a select 0) select 1] call agh_fnc_getOn;
            true
        }] call skd_fnc_on;
        private _d = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" }, "p1 is on the rope by agh_fnc_getOn", 5] call skd_fnc_tryWaitUntil;
        ["get on: asked by agh_fnc_getOn for the nearest rope, [on it within 5 s, refusals]", [_d, ["p1", { ["agh_refused", acc_m02_directEv] call CBA_fnc_removeEventHandler; acc_m02_direct }] call skd_fnc_on]] call skd_fnc_evidence;
    };
    [_on, "==", true, "p1 is on the rope within 10 s of choosing Get on rope"] call skd_fnc_expect;
}];

// (body) p1 pushes off with the push off key (agh_pushOff, pressed by its mod and action names)
// while the keys _held are held down, and the swing is read from p1's log over _secs s.
// Returns [tick of the press, "swing" of it].
_m set ["push", {
    params [["_held", []], ["_secs", 6]];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    { ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey } forEach _held;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 s of the swing pass", _secs], _secs + 10, [_t0, _secs]] call skd_fnc_waitUntil;
    { ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey } forEach _held;
    private _s = ["p1", { [_this select 0] call ((call skd_lib_acceptance_m02) get "swing") }, [_t0]] call skd_fnc_on;
    [_t0, _s]
}];

// (p1) The push off or swing in the log from _t0 to _t1, read against the face of M00's scene:
// [out at the start (m, the unit's origin and the hip above it from the face), the farthest out beyond that, s from _t0 to the
// farthest, s from _t0 until back within 0.05 m of the start, the nearest the origin came to the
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
// [tick, position ASL (visual)], at most 20000 rows. A watcher's view (MP-06): the body is drawn
// round that point, and a let go leaves it where it is (m02-suite.md).
_m set ["watch", {
    params ["_unit"];
    acc_m02_seen = [];
    acc_m02_seenUnit = _unit;
    if (!isNil "acc_m02_seenEh") then { removeMissionEventHandler ["EachFrame", acc_m02_seenEh] };
    acc_m02_seenEh = addMissionEventHandler ["EachFrame", {
        if (count acc_m02_seen < 20000) then {
            acc_m02_seen pushBack [diag_tickTime, getPosASLVisual acc_m02_seenUnit];
        };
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

// (any) Starts logging, each frame on this machine, where it draws the parts of _unit's body
// from its feet to its hands: in acc_m02_limbs, [tick, [[selection, position ASL (visual)], ...]]
// for the hands, the feet, the head, the pelvis and the chest (spine3), at most 20000 rows.
_m set ["limbs", {
    params ["_unit"];
    acc_m02_limbs = [];
    acc_m02_limbsUnit = _unit;
    if (!isNil "acc_m02_limbsEh") then { removeMissionEventHandler ["EachFrame", acc_m02_limbsEh] };
    acc_m02_limbsEh = addMissionEventHandler ["EachFrame", {
        private _u = acc_m02_limbsUnit;
        if (count acc_m02_limbs < 20000) then {
            acc_m02_limbs pushBack [diag_tickTime, ["lefthand", "righthand", "leftfoot", "rightfoot", "head", "pelvis", "spine3"] apply { [_x, _u modelToWorldVisualWorld (_u selectionPosition _x)] }];
        };
    }];
    true
}];

// (any) Ends "limbs" and returns, over its frames, the least of _code over every part, with
// the part and the tick: _code takes a position ASL and gives how far it lies out of a surface
// (negative inside it). Returns [least, selection, tick, frames].
_m set ["limbsStop", {
    params ["_code"];
    if (!isNil "acc_m02_limbsEh") then { removeMissionEventHandler ["EachFrame", acc_m02_limbsEh] };
    acc_m02_limbsEh = nil;
    private _least = [1e9, "", 0];
    {
        private _t = _x select 0;
        { private _d = (_x select 1) call _code; if (_d < (_least select 0)) then { _least = [_d, _x select 0, _t] } } forEach (_x select 1);
    } forEach acc_m02_limbs;
    _least + [count acc_m02_limbs]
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

// (body) The opening of US-070: at [160, 140] a VR block on the ground and another 2.5 m above
// it, their south faces one plane, y = 134.75, so a gap 2.5 m high and 10.5 m wide runs into the
// wall between them, its floor the lower block's top, 9 m above the ground. The long hook is
// placed on the upper block's lip. Returns [ground ASL, top ASL, face plane y].
_m set ["opening", {
    private _acc = call skd_lib_acceptance_m02;
    private _g = getTerrainHeightASL [160, 130];
    ["Land_VR_Block_04_F", [160, 140, _g]] call (_acc get "make");
    ["Land_VR_Block_04_F", [160, 140, _g + 11.5]] call (_acc get "make");
    call ((call skd_lib_acceptance_m00) get "cleanup");
    [[160, 133.9, _g]] call (_acc get "cleanupAt");
    private _top = _g + 20.5;
    [[160, 135.6, _top], 180, "agh_placed_long", "Place hook (30 m)"] call (_acc get "putUpAt");
    [_g, _top, 134.75]
}];

// (body) In the opening's scene, p1 gets on at the top, hangs with its feet 0.3 m above the gap,
// pushes off and 0.3 s later slides until its feet are 0.7 m above the gap's floor, and lets go
// once _letGoWhen holds of p1, the unit's origin with the hip straight above it, round which the body
// is drawn and which a let go leaves where it is: "in", inside the face plane and moving in; "out",
// 0.5 m outside it and moving out, having been inside 0.5 m of it. The _watchers start watching _unit once p1 hangs above
// the gap, so what they see is the swing and the landing, not the get on at the top. Returns
// [[p1, its speed in, the furthest in it had swung] at the let go, where p1 landed, the fall's hits].
_m set ["swingIn", {
    params ["_letGoWhen", "_g", "_top", "_FY", ["_watchers", []], ["_unit", objNull]];
    [[160, 135.6, _top], 180] call ((call skd_lib_acceptance_m02) get "getOnAt");
    [_g + 11.5 + 0.3] call ((call skd_lib_acceptance_m02) get "holdAt");
    { [_x, { [_this select 0] call ((call skd_lib_acceptance_m02) get "watch") }, [_unit]] call skd_fnc_on } forEach _watchers;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 0.3 }, "0.3 s pass", 5, [_t0]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_z", "_letGoWhen", "_FY"];
        [_z, "slide"] call ((call skd_lib_acceptance_m02) get "feetTo");
        acc_m02_lg = [_letGoWhen, _FY, getPosASL player, [], -1e9];
        acc_m02_lgEh = addMissionEventHandler ["EachFrame", {
            acc_m02_lg params ["_when", "_FY", "_last", "", "_most"];
            private _p = getPosASL player;
            private _in = (_p select 1) - _FY;
            private _dy = (_p select 1) - (_last select 1);
            acc_m02_lg set [2, _p];
            if (_dy > 0 || { _most > -1e8 }) then { _most = _most max _in; acc_m02_lg set [4, _most] };
            if (isNil "acc_m02_goEh" && { (_when isEqualTo "in" && { _in > 0 && { _dy > 0 } }) || { _when isEqualTo "out" && { _most > -0.5 && { _in <= -0.5 && { _dy < 0 } } } } }) then {
                acc_m02_lg set [3, [_p, _dy / (diag_deltaTime max 0.001), _most]];
                [player] call agh_fnc_letGo;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
            };
        }];
        true
    }, [_g + 9 + 0.7, _letGoWhen, _FY]] call skd_fnc_on;
    ["p1", { (acc_m02_lg select 3) isNotEqualTo [] }, format ["p1 swings %1 and lets go", _letGoWhen], 12] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop"); [acc_m02_lg select 3, getPosASL player, call ((call skd_lib_acceptance_m00) get "hits")] }] call skd_fnc_on
}];

_m
