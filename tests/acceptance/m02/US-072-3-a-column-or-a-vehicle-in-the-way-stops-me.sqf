// @check US-072-3 A column standing out of the wall or a vehicle parked against it, in the way of a walk along the wall, stops p1 0.3 m off it as the wall does, and p1 stays on the rope
// @tags acceptance acceptance-m02 US-072 CLB-14 CLB-11
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-072 criteria 3 and 4 (and 2 as far as a second face meeting the first: the column's side
// is a face round a corner from the wall). On M00's face: a column of four 1 m VR cubes stands
// 1 m out of the wall, its west side the plane x = 102, from 14 m to 18 m above the sea, beside
// p1 hanging with 6 m of rope above its hands. p1 holds move right: it walks east into the
// column and stops, its feet no nearer the column's side than 0.25 m (0.3 m with 0.05 m for a
// frame's step), never past it, on the rope; released, it swings back. Then an MRAP
// (B_MRAP_01_F) parked along the foot of the face east of the rope, and p1 hanging with its
// feet 1 m above the ground: it walks east into the vehicle's west end and stops 0.25 m off its
// bounding box at least, on the rope. A rock and a tree stop p1 by the same keep-out on the same
// geometry LOD (CLB-14); their look against them is the user's in G7.

private _acc = call skd_lib_acceptance_m02;
private _g = getTerrainHeightASL [100, 122];
{ ["Land_VR_Shape_01_cube_1m_F", [102.5, 124.25, _x]] call (_acc get "make") } forEach [14, 15, 16, 17];
(call (_acc get "onRope")) params ["_top", "_anchor"];

private _walkInto = {
    params ["_what", "_xStop"];
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    // Stopped: with the key held the feet stay within 0.02 m of where they are over the last 1 s.
    // Held against a surface by the push, a climber may shift a few millimetres a frame without
    // going anywhere, which "still" (0.05 m/s in any frame) does not take as rest.
    ["p1", {
        diag_tickTime > (_this select 0) + 3 && {
            private _rows = [diag_tickTime - 1] call ((call skd_lib_acceptance_m02) get "since");
            private _p = getPosASL player;
            count _rows > 5 && { selectMax (_rows apply { (_x select 2) distance _p }) < 0.02 }
        }
    }, format ["p1 walks into the %1 and stops", _what], 40, [_t0]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t0"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        [selectMax (_rows apply { (_x select 2) select 0 }), (getPosASL player) select 0, count (_rows select { !(_x select 5) }), player getVariable ["agh_climbState", "OFF"]]
    }, [_t0]] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    [format ["walking into the %1 (its side at x = %2): [farthest east the feet came, where they stopped, frames off the rope, state]", _what, _xStop], _r] call skd_fnc_evidence;
    [_xStop - (_r select 0), ">=", 0.25, format ["the %1 stops p1 0.3 m off it", _what]] call skd_fnc_expect;
    [_r select 2, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 1.5 && { call ((call skd_lib_acceptance_m02) get "still") } }, "released, p1 swings back and comes to rest", 25, [_t1]] call skd_fnc_waitUntil;
};

["a column standing out of the wall", {
    params ["_top", "_walkInto"];
    [_top - 6 - 1.6] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["column", 102] call _walkInto;
}, [_top, _walkInto]] call skd_fnc_step;

["a vehicle parked against the wall", {
    params ["_g", "_walkInto"];
    private _v = ["B_MRAP_01_F", [106.5, 123.5, _g], 90] call ((call skd_lib_acceptance_m02) get "make");
    // Held still, so that the wall it stands against does not shove it: the keep-out reads its
    // geometry, which a vehicle at rest has as well.
    ["server", { (_this select 0) enableSimulationGlobal false; true }, [_v]] call skd_fnc_on;
    // Where the vehicle's geometry meets the line p1 walks, at its feet, hips and hands.
    private _west = ["p1", {
        params ["_id", "_g"];
        private _v = _id call BIS_fnc_objectFromNetId;
        private _xs = [0.3, 1.0, 1.8] apply {
            private _h = lineIntersectsSurfaces [[100, 124.4, _g + 0.8 + _x], [112, 124.4, _g + 0.8 + _x], player, objNull, true, 1, "GEOM", "VIEW"];
            if (_h isNotEqualTo [] && { ((_h select 0) select 2) isEqualTo _v }) then { ((_h select 0) select 0) select 0 } else { 1e9 }
        };
        selectMin _xs
    }, [_v call BIS_fnc_netId, _g]] call skd_fnc_on;
    ["where the vehicle's geometry meets p1's line, x", _west] call skd_fnc_evidence;
    [_west, "<", 105, "the vehicle stands in the way of p1's walk along the wall"] call skd_fnc_expect;
    [_g + 1, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["vehicle", _west] call _walkInto;
}, [_g, _walkInto]] call skd_fnc_step;
