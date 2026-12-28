// @check US-072 Swinging back into the wall, and walking the wall into a column or a parked vehicle, p1 stops against it with no hand or foot through it, and passes a sill in the face going up and down without being pushed aside, on the rope all the way
// @tags acceptance acceptance-m02 US-072 CLB-14 CLB-11 CLB-16 M02-002 M05-002 M02-014 M17-006
// @setups sp-cba
// @timeout 240
//
// US-072 criteria 1 to 5. On M00's face: a sill 0.3 m deep across the rope 8 m up, a column standing 1 m out of
// the wall to the right, x 102, 13 to 17 m up, and later a vehicle parked against the wall's foot. The hip keeps
// 0.7 m off what the body moves toward (spec/04, section 1), read with 0.1 m for a frame's step.

private _m2 = call skd_lib_acceptance_m02;
private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
private _g = getTerrainHeightASL [100, 122];
{ ["Land_VR_Shape_01_cube_1m_F", [102.5, 124.25, _g + _x]] call (_m2 get "make") } forEach [13, 14, 15, 16];
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.95, _g + 7]] call (_m2 get "make") } forEach [99, 100, 101];
(call (_m2 get "onRope")) params ["_top", "_anchor"];
[_g + 13.5] call (_m2 get "holdAt");
private _t0 = ["p1", { [player] call ((call skd_lib_acceptance_m14) get "joints"); diag_tickTime }] call skd_fnc_on;

// (body) p1 walks right until it stands still, and how far east its hip came.
private _walkInto = {
    params ["_what", "_x"];
    private _t = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", {
        diag_tickTime > (_this select 0) + 3 && {
            private _p = getPosASL player;
            selectMax (([diag_tickTime - 1] call ((call skd_lib_acceptance_m02) get "since")) apply { (_x select 2) distance _p }) < 0.02
        }
    }, format ["p1 walks into the %1 and stops", _what], 40, [_t]] call skd_fnc_waitUntil;
    private _far = ["p1", { selectMax (([_this select 0] call ((call skd_lib_acceptance_m02) get "since")) apply { (_x select 2) select 0 }) }, [_t]] call skd_fnc_on;
    [format ["%1: m from it at the nearest", _what], _x - _far] call skd_fnc_evidence;
    [_x - _far, ">=", 0.6, format ["the %1 stops p1 before it", _what]] call skd_fnc_expect;
    [_x - _far, "<", 1.5, format ["p1 comes up to the %1", _what]] call skd_fnc_expect;
    [_t, format ["at the %1", _what]] call ((call skd_lib_acceptance_m14) get "stayedOn");
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    call ((call skd_lib_acceptance_m14) get "rest");
};

["a column", { ["column", 102] call (_this select 0) }, [_walkInto]] call skd_fnc_step;

["a push off and a walk to the left, and the swing back into the wall", {
    private _m14 = call skd_lib_acceptance_m14;
    ["p1", { [124.75] call ((call skd_lib_acceptance_m14) get "boots") }] call skd_fnc_on;
    ([[], 6] call ((call skd_lib_acceptance_m02) get "push")) params ["_t", "_s"];
    [[_s select 3 > 0, _s select 8 < 0.2], "==", [true, true], "p1 comes back onto the wall and does not bounce"] call skd_fnc_expect;
    ["p1", "Grappling hooks", "agh_moveLeft", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 0) < 98.5 }, "p1 walks far to the left", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_moveLeft", "up"] call skd_fnc_pressKey;
    [1.5] call ((call skd_lib_acceptance_m03) get "pass");
    call (_m14 get "rest");
    [_t, "swinging back"] call (_m14 get "stayedOn");
    ["swinging back"] call (_m14 get "bootsOut");
    [124.75, "at rest and swinging"] call (_m14 get "jointsOut");
}] call skd_fnc_step;

["past the sill down and up", {
    params ["_g"];
    private _t = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
    private _x = ["p1", { (getPosASL player) select 0 }] call skd_fnc_on;
    {
        _x params ["_z", "_how"];
        ["p1", { _this call ((call skd_lib_acceptance_m02) get "feetTo") }, [_z, _how]] call skd_fnc_on;
        ["p1", { isNil "acc_m02_goEh" && { abs (((getPosASL player) select 2) - (_this select 0)) < 0.5 } }, format ["p1 passes the sill (%1)", _how], 30, [_z]] call skd_fnc_waitUntil;
    } forEach [[_g + 3, "down"], [_g + 11, "up"], [_g + 3, "slide"]];
    private _aside = ["p1", { params ["_t", "_x"]; selectMax (([_t] call ((call skd_lib_acceptance_m02) get "since")) apply { abs (((_x select 2) select 0) - (_this select 1)) }) }, [_t, _x]] call skd_fnc_on;
    [_aside, "<", 0.1, "the sill does not push p1 aside, m"] call skd_fnc_expect;
    [_t, "past the sill"] call ((call skd_lib_acceptance_m14) get "stayedOn");
}, [_g]] call skd_fnc_step;

["a vehicle parked against the wall", {
    params ["_g", "_walkInto"];
    private _v = ["B_MRAP_01_F", [106.5, 123.5, _g], 90] call ((call skd_lib_acceptance_m02) get "make");
    ["server", { (_this select 0) enableSimulationGlobal false; true }, [_v]] call skd_fnc_on;
    ["p1", {
        params ["_v", "_g"];
        acc_m02_west = selectMin ([0.2, 1.0, 1.5] apply {
            private _h = (lineIntersectsSurfaces [[100, 124.04, _g + 1 + _x], [112, 124.04, _g + 1 + _x], player, objNull, true, -1, "GEOM", "VIEW"]) select { (_x select 2) isEqualTo _v };
            if (_h isEqualTo []) then { 1e9 } else { ((_h select 0) select 0) select 0 }
        });
        acc_m02_west < 105
    }, "the vehicle stands in the way", 10, [_v, _g]] call skd_fnc_waitUntil;
    [_g + 1, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["vehicle", ["p1", { acc_m02_west }] call skd_fnc_on] call _walkInto;
}, [_g, _walkInto]] call skd_fnc_step;
