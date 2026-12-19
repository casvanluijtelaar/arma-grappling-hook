// @check CLB-16 The room a climber needs to go onto their feet standing holds the game's standing soldier with each weapon in hand
// @tags backend backend-m17 backend-climb CLB-16 CLB-08
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-16 and section 1 of spec/04-functional-requirements.md, "Ground under the feet" (docs/climbing.md, "Feet on
// solid ground"): the height of the game's standing soldier, measured as backend/climb/CLB-08-the-room-fits-the-crouch
// measures the crouch. p1 stands on open ground in each standing state a climber goes onto their feet in, with the
// MX, the P07 and nothing in hand (agh_fnc_weaponMove), and the highest point of its hit and fire geometry above
// its feet is measured. AGH_STAND_HEIGHT, 1.9 m, the height the mod looks for room to stand in, holds the highest
// of them, and is no more than 0.15 m above it, so a climber is not made to crouch where they could stand.

call skd_lib_backend_weapons;
private _p1 = ["p1"] call skd_fnc_player;
private _stand = 1.9;

["p1 stands with each weapon, and the standing room holds them", {
    private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
    private _r = ["p1", {
        params ["_u", "_kit"];
        private _out = [];
        {
            if (_x isEqualTo "") then { _u action ["SwitchWeapon", _u, _u, 299] } else { _u selectWeapon _x };
            private _t = diag_tickTime;
            waitUntil { currentWeapon _u isEqualTo _x || { diag_tickTime - _t > 10 } };
            private _move = [_u, false] call agh_fnc_weaponMove;
            _t = diag_tickTime;
            waitUntil { animationState _u isEqualTo toLowerANSI _move || { diag_tickTime - _t > 5 } };
            _t = diag_tickTime;
            waitUntil { diag_tickTime - _t > 1 };
            private _top = 0;
            {
                private _lod = _x;
                {
                    private _p = _u selectionPosition [_x, _lod];
                    if (_p isNotEqualTo [0, 0, 0]) then { _top = _top max (_p select 2) };
                } forEach (_u selectionNames _lod);
            } forEach ["HitPoints", "FireGeometry"];
            _out pushBack [animationState _u, round (_top * 100) / 100];
        } forEach [_kit select 0, _kit select 1, ""];
        _u selectWeapon (_kit select 0);
        [_u] call agh_fnc_weaponMove;
        _out
    }, [_p1, _kit], 60] call skd_fnc_on;
    ["each standing state and its top above the feet", _r] call skd_fnc_evidence;
    private _max = 0;
    { _max = _max max (_x select 1) } forEach _r;
    [_max, "<=", _stand, "the standing soldier's top is within AGH_STAND_HEIGHT"] call skd_fnc_expect;
    [_stand - _max, "<=", 0.15, "AGH_STAND_HEIGHT is no more than 0.15 m above it"] call skd_fnc_expect;
}] call skd_fnc_step;
