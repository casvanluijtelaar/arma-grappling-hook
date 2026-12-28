// @check CLB-08 The room to climb over is sized to the crouch a climb over ends in, on a pitched roof too, and the room to stand up to the standing soldier, with each weapon in hand
// @tags backend backend-m05 backend-climb CLB-08 CLB-15 CLB-16
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-08 and section 1 of spec/04-functional-requirements.md, "Room to climb over" (docs/climbing.md,
// "Climbing over"). p1 stands on open ground in each crouching state a climb over ends in, with the MX, the P07
// and nothing in hand (agh_fnc_weaponMove). Its body is measured by the points of its hit and fire geometry,
// which move with the pose (the memory holds points, such as water_surface, that stay where the model has
// them standing): the highest above its feet, and how far they reach along and across its facing. The room's
// settings hold that crouch: the height above the lip at least its top, the end point 0.35 of the depth back from
// the lip, at least its reach behind its feet, the rest of the depth at least its reach ahead, and the width
// at least its reach across (agh_fnc_roomCheck). Standing, measured the same way, AGH_STAND_HEIGHT, the 1.9 m the
// mod looks for to stand a climber up in (CLB-16), holds the highest top and is no more than 0.15 m above it, so a
// climber is not made to crouch where they could stand. Last, the room over a pitched roof's eave leans with the roof: clear
// on the bare roof of a house, and not with a container 1 m over it, nor over a flat top with a step 0.5 m behind its lip.

call skd_lib_backend_weapons;
private _p1 = ["p1"] call skd_fnc_player;

["p1 crouches and stands with each weapon and the room holds both", {
    private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
    private _r = ["p1", {
        params ["_u", "_kit"];
        private _out = [];
        {
            _x params ["_weapon", "_crouched"];
            if (_weapon isEqualTo "") then { _u action ["SwitchWeapon", _u, _u, 299] } else { _u selectWeapon _weapon };
            private _t = diag_tickTime;
            waitUntil { currentWeapon _u isEqualTo _weapon || { diag_tickTime - _t > 10 } };
            private _move = [_u, _crouched] call agh_fnc_weaponMove;
            _t = diag_tickTime;
            waitUntil { animationState _u isEqualTo toLowerANSI _move || { diag_tickTime - _t > 5 } };
            _t = diag_tickTime;
            waitUntil { diag_tickTime - _t > 1 };
            private _top = 0;
            private _front = 0;
            private _back = 0;
            private _side = 0;
            {
                private _lod = _x;
                {
                    private _p = _u selectionPosition [_x, _lod];
                    if (_p isNotEqualTo [0, 0, 0]) then {
                        _top = _top max (_p select 2);
                        _front = _front max (_p select 1);
                        _back = _back min (_p select 1);
                        _side = _side max abs (_p select 0);
                    };
                } forEach (_u selectionNames _lod);
            } forEach ["HitPoints", "FireGeometry"];
            _out pushBack [animationState _u, [_top, _front, _back, _side] apply { round (_x * 100) / 100 }];
        } forEach (([true, false] apply { private _c = _x; [_kit select 0, _kit select 1, ""] apply { [_x, _c] } }) call { (_this select 0) + (_this select 1) });
        _u selectWeapon (_kit select 0);
        [_u] call agh_fnc_weaponMove;
        _out
    }, [_p1, _kit], 60] call skd_fnc_on;
    private _stand = 0;
    { _stand = _stand max ((_x select 1) select 0) } forEach (_r select [3, 3]);
    ["each crouch and each stand: state, [top above the feet, reach in front, reach behind, reach to the side]", _r] call skd_fnc_evidence;
    private _room = ["server", { [agh_roomHeight, agh_roomDepth, agh_roomWidth] }] call skd_fnc_on;
    ["the room's height, depth and width", _room] call skd_fnc_evidence;
    _room params ["_h", "_d", "_w"];
    {
        _x params ["_state", "_m"];
        _m params ["_top", "_front", "_back", "_side"];
        [_top, "<=", _h, format ["in %1 the crouch's top is within the room's height", _state]] call skd_fnc_expect;
        [-_back, "<=", 0.35 * _d, format ["in %1 the crouch's back stays on the top, the end point 0.35 of the room's depth from the lip", _state]] call skd_fnc_expect;
        [_front, "<=", 0.65 * _d, format ["in %1 the crouch reaches no further ahead than the room's depth", _state]] call skd_fnc_expect;
        [_side * 2, "<=", _w, format ["in %1 the crouch is no wider than the room", _state]] call skd_fnc_expect;
    } forEach (_r select [0, 3]);
    [_stand, "<=", 1.9, "the standing soldier's top is within AGH_STAND_HEIGHT"] call skd_fnc_expect;
    [1.9 - _stand, "<=", 0.15, "AGH_STAND_HEIGHT is no more than 0.15 m above it"] call skd_fnc_expect;
}] call skd_fnc_step;

["over a pitched roof the room leans with it, and an overhang or a step in it still refuses", {
    call skd_lib_backend_lay;
    private _z = getTerrainHeightASL [1000, 1060];
    // [class, x, y, m over the ground] call _put: the object there.
    private _put = {
        params ["_cls", "_x", "_y", "_up"];
        private _o = [_cls, [_x, _y, _z], 0] call skd_fnc_create;
        _o enableSimulationGlobal false;
        _o setPosASL [_x, _y, _z + _up];
        _o
    };
    // [x, y of a point over the top] call _lip: the south lip of the top there.
    private _lip = {
        params ["_x", "_y"];
        private _last = [];
        for "_i" from 0 to 600 do {
            private _q = _y - _i * 0.01;
            private _h = [[_x, _q, _z + 30], [_x, _q, _z - 1]] call (bk_lay get "ray");
            if (_h isEqualTo [] || { _last isNotEqualTo [] && { ((_h select 0) select 2) < (_last select 2) - 0.1 } }) exitWith {};
            _last = _h select 0;
        };
        _last
    };
    private _house = ["Land_i_House_Big_02_V1_F", 1000, 1060, 0] call _put;
    _house setPosATL [1000, 1060, 0];
    private _eave = [998.5, 1057] call _lip;
    private _back = ([[998.5, (_eave select 1) + 1.3, _z + 30], [998.5, (_eave select 1) + 1.3, _z]] call (bk_lay get "ray")) select 0;
    ["the eave, and how much higher the roof is 1.3 m behind it", [_eave, (_back select 2) - (_eave select 2)]] call skd_fnc_evidence;
    [(_back select 2) - (_eave select 2), ">", 0.2, "the roof rises behind its eave"] call skd_fnc_expect;
    private _over = [_eave, 0] call agh_fnc_roomCheck;
    [_over select 0, "==", true, "there is room on the pitched roof"] call skd_fnc_expect;
    [(_over select 1) select 2, ">", _eave select 2, "the climber ends on the roof, not in it"] call skd_fnc_expect;
    ["Land_Cargo20_military_green_F", 998.5, (_eave select 1) + 1.5, (_back select 2) - _z + 1] call _put;
    [([_eave, 0] call agh_fnc_roomCheck) select 0, "==", false, "there is none with a container 1 m over it"] call skd_fnc_expect;
    ["Land_Cargo20_military_green_F", 1030, 1060, 0] call _put;
    private _flat = [1030, 1060] call _lip;
    [([_flat, 0] call agh_fnc_roomCheck) select 0, "==", true, "there is room on a flat top"] call skd_fnc_expect;
    private _step = ["Land_Cargo20_military_green_F", 1030, 1060, 0.5] call _put;
    _step setPosASL [1030, (getPosASL _step select 1) + 0.5, (_flat select 2) - 2.09];
    [([_flat, 0] call agh_fnc_roomCheck) select 0, "==", false, "there is none with a step 0.5 m high 0.5 m behind the lip"] call skd_fnc_expect;
}] call skd_fnc_step;
