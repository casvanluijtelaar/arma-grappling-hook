// @check ROPE-11 Another player draws a hook in flight where their machine draws its loose rope to start in every frame, and the missed hook with its rope where it lies
// @tags backend backend-m06 backend-throw ROPE-11 C18 US-076 M06-001
// @setups dedicated-two-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-11 and US-076 4 for a player who did not throw, finding M06-001 (docs/thrown-hook.md, "The loose rope"). p1
// throws a short hook onto open ground and fires the grapple gun's short hook low into the stack's face; p2 stands
// 20 m off. Each frame it draws, p2 logs the bare hook it shows in flight and the drawn place of the first segment of
// every game rope of an agh_loose_end it has, where the engine draws that rope to start: in every frame the hook shows,
// the nearest such place is within 0.3 m of it, and the hook shows for most of the flight, from once its rope reaches p2. Once the hook lies, p2 has the missed hook
// with one rope tied within 0.3 m of its eye.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
[{ if (!isNil "bk_farLogEh") then { removeMissionEventHandler ["Draw3D", bk_farLogEh]; bk_farLogEh = nil } }, [], "p2"] call skd_fnc_cleanup;

private _logStart = {
    ["p2", {
        bk_farLog = [];
        bk_farHidden = 0;
        bk_farLogEh = addMissionEventHandler ["Draw3D", {
            {
                private _h = _x get "hook";
                if ((_x get "state") isEqualTo "flying" && { !isNull _h } && { isObjectHidden _h }) then { bk_farHidden = bk_farHidden + 1 };
                if ((_x get "state") isEqualTo "flying" && { !isNull _h } && { !isObjectHidden _h }) then {
                    private _at = _h modelToWorldVisualWorld [0, 0, 0.17 - ((boundingCenter _h) select 2)];
                    private _best = 1e9;
                    {
                        { _best = _best min ((getPosASLVisual ((ropeSegments _x) param [0, objNull])) distance _at) } forEach ropes _x;
                    } forEach (_at nearObjects ["agh_loose_end", 100]);
                    bk_farLog pushBack _best;
                };
            } forEach values agh_loose;
        }];
        true
    }] call skd_fnc_on;
};
// [frames the hook shows in flight, frames with a rope, frames beyond 0.3 m, the furthest m, frames not yet shown].
private _logStop = {
    ["p2", {
        removeMissionEventHandler ["Draw3D", bk_farLogEh];
        bk_farLogEh = nil;
        private _with = bk_farLog select { _x < 1e8 };
        [count bk_farLog, count _with, { _x > 0.3 } count _with, selectMax (_with + [0]), bk_farHidden]
    }] call skd_fnc_on
};
// [holder] -> p2's missed hook: [ropes on it, its rope's end to its eye m].
private _lying = {
    params ["_h", "_what"];
    ["p2", { !isNil { (_this select 0) getVariable "agh_hook_laid" } && { !isNull ((_this select 0) getVariable ["agh_looseRope", objNull]) } }, format ["%1: p2 has the missed hook laid with its rope", _what], 30, [_h]] call skd_fnc_waitUntil;
    ["p2", {
        params ["_h"];
        private _e = _h getVariable ["agh_loose_end", objNull];
        private _r = _h getVariable ["agh_looseRope", objNull];
        private _eye = (getPosASL _h) vectorAdd ((vectorUp _h) vectorMultiply 0.17);
        [count ((_h nearObjects ["agh_loose_end", 3]) select { (ropes _x) isNotEqualTo [] }), (AGLToASL ((ropeEndPosition _r) select 0)) distance _eye, attachedTo _e isEqualTo _h]
    }, [_h]] call skd_fnc_on
};

["p1 throws onto open ground: p2 draws the hook on its rope", {
    private _open = _scene get "open";
    ["p2", _open vectorAdd [20, 0, 0], 270] call skd_fnc_place;
    [_open, 0] call (bk_throw get "stand");
    call _logStart;
    (["agh_hook_short", _open vectorAdd [0, 9, 0], 45] call (bk_throw get "decideP1")) params ["_t", "_dec", "", "_holders"];
    private _log = call _logStop;
    ["p2's flight [frames, frames with a rope, beyond 0.3 m, furthest m]; decision", [_log, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the throw onto open ground misses"] call skd_fnc_expect;
    [_log select 1, ">=", 10, "p2 draws the flight with its rope"] call skd_fnc_expect;
    [_log select 4, "<", _log select 0, "p2 shows the hook for most of its flight"] call skd_fnc_expect;
    [_log select 2, "==", 0, "in every frame p2 draws the rope to start within 0.3 m of the hook it draws"] call skd_fnc_expect;
    private _l = [_holders select 0, "open ground"] call _lying;
    ["p2's missed hook [ends with a rope by it, rope's end to eye m, tied to it]", _l] call skd_fnc_evidence;
    [_l select 0, "==", 1, "p2 has one rope at the missed hook"] call skd_fnc_expect;
    [_l select 1, "<=", 0.3, "p2 has its end at the hook's eye"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 fires the gun's hook low into the stack's face: p2 draws it on its rope", {
    ["p1", _scene, 8] call (bk_gun get "stand");
    private _p1 = ["p1"] call skd_fnc_player;
    ["p2", (_scene get "belowA") vectorAdd [20, -10, 0], 270] call skd_fnc_place;
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 20] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "p1 holds the loaded gun", 10, [_p1]] call skd_fnc_waitUntil;
    private _target = [_scene] call (bk_gun get "faceTarget");
    _target set [2, (_scene get "ground") + 3];
    call _logStart;
    private _h0 = allMissionObjects "agh_hook_holder";
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec"];
    private _log = call _logStop;
    ["p2's flight; decision", [_log, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the shot low on the face misses"] call skd_fnc_expect;
    [_log select 1, ">=", 1, "p2 draws the flight with its rope"] call skd_fnc_expect;
    [_log select 4, "<", _log select 0, "p2 shows the hook for most of its flight"] call skd_fnc_expect;
    [_log select 2, "==", 0, "in every frame p2 draws the rope to start within 0.3 m of the hook it draws"] call skd_fnc_expect;
    private _h = ((allMissionObjects "agh_hook_holder") - _h0) param [0, objNull];
    private _l = [_h, "the wall's foot"] call _lying;
    ["p2's missed hook [ends with a rope by it, rope's end to eye m, tied to it]", _l] call skd_fnc_evidence;
    [_l select 1, "<=", 0.3, "p2 has its end at the hook's eye"] call skd_fnc_expect;
}] call skd_fnc_step;
