// @check ROPE-11 A fired hook's loose rope is tied at the hook it draws every frame, leaves the muzzle with its coil, which falls, and lies on the ground with the hook
// @tags backend backend-m17 backend-gun ROPE-11 C18 US-017 US-076 M17-001 M17-008 M17-009
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-11 and C18 (docs/thrown-hook.md, "The loose rope"), findings M17-001, M17-008 and M17-009. p1 fires the short gun
// hook into the face below lip A from 8 m back, where it misses at the wall and falls. Each frame p1's machine logs its
// loose rope (agh_looseRope) and the bare hook it draws: in flight the rope's end at the hook is within 0.3 m of the
// drawn hook; in the first frame the loose end, the last point, is within 0.5 m of where the hook left, and the coil
// falls from there to the ground, never below it. Once the hook lies, the rope's end at the hook is within 0.3 m of
// the hook's holder and no more than 0.1 m under the surface below it.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
[{ if (!isNil "bk_looseLogEh") then { removeMissionEventHandler ["EachFrame", bk_looseLogEh]; bk_looseLogEh = nil } }, [], "p1"] call skd_fnc_cleanup;

["p1 fires at the face; its machine logs the loose rope each frame of the flight", {
    ["p1", _scene, 8] call (bk_gun get "stand");
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "p1 holds the loaded gun", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", {
        bk_looseLog = [];
        bk_looseLogEh = addMissionEventHandler ["EachFrame", {
            {
                if ((_x get "state") isEqualTo "flying" && { !isNull (_x get "proj") }) then {
                    private _pts = (_x get "proj") getVariable ["agh_looseRope", []];
                    if (_pts isNotEqualTo []) then {
                        bk_looseLog pushBack [time, (_pts select 0) distance getPosASL (_x get "hook"), (_pts select -1) distance (_x get "origin"), (_pts select -1) select 2, _x get "origin"];
                    };
                };
            } forEach values agh_loose;
        }];
        true
    }] call skd_fnc_on;
    private _target = [_scene] call (bk_gun get "faceTarget");
    // Low on the face, where the shot meets the wall and misses.
    _target set [2, (_scene get "ground") + 3];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    ["the shot and the decision", [_t, _dec]] call skd_fnc_evidence;
    private _log = ["p1", { removeMissionEventHandler ["EachFrame", bk_looseLogEh]; bk_looseLogEh = nil; bk_looseLog }] call skd_fnc_on;
    private _worst = 0;
    { _worst = _worst max (_x select 1) } forEach _log;
    ["frames logged; the most the rope's end lay from the drawn hook; the first frame [time, hook end off, loose end from where it left, its height, where it left]", [count _log, _worst, _log param [0, []]]] call skd_fnc_evidence;
    [count _log, ">=", 1, "the flight is logged"] call skd_fnc_expect;
    [_worst, "<=", 0.3, "in flight the rope's end at the hook is within 0.3 m of the drawn hook every frame (M17-001)"] call skd_fnc_expect;
    [(_log select 0) select 2, "<=", 0.5, "in its first frame the loose end is within 0.5 m of where the hook left (M17-008)"] call skd_fnc_expect;
}] call skd_fnc_step;

["the hook lies at the foot of the face with its rope on the ground", {
    ["p1", { (values agh_loose) isNotEqualTo [] && { (values agh_loose) findIf { _x get "moving" } < 0 } }, "the hook and its loose rope lie still", 40] call skd_fnc_waitUntil;
    private _r = ["p1", {
        private _l = (values agh_loose) select 0;
        private _h = _l get "holder";
        private _pts = _h getVariable ["agh_looseRope", []];
        private _p0 = _pts select 0;
        private _below = (lineIntersectsSurfaces [_p0 vectorAdd [0, 0, 0.5], _p0 vectorAdd [0, 0, -2], _h, player, true, 16, "GEOM", "VIEW"]) select {
            isNull (_x select 2) || { !(((getModelInfo (_x select 2)) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) }
        };
        private _surf = if (_below isEqualTo []) then { getTerrainHeightASL _p0 } else { ((_below select 0) select 0) select 2 };
        private _coil = _pts select -1;
        [_p0, getPosASL _h, _p0 distance getPosASL _h, (_p0 select 2) - _surf, (_coil select 2) - getTerrainHeightASL _coil]
    }] call skd_fnc_on;
    ["the rope's end at the hook, the holder, how far apart, the end's height over the surface below it, the loose end's height over the ground", _r] call skd_fnc_evidence;
    [_r select 2, "<=", 0.3, "the lying rope's end is at the hook"] call skd_fnc_expect;
    [_r select 3, ">=", -0.1, "the lying rope's end is no more than 0.1 m under the surface below it (M17-009)"] call skd_fnc_expect;
    [abs (_r select 4), "<", 0.1, "the loose end lies on the ground"] call skd_fnc_expect;
}] call skd_fnc_step;
