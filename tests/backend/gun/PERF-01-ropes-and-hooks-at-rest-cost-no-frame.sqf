// @check PERF-01 The grapple gun's rope, a placed rope and a missed thrown hook with its loose rope, all at rest, run no per-frame script and cost no frames
// @tags backend backend-m17 backend-gun PERF-01 ROPE-11 C18 GUN-03
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PERF-01 with ROPE-11 and C18 (docs/placed-rope.md; docs/thrown-hook.md, "The loose rope"; docs/grapple-gun.md). p1's
// frame rate is read over 10 s with nothing of the mod in the world. p1 fires the gun at the face below lip A and
// lets go, places the long rope at lip B, and throws the short hook onto open ground, where it misses and lies with
// its loose rope. Once everything lies still: the mod runs no EachFrame handler on p1 (agh_loose_eh, agh_rope_drawEh,
// agh_foot_eh and agh_climb_eh unset) and no CBA per-frame handler more than with nothing up, on p1 and on the server;
// the rope objects drawn are as many as PERF-01 gives; and p1's frame rate over 10 s is within 10 % of the first
// reading, or 3 frames a second, whichever is more.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

// [seconds] on p1: the mean frame rate over that time, and the worst frame, in ms.
private _fps = {
    ["p1", {
        params ["_s"];
        private _t = diag_tickTime;
        private _f = diag_frameNo;
        private _worst = 0;
        private _last = diag_tickTime;
        waitUntil {
            _worst = _worst max (diag_tickTime - _last);
            _last = diag_tickTime;
            diag_tickTime - _t > _s
        };
        [round (((diag_frameNo - _f) / (diag_tickTime - _t)) * 10) / 10, round (_worst * 10000) / 10]
    }, [_this], _this + 20] call skd_fnc_on
};
private _handlers = {
    [
        ["p1", { [missionNamespace getVariable ["agh_loose_eh", -1], missionNamespace getVariable ["agh_rope_drawEh", -1], !isNil "agh_foot_eh", !isNil "agh_climb_eh", count (missionNamespace getVariable ["CBA_common_perFrameHandlerArray", []])] }] call skd_fnc_on,
        ["server", { count (missionNamespace getVariable ["CBA_common_perFrameHandlerArray", []]) }] call skd_fnc_on
    ]
};

private _base = [];
private _baseH = [];
["with nothing of the mod in the world, p1's frame rate and handlers", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    _baseH = call _handlers;
    _base = 10 call _fps;
    ["p1's frames a second and worst frame in ms over 10 s; p1's EachFrame handlers and CBA per-frame handlers, the server's CBA per-frame handlers", [_base, _baseH]] call skd_fnc_evidence;
}] call skd_fnc_step;

["the gun's rope, a placed rope and a missed hook with its loose rope come to rest", {
    (["p1", _scene] call (bk_gun get "onFoot")) params ["_a"];
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the gun's rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", "agh_placed_long", _scene get "onTopB", 180] call (bk_rope get "place");
    ["p1", (_scene get "belowA") vectorAdd [0, -10, 0], 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { (_this select 0) addMagazine "agh_hook_short"; true }, [_p1]] call skd_fnc_on;
    private _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    private _target = _at vectorAdd [0, -12, 0];
    _target set [2, getTerrainHeightASL _target];
    private _thrown = ["p1", { _this call (call skd_lib_backend_throw get "throw") }, [_p1, "agh_hook_short", _target, 30], 30] call skd_fnc_on;
    ["the throw onto open ground", _thrown] call skd_fnc_evidence;
    ["p1", { (values agh_loose) isNotEqualTo [] && { (values agh_loose) findIf { _x get "moving" } < 0 } && { agh_loose_eh < 0 } }, "the missed hook and its loose rope lie still", 40] call skd_fnc_waitUntil;
    ["p1", (_scene get "belowA") vectorAdd [0, -4, 0], 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["at rest the mod runs no per-frame script and costs no frames", {
    private _h = call _handlers;
    private _drawn = ["p1", {
        [count agh_rope_list, { (toLower ((getModelInfo _x) select 1)) find "rope.p3d" >= 0 } count allSimpleObjects [], count (values agh_loose)]
    }] call skd_fnc_on;
    private _now = 10 call _fps;
    ["p1's frames a second and worst frame in ms over 10 s; the handlers; ropes up, rope objects drawn, loose ropes", [_now, _h, _drawn]] call skd_fnc_evidence;
    [(_h select 0) select [0, 4], "==", [-1, -1, false, false], "p1 runs none of the mod's EachFrame handlers"] call skd_fnc_expect;
    [[(_h select 0) select 4, _h select 1], "==", [(_baseH select 0) select 4, _baseH select 1], "no CBA per-frame handler more on p1 or the server than with nothing up"] call skd_fnc_expect;
    [_drawn select 0, "==", 2, "two ropes are up"] call skd_fnc_expect;
    [_now select 0, ">=", ((_base select 0) * 0.9) min ((_base select 0) - 3), "p1's frame rate is within 10 % or 3 frames a second of the first reading"] call skd_fnc_expect;
}] call skd_fnc_step;
