// @check US-025 A hook thrown at what is no edge, or beyond its rope's reach, misses: the miss sound once, and the hook falls and lies there for the game's Take
// @tags backend backend-m01 backend-throw US-025 US-016 US-018 US-015 THR-01 THR-03 FB-01 FB-02 PR-04 ROPE-02 ROPE-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-025 criteria 1 and 2, US-016 criteria 1, 2 and 4, US-018 criterion 1, THR-01 and THR-03
// (docs/thrown-hook.md), as M01's test mission m01-thrown-hook threw them. p1 stands on open VR ground with
// the targets around it and throws the short hook with the game's throw, steered onto: a single container's
// face 1 m up, a car's roof, a soldier, a wire fence, a tree, and open ground 20 m away, beyond the short
// rope's reach; and once onto open ground as thrown. Each misses: agh_decided [p1, item, miss, reason], with
// outOfReach for the far one, noEdge for the rest, and for the throw as thrown, which goes where p1 aims,
// noEdge within the short rope's length of its origin and outOfReach beyond; one missed hook with the item that comes to rest; no
// rope; one agh_snd_miss within 1.5 m of the touched point. A hook may pass through a wire fence's wires or a
// tree's leaves, so those throws come down at 30 degrees and land within reach either way; the server's edge
// check on landings that touch them is backend/throw/ROPE-03-edge-finder-targets. The throw as thrown leaves at the speed
// agh_fnc_throwSpeed gives for its elevation and lands where a throw at that speed with no air friction lands.
// p1 takes that hook back with the game's Take, and every other missed hook still lies there with its hook.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _x0 = 1000;
private _y0 = 1000;
private _ground = getTerrainHeightASL [_x0, _y0];
private _mk = {
    params ["_cls", "_x", "_y", "_dir"];
    private _o = [_cls, [_x, _y, getTerrainHeightASL [_x, _y]], _dir] call skd_fnc_create;
    _o enableSimulationGlobal false;
    _o
};
private _box = ["Land_Cargo20_military_green_F", _x0, _y0 + 10, 0] call _mk;
private _car = ["B_MRAP_01_F", _x0 + 10, _y0, 0] call _mk;
private _man = ["B_Soldier_F", _x0 - 10, _y0, 90] call _mk;
private _fence = ["Land_New_WiredFence_5m_F", _x0, _y0 - 10, 0] call _mk;
private _tree = createSimpleObject ["a3\plants_f\tree\t_ficusb1s_f.p3d", [0, 0, 0]];
_tree setPosATL [_x0 + 8, _y0 + 8, 0];
[{ deleteVehicle (_this select 0) }, [_tree], "server"] call skd_fnc_cleanup;
private _boxFace = [[_x0 - 0.5, _y0 + 5, _ground + 1], [_x0 - 0.5, _y0 + 12, _ground + 1]] call {
    private _ix = lineIntersectsSurfaces [_this select 0, _this select 1, objNull, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) then { [] } else { (_ix select 0) select 0 }
};
private _carTop = [[_x0 + 10, _y0], _ground + 6] call (bk_throw get "topAt");
["p1", {
    params ["_car"];
    !isNull _car && { (getPosASL _car) distance2D [1010, 1000] < 1 }
}, "p1 has the targets", 20, [_car]] call skd_fnc_waitUntil;
[_boxFace isNotEqualTo [] && { _carTop isNotEqualTo [] }, "==", true, "the container's face and the car's roof are where the check aims"] call skd_fnc_expect;

private _holders = [];
// [name, target, angle, dir, reason] call _miss: p1 stands at the centre facing dir and throws the short hook.
private _miss = {
    params ["_name", "_target", "_angle", "_dir", "_reason"];
    [[_x0, _y0, _ground], _dir] call (bk_throw get "stand");
    private _count0 = agh_ropeCount;
    (["agh_hook_short", _target, _angle] call (bk_throw get "decideP1")) params ["_t", "_dec", "_anchors", "_new", "_snd"];
    [_name + ": the hook's report and last position", [_t get "report", _t get "last"]] call skd_fnc_evidence;
    // A throw as the game throws it goes where p1 aims, which a check before this one can leave raised: on open
    // ground it is noEdge within the short rope's 15 m of the throw's origin and outOfReach beyond, in PR-04's order.
    if (_reason isEqualTo "byReach") then {
        private _r = _t get "report";
        private _d = (_r param [3, _t get "last"]) distance (_r param [2, _t get "at"]);
        _reason = ["noEdge", "outOfReach"] select (_d > agh_ropeLengthShort);
        [_name + ": the touch's distance from the throw's origin, and the reason it gives", [_d, _reason]] call skd_fnc_evidence;
    };
    [_dec, "==", [_p1, "agh_hook_short", "miss", _reason], format ["%1: agh_decided names p1, the short hook, a miss and %2", _name, _reason]] call skd_fnc_expect;
    [count _anchors, "==", 0, format ["%1: no rope", _name]] call skd_fnc_expect;
    [agh_ropeCount, "==", _count0, format ["%1: the rope count is unchanged", _name]] call skd_fnc_expect;
    [_new apply { magazineCargo _x }, "==", [["agh_hook_short"]], format ["%1: one missed hook, holding the short hook", _name]] call skd_fnc_expect;
    private _h = _new select 0;
    ["server", { vectorMagnitude velocity (_this select 0) < 0.05 && { ((getPosATL (_this select 0)) select 2) < 20 } }, format ["%1: the missed hook comes to rest", _name], 15, [_h]] call skd_fnc_waitUntil;
    private _touched = ((_t get "report") param [3, []]);
    if (_touched isEqualTo []) then { _touched = _t get "last" };
    [_snd apply { _x select 0 }, "==", ["agh_snd_miss"], format ["%1: one sound, the miss sound", _name]] call skd_fnc_expect;
    [((_snd select 0) select 1) distance _touched, "<", 1.5, format ["%1: the miss sound plays where the hook touched", _name]] call skd_fnc_expect;
    _holders pushBack _h;
    _t
};

["a hook at a single container's face 1 m up misses with noEdge", {
    ["container face", _boxFace, 0, 0, "noEdge"] call _miss;
}] call skd_fnc_step;
["a hook at a car's roof misses with noEdge", {
    ["car", _carTop, 45, 90, "noEdge"] call _miss;
}] call skd_fnc_step;
["a hook at a soldier misses with noEdge", {
    ["soldier", [_x0 - 10, _y0, _ground + 1.2], 0, 270, "noEdge"] call _miss;
}] call skd_fnc_step;
["a hook at a wire fence misses with noEdge", {
    ["fence", [_x0, _y0 - 10, _ground + 1], 30, 180, "noEdge"] call _miss;
}] call skd_fnc_step;
["a hook at a tree misses with noEdge", {
    ["tree", [_x0 + 8, _y0 + 8, _ground + 1.5], 30, 45, "noEdge"] call _miss;
}] call skd_fnc_step;
["a short hook onto open ground 20 m away, beyond its rope's reach, misses with outOfReach", {
    ["far-short", [_x0 - 14, _y0 + 14.5, getTerrainHeightASL [_x0 - 14, _y0 + 14.5]], 45, 315, "outOfReach"] call _miss;
}] call skd_fnc_step;

private _ground1 = ["a hook thrown onto open ground as the game throws it misses with noEdge, at the speed of THR-01", {
    private _t = ["ground", [], 45, 225, "byReach"] call _miss;
    private _want = [_t get "sin"] call agh_fnc_throwSpeed;
    [_t get "speed", "~=", [_want, 0.5], "the hook leaves at agh_fnc_throwSpeed's speed for its elevation (THR-01)"] call skd_fnc_expect;
    // With no air friction it lands where that speed carries it from where it was when the speed was read.
    private _o = _t get "at";
    private _report = _t get "report";
    [count _report, "==", 7, "p1's machine reported the hook's contact"] call skd_fnc_expect;
    private _p = _report select 3;
    private _v = _t get "speed";
    private _s = _t get "sin";
    private _vz = _v * _s;
    private _vh = _v * sqrt (1 - _s * _s);
    private _dz = (_o select 2) - (_p select 2);
    private _tt = (_vz + sqrt (_vz * _vz + 2 * 9.81 * _dz)) / 9.81;
    [_o distance2D _p, "~=", [_vh * _tt, 1], "the hook lands where a throw at that speed with no air friction lands"] call skd_fnc_expect;
    _holders select (count _holders - 1)
}] call skd_fnc_step;

["p1 takes the hook back from the open ground with the game's Take (US-016 criterion 3)", {
    private _at = getPosASL _ground1;
    [_at vectorAdd [1, 0, 0], 270] call (bk_throw get "stand");
    ["p1", { params ["_u", "_h"]; _u removeMagazines "agh_hook_short"; _u action ["TakeMagazine", _h, "agh_hook_short"]; true }, [_p1, _ground1]] call skd_fnc_on;
    ["p1", { "agh_hook_short" in magazines (_this select 0) }, "p1 has the short hook back", 10, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull (_this select 0) || { magazineCargo (_this select 0) isEqualTo [] } }, "the missed hook it took is empty or gone", 10, [_ground1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["every other missed hook still lies there with its hook (US-016 criterion 4)", {
    private _others = _holders - [_ground1];
    [_others apply { [!isNull _x, magazineCargo _x] }, "==", _others apply { [true, ["agh_hook_short"]] }, "each missed hook is there and holds the short hook"] call skd_fnc_expect;
}] call skd_fnc_step;
