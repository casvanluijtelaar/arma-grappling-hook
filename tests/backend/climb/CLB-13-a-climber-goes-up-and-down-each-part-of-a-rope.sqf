// @check CLB-13 A climber goes up and down each part of a rope over a ledge, over a wall, down a steep slope and past a slight bend, gets on the part they face or the nearest, never one behind a wall, over a balcony's railing too, and climbs over at every edge
// @tags backend backend-m14 backend-climb CLB-13 CLB-08 CLB-14 CLB-16 PR-06 PR-07 PR-08 ROPE-01 AUTH-06
// @setups sp-cba dedicated-hc-cba dedicated-two-cba
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-13 (docs/climbing.md, "The parts of a rope"). No other test climbs a rope with more than one part or a part that is
// not straight: every other climb is on one straight face. Four ropes hang side by side on VR:
// - over a ledge, two containers on a third that stands 1.6 m further out: a part to the ledge and one to the ground;
// - over a compound wall, from the ground north of it to the ground south of it: a part on each side;
// - down a container tilted by 20 degrees, whose face leans out as it goes down: one part that leans;
// - over a container that stands 0.25 m further out than the one on it: one part with a slight bend on its way.
// A fifth hangs down the front of a hotel, just outside a balcony's railing, which stands higher than the hip.
// Every frame of each climb p1's machine reads the state, the part, the length of rope above the hip, and what lies
// between the hip and a point 2 m out: anything there means the climber is in the wall. In every stop the rope is drawn
// as the server has it (backend_rope, "expectDrawn"), with the part held through the hip. With a second player in the game,
// p2 watches from 14 m off: it draws the rope as the server has it at each stop, shows p1 in a rope state on each part, and
// shows p1 off the rope where p1 stands after each climb over.

call skd_lib_backend_rope;
call skd_lib_backend_swing;
call skd_lib_backend_lay;
call (bk_rope get "cleanup");
call (bk_swing get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["p1", "agh_refused"] call skd_fnc_record;
private _seers = call (bk_rope get "players");
private _others = _seers - ["p1"];
private _ground = getTerrainHeightASL [1000, 1035];
private _boxH = 2.59;
[{ removeMissionEventHandler ["EachFrame", missionNamespace getVariable ["bk_partEh", -1]] }, [], "p1"] call skd_fnc_cleanup;

private _down = { params ["_x", "_y"]; ((([[_x, _y, _ground + 30], [_x, _y, _ground - 1]] call (bk_lay get "ray")) param [0, [0, 0, 0]]) select 2) };
// [x, y, z, pitch] call _box: a container with its base there.
private _box = {
    params ["_x", "_y", "_z", ["_pitch", 0]];
    private _c = ["Land_Cargo20_military_green_F", [_x, _y, _ground], 0] call skd_fnc_create;
    _c enableSimulationGlobal false;
    if (_pitch != 0) then { _c setVectorDirAndUp [[0, cos _pitch, sin _pitch], [0, -(sin _pitch), cos _pitch]] };
    _c setPosASL [_x, _y, _ground + _z];
    _c
};
// [x, y] call _lipOf: the south lip of what stands there, [y, z].
private _lipOf = {
    params ["_x", "_y"];
    private _z = [_x, _y] call _down;
    private _was = _y;
    for "_i" from 1 to 400 do {
        private _q = _y - _i * 0.01;
        private _h = [_x, _q] call _down;
        if (_h < _z - 0.02) exitWith {};
        _was = _q;
        _z = _h;
    };
    [_was, _z]
};
// [pos, dir, name] call _stand: p1 stands there, and the server has p1 there, facing so.
private _stand = {
    params ["_pos", "_dir", "_name", ["_near", 0.5]];
    ["p1", _pos, _dir] call skd_fnc_place;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, _name + ": p1 stands", 10, [_p1]] call skd_fnc_waitUntil;
    ["server", { params ["_u", "_p", "_d", "_near"]; (getPosASL _u) distance _p < _near && { abs (((getDir _u) - _d + 540) mod 360 - 180) < 5 } }, _name + ": the server has p1 there", 10, [_p1, _pos, _dir, _near]] call skd_fnc_waitUntil;
};
// [name, part] call _on: p1 gets on, on that part.
private _on = {
    params ["_name", "_want"];
    // Rested, as stamina would end the later climbs (CLB-04).
    private _got = ["p1", { (_this select 0) setStamina 60; _this call (call skd_lib_backend_swing get "getOn") }, [_p1, bk_a], 20] call skd_fnc_on;
    if (!_got) then { [_name + ": what the server answered, where p1 stood", [(["p1", "agh_refused"] call skd_fnc_events) apply { _x get "args" }, ["p1", { [getPosASL player, getDir player, animationState player] }] call skd_fnc_on, ["server", { _this call agh_fnc_ropeWayOn }, [_p1, bk_a]] call skd_fnc_on]] call skd_fnc_evidence };
    [_got, "==", true, _name + ": p1 is on the rope"] call skd_fnc_expect;
    [["agh_holder", "agh_holderPart"] apply { bk_a getVariable _x }, "==", [_p1, _want], _name + ": the server has p1 on that part"] call skd_fnc_expect;
    { [_x, { params ["_u", "_a", "_part"]; "agh_rope_" in animationState _u && { (_a getVariable ["agh_holderPart", -2]) == _part } && { (_a getVariable ["agh_holder", objNull]) isEqualTo _u } }, format ["%1: %2 shows p1 on that part, in a rope state", _name, _x], 10, [_p1, bk_a, _want]] call skd_fnc_waitUntil } forEach _others;
};
// [name, input] call _go: p1 climbs that way until the climb ends or the rope's part does. Returns [state it ended in, frames,
// lengths it began and ended at, the frames in which something lay before the hip as [length, what, m], the longest time the
// length stood still on the way, s, the parts it was on].
private _go = {
    params ["_name", "_input"];
    private _r = ["p1", {
        params ["_u", "_input", "_a"];
        bk_part = [[], [], []];
        bk_partU = _u;
        bk_partStill = [0, 0, -1];
        private _out = agh_climb_hold get "out";
        private _from = agh_climb_hold get "len";
        bk_partOut = _out;
        bk_partA = _a;
        bk_partEh = addMissionEventHandler ["EachFrame", {
            if (isNil "agh_climb_hold") exitWith {};
            private _hip = agh_climb_hold get "hang";
            private _len = agh_climb_hold get "len";
            (bk_part select 0) pushBack _len;
            (bk_part select 1) pushBackUnique (bk_partA getVariable ["agh_holderPart", -2]);
            private _hit = (lineIntersectsSurfaces [_hip vectorAdd (bk_partOut vectorMultiply 2), _hip, bk_partU, objNull, true, 8, "GEOM", "VIEW"]) select { isNull (_x select 2) || { !(((getModelInfo (_x select 2)) select 0) in ["rope.p3d", "hook_bare.p3d", "hook_bare_fly.p3d"]) } };
            if (_hit isNotEqualTo []) then { (bk_part select 2) pushBack [_len, (getModelInfo ((_hit select 0) select 2)) select 0, _hip distance ((_hit select 0) select 0)] };
            if (abs (_len - (bk_partStill select 2)) > 0.001) then { bk_partStill set [1, time]; bk_partStill set [2, _len] };
            bk_partStill set [0, (bk_partStill select 0) max (time - (bk_partStill select 1))];
        }];
        bk_partStill set [1, time];
        [_u, _input] call agh_fnc_setClimbInput;
        private _end = time + 40;
        waitUntil {
            private _s = _u getVariable ["agh_climbState", "OFF"];
            _s isEqualTo "OFF" || { _input isEqualTo "up" && { _s isEqualTo "AT_TOP" } } || { time > _end } || { (bk_partStill select 0) > 3 }
        };
        if (!isNil "agh_climb_hold") then { [_u, "none"] call agh_fnc_setClimbInput };
        removeMissionEventHandler ["EachFrame", bk_partEh];
        bk_partEh = -1;
        [_u getVariable ["agh_climbState", "OFF"], count (bk_part select 0), [_from, (bk_part select 0) param [count (bk_part select 0) - 1, -1]], bk_part select 2, bk_partStill select 0, bk_part select 1, getPosASL _u]
    }, [_p1, _input, bk_a], 60] call skd_fnc_on;
    [_name + ": ended in, frames, lengths, frames with something before the hip, longest stop, parts, feet", [_r select 0, _r select 1, _r select 2, (_r select 3) select [0, 10], _r select 4, _r select 5, _r select 6]] call skd_fnc_evidence;
    [_r select 3, "==", [], _name + ": never in the wall"] call skd_fnc_expect;
    [_r select 4, "<", 0.6, _name + ": no stop on the way"] call skd_fnc_expect;
    [count (_r select 5), "<=", 2, _name + ": the climber stays on one part until they are off"] call skd_fnc_expect;
    _r
};
// [name] call _up: to the top of the part, where the rope is drawn through p1 and p1 is told they can climb over.
private _up = {
    params ["_name"];
    private _r = [_name, "up"] call _go;
    [_r select 0, "==", "AT_TOP", _name + ": stops at the edge"] call skd_fnc_expect;
    [bk_a, _seers, true] call (bk_rope get "expectDrawn");
    _r
};
// [name, top z] call _over: p1 climbs over and stands on what is there, off the rope.
private _over = {
    params ["_name", "_z"];
    ["p1", { [_this select 0] call agh_fnc_climbOver }, [_p1]] call skd_fnc_on;
    ["server", { isNull (bk_a getVariable ["agh_holder", objNull]) }, _name + ": the rope is free", 5] call skd_fnc_waitUntil;
    [bk_a getVariable "agh_holderPart", "==", -1, _name + ": no part is held"] call skd_fnc_expect;
    ["p1", { (_this select 0) getVariable ["agh_climbState", ""] isEqualTo "OFF" && { [_this select 0] call (call skd_lib_backend_rope get "landed") } }, _name + ": p1 stands", 10, [_p1]] call skd_fnc_waitUntil;
    if (_z > 0) then { [(["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on) select 2, "~=", [_z, 0.25], _name + ": on top"] call skd_fnc_expect };
    [bk_a, _seers] call (bk_rope get "expectDrawn");
    { [_x, { params ["_u", "_at"]; !("agh_rope_" in animationState _u) && { (getPosASLVisual _u) distance _at < 0.6 } }, format ["%1: %2 shows p1 off the rope where p1 stands", _name, _x], 10, [_p1, ["p1", { getPosASL player }] call skd_fnc_on]] call skd_fnc_waitUntil } forEach _others;
};
// [name, top z] call _off: down to the bottom of the part, onto their feet at that height.
private _off = {
    params ["_name", "_z"];
    private _r = [_name, "down"] call _go;
    [_r select 0, "==", "OFF", _name + ": off the rope at the bottom"] call skd_fnc_expect;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, _name + ": p1 stands", 10, [_p1]] call skd_fnc_waitUntil;
    [(["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on) select 2, "~=", [_z, 0.2], _name + ": on what the part's bottom lies on"] call skd_fnc_expect;
    ["server", { isNull (bk_a getVariable ["agh_holder", objNull]) }, _name + ": the rope is free", 5] call skd_fnc_waitUntil;
};
private _show = {
    params ["_name"];
    { [_x, { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } }, format ["%1: %2 draws it", _name, _x], 10, [bk_a]] call skd_fnc_waitUntil } forEach _seers;
    { [_x, [((getPosASL bk_a) select 0) + 6, 1026, _ground], 0] call skd_fnc_place } forEach _others;
    [_name + ": corners, parts, end in the air", ["agh_corners", "agh_parts", "agh_rope_hangs"] apply { bk_a getVariable _x }] call skd_fnc_evidence;
};

["over a ledge: up to it, over onto it, up to the top, and down both parts again", {
    private _x0 = 1000;
    [_x0, 1040 - 1.6, 0] call _box;
    [_x0, 1040, _boxH] call _box;
    [_x0, 1040, 2 * _boxH] call _box;
    ([_x0, 1040] call _lipOf) params ["_south", "_topZ"];
    private _ledgeZ = [_x0, _south - 0.5] call _down;
    ["p1", { abs ((((([[_this select 0, _this select 1, 40], [_this select 0, _this select 1, 0]] call (call skd_lib_backend_lay get "ray"))) param [0, [0, 0, 0]]) select 2) - (_this select 2)) < 0.05 }, "p1 has the containers", 20, [_x0, 1040, _topZ]] call skd_fnc_waitUntil;
    // A thrown hook's, as a placed one's ends on the ledge (PLC-02).
    private _from = [_x0, _south - 12, _ground + 1.6];
    bk_a = (([[[_from, [_from, [_x0, _south + 0.5, _topZ], true] call (bk_lay get "fly")]], 0, _p1] call (bk_lay get "land")) select 0) get "anchor";
    ["ledge"] call _show;
    [count (bk_a getVariable "agh_parts"), "==", 2, "two parts"] call skd_fnc_expect;
    [[_x0 + 0.3, _south - 2.5, _ground], 0, "at the foot"] call _stand;
    ["at the foot", 1] call _on;
    ["up to the ledge"] call _up;
    ["onto the ledge", _ledgeZ] call _over;
    // On the ledge both parts are in reach: the wall's facing in, the lower one's facing out over the drop, and with neither
    // faced, along the ledge, the nearest.
    { [[_x0 + 0.5, _south - 1.05, _ledgeZ], _x select 0, "on the ledge"] call _stand; [(["server", { _this call agh_fnc_ropeWayOn }, [_p1, bk_a]] call skd_fnc_on) param [0, -1], "==", _x select 1, format ["on the ledge facing %1 degrees, the part", _x select 0]] call skd_fnc_expect } forEach [[0, 0], [180, 1], [90, 1]];
    [[_x0 + 0.5, _south - 1.05, _ledgeZ], 0, "on the ledge, facing the wall"] call _stand;
    ["on the ledge", 0] call _on;
    ["up to the top"] call _up;
    ["onto the top", _topZ] call _over;
    [[_x0 + 0.5, _south + 0.5, _topZ], 180, "on the top, facing out"] call _stand;
    ["from the top", 0] call _on;
    ["down to the ledge", _ledgeZ] call _off;
    [[_x0 + 0.5, _south - 1.1, _ledgeZ], 180, "on the ledge, facing out"] call _stand;
    ["from the ledge", 1] call _on;
    ["down to the ground", _ground] call _off;
    // Nobody gets on from the top while facing it from too far, nor from under the ledge's floor.
    // Where it can be retrieved from the top it can be got on.
    [[_x0, _south + 1.8, _topZ], 180, "1.8 m behind the edge"] call _stand;
    [(["server", { _this call agh_fnc_ropeWayOn }, [_p1, bk_a]] call skd_fnc_on) param [0, -1], "==", 0, "1.8 m behind the edge the upper part is in reach"] call skd_fnc_expect;
    [[_x0, _south + 2.3, _topZ], 180, "2.3 m behind the edge"] call _stand;
    [["server", { _this call agh_fnc_ropeWayOn }, [_p1, bk_a]] call skd_fnc_on, "==", [], "2.3 m behind the edge no part is in reach"] call skd_fnc_expect;
    ["server", { [bk_a, "retrieved"] call agh_fnc_ropeRemove }] call skd_fnc_on;
}] call skd_fnc_step;

["over a wall: a part on each side, neither through the wall", {
    private _x0 = 1040;
    private _wall = ["Land_Mil_WallBig_4m_F", [_x0, 1040, _ground], 0] call skd_fnc_create;
    _wall enableSimulationGlobal false;
    private _ty = 1040;
    private _best = 0;
    for "_i" from -100 to 100 do { private _z = [_x0, 1040 + _i * 0.01] call _down; if (_z > _best) then { _best = _z; _ty = 1040 + _i * 0.01 } };
    ["the wall's top", [_ty, _best - _ground]] call skd_fnc_evidence;
    ["p1", { ([[_this select 0, _this select 1, 40], [_this select 0, _this select 1, 0]] call (call skd_lib_backend_lay get "ray")) param [0, [0, 0, 0]] select 2 > (_this select 2) - 0.1 }, "p1 has the wall", 20, [_x0, _ty, _best]] call skd_fnc_waitUntil;
    private _from = [_x0, 1031, _ground + 1.6];
    private _f = [_from, [_x0, 1045, _ground], true] call (bk_lay get "fly");
    [(_f select 0) select 1, ">", 1042, "the hook flies over the wall"] call skd_fnc_expect;
    private _l = ([[[_from, _f]], 0, _p1] call (bk_lay get "land")) select 0;
    bk_a = _l get "anchor";
    ["wall"] call _show;
    private _parts = bk_a getVariable "agh_parts";
    [count _parts, "==", 2, "two parts"] call skd_fnc_expect;
    private _south = _parts findIf { abs ((_x select 2) - 180) < 30 };
    [_south, ">=", 0, "one faces south"] call skd_fnc_expect;
    private _facing = [0, 180];
    {
        private _side = ["south", "north"] select _forEachIndex;
        private _i = [_south, 1 - _south] select _forEachIndex;
        private _y = _ty + ([-1, 1] select _forEachIndex) * 1.1;
        // Whichever way they face, the part beyond the wall is not in reach.
        {
            [[_x0 + 0.4, _y, _ground], _x, _side + " of the wall"] call _stand;
            [(["server", { _this call agh_fnc_ropeWayOn }, [_p1, bk_a]] call skd_fnc_on) param [0, -1], "==", _i, format ["%1 of the wall, facing %2 degrees, the part on this side", _side, _x]] call skd_fnc_expect;
        } forEach [90, 180, 0];
        [[_x0 + 0.4, _y, _ground], _facing select _forEachIndex, _side + " of the wall"] call _stand;
        [_side, _i] call _on;
        [_side + ", up"] call _up;
        [_side + ", down", _ground] call _off;
        [[_x0 + 0.4, _y, _ground], _facing select _forEachIndex, _side + " of the wall"] call _stand;
        [_side, _i] call _on;
        [_side + ", up again"] call _up;
        // What a climber does on a top this narrow is the game's (CLB-13).
        [_side + ", over", -1] call _over;
    } forEach [0, 1];
    ["server", { [bk_a, "retrieved"] call agh_fnc_ropeRemove }] call skd_fnc_on;
}] call skd_fnc_step;

{
    _x params ["_name", "_x0", "_make"];
    [_name, {
        call _make;
        ([_x0, 1040] call _lipOf) params ["_south", "_topZ"];
        ["p1", { abs ((((([[_this select 0, _this select 1, 40], [_this select 0, _this select 1, 0]] call (call skd_lib_backend_lay get "ray"))) param [0, [0, 0, 0]]) select 2) - (_this select 2)) < 0.05 }, "p1 has it", 20, [_x0, 1040, [_x0, 1040] call _down]] call skd_fnc_waitUntil;
        bk_a = [[_x0, _south, _topZ], 180] call (bk_rope get "put");
        [_name] call _show;
        private _parts = bk_a getVariable "agh_parts";
        [count _parts, "==", 1, _name + ": one part"] call skd_fnc_expect;
        private _foot = (_parts select 0) select 1;
        [[_x0 + 0.3, (_foot select 1) - 0.8, _ground], 0, _name + ": at the foot"] call _stand;
        [_name, 0] call _on;
        [_name + ", up"] call _up;
        [_name + ", over", -1] call _over;
        [[_x0 + 0.3, _south + 0.5, [_x0 + 0.3, _south + 0.5] call _down], 180, _name + ": on the top, facing out", 1.3] call _stand;
        [_name + ", from the top", 0] call _on;
        [_name + ", down", _ground] call _off;
        // Off to the side on the lower face and let go of the walk, they come to hang under the rope again and are never in it.
        [[_x0 + 0.3, (_foot select 1) - 0.8, _ground], 0, _name + ": at the foot"] call _stand;
        [_name, 0] call _on;
        private _r = ["p1", {
            params ["_u"];
            private _s = call skd_lib_backend_swing;
            [_u, (agh_climb_hold get "lenMax") - 1.2] call (_s get "toLen");
            private _h0 = +(agh_climb_hold get "hang");
            bk_wide = 0;
            private _eh = addMissionEventHandler ["EachFrame", { bk_wide = bk_wide max abs (((agh_climb_hold get "hang") select 0) - ((agh_climb_hold get "part") get "way" select 0 select 0)) }];
            [_u, "right"] call agh_fnc_setSideInput;
            [1.5] call (_s get "waitGame");
            [_u, "none"] call agh_fnc_setSideInput;
            private _t = time;
            waitUntil { agh_climb_hold get "atRest" || { time - _t > 15 } };
            [_u] call agh_fnc_pushOff;
            [0.5] call (_s get "waitGame");
            waitUntil { agh_climb_hold get "atRest" || { time - _t > 30 } };
            removeMissionEventHandler ["EachFrame", _eh];
            [_h0 distance (agh_climb_hold get "hang"), agh_climb_hold get "atRest", bk_wide]
        }, [_p1], 60] call skd_fnc_on;
        [_name + ": how far from where they hung they come to rest after a walk to the side and a push off, at rest, how far to the side they went", _r] call skd_fnc_evidence;
        [_r select 1, "==", true, _name + ": at rest"] call skd_fnc_expect;
        [_r select 2, ">", 0.3, _name + ": they walked the wall"] call skd_fnc_expect;
        [_r select 0, "<", 0.35, _name + ": under the rope again"] call skd_fnc_expect;
        [_name + ", down again", _ground] call _off;
        ["server", { [bk_a, "retrieved"] call agh_fnc_ropeRemove }] call skd_fnc_on;
    }] call skd_fnc_step;
} forEach [
    ["down a steep slope", 1080, { [_x0, 1038.6, -0.5, -20] call _box; [_x0, 1039.486, 1.934, -20] call _box; }],
    ["past a slight bend", 1120, { [_x0, 1040 - 0.25, 0] call _box; [_x0, 1040, _boxH] call _box; [_x0, 1040, 2 * _boxH] call _box; }]
];

["over a balcony's railing: the rope outside it is in reach at the height of the head", {
    private _at = [1300, 1040, _ground];
    private _hotel = ["Land_Hotel_01_F", _at, 0] call skd_fnc_create;
    _hotel enableSimulationGlobal false;
    _hotel setPosASL _at;
    { [_x, { (lineIntersectsSurfaces [_this vectorAdd [0, 0, 30], _this, objNull, objNull, true, 1, "GEOM", "VIEW"]) isNotEqualTo [] }, _x + " has the hotel", 30, _at vectorAdd [0, 0, 0.2]] call skd_fnc_waitUntil } forEach (["server"] + _seers);
    bk_a = [_at vectorAdd [2.5, 8.49, 10.99], 0] call (bk_rope get "put");
    ["balcony"] call _show;
    [_at vectorAdd [3.11, 7.59, 3.95], 345, "on the balcony"] call _stand;
    private _feet = ["p1", { getPosASL player }] call skd_fnc_on;
    private _over = [0.5, 1, 1.1, 1.2, 1.25, 1.3, 1.7] apply {
        [_x, ([_feet vectorAdd [0, 0, _x], [((getPosASL bk_a) select 0), ((getPosASL bk_a) select 1) + 0.4, (_feet select 2) + _x]] call (bk_lay get "ray")) isEqualTo []]
    };
    ["on the balcony: m over the feet, whether the way to the rope is clear there", _over] call skd_fnc_evidence;
    [_over select 1 select 1, "==", false, "the railing is higher than the hip"] call skd_fnc_expect;
    ["on the balcony", 0] call _on;
    ["down from the balcony", _ground] call _off;
    ["server", { [bk_a, "retrieved"] call agh_fnc_ropeRemove }] call skd_fnc_on;
}] call skd_fnc_step;
