// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The backend's helpers for weapons on the rope and the mod's own animation states (CLB-03, CLB-09, M05).
// call skd_lib_backend_weapons returns them as a hash map, bk_weapons.

bk_weapons = createHashMapFromArray [
    // [unit] call kit, where the unit is local: makes sure it carries an MX with a spare magazine and a P07
    // with a spare magazine, both loaded. Returns [primary, handgun].
    ["kit", {
        params ["_u"];
        if (primaryWeapon _u isEqualTo "") then {
            _u addMagazine "30Rnd_65x39_caseless_mag";
            _u addWeapon "arifle_MX_F";
        };
        if (handgunWeapon _u isEqualTo "") then {
            _u addMagazine "16Rnd_9x21_Mag";
            _u addWeapon "hgun_P07_F";
        };
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        {
            private _mags = getArray (configFile >> "CfgWeapons" >> _x >> "magazines");
            if (_mags isNotEqualTo []) then {
                private _mag = _mags select 0;
                if (({ _x isEqualTo _mag } count magazines _u) < 2) then { _u addMagazines [_mag, 2] };
                if ((_u ammo _x) == 0) then { _u setAmmo [_x, 1e6] };
            };
        } forEach [primaryWeapon _u, handgunWeapon _u];
        [primaryWeapon _u, handgunWeapon _u]
    }],

    // [unit, weapon, ceiling] call take, where the unit is local: takes the weapon in hand and waits until
    // it is the weapon in hand. Returns whether it is.
    ["take", {
        params ["_u", "_w", ["_ceiling", 10]];
        _u selectWeapon _w;
        private _t = diag_tickTime;
        waitUntil { currentWeapon _u isEqualTo _w || { diag_tickTime - _t > _ceiling } };
        currentWeapon _u isEqualTo _w
    }],

    // [unit, states, ceiling] call waitAnim, where the unit is local: waits until the unit's animation state
    // is one of states. Returns the state it is in.
    ["waitAnim", {
        params ["_u", "_states", ["_ceiling", 10]];
        private _t = diag_tickTime;
        waitUntil { (animationState _u) in _states || { diag_tickTime - _t > _ceiling } };
        animationState _u
    }],

    // The mod's own animation states (addons/anims, docs/animations.md): the climbs in each of their paces.
    ["paces", ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"]],
    ["climbs", ["agh_rope_up", "agh_rope_down", "agh_rope_up_rfl", "agh_rope_down_rfl"]],
    ["states", [
        "agh_rope_hold", "agh_rope_line", "agh_rope_slide", "agh_rope_side",
        "agh_rope_push", "agh_rope_swing", "agh_rope_over",
        "agh_rope_slide_rfl", "agh_rope_side_rfl", "agh_rope_push_rfl", "agh_rope_over_rfl", "agh_rope_rfl",
        "agh_rope_pst", "agh_rope_rfl_pst", "agh_rope_rfl_pst_end", "agh_rope_pst_rfl", "agh_rope_pst_rfl_end"
    ] + flatten (["agh_rope_up", "agh_rope_down", "agh_rope_up_rfl", "agh_rope_down_rfl"] apply {
        private _move = _x;
        ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"] apply { _move + "_" + _x }
    })],

    // [unit, move] call climbing, where the unit is local: whether the unit is in a pace of the climbing move,
    // such as agh_rope_up_rfl.
    ["climbing", {
        params ["_u", "_move"];
        private _s = animationState _u;
        ((_s select [0, count _move + 1]) isEqualTo (_move + "_")) && { (_s select [count _move + 1]) in ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"] }
    }],

    // [unit] call bodyRoom, where the unit is local and on a rope: the least distance, up to 1 m, from the
    // climber's drawn body to a surface across the ground, the climber and the rope aside. The body is the
    // keep-out's (CLB-14): from the unit's origin forward to the hands' line, 0.55 m the way it faces, at the
    // feet, the hips and the hands; from its origin and its middle eight rays go out, and one runs along it. A
    // surface the body is in reads 0.
    ["bodyRoom", {
        params ["_u"];
        private _o = getPosASL _u;
        private _d = vectorDir _u;
        private _f = vectorNormalized [_d select 0, _d select 1, 0];
        private _least = 1;
        {
            private _back = _o vectorAdd [0, 0, _x];
            private _front = _back vectorAdd (_f vectorMultiply 0.5);
            {
                _x params ["_pos", "", "_obj"];
                if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith { _least = 0 };
            } forEach (lineIntersectsSurfaces [_front, _back, _u, objNull, true, 2, "GEOM", "VIEW"]);
            {
                private _p = _x;
                for "_a" from 0 to 315 step 45 do {
                    private _r = [sin _a, cos _a, 0];
                    {
                        _x params ["_pos", "", "_obj"];
                        if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith { _least = _least min (_pos distance _p) };
                    } forEach (lineIntersectsSurfaces [_p, _p vectorAdd (_r vectorMultiply 1), _u, objNull, true, 2, "GEOM", "VIEW"]);
                };
            } forEach [_back, _back vectorAdd (_f vectorMultiply 0.25)];
        } forEach [0.15, 0.9, 1.6];
        _least
    }],

    // [unit] call restand, where the unit is local: back on its feet with the weapon in hand, off any rope
    // state, for the next step.
    ["restand", {
        params ["_u"];
        if (!isNil "agh_climb_hold") then { [_u, "removed"] call agh_fnc_holdEnd };
        [_u] call agh_fnc_weaponMove;
    }]
];
bk_weapons
