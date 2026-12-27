// @check PERF-02 With 20 ropes up at one place, a hook thrown and a hook fired beside them take under 2.0 ms a frame in flight
// @tags backend backend-m06 backend-perf backend-throw backend-gun PERF-02 PERF-05 ROPE-11 C18
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PERF-02 with PERF-05's ropes (docs/thrown-hook.md, "The loose rope"). The engine looks through every simple object in a
// square of the map each time one there is moved, and each segment of the game's rope that moves costs more the more
// objects stand near it, so a hook in flight costs more the more ropes stand where it flies. 20 long ropes hang 0.25 m
// apart; p1 throws a long hook three times and fires one three times at the foot of the wall they hang on. Every frame
// is held 18 ms by the check, longer than a display's 60 frames a second, on top of what the engine and the mod do in it:
// a flight's frames against those before it give the whole cost, the engine's rope and the mod's handler together. A hook
// another machine threw, which waits at the end of its rope once it has touched, is drawn by the same code on p1's machine
// alone: a hook in flight whose rope p1's machine is told it did not make, its end moved in each frame.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
[{ if (!isNil "bk_flyEh") then { removeMissionEventHandler ["EachFrame", bk_flyEh]; bk_flyEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["20 long ropes go up along the lip, 0.25 m apart", {
    ["server", {
        params ["_topZ"];
        for "_i" from 0 to 19 do {
            [[997.6 + _i * 0.25, 1038.76, _topZ], 180, agh_ropeLengthLong, "agh_placed_long", "placed"] call agh_fnc_ropeCreate;
        };
        true
    }, [_scene get "topZ"]] call skd_fnc_on;
    ["p1", { count (agh_rope_list select { !isNull _x }) == 20 }, "p1 lists the 20 ropes", 30] call skd_fnc_waitUntil;
}] call skd_fnc_step;

// The mod's handler goes once every hook lies still, and starts anew with the next.
private _allLie = { ["p1", { agh_loose_eh < 0 }, "every hook lies still on p1's machine", 20] call skd_fnc_waitUntil };
// Each frame on p1: [a hook flies, the frame's ms].
private _logStart = {
    call _allLie;
    ["p1", {
        bk_flyLog = [];
        bk_flyAt = diag_tickTime;
        bk_flyEh = addMissionEventHandler ["EachFrame", {
            private _t = diag_tickTime;
            private _flies = (values agh_loose) findIf { (_x get "state") isEqualTo "flying" && { !isNull (_x get "proj") } } >= 0;
            bk_flyLog pushBack [_flies, 1000 * (_t - bk_flyAt)];
            bk_flyAt = _t;
            while { diag_tickTime - _t < 0.018 } do { for "_i" from 0 to 20 do {} };
        }];
        true
    }] call skd_fnc_on;
    ["p1", { count bk_flyLog > 60 }, "60 frames before the flight are read", 20] call skd_fnc_waitUntil;
};
private _mean = { params ["_a"]; private _s = 0; { _s = _s + _x } forEach _a; _s / ((count _a) max 1) };
// The mean of the middle half: a frame reads in whole milliseconds, too coarse for a median, and a stray long frame of
// the machine's is not the flight's.
private _middle = { params ["_a"]; _a = +_a; _a sort true; private _q = floor (count _a / 4); [_a select [_q, count _a - 2 * _q]] call _mean };
// Stops it and adds the flight to those read before it: [frames, ms a frame in flight, in the 60 frames before it, the cost].
// The missed hook and its rope are then taken away, as the engine still works on a rope that lies among others.
private _logStop = {
    params ["_all"];
    (["p1", {
        removeMissionEventHandler ["EachFrame", bk_flyEh];
        bk_flyEh = nil;
        private _first = bk_flyLog findIf { _x select 0 };
        if (_first < 0) exitWith { [[], []] };
        // A frame's own length is read in the frame after it; the first frame of a flight holds the making of its rope.
        private _fly = [];
        { if (_x select 0 && { _forEachIndex > _first + 1 }) then { _fly pushBack (_x select 1) } } forEach bk_flyLog;
        [_fly, (bk_flyLog select [(_first - 60) max 1, 59 min (_first - 1)]) apply { _x select 1 }]
    }] call skd_fnc_on) params ["_fly", "_before"];
    _fly = [count _fly, [_fly] call _middle];
    _before = [_before] call _middle;
    _all pushBack [_fly select 0, _fly select 1, _before, (_fly select 1) - _before];
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
    ["p1", { count agh_loose == 0 }, "p1 has no loose rope left", 10] call skd_fnc_waitUntil;
};
private _judge = {
    params ["_what", "_flights"];
    [format ["%1, each flight [frames, ms a frame in flight, before, the cost]", _what], _flights] call skd_fnc_evidence;
    [selectMin (_flights apply { _x select 0 }), ">=", 5, format ["%1: every flight is read", _what]] call skd_fnc_expect;
    [[_flights apply { _x select 3 }] call _mean, "<", 2.0, format ["%1: ms a frame in flight over one before it, the engine's work and the mod's, on average over three (PERF-02)", _what]] call skd_fnc_expect;
};
private _thrown = [];
private _fired = [];
private _target = [_scene] call (bk_gun get "faceTarget");
_target set [2, (_scene get "ground") + 2];

["p1 throws a hook three times at the wall the ropes hang on", {
    [(_scene get "belowA") vectorAdd [0, -8, 0], 0] call (bk_throw get "stand");
    for "_i" from 1 to 3 do {
        call _logStart;
        ["agh_hook_long", _target, 45] call (bk_throw get "decideP1");
        [_thrown] call _logStop;
    };
}] call skd_fnc_step;

["p1 fires a hook at it three times", {
    ["p1", _scene, 12] call (bk_gun get "stand");
    for "_i" from 1 to 3 do {
        ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
        ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "p1 holds the loaded gun", 10, [_p1]] call skd_fnc_waitUntil;
        call _logStart;
        ["p1", _target] call (bk_gun get "shoot");
        [_fired] call _logStop;
    };
}] call skd_fnc_step;

["both flights stay under PERF-02's bar", {
    ["thrown", _thrown] call _judge;
    ["fired", _fired] call _judge;
}] call skd_fnc_step;

["another machine's hook that touched is drawn where its rope is drawn to start, among the ropes, at the same small cost", {
    call _allLie;
    private _at = (_scene get "belowA") vectorAdd [0, -1, 2];
    ["p1", { bk_farMade = [_this select 0, 30] call agh_fnc_looseRope; true }, [_at]] call skd_fnc_on;
    ["p1", { (bk_farMade select 0) in (nearestObjects [ASLToAGL (_this select 0), ["agh_loose_end"], 5]) }, "p1's machine finds the rope's end", 10, [_at]] call skd_fnc_waitUntil;
    private _made = ["p1", {
        params ["_at"];
        bk_farMade params ["_end"];
        private _p = createVehicleLocal ["agh_ammo_hook", ASLToATL _at, [], 0, "CAN_COLLIDE"];
        private _known = keys agh_loose;
        bk_farLog = [];
        bk_farKey = -1;
        isNil {
            // Ahead of the mod's own handler, so the move is made in the call that is timed.
            bk_flyEh = addMissionEventHandler ["EachFrame", {
                _thisArgs params ["_end", "_at"];
                private _l = agh_loose getOrDefault [bk_farKey, createHashMap];
                if (count _l == 0) exitWith {};
                private _h = _l get "hook";
                private _was = getPosWorld _h;
                _end setPosASL (_at vectorAdd [0.05 * ((count bk_farLog) % 7), 0, 0]);
                private _t = diag_tickTime;
                [_l] call agh_fnc_looseFrame;
                private _ms = 1000 * (diag_tickTime - _t);
                bk_farLog pushBack [_ms, (_h modelToWorldWorld [0, 0, 0.17 - ((boundingCenter _h) select 2)]) distance (getPosASLVisual ((ropeSegments ((ropes _end) select 0)) select 0)), (getPosWorld _h) distance _was, isSimpleObject _h, isObjectHidden _h];
            }, [_end, _at]];
            [_p, "agh_hook_long", false] call agh_fnc_looseStart;
            bk_farKey = ((keys agh_loose) - _known) param [0, -1];
            private _l = agh_loose getOrDefault [bk_farKey, createHashMap];
            // Touched, as this machine sees it: its copy of the hook is gone.
            if (count _l > 0) then { _l set ["proj", objNull] };
        };
        deleteVehicle _p;
        bk_farKey >= 0
    }, [_at]] call skd_fnc_on;
    [_made, "==", true, "p1's machine has a hook whose rope it did not make"] call skd_fnc_expect;
    ["p1", { count bk_farLog >= 60 }, "60 frames of the waiting hook are read", 10] call skd_fnc_waitUntil;
    (["p1", {
        removeMissionEventHandler ["EachFrame", bk_flyEh];
        bk_flyEh = nil;
        [bk_farKey] call agh_fnc_looseRemove;
        bk_farMade params ["_end", "_rope"];
        ropeDestroy _rope;
        deleteVehicle _end;
        private _moved = bk_farLog select { (_x select 2) > 0.01 };
        private _s = 0;
        { _s = _s + (_x select 0) } forEach _moved;
        [_s / ((count _moved) max 1), count _moved, selectMax ((bk_farLog select { !(_x select 4) }) apply { _x select 1 }), (bk_farLog findIf { _x select 3 }) >= 0]
    }] call skd_fnc_on) params ["_ms", "_n", "_off", "_simple"];
    ["ms a frame of the waiting hook that moved it, those frames, m from its eye, while it shows, to where its rope is drawn to start at the most, a simple object", [_ms, _n, _off, _simple]] call skd_fnc_evidence;
    [_n, ">=", 20, "the hook follows its rope's end"] call skd_fnc_expect;
    [_off, "~=", [0, 0.01], "its eye is where its rope is drawn to start"] call skd_fnc_expect;
    [_ms, "<", 1.0, "ms the mod's frame of it"] call skd_fnc_expect;
    [_simple, "==", false, "it is drawn with no simple object"] call skd_fnc_expect;
}] call skd_fnc_step;
