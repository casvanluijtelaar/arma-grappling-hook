// @check CLB-08 The room to climb over is sized to the crouch a climb over ends in, with each weapon in hand
// @tags backend backend-m05 backend-climb CLB-08 CLB-15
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
// at least its reach across (agh_fnc_roomCheck).

call skd_lib_backend_weapons;
private _p1 = ["p1"] call skd_fnc_player;

["p1 crouches with each weapon and the room holds the crouch", {
    private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
    private _r = ["p1", {
        params ["_u", "_kit"];
        private _out = [];
        {
            if (_x isEqualTo "") then { _u action ["SwitchWeapon", _u, _u, 299] } else { _u selectWeapon _x };
            private _t = diag_tickTime;
            waitUntil { currentWeapon _u isEqualTo _x || { diag_tickTime - _t > 10 } };
            private _move = [_u, true] call agh_fnc_weaponMove;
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
        } forEach [_kit select 0, _kit select 1, ""];
        _u selectWeapon (_kit select 0);
        [_u] call agh_fnc_weaponMove;
        _out
    }, [_p1, _kit], 60] call skd_fnc_on;
    ["each crouch: state, [top above the feet, reach in front, reach behind, reach to the side]", _r] call skd_fnc_evidence;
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
    } forEach _r;
}] call skd_fnc_step;
