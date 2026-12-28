// @check US-066 Holding a move key walks p1 along the wall to that side until gravity holds it, letting go swings it back to rest under the rope, it climbs and slides while it walks, and no hand or foot goes into the wall
// @tags acceptance acceptance-m02 US-066 CLB-11 CLB-14 CLB-06 M02-002
// @setups sp-cba
// @timeout 200
//
// US-066 criteria 1 to 4. M02-002: in every frame, the drawn joints of p1's hands, feet, head,
// pelvis and chest lie outside the face (M02's "limbs").

private _m2 = call skd_lib_acceptance_m02;
[] call ((call skd_lib_acceptance_m14) get "begin");
(call (_m2 get "onRope")) params ["_top", "_anchor"];
private _ax = (["server", { getPosASL (_this select 0) }, [_anchor]] call skd_fnc_on) select 0;
[_top - 7] call (_m2 get "holdAt");
["p1", { [player] call ((call skd_lib_acceptance_m14) get "joints") }] call skd_fnc_on;

{
    _x params ["_key", "_sign"];
    [format ["%1 held, and let go", _key], {
        params ["_key", "_sign", "_ax"];
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "MOVING_SIDEWAYS", format ["%1 walks the wall", _key], 3] call skd_fnc_expectOn;
        ["p1", { diag_tickTime > (_this select 0) + 3 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 walks until gravity holds it", 40, [_t]] call skd_fnc_waitUntil;
        private _side = _sign * ((["p1", { (getPosASL player) select 0 }] call skd_fnc_on) - _ax);
        ["m to the side where gravity holds p1", _side] call skd_fnc_evidence;
        [_side, ">", 2, format ["%1 takes p1 well to that side", _key]] call skd_fnc_expect;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        ["p1", { abs (((getPosASL player) select 0) - (_this select 0)) < 0.1 && { call ((call skd_lib_acceptance_m02) get "still") } }, "let go, p1 swings back and rests under the rope's top", 15, [_ax]] call skd_fnc_waitUntil;
    }, [_key, _sign, _ax]] call skd_fnc_step;
} forEach [["agh_moveRight", 1], ["agh_moveLeft", -1]];

["walking, p1 climbs down, slides, and climbs to the top, where it hangs under the hook", {
    params ["_ax"];
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 0) - (_this select 0) > 1.5 }, "p1 walks to the right", 20, [_ax]] call skd_fnc_waitUntil;
    {
        private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
        ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey;
        ["p1", { ((getPosASL player) select 2) < (_this select 0) - 0.7 }, format ["walking, %1 takes p1 down", _x], 8, [_z]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey;
    } forEach ["agh_climbDown", "agh_slide"];
    ["agh_climbUp", ["AT_TOP"], 60] call ((call skd_lib_acceptance_m14) get "until");
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    ["p1", { abs (((getPosASL player) select 0) - (_this select 0)) }, "<", 0.15, "at the top p1 hangs straight under the hook", 5, [_ax]] call skd_fnc_expectOn;
}, [_ax]] call skd_fnc_step;

[124.75, "through both walks"] call ((call skd_lib_acceptance_m14) get "jointsOut");
