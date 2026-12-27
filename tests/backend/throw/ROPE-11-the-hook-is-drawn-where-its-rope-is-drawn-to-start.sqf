// @check ROPE-11 A thrown and a fired hook are drawn where their rope is drawn to start in every frame, and fly on to where they touched before what takes their place shows
// @tags backend backend-m06 backend-throw backend-gun ROPE-11 C18 US-076 GUN-06 THR-03
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-11 and US-076 as a player sees them (docs/thrown-hook.md, "The loose rope"). The engine draws a rope in flight
// some 0.1 s of its travel behind the end ropeEndPosition reads, so what is read here is what is drawn: the place the
// rope's first segment is drawn at (getPosASLVisual), from which the segment's model runs down the rope, and the eye of
// each bare hook that shows, as each frame is drawn. A miss and a catch, thrown and fired: from the hook's first frame
// until a second after it touched, one hook shows in every frame, the hook in flight or what took its place; the hook in
// flight is within 0.05 m of the drawn rope's start in every frame the rope is drawn; it never goes back along its way;
// it comes to within 0.5 m of the place its rope's end was held at, and what it flies in one more frame, before what takes
// its place shows (M06-015); from the first drawn rope on one rope shows in every frame, the loose one or, after a catch,
// the hanging one, but for one frame at the swap; the hanging rope shows with all of its objects, within FB-01's second;
// and once it touched it goes on to what takes its place in steps no faster than three times its flight, as the engine
// draws the rope's start the last bit to its end in one frame, but for the 0.2 m a missed hook is laid out from what it
// touched: a hook put there in one step, 1 m from a throw's drawn hook and 4 m from a gun's, goes four times as fast. In
// the first frames of a rope the engine draws it nowhere, which reads as the map's origin or a place on the way from
// there: the first drawn start is one no further from the rope's end than that has gone.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
[{ if (!isNil "bk_drawnEh") then { removeMissionEventHandler ["Draw3D", bk_drawnEh]; bk_drawnEh = nil } }, [], "p1"] call skd_fnc_cleanup;

// Each frame p1 draws, from the first with a hook in flight: [time, the state of its loose rope, eyes of the flying hooks
// that show, eyes of the missed hooks that show, how many new lip hooks show, where the rope is drawn to start or [], its
// end, the frame's time, [segments of new hanging ropes that show, all of them, points it says it draws them through]].
private _logStart = {
    ["p1", {
        bk_drawnLog = [];
        bk_drawnHad = allMissionObjects "agh_hook_holder";
        bk_drawnRopes = keys agh_rope_drawn;
        bk_drawnL = createHashMap;
        bk_drawnFrom = [];
        bk_drawnEh = addMissionEventHandler ["Draw3D", {
            if (count bk_drawnL == 0) then { bk_drawnL = (values agh_loose) param [(values agh_loose) findIf { (_x get "state") isEqualTo "flying" }, createHashMap] };
            if (count bk_drawnL == 0 || { count bk_drawnLog > 600 }) exitWith {};
            private _eye = { _this modelToWorldVisualWorld [0, 0, 0.17 - ((boundingCenter _this) select 2)] };
            private _hook = bk_drawnL get "hook";
            private _fly = ([_hook] select { !isNull _x && { !isObjectHidden _x } }) apply { _x call _eye };
            private _lie = ((allMissionObjects "agh_hook_holder") select { !(_x in bk_drawnHad) && { !isObjectHidden _x } }) apply { (getPosASLVisual _x) vectorAdd ((vectorUpVisual _x) vectorMultiply 0.17) };
            private _lip = { private _h = (agh_rope_drawn get _x) select 6; !(_x in bk_drawnRopes) && { !isNull _h } && { !isObjectHidden _h } } count keys agh_rope_drawn;
            private _r = bk_drawnL get "rope";
            private _start = [];
            private _end = [];
            if (!isNull _r) then {
                _end = AGLToASL ((ropeEndPosition _r) select 0);
                _start = getPosASLVisual ((ropeSegments _r) select 0);
                if (bk_drawnFrom isEqualTo []) then { bk_drawnFrom = [_end, false] };
                if ((_start distance _end) > ([((bk_drawnFrom select 0) distance _end) + 1, 25] select (bk_drawnFrom select 1))) then { _start = [] } else { bk_drawnFrom set [1, true] };
            };
            private _hung = [0, 0, 0];
            {
                if !(_x in bk_drawnRopes) then {
                    _y params ["_a", "_hang", "_coils", "", "_coil"];
                    private _objs = _hang + (_coils select [0, _coil]);
                    _hung = [{ !isObjectHidden _x } count _objs, count _objs, count (_a getVariable ["agh_ropeDrawn", []])];
                };
            } forEach agh_rope_drawn;
            bk_drawnLog pushBack [time, bk_drawnL get "state", _fly, _lie, _lip, _start, _end, diag_deltaTime, _hung];
        }];
        true
    }] call skd_fnc_on;
};
// Stops it, a second after the last frame of the hook in flight, and judges it.
private _judge = {
    params ["_what", "_catch"];
    ["p1", {
        private _i = bk_drawnLog findIf { (_x select 1) isNotEqualTo "flying" && { (_x select 2) isEqualTo [] } };
        _i >= 0 && { time - ((bk_drawnLog select _i) select 0) > 1 }
    }, format ["%1: a second has gone since the hook in flight went", _what], 15] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_catch"];
        removeMissionEventHandler ["Draw3D", bk_drawnEh];
        bk_drawnEh = nil;
        private _shown = [];
        private _off = 0;
        private _joined = 0;
        private _back = 0;
        private _step = 0;
        private _after = 0;
        private _behind = 0;
        private _last = [];
        private _lastFly = [];
        private _way = [];
        private _swap = -1;
        private _left = -1;
        private _lastStep = 0;
        private _both = 0;
        private _none = 0;
        private _part = 0;
        private _touched = -1;
        private _hungAt = -1;
        {
            _x params ["_t", "_state", "_fly", "_lie", "_lip", "_start", "_end", "", "_hung"];
            if (_touched < 0 && { _state isNotEqualTo "flying" }) then { _touched = _t };
            _hung params ["_hangs", "_all", "_pts"];
            if (_hangs > 0 && { _hungAt < 0 }) then { _hungAt = _t };
            if (_hangs > 0 && { _end isNotEqualTo [] }) then { _both = _both + 1 };
            if (_joined > 0 && { _hangs == 0 } && { _end isEqualTo [] }) then { _none = _none + 1 };
            if (_hangs != 0 && { _hangs != _all } || { (_hangs > 0) isNotEqualTo (_pts > 0) }) then { _part = _part + 1 };
            _shown pushBackUnique (count _fly + count _lie + _lip);
            if (_fly isNotEqualTo []) then {
                private _at = _fly select 0;
                if (_start isNotEqualTo []) then {
                    _joined = _joined + 1;
                    _off = _off max (_at distance _start);
                    _behind = _behind max (_at distance _end);
                };
                if (_lastFly isNotEqualTo []) then {
                    private _d = _at vectorDiff (_lastFly select 0);
                    // Its way is the way its rope's end went meanwhile, while that moved.
                    private _w = _end vectorDiff (_lastFly select 1);
                    if (_state isEqualTo "flying" && { vectorMagnitude _w > 0.05 }) then { _back = _back max -(_d vectorDotProduct (vectorNormalized _w)) };
                    private _dt = (_t - (_lastFly select 2)) max 0.001;
                    _lastStep = vectorMagnitude _d;
                    if (_state isEqualTo "flying") then { _step = _step max (vectorMagnitude _d / _dt) } else { _after = _after max (vectorMagnitude _d / _dt) };
                };
                _lastFly = [_at, _end, _t];
            } else {
                if (_swap < 0 && { _lastFly isNotEqualTo [] }) then {
                    _left = (((_lastFly select 0) distance (_lastFly select 1)) - _lastStep) max 0;
                    _swap = ((((_lastFly select 0) distance ([(_lie + [[0, 0, 0]]) select 0, _lastFly select 1] select _catch)) - 0.2) max 0) / ((_t - (_lastFly select 2)) max 0.001);
                };
            };
        } forEach bk_drawnLog;
        [count bk_drawnLog, _joined, _shown, _off, _behind, _back, _step, _after, _swap, _left, _both, _none, _part, _hungAt - _touched]
    }, [_catch]] call skd_fnc_on;
    [format ["%1: frames, frames a hook flies with its rope drawn, hooks shown in a frame, furthest from the hook to the rope's drawn start m, to the end a script reads m, furthest back in a frame m, fastest in flight m/s, once it touched m/s, in the step from the last place it is drawn to the missed hook or, caught, to where its rope ended, less 0.2 m, m/s, m it had left to fly beyond one more frame's, frames with a loose and a hanging rope, with neither, with part of the hanging rope, s from the touch to the hanging rope", _what], _r] call skd_fnc_evidence;
    _r params ["", "_joined", "_shown", "_off", "", "_back", "_step", "_after", "_swap", "_left", "_both", "_none", "_part", "_hungAfter"];
    [_joined, ">=", 5, format ["%1: the flight is read", _what]] call skd_fnc_expect;
    [_shown, "==", [1], format ["%1: one hook shows in every frame", _what]] call skd_fnc_expect;
    [_off, "<=", 0.05, format ["%1: the hook is drawn where its rope is drawn to start", _what]] call skd_fnc_expect;
    [_back, "<=", 0.05, format ["%1: the drawn hook never goes back", _what]] call skd_fnc_expect;
    [_after max _swap, "<=", 3 * _step, format ["%1: the drawn hook makes no jump once it touched, nor to what takes its place", _what]] call skd_fnc_expect;
    [_left, "<=", 0.5, format ["%1: the drawn hook has flown in before what takes its place shows", _what]] call skd_fnc_expect;
    [_both, "<=", 1, format ["%1: the loose rope and the hanging one never show together", _what]] call skd_fnc_expect;
    [_part, "==", 0, format ["%1: the hanging rope shows whole or not at all", _what]] call skd_fnc_expect;
    if (_catch) then {
        [_none, "<=", 1, format ["%1: a rope shows in every frame", _what]] call skd_fnc_expect;
        [_hungAfter, "~=", [0.5, 0.5], format ["%1: the rope hangs within a second of the touch", _what]] call skd_fnc_expect;
    };
};
private _face = [_scene] call (bk_gun get "faceTarget");
private _arm = {
    ["p1", _scene, 12] call (bk_gun get "stand");
    ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "p1 holds the loaded gun", 10, [_p1]] call skd_fnc_waitUntil;
};

["a throw onto open ground", {
    private _open = _scene get "open";
    [_open, 0] call (bk_throw get "stand");
    call _logStart;
    (["agh_hook_short", _open vectorAdd [0, 9, 0], 45] call (bk_throw get "decideP1")) params ["", "_dec"];
    [_dec select 2, "==", "miss", "the throw onto open ground misses"] call skd_fnc_expect;
    ["a miss, thrown", false] call _judge;
}] call skd_fnc_step;

["a throw that catches", {
    [(_scene get "belowA") vectorAdd [0, -6, 0], 0] call (bk_throw get "stand");
    call _logStart;
    (["agh_hook_long", _face, 20] call (bk_throw get "decideP1")) params ["", "_dec"];
    [_dec select 2, "==", "catch", "the throw at the face catches"] call skd_fnc_expect;
    ["a catch, thrown", true] call _judge;
}] call skd_fnc_step;

["a shot low into the stack's face", {
    call _arm;
    call _logStart;
    (["p1", [_face select 0, _face select 1, (_scene get "ground") + 3]] call (bk_gun get "shoot")) params ["", "_dec"];
    [_dec select 2, "==", "miss", "the shot low on the face misses"] call skd_fnc_expect;
    ["a miss, fired", false] call _judge;
}] call skd_fnc_step;

["a shot that catches", {
    call _arm;
    call _logStart;
    (["p1", _face] call (bk_gun get "shoot")) params ["", "_dec"];
    [_dec select 2, "==", "catch", "the shot at the face catches"] call skd_fnc_expect;
    ["a catch, fired", true] call _judge;
}] call skd_fnc_step;

["a player gets on the rope that went up while the hook flies in: it shows at once", {
    [(_scene get "belowA") vectorAdd [0, -6, 0], 0] call (bk_throw get "stand");
    ["p1", {
        bk_heldLog = [];
        bk_heldEh = ["agh_ropeUp", {
            params ["_a"];
            _a setVariable ["agh_holder", player];
            bk_heldLog = [_a, isNil { _a getVariable "agh_ropeDrawn" }, diag_frameNo];
            [{ !isNil { (_this select 0) getVariable "agh_ropeDrawn" } }, { bk_heldLog pushBack diag_frameNo }, [_a], 2] call CBA_fnc_waitUntilAndExecute;
        }] call CBA_fnc_addEventHandler;
        true
    }] call skd_fnc_on;
    ["agh_hook_long", _face, 20] call (bk_throw get "decideP1");
    ["p1", { count bk_heldLog == 4 }, "the held rope shows", 5] call skd_fnc_waitUntil;
    private _r = ["p1", {
        ["agh_ropeUp", bk_heldEh] call CBA_fnc_removeEventHandler;
        bk_heldLog params ["_a", "_waited", "_from", "_to"];
        _a setVariable ["agh_holder", objNull];
        [_waited, _to - _from]
    }] call skd_fnc_on;
    ["the rope waited as it went up, frames until it showed to its holder", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "the rope waits for the hook as it goes up"] call skd_fnc_expect;
    [_r select 1, "<=", 2, "it shows to its holder within two frames"] call skd_fnc_expect;
}] call skd_fnc_step;
