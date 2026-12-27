// @check PERF-02 With 20 ropes up at one place, a hook thrown and a hook fired beside them take under 2.0 ms a frame in flight, drawn with no simple object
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
// apart; p1 throws a long hook three times and fires one three times at the foot of the wall they hang on. In every frame
// of a flight the mod's own frame of that hook is timed, ahead of the mod's handler, whose move of a hook that is already
// in its place then costs nothing, and every frame is held to 18 ms with that timing inside it, longer than a display's 60
// frames a second, so what a frame takes beyond it is the engine's and the mod's work: a flight's frames against those
// before it give the whole cost, the engine's rope with it. A hook another machine threw, which waits at the end of its rope once
// it has touched, is drawn by the same code on p1's machine alone: a hook in flight whose rope p1's machine is told it did
// not make, its end moved between the drawings that are timed.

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

// Each frame on p1: [a hook flies, ms of the mod's frame of it, whether it is drawn by a simple object], and the frame's ms.
private _logStart = {
    ["p1", {
        bk_flyLog = [];
        bk_flyAt = diag_tickTime;
        bk_flyEh = addMissionEventHandler ["EachFrame", {
            private _t = diag_tickTime;
            private _l = (values agh_loose) select { (_x get "state") isEqualTo "flying" && { !isNull (_x get "proj") } };
            private _ms = -1;
            private _simple = false;
            if (_l isNotEqualTo []) then {
                _l = _l select 0;
                private _t1 = diag_tickTime;
                [_l] call agh_fnc_looseFrame;
                _ms = 1000 * (diag_tickTime - _t1);
                _simple = isSimpleObject (_l get "hook");
            };
            bk_flyLog pushBack [_ms >= 0, _ms, _simple, 1000 * (_t - bk_flyAt)];
            bk_flyAt = _t;
            while { diag_tickTime - _t < 0.018 } do { for "_i" from 0 to 20 do {} };
        }];
        true
    }] call skd_fnc_on;
    ["p1", { count bk_flyLog > 60 }, "60 frames before the flight are read", 20] call skd_fnc_waitUntil;
};
// Stops it and adds the flight to those read before it: [ms of the mod's frame of the hook, each frame; drawn by a simple
// object in any; ms a frame in flight; ms a frame in the 60 before the flight].
private _logStop = {
    params ["_all"];
    (["p1", {
        removeMissionEventHandler ["EachFrame", bk_flyEh];
        bk_flyEh = nil;
        private _first = bk_flyLog findIf { _x select 0 };
        if (_first < 0) exitWith { [[], false, [], []] };
        // A frame's own length is read in the frame after it; the first frame of a flight holds the making of its rope.
        private _own = [];
        private _fly = [];
        { if (_x select 0) then { _own pushBack (_x select 1); if (_forEachIndex > _first + 1) then { _fly pushBack (_x select 3) } } } forEach bk_flyLog;
        [_own, (bk_flyLog findIf { _x select 2 }) >= 0, _fly, (bk_flyLog select [(_first - 60) max 1, 59 min (_first - 1)]) apply { _x select 3 }]
    }] call skd_fnc_on) params ["_own", "_simple", "_fly", "_before"];
    (_all select 0) append _own;
    _all set [1, (_all select 1) || _simple];
    (_all select 2) append _fly;
    (_all select 3) append _before;
};
private _mean = { params ["_a"]; private _s = 0; { _s = _s + _x } forEach _a; _s / ((count _a) max 1) };
// The mean of the middle half: a frame reads in whole milliseconds, too coarse for a median, and a stray long frame of
// the machine's is not the flight's.
private _middle = { params ["_a"]; _a = +_a; _a sort true; private _q = floor (count _a / 4); [_a select [_q, count _a - 2 * _q]] call _mean };
private _judge = {
    params ["_what", "_log"];
    _log params ["_owns", "_simple", "_flies", "_befores"];
    private _own = [_owns] call _mean;
    private _fly = [_flies] call _middle;
    private _before = [_befores] call _middle;
    [format ["%1 [frames, ms the mod's frame of the hook, a simple object, ms a frame in flight, before, the cost]", _what], [count _owns, _own, _simple, _fly, _before, _fly - _before]] call skd_fnc_evidence;
    [count _flies, ">=", 15, format ["%1: the flights are read", _what]] call skd_fnc_expect;
    [_simple, "==", false, format ["%1: the hook is drawn with no simple object", _what]] call skd_fnc_expect;
    [_own, "<", 1.0, format ["%1: ms the mod's frame of the hook, a share of PERF-02's 2.0", _what]] call skd_fnc_expect;
    [_fly - _before, "<", 2.0, format ["%1: ms a frame in flight over one before it, the engine's work and the mod's (PERF-02)", _what]] call skd_fnc_expect;
};
private _thrown = [[], false, [], []];
private _fired = [[], false, [], []];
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

["another machine's hook that touched is drawn at its rope's end, among the ropes, at the same small cost", {
    (["p1", {
        params ["_at"];
        ([_at, 30] call agh_fnc_looseRope) params ["_end", "_rope"];
        private _p = createVehicleLocal ["agh_ammo_hook", ASLToATL _at, [], 0, "CAN_COLLIDE"];
        private _known = keys agh_loose;
        private _n = 40;
        private _ms = -1;
        private _off = -1;
        private _simple = true;
        isNil {
            [_p, "agh_hook_long", false] call agh_fnc_looseStart;
            private _key = ((keys agh_loose) - _known) param [0, -1];
            private _l = agh_loose getOrDefault [_key, createHashMap];
            if (count _l == 0) exitWith {};
            // Touched, as this machine sees it: its copy of the hook is gone.
            _l set ["proj", objNull];
            [_l] call agh_fnc_looseFrame;
            _simple = isSimpleObject (_l get "hook");
            private _move = { _end setPosASL (_at vectorAdd [0.03 * (_this % 7), 0, 0]) };
            private _t = diag_tickTime;
            for "_i" from 1 to _n do { _i call _move };
            private _own = diag_tickTime - _t;
            _t = diag_tickTime;
            for "_i" from 1 to _n do { _i call _move; [_l] call agh_fnc_looseFrame };
            _ms = 1000 * (diag_tickTime - _t - _own) / _n;
            private _h = _l get "hook";
            _off = (_h modelToWorldWorld [0, 0, 0.17 - ((boundingCenter _h) select 2)]) distance (_l get "eye");
            [_key] call agh_fnc_looseRemove;
        };
        deleteVehicle _p;
        ropeDestroy _rope;
        deleteVehicle _end;
        [_ms, _off, _simple]
    }, [(_scene get "belowA") vectorAdd [0, -1, 2]], 20] call skd_fnc_on) params ["_ms", "_off", "_simple"];
    ["ms a drawing of the waiting hook, m from its eye to the rope's end, a simple object", [_ms, _off, _simple]] call skd_fnc_evidence;
    [[_ms >= 0, _simple], "==", [true, false], "it is drawn, with no simple object"] call skd_fnc_expect;
    [_off, "~=", [0, 0.01], "its eye is at its rope's end"] call skd_fnc_expect;
    [_ms, "<", 1.0, "ms a drawing of it, on average over 40"] call skd_fnc_expect;
}] call skd_fnc_step;
