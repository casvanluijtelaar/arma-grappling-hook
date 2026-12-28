// @check US-083 A hook thrown over a wall leaves a rope that hangs down both sides of it, and p1 climbs either side, is dropped on top of the wall by climb over, and from the top goes down the side it faces
// @tags acceptance acceptance-m14 US-083 ROPE-01 CLB-13 CLB-08 THR-03
// @setups sp-cba
// @timeout 240
//
// US-083 criteria 1, 2, 3, 5 and 6. Two walls: a concrete wall too thin to stand on, and a
// container, 2.4 m deep, whose top holds a player. p1 throws the long hook over each from 8 m,
// 45 degrees up. On the thin wall the game decides what happens to p1 once it is dropped on top (the user's decision
// of 2026-12-28), so the check holds that p1 is brought over the edge and is off the rope.

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
private _g = getTerrainHeightASL [130, 130];

{
    _x params ["_what", "_class", "_at", "_dir", "_stand"];
    [format ["over the %1", _what], {
        params ["_what", "_class", "_at", "_dir", "_stand"];
        private _m14 = call skd_lib_acceptance_m14;
        private _g = getTerrainHeightASL _at;
        private _o = [_class, [_at select 0, _at select 1, _g], _dir] call ((call skd_lib_acceptance_m02) get "make");
        private _top = ["server", {
            params ["_at", "_g"];
            private _z = _g;
            for "_i" from -20 to 20 do {
                private _h = lineIntersectsSurfaces [[_at select 0, (_at select 1) + _i * 0.025, _g + 10], [_at select 0, (_at select 1) + _i * 0.025, _g - 1], objNull, objNull, true, 1, "GEOM", "VIEW"];
                if (_h isNotEqualTo []) then { _z = _z max (((_h select 0) select 0) select 2) };
            };
            _z
        }, [_at, _g]] call skd_fnc_on;
        [_top - _g, ">", 1.5, format ["the %1 is higher than the edge drop (the check's staging)", _what]] call skd_fnc_expect;
        [[_at select 0, (_at select 1) - 8, _g]] call ((call skd_lib_acceptance_m17) get "standAt");
        private _before = call (_m14 get "ropes");
        ["the throw", ["p1", "agh_hook_long", 45] call ((call skd_lib_acceptance_m01) get "throw")] call skd_fnc_evidence;
        private _a = [_before, 25] call (_m14 get "newRope");
        private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
        private _parts = _was select 2;
        [((_was select 1) select 0) select 1, ">", (_at select 1) + 1, "the hook lies on the far side"] call skd_fnc_expect;
        [count _parts, "==", 2, format ["the rope has a part on each side of the %1", _what]] call skd_fnc_expect;
        // The side each part faces: 1 the far side, north, -1 the near one.
        private _sides = _parts apply { [-1, 1] select ((cos (_x select 2)) > 0) };
        [_sides, "==", [1, -1], "the first part faces the far side, the second the near one"] call skd_fnc_expect;
        [(_parts findIf { abs (((_x select 0) select 2) - _top) > 0.3 || { ((_x select 1) select 2) > _g + 0.6 } }), "==", -1, format ["each part hangs from the %1's top to the ground", _what]] call skd_fnc_expect;
        private _in = ["server", {
            params ["_a", "_o"];
            private _p = [_a] call agh_fnc_ropePose;
            private _n = 0;
            for "_i" from 1 to (count _p - 1) do {
                private _hits = lineIntersectsSurfaces [_p select (_i - 1), _p select _i, objNull, objNull, true, 1, "GEOM", "VIEW"];
                if (_hits isNotEqualTo [] && { ((_hits select 0) select 2) isEqualTo _o }) then { _n = _n + 1 };
            };
            _n
        }, [_a, _o]] call skd_fnc_on;
        [_in, "==", 0, format ["no stretch of the rope runs through the %1", _what]] call skd_fnc_expect;
        // Each side: on at the foot, back turned to the wall on the near side, up to the edge, down again; up again, and over.
        {
            private _side = _sides select _forEachIndex;
            private _foot = _x select 1;
            private _pos = [_foot select 0, (_foot select 1) + _side * 0.8, _g];
            private _face = [0, 180] select (_side > 0);
            [_a, _pos, [_face, (_face + 180) mod 360] select (_side < 0), _forEachIndex] call (_m14 get "getOn");
            ["agh_climbUp", ["AT_TOP"], 20] call (_m14 get "until");
            private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
            [_z, "<", _top, format ["p1 stops hanging at the %1's edge", _what]] call skd_fnc_expect;
            ["agh_climbDown", ["OFF"], 20] call (_m14 get "until");
            [_a, _g, _was, format ["climbed down on side %1 of the %2", _side, _what]] call (_m14 get "offOnto");
            [_a, _pos, _face, _forEachIndex] call (_m14 get "getOn");
            ["agh_climbUp", ["AT_TOP"], 20] call (_m14 get "until");
            ["p1", {
                acc_m14_high = -1e9;
                acc_m14_eachEh = addMissionEventHandler ["EachFrame", { acc_m14_high = acc_m14_high max ((getPosASL player) select 2) }];
                true
            }] call skd_fnc_on;
            call (_m14 get "over");
            ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "climb over takes p1 off the rope", 10] call skd_fnc_waitUntil;
            private _high = ["p1", { removeMissionEventHandler ["EachFrame", acc_m14_eachEh]; acc_m14_eachEh = nil; acc_m14_high }] call skd_fnc_on;
            [_high, ">", _top - 0.15, format ["climb over puts p1 on top of the %1", _what]] call skd_fnc_expect;
            if (_stand) then { [_a, _top, _was, format ["over onto the %1 from side %2", _what, _side]] call (_m14 get "offOnto") };
            ["server", { (_this call ((call skd_lib_acceptance_m14) get "read")) select [0, 6] }, "==", _was select [0, 6], "the rope is free and stays as it lay", 5, [_a]] call skd_fnc_expectOn;
            ["p1", { isTouchingGround player && { vectorMagnitude velocity player < 0.3 } }, "p1 is still again", 10] call skd_fnc_waitUntil;
        } forEach _parts;
        // On top, facing each side in turn: on from the top, on that side's part.
        if (_stand) then {
            {
                private _side = _sides select _forEachIndex;
                private _lip = _x select 0;
                private _s = [_a, [_lip select 0, _at select 1, _top], [180, 0] select (_side > 0), _forEachIndex] call (_m14 get "getOn");
                [_s, "==", "AT_TOP", "p1 gets on from the top, on the side it faces"] call skd_fnc_expect;
                ["agh_climbDown", ["OFF"], 20] call (_m14 get "until");
                private _now = [_a, _g, _was, format ["from the top down side %1", _side]] call (_m14 get "offOnto");
                [(((_now select 1) select 1) - (_at select 1)) * _side, ">", 0, "p1 comes down on the side it faced"] call skd_fnc_expect;
            } forEach _parts;
        };
    }, [_what, _class, _at, _dir, _stand]] call skd_fnc_step;
} forEach [
    ["container", "Land_Cargo20_military_green_F", [130, 130], 0, true],
    ["thin wall", "Land_CncWall4_F", [170, 130], 0, false]
];
