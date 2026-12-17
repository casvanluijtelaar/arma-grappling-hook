// @check US-072-1 Swinging back into the wall after a push off or a walk, p1 stops against it with its feet on it and no part of its drawn body through it, does not bounce, and stays on the rope
// @tags acceptance acceptance-m02 US-072 CLB-14 CLB-12 CLB-11 M02-002
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 200
//
// US-072 criteria 1 and 4, CLB-01 and CLB-14's keep-out (spec/04-functional-requirements.md,
// section 1: the hip stays 0.7 m off a surface the body moves toward, and the feet reach further,
// onto the wall the climber walks). p1 hangs on M00's face with 6 m of rope above its hip. At rest,
// then through a push off and its swing back, then through a walk far along the wall and the swing
// back when it is released, the check reads each frame on p1's machine its unit's origin, with the
// hip straight above it, and where the game draws its hands, feet, head, pelvis and chest (the
// model's selections, as every player sees them): the hip never comes nearer the face than 0.65 m
// (0.7 m with 0.05 m for a frame's step), no drawn part is inside the face (out from it at least
// 0 m), p1 does not move away from the face faster than 0.1 m/s after it is back (no bounce), and
// it stays on the rope throughout. At rest, and at rest again after each swing back, both drawn feet
// are on the wall: the foot joint, above the sole, within 0.2 m of the face.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
[_top - 6 - 1.0] call (_acc get "holdAt");

// The drawn parts are asserted last, so that each step's hip, swing and rope are read first.
acc_m02_drawn = [];
private _read = {
    params ["_what", "_t0"];
    private _r = ["p1", {
        params ["_t0"];
        private _acc = call skd_lib_acceptance_m02;
        private _limbs = [{ 124.75 - (_this select 1) }] call (_acc get "limbsStop");
        private _rows = [_t0] call (_acc get "since");
        [selectMin (_rows apply { 124.75 - ((_x select 2) select 1) }), _limbs, count (_rows select { !(_x select 5) }), [_t0] call (_acc get "swing")]
    }, [_t0]] call skd_fnc_on;
    [format ["%1: [nearest the hip came to the face, [least a drawn part lay out of it, the part, tick, frames], frames off the rope, the swing]", _what], _r] call skd_fnc_evidence;
    _r params ["_hip", "_limbs", "_off", "_swing"];
    [_hip, ">=", 0.65, format ["%1: p1's hip stays 0.7 m off the face", _what]] call skd_fnc_expect;
    acc_m02_drawn pushBack [_what, _limbs];
    [_off, "==", 0, format ["%1: p1 stays on the rope", _what]] call skd_fnc_expect;
    _swing
};

// Both feet on the wall: how far each drawn foot joint lies out of the face, and the state.
private _feetOn = {
    params ["_what"];
    private _r = ["p1", { (["leftfoot", "rightfoot"] apply { 124.75 - ((player modelToWorldVisualWorld (player selectionPosition _x)) select 1) }) + [animationState player] }] call skd_fnc_on;
    [format ["%1: [left foot, right foot out of the face, m, state]", _what], _r] call skd_fnc_evidence;
    [(_r select 0) max (_r select 1), "<=", 0.2, format ["%1: p1 rests with both feet on the wall", _what]] call skd_fnc_expect;
};

["at rest against the face", {
    params ["_unit", "_read", "_feetOn"];
    private _t0 = ["p1", { [_this select 0] call ((call skd_lib_acceptance_m02) get "limbs"); call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }, [_unit]] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s at rest", 5, [_t0]] call skd_fnc_waitUntil;
    ["at rest", _t0] call _read;
    ["at rest"] call _feetOn;
}, [_unit, _read, _feetOn]] call skd_fnc_step;

["a push off and the swing back", {
    params ["_unit", "_read", "_feetOn"];
    ["p1", { [_this select 0] call ((call skd_lib_acceptance_m02) get "limbs") }, [_unit]] call skd_fnc_on;
    ([[], 6] call ((call skd_lib_acceptance_m02) get "push")) params ["_t0"];
    private _s = ["the push off", _t0] call _read;
    [_s select 3, ">=", 0, "p1 comes back onto the wall"] call skd_fnc_expect;
    [_s select 8, "<=", 0.1, "p1 does not bounce off the wall"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["after the push off"] call _feetOn;
}, [_unit, _read, _feetOn]] call skd_fnc_step;

["a walk far along the wall and the swing back", {
    params ["_unit", "_read", "_feetOn"];
    private _t0 = ["p1", { [_this select 0] call ((call skd_lib_acceptance_m02) get "limbs"); call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }, [_unit]] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 4 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 walks until gravity holds it", 40, [_t0]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 1.5 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 comes to rest after the swing back", 25, [_t1]] call skd_fnc_waitUntil;
    ["the walk and the swing back", _t0] call _read;
    ["after the walk"] call _feetOn;
}, [_unit, _read, _feetOn]] call skd_fnc_step;

["no drawn part of p1 is through the face", {
    ["the least a drawn part lay out of the face, per step", acc_m02_drawn] call skd_fnc_evidence;
    { [(_x select 1) select 0, ">=", 0, format ["%1: no drawn part of p1 is through the face", _x select 0]] call skd_fnc_expect } forEach acc_m02_drawn;
}] call skd_fnc_step;
