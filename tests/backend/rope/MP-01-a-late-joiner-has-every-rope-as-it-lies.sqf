// @check MP-01 A player who joins late has every rope as the server lays it, once each, with its parts, coil and hook, its climber on their part, a hook that still falls with its loose rope and then the rope it leaves, and none that was taken back
// @tags backend backend-m14 backend-rope MP-01 MP-03 ROPE-01 ROPE-11 THR-03 CLB-13 CFG-03 US-030
// @setups dedicated-late-cba
// @timeout 480

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// MP-01 for a late joiner (docs/placed-rope.md). No other test joins a game with laid ropes: PLAT-04's late joiner looks at
// a climber's pose alone. Before p2 joins there are a rope over a ledge, in two parts, with p1 on its lower one; a placed
// rope; one placed 14 km out, where the numbers of a place are largest; a rope that lies on open ground with no edge; a
// rope that was taken back; and a hook that still falls, which the test keeps from lying still. p2 then has each of them
// as the server does, and the rope of the hook that fell once the test lets it lie.

call skd_lib_backend_rope;
call skd_lib_backend_swing;
call skd_lib_backend_throw;
call skd_lib_backend_lay;
[["p1"]] call (bk_rope get "cleanup");
call (bk_swing get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
[{
    removeMissionEventHandler ["EachFrame", missionNamespace getVariable ["bk_lateEh", -1]];
    call (bk_lay get "clear");
    { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
}, [], "server"] call skd_fnc_cleanup;

private _s = call (bk_throw get "stack");
private _ground = _s get "ground";
private _topZ = _s get "topZ";
private _southY = _s get "southY";
private _down = { params ["_x", "_y"]; ((([[_x, _y, _ground + 30], [_x, _y, _ground - 1]] call (bk_lay get "ray")) param [0, [0, 0, 0]]) select 2) };
// [origin, aim] call _lay: the rope of a hook thrown so, by the server's own decision.
private _lay = {
    params ["_from", "_aim"];
    (([[[_from, [_from, _aim, true] call (bk_lay get "fly")]], 0, _p1] call (bk_lay get "land")) select 0) get "anchor"
};
private _ropes = [];

["a rope over a ledge, a placed one, one with no edge and one taken back", {
    // A container 1.6 m further out at the foot of two more makes the ledge.
    {
        _x params ["_y", "_z"];
        private _c = ["Land_Cargo20_military_green_F", [1030, _y, _ground], 0] call skd_fnc_create;
        _c enableSimulationGlobal false;
        _c setPosASL [1030, _y, _ground + _z];
    } forEach [[1038.4, 0], [1040, 2.59], [1040, 5.18]];
    ["server", { abs ((_this select 0) - (_this select 1)) > 7 }, "the ledge's stack stands", 10, [[1030, 1040] call _down, _ground]] call skd_fnc_waitUntil;
    private _high = [1030, 1040] call _down;
    private _ledge = [[1030, 1026, _ground + 1.6], [1030, 1039.3, _high]] call _lay;
    [count (_ledge getVariable ["agh_parts", []]), "==", 2, "the rope over the ledge has two parts"] call skd_fnc_expect;
    private _placed = [[998, _southY, _topZ], 180] call (bk_rope get "put");
    private _lies = [[1060, 1030, _ground + 1.6], [1060, 1020, _ground]] call _lay;
    [_lies getVariable "agh_caught", "==", false, "the rope on open ground lies with no edge"] call skd_fnc_expect;
    private _back = [[1002, _southY, _topZ], 180] call (bk_rope get "put");
    ["server", { [_this select 0, "retrieved"] call agh_fnc_ropeRemove; true }, [_back]] call skd_fnc_on;
    private _c = ["Land_Cargo20_military_green_F", [14023.4567, 16789.1234, _ground], 0] call skd_fnc_create;
    _c enableSimulationGlobal false;
    _c setPosASL [14023.4567, 16789.1234, _ground];
    ["server", { (lineIntersectsSurfaces [_this vectorAdd [0, 0, 20], _this, objNull, objNull, true, 1, "GEOM", "NONE"]) isNotEqualTo [] }, "the container far out stands", 10, [14023.4567, 16789.1234, _ground + 1]] call skd_fnc_waitUntil;
    private _far = [[14023.4567, 16789.1234 + (((boundingBoxReal _c) select 0) select 1), [14023.4567, 16789.1234] call _down], 180] call (bk_rope get "put");
    _ropes = [_ledge, _placed, _lies, _far];
    [agh_ropeCount, "==", 4, "four ropes count"] call skd_fnc_expect;
}] call skd_fnc_step;

["a hook falls and does not come to lie still, and p1 is on the lower part of the rope over the ledge", {
    // Each frame the falling hook is moved a little and its wait begins again, so it falls for as long as the join takes.
    bk_lateEh = addMissionEventHandler ["EachFrame", {
        {
            private _h = _x getOrDefault ["holder", objNull];
            if (!isNull _h) then {
                _h setPosASL ((getPosASL _h) vectorAdd [[0.03, -0.03] select (diag_frameNo mod 2), 0, 0]);
                _x set ["fellAt", time];
            };
        } forEach agh_lay_queue;
    }];
    [[1015, 1030, _ground], 180] call (bk_throw get "stand");
    ["p1", { _this call (call skd_lib_backend_throw get "throw") }, [_p1, "agh_hook_long", [1015, 1021, _ground], 45], 40] call skd_fnc_on;
    ["server", { count (allMissionObjects "agh_hook_falling") == 1 }, "the hook falls", 15] call skd_fnc_waitUntil;
    ["p1", [1030.3, ((((_ropes select 0) getVariable "agh_parts") select 1) select 1 select 1) - 0.8, _ground], 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { (getPosASL (_this select 0)) distance (_this select 1) < 0.5 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { params ["_u", "_a"]; private _s = call skd_lib_backend_swing; [_u, _a] call (_s get "getOn") && { [_u, (agh_climb_hold get "lenMax") - 0.8] call (_s get "toLen"); true } }, [_p1, _ropes select 0], 40] call skd_fnc_on;
    [(_ropes select 0) getVariable "agh_holderPart", "==", 1, "p1 is on the lower part"] call skd_fnc_expect;
}] call skd_fnc_step;

// [anchor] call _state: what a machine has of a rope, each number as text to a tenth of a millimetre, since a number that
// goes to or comes from another machine as an argument of a step is cut to six digits, 4 cm for a place 14 km out.
private _state = {
    params ["_a"];
    private _text = { params ["_v"]; if (_v isEqualType []) then { _v apply { [_x] call _text } } else { if (_v isEqualType 0) then { _v toFixed 4 } else { _v } } };
    private _have = ["agh_corners", "agh_parts", "agh_spare", "agh_caught", "agh_length", "agh_item", "agh_source", "agh_bottomASL", "agh_holderPart"] apply { [_a getVariable _x] call _text };
    _have pushBack netId (_a getVariable ["agh_holder", objNull]);
    _have
};
// [name, anchors] call _same: p2 lists those ropes and no other, once each, and has each as the server does.
private _same = {
    params ["_name", "_all"];
    ["p2", { params ["_all"]; private _l = agh_rope_list - [objNull]; count _l == count _all && { (_all findIf { !(_x in _l) || { isNil { _x getVariable "agh_ropeDrawn" } } }) < 0 } && { count agh_rope_drawn == count _all } }, _name + ": p2 lists and draws each rope once and no other", 30, [_all]] call skd_fnc_waitUntil;
    {
        ["p2", _state, "==", [_x] call _state, format ["%1: p2 has rope %2's corners, parts, coil, bottom and holder as the server has them", _name, _forEachIndex], 10, [_x]] call skd_fnc_expectOn;
        [_x, ["p1", "p2"], !isNull (_x getVariable ["agh_holder", objNull])] call (bk_rope get "expectDrawn");
        private _hook = {
            params ["_a"];
            private _h = (agh_rope_drawn getOrDefault [netId _a, createHashMap]) getOrDefault ["hook", objNull];
            [!isNull _h && { !isObjectHidden _h }, (getPosWorld _h) apply { round (_x * 20) / 20 }]
        };
        ["p2", _hook, "==", ["p1", _hook, [_x]] call skd_fnc_on, format ["%1: p2 shows rope %2's hook where p1 does", _name, _forEachIndex], 10, [_x]] call skd_fnc_expectOn;
    } forEach _all;
    ["p2", { missionNamespace getVariable ["agh_ropeCount", -1] }, "==", agh_ropeCount, _name + ": p2 has the server's count", 10] call skd_fnc_expectOn;
};

["p2 joins and has the four ropes, p1 on its part, and the hook that falls with its loose rope", {
    ["p2"] call skd_fnc_join;
    ["p2", { !isNull player && { alive player } }, "p2 is in the game", 60] call skd_fnc_waitUntil;
    ["p2", [1020, 1026, _ground], 0] call skd_fnc_place;
    ["joined", _ropes] call _same;
    ["p2", { params ["_u"]; "agh_rope_" in animationState _u }, "p2 shows p1 in a rope state", 10, [_p1]] call skd_fnc_waitUntil;
    ["p2", {
        private _f = (nearestObjects [player, ["agh_hook_falling"], 100]) select { !isObjectHidden _x };
        count _f == 1 && {
            private _r = (_f select 0) getVariable ["agh_looseRope", objNull];
            !isNull _r && { !isObjectHidden ((ropeSegments _r) param [0, objNull]) } && { (AGLToASL ((ropeEndPosition _r) select 0)) distance (getPosASL (_f select 0)) < 1 }
        }
    }, "p2 shows the falling hook with its loose rope tied to it", 20] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the hook lies still, and p2 has the rope it leaves in its place", {
    removeMissionEventHandler ["EachFrame", bk_lateEh];
    bk_lateEh = -1;
    ["server", { agh_lay_queue isEqualTo [] }, "the hook has its rope", 20] call skd_fnc_waitUntil;
    private _all = _ropes + ((allMissionObjects "agh_anchor") - _ropes);
    [count _all, "==", 5, "five ropes are up"] call skd_fnc_expect;
    ["the hook lies", _all] call _same;
    ["p2", { (nearestObjects [player, ["agh_hook_falling", "agh_loose_end"], 100]) isEqualTo [] }, "p2 has nothing left of the hook in the air", 10] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 climbs off its part, and p2 takes the rope that lies back from its middle", {
    ["p1", { params ["_u"]; [_u, "down"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p2", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) && { !("agh_rope_" in animationState (_this select 1)) } }, "p2 shows p1 off the rope", 20, [_ropes select 0, _p1]] call skd_fnc_waitUntil;
    private _c = (_ropes select 2) getVariable "agh_corners";
    private _u = ["p2"] call skd_fnc_player;
    private _mid = (((_c select 0) vectorAdd (_c select -1)) vectorMultiply 0.5) vectorAdd [1.5, 0, 0];
    _mid set [2, _ground];
    ["p2", { if (backpack player isEqualTo "") then { player addBackpack "B_AssaultPack_rgr" } }] call skd_fnc_on;
    ["p2", _mid, 0] call skd_fnc_place;
    ["server", { (getPosASL (_this select 0)) distance2D (_this select 1) < 0.5 }, "the server has p2 there", 10, [_u, _mid]] call skd_fnc_waitUntil;
    ["p2", { [player, _this select 0] call agh_fnc_retrieve; true }, [_ropes select 2]] call skd_fnc_on;
    ["p2", { "agh_hook_long" in magazines player }, "p2 has the hook", 10] call skd_fnc_waitUntil;
    { [_x, { isNull (_this select 0) && { count agh_rope_drawn == 4 } }, _x + " draws the other four ropes alone", 10, [_ropes select 2]] call skd_fnc_waitUntil } forEach ["p1", "p2"];
    [agh_ropeCount, "==", 4, "four ropes count"] call skd_fnc_expect;
}] call skd_fnc_step;
