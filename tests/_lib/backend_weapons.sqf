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

    // The mod's own animation states (addons/anims, docs/animations.md): for each kind of weapon in hand the
    // climber's holding still, their moves with and without the wall at their feet, and the walks on the wall, each
    // in its paces.
    ["paces", ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"]],
    ["states", [
        "agh_rope_hold", "agh_rope_rfl", "agh_rope_pst", "agh_rope_swing_climb_gun", "agh_rope_over", "agh_rope_over_rfl",
        "agh_rope_rfl_pst", "agh_rope_rfl_pst_end", "agh_rope_pst_rfl", "agh_rope_pst_rfl_end"
    ] + flatten (["", "_rfl", "_pst"] apply {
        private _tail = _x;
        (["swing", "swing_climb", "swing_slide", "slide", "push", "side"] apply { "agh_rope_" + _x + _tail })
        + (["up", "down"] apply {
            private _move = "agh_rope_" + _x + _tail;
            ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"] apply { _move + "_" + _x }
        })
        + (["side_left", "side_right"] apply {
            private _move = "agh_rope_" + _x + _tail;
            ["025", "035", "050", "071", "100", "141", "200"] apply { _move + "_" + _x }
        })
    }) + flatten (["up", "down"] apply {
        // The grapple gun's motor (GUN-07).
        private _move = "agh_rope_" + _x + "_gun";
        ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"] apply { _move + "_" + _x }
    })],

    // [unit, move] call climbing, where the unit is local: whether the unit is in a pace of the walking move,
    // such as agh_rope_up_rfl.
    ["climbing", {
        params ["_u", "_move"];
        private _s = animationState _u;
        ((_s select [0, count _move + 1]) isEqualTo (_move + "_")) && { (_s select [count _move + 1]) in ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"] }
    }],

    // The joints of the drawn body from the toes to the head, hands aside, each with how far the body reaches round
    // it, in metres: a boot, a knee, the seat, the chest, a shoulder, an elbow, the head.
    ["joints", [["lefttoebase", 0.05], ["righttoebase", 0.05], ["leftfoot", 0.06], ["rightfoot", 0.06], ["leftleg", 0.07], ["rightleg", 0.07],
        ["pelvis", 0.15], ["spine3", 0.15], ["leftshoulder", 0.07], ["rightshoulder", 0.07], ["leftforearm", 0.06], ["rightforearm", 0.06], ["head", 0.12]]],

    // [unit, hip, out] call faceFrom, where the unit is local: how far the plain face is from the hip, the nearest of
    // rays at the hip and 0.3 m above and below it, as one may pass through the seam between two containers.
    ["faceFrom", {
        params ["_u", "_hip", "_out"];
        private _face = 9;
        {
            private _from = _hip vectorAdd [0, 0, _x];
            {
                _x params ["_pos", "", "_obj"];
                if (isNull _obj || { ((getModelInfo _obj) select 0) isNotEqualTo "rope.p3d" }) exitWith { _face = _face min (_from distance _pos) };
            } forEach (lineIntersectsSurfaces [_from, _from vectorAdd (_out vectorMultiply -8), _u, objNull, true, 3, "GEOM", "VIEW"]);
        } forEach [-0.3, 0, 0.3];
        _face
    }],

    // [unit] call bodyRoom, where the unit is local and on a rope that hangs down a plain face: how far the drawn body
    // is off the face, [metres, joint], the joint nearest to it less what the body reaches round it. The face is
    // where a ray from the hip the climber hangs by meets it; below 0 the body is in it.
    ["bodyRoom", {
        params ["_u"];
        private _out = agh_climb_hold get "out";
        private _hip = getPosASLVisual _u vectorAdd [0, 0, 1];
        private _face = [_u, _hip, _out] call ((call skd_lib_backend_weapons) get "faceFrom");
        private _best = [9, ""];
        {
            _x params ["_joint", "_round"];
            private _off = ((_u modelToWorldVisualWorld (_u selectionPosition _joint)) vectorDiff _hip) vectorDotProduct _out;
            if (_face + _off - _round < _best select 0) then { _best = [_face + _off - _round, _joint] };
        } forEach ((call skd_lib_backend_weapons) get "joints");
        _best
    }],

    // [unit] call feetOff, where the unit is local and on a rope that hangs down a plain face: how far the ball of each
    // foot of the drawn body is from the face, [left, right], in metres.
    ["feetOff", {
        params ["_u"];
        private _out = agh_climb_hold get "out";
        private _hip = getPosASLVisual _u vectorAdd [0, 0, 1];
        private _face = [_u, _hip, _out] call ((call skd_lib_backend_weapons) get "faceFrom");
        ["lefttoebase", "righttoebase"] apply {
            _face + (((_u modelToWorldVisualWorld (_u selectionPosition _x)) vectorDiff _hip) vectorDotProduct _out)
        }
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
