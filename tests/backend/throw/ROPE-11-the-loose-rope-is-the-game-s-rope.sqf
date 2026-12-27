// @check ROPE-11 A thrown and a fired hook fly and lie with the game's own rope tied at the hook, on open ground, on a roof and against a wall, and a catch takes its place, within PERF-02
// @tags backend backend-m17 backend-throw ROPE-11 C18 US-076 US-017 THR-03 GUN-04 PERF-01 PERF-02
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-11 and C18 (docs/thrown-hook.md, "The loose rope"). The thrown hook and the gun hook go one path: each case
// throws or fires a short hook and logs, each frame on p1, the engine rope p1's machine has on the hook in flight
// (agh_looseRope): that it is there from the first frame, made by p1's machine, the thrower's, as long as the hook's rope, its end at the hook
// within 0.3 m of the drawn hook and never ahead of the hook itself along its travel, as a shell ends on the first thing it touches, its own rope too, and the frame's time. Cases: a throw onto open ground, a shot low into the stack's face
// (a miss against a wall), a long throw onto the middle of the HQ's roof (a miss on a roof), and a throw that
// catches at the stack's lip. After a miss the rope's end is tied to the missed hook, within 0.3 m of its eye, the
// hook lies at rest, and the mod's per-frame handler is gone (PERF-01); the missed hook on open ground, taken with the
// game's Take, takes its rope and the rope's end with it (THR-03); where the rope's free end and its middle lie
// is evidence, the engine's own physics. A catch removes the loose rope once the rope goes up. The flight's frames
// against the frames before it give the cost (PERF-02, 2.0 ms).

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
// The HQ, a wide roof, is made before any flight, so its first drawing is not in a flight's frames.
private _hq = ["Land_Cargo_HQ_V1_F", [1040, 1000, getTerrainHeightASL [1040, 1000]], 0] call skd_fnc_create;
_hq enableSimulationGlobal false;
private _top = [[1040, 1000], (getTerrainHeightASL [1040, 1000]) + 15] call (bk_throw get "topAt");
["p1", { params ["_t"]; ([[1040, 1000], (_t select 2) + 2] call (call skd_lib_backend_throw get "topAt")) isNotEqualTo [] }, "p1 has the HQ", 20, [_top]] call skd_fnc_waitUntil;
["p1", "agh_looseGone"] call skd_fnc_record;
[{ if (!isNil "bk_looseLogEh") then { removeMissionEventHandler ["Draw3D", bk_looseLogEh]; bk_looseLogEh = nil } }, [], "p1"] call skd_fnc_cleanup;

// Starts p1's per-frame log of every loose rope in flight and of the frame's time, as the frame is drawn, after the
// mod's own per-frame handler placed the hook.
private _logStart = {
    ["p1", {
        bk_looseLog = [];
        bk_looseDt = [];
        bk_loosePrev = createHashMap;
        bk_looseLogEh = addMissionEventHandler ["Draw3D", {
            private _fly = false;
            {
                private _p = _x get "proj";
                if ((_x get "state") isEqualTo "flying" && { !isNull _p }) then {
                    _fly = true;
                    private _r = _p getVariable ["agh_looseRope", objNull];
                    // Its way: its velocity, or where it read none, its travel since the frame before.
                    private _was = bk_loosePrev getOrDefault [_x get "key", getPosASLVisual _p];
                    bk_loosePrev set [_x get "key", getPosASLVisual _p];
                    private _dir = if (vectorMagnitude (velocity _p) >= 1) then { velocity _p } else { (getPosASLVisual _p) vectorDiff _was };
                    bk_looseLog pushBack [time, !isNull _r, if (isNull _r) then { -1 } else { ropeLength _r },
                        if (isNull _r) then { -1 } else { (AGLToASL ((ropeEndPosition _r) select 0)) distance ((_x get "hook") modelToWorldVisualWorld [0, 0, 0.17 - ((boundingCenter (_x get "hook")) select 2)]) },
                        if (isNull _r) then { false } else { local _r },
                        if (isNull _r || { vectorMagnitude _dir < 0.01 }) then { -1 } else { ((AGLToASL ((ropeEndPosition _r) select 0)) vectorDiff (getPosASLVisual _p)) vectorDotProduct (vectorNormalized _dir) }];
                };
            } forEach values agh_loose;
            bk_looseDt pushBack [diag_deltaTime, _fly];
        }];
        true
    }] call skd_fnc_on;
};
// Stops it and returns [frames in flight, the worst end-to-hook distance, the lengths seen, all local, there in the first
// frame, mean frame ms in flight, mean frame ms before, the end's furthest from the hook, the longest frame in flight ms].
private _logStop = {
    ["p1", {
        removeMissionEventHandler ["Draw3D", bk_looseLogEh];
        bk_looseLogEh = nil;
        private _worst = 0;
        private _lag = -1e9;
        private _lens = [];
        private _local = true;
        { _worst = _worst max (_x select 3); _lag = _lag max (_x select 5); _lens pushBackUnique (round ((_x select 2) * 10) / 10); _local = _local && (_x select 4) } forEach bk_looseLog;
        private _fly = bk_looseDt select { _x select 1 };
        private _rest = bk_looseDt select { !(_x select 1) };
        private _mean = { params ["_a"]; if (_a isEqualTo []) then { -1 } else { private _s = 0; { _s = _s + (_x select 0) } forEach _a; 1000 * _s / count _a } };
        [count bk_looseLog, _worst, _lens, _local, (bk_looseLog param [0, [0, false]]) select 1, [_fly] call _mean, [_rest] call _mean, _lag, 1000 * (selectMax ((_fly apply { _x select 0 }) + [0]))]
    }] call skd_fnc_on
};
// [holder] -> after the hook lies at rest: [end at hook to eye, free end's height above the terrain, rope's lowest segment
// above the terrain, the hook's height above the terrain, mod handler gone].
private _lying = {
    params ["_h", "_what"];
    ["p1", { params ["_h"]; !isNil { _h getVariable "agh_hook_laid" } && { private _k = _h getVariable ["agh_loose_key", -1]; _k >= 0 && { !((agh_loose getOrDefault [_k, createHashMap]) getOrDefault ["moving", true]) } } }, format ["%1: the hook and its rope lie at rest on p1", _what], 30, [_h]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_h"];
        private _r = _h getVariable ["agh_looseRope", objNull];
        if (isNull _r) exitWith { [] };
        private _ends = ropeEndPosition _r;
        private _eye = (getPosASL _h) vectorAdd ((vectorUp _h) vectorMultiply 0.17);
        private _low = 1e9;
        { _low = _low min ((getPosATL _x) select 2) } forEach ropeSegments _r;
        [(AGLToASL (_ends select 0)) distance _eye, (_ends select 1) select 2, _low, (getPosATL _h) select 2, agh_loose_eh < 0, ropeLength _r, local _r]
    }, [_h]] call skd_fnc_on;
    _r
};

["a throw onto open ground: the game's rope flies tied at the hook and lies with it", {
    private _open = _scene get "open";
    [_open, 0] call (bk_throw get "stand");
    call _logStart;
    ([["agh_hook_short", _open vectorAdd [0, 9, 0], 45]] call { (_this select 0) call (bk_throw get "decideP1") }) params ["_t", "_dec", "", "_holders"];
    private _log = call _logStop;
    ["flight [frames, worst end-to-hook m, lengths, local, there in the first frame, ms a frame in flight, before, the end's furthest ahead of the hook along its travel m, longest frame in flight ms]; decision", [_log, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the throw onto open ground misses"] call skd_fnc_expect;
    [_log select 0, ">=", 1, "the flight is logged"] call skd_fnc_expect;
    [_log select 4, "==", true, "the rope is there from the hook's first frame"] call skd_fnc_expect;
    [_log select 3, "==", true, "the rope is p1's machine's own"] call skd_fnc_expect;
    [(_log select 5) - (_log select 6), "<=", 2.0, "a frame in flight takes no more than 2.0 ms over one before it (PERF-02)"] call skd_fnc_expect;
    [_log select 2, "==", [15], "the rope is as long as the short hook's"] call skd_fnc_expect;
    [_log select 1, "<=", 0.3, "in flight the rope's end is at the drawn hook every frame"] call skd_fnc_expect;
    [_log select 7, "<=", 0, "in flight the rope's end is never ahead of the hook along its travel"] call skd_fnc_expect;
    private _l = [_holders select 0, "open ground"] call _lying;
    ["lying [end to eye, free end AGL, lowest segment ATL, hook ATL, handler gone, length, local]", _l] call skd_fnc_evidence;
    [_l select 0, "<=", 0.3, "the lying rope's end is at the hook's eye"] call skd_fnc_expect;
    [_l select 4, "==", true, "a lying rope runs no per-frame script of the mod (PERF-01)"] call skd_fnc_expect;
    [_l select 1, "<", 0.5, "the free end lies on the ground"] call skd_fnc_expect;
    private _h = _holders select 0;
    private _parts = ["p1", { params ["_h"]; [_h getVariable ["agh_looseRope", objNull], _h getVariable ["agh_loose_end", objNull]] }, [_h]] call skd_fnc_on;
    ["p1", (getPosASL _h) vectorAdd [0, -1, 0], 0] call skd_fnc_place;
    ["p1", { params ["_u", "_h"]; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _h]] call skd_fnc_on;
    ["p1", { params ["_r", "_e"]; isNull _r && { isNull _e } }, "p1 takes the hook: its rope and the rope's end go (THR-03)", 10, _parts] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["a shot low into the stack's face: the gun's hook flies the same way and lies at the wall's foot", {
    ["p1", _scene, 8] call (bk_gun get "stand");
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "p1 holds the loaded gun", 10, [_p1]] call skd_fnc_waitUntil;
    call _logStart;
    private _target = [_scene] call (bk_gun get "faceTarget");
    _target set [2, (_scene get "ground") + 3];
    private _h0 = allMissionObjects "agh_hook_holder";
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    private _log = call _logStop;
    ["flight; decision", [_log, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the shot low on the face misses"] call skd_fnc_expect;
    [_log select 4, "==", true, "the rope is there from the hook's first frame"] call skd_fnc_expect;
    [_log select 1, "<=", 0.3, "in flight the rope's end is at the drawn hook every frame"] call skd_fnc_expect;
    [_log select 7, "<=", 0, "in flight the rope's end is never ahead of the hook along its travel"] call skd_fnc_expect;
    private _h = ((allMissionObjects "agh_hook_holder") - _h0) param [0, objNull];
    private _l = [_h, "the wall's foot"] call _lying;
    ["lying [end to eye, free end AGL, lowest segment ATL, hook ATL, handler gone, length, local]", _l] call skd_fnc_evidence;
    [_l select 0, "<=", 0.3, "the lying rope's end is at the hook's eye"] call skd_fnc_expect;
    [_l select 4, "==", true, "a lying rope runs no per-frame script of the mod (PERF-01)"] call skd_fnc_expect;
}] call skd_fnc_step;

["a long throw onto the middle of a wide roof: a miss on a roof, the rope by the engine's physics", {
    [[1040, 986, getTerrainHeightASL [1040, 986]], 0] call (bk_throw get "stand");
    call _logStart;
    (["agh_hook_long", _top, 30] call (bk_throw get "decideP1")) params ["_t", "_dec", "", "_holders"];
    private _log = call _logStop;
    ["flight; decision; the roof's top", [_log, _dec, _top]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the hook in the middle of the roof misses"] call skd_fnc_expect;
    [_log select 1, "<=", 0.3, "in flight the rope's end is at the drawn hook every frame"] call skd_fnc_expect;
    [_log select 7, "<=", 0, "in flight the rope's end is never ahead of the hook along its travel"] call skd_fnc_expect;
    private _h = _holders param [0, objNull];
    private _l = [_h, "the roof"] call _lying;
    ["lying [end to eye, free end AGL, lowest segment ATL, hook ATL, handler gone, length, local]", _l] call skd_fnc_evidence;
    [_l select 0, "<=", 0.3, "the lying rope's end is at the hook's eye"] call skd_fnc_expect;
    [_l select 3, ">", 2, "the hook lies on the roof"] call skd_fnc_expect;
    [_l select 4, "==", true, "a lying rope runs no per-frame script of the mod (PERF-01)"] call skd_fnc_expect;
}] call skd_fnc_step;

["a throw that catches: the loose rope goes once the rope goes up", {
    [(_scene get "belowA") vectorAdd [0, -6, 0], 0] call (bk_throw get "stand");
    private _g0 = count (["p1", "agh_looseGone"] call skd_fnc_events);
    call _logStart;
    (["agh_hook_long", [_scene] call (bk_gun get "faceTarget"), 20] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors"];
    private _log = call _logStop;
    ["flight; decision", [_log, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the throw at the face catches"] call skd_fnc_expect;
    [_log select 1, "<=", 0.3, "in flight the rope's end is at the drawn hook every frame"] call skd_fnc_expect;
    [_log select 7, "<=", 0, "in flight the rope's end is never ahead of the hook along its travel"] call skd_fnc_expect;
    ["p1", { (values agh_loose) findIf { (_x get "state") in ["flying", "landed"] } < 0 }, "p1 draws no loose rope in flight or landed once the rope is up", 5] call skd_fnc_waitUntil;
    [count (["p1", "agh_looseGone"] call skd_fnc_events) - _g0, "==", 1, "the loose rope went once"] call skd_fnc_expect;
}] call skd_fnc_step;
