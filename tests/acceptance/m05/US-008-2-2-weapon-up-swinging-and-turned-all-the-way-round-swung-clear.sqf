// @check US-008-2 Swinging back after a wall walk p1 holds its rifle up and fires it, and hanging clear of any face it turns all the way round and fires behind it
// @tags acceptance acceptance-m05 US-008 CLB-03 CLB-14 M05-001
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-008 criterion 2 in the swing. spec/02-domain-model.md, "Weapons": holding still, swinging
// included, the climber holds the weapon up; docs/climbing.md, "Weapons on the rope": the climber
// keeps it up in agh_rope_rfl with the feet on the wall and in agh_rope_swing_rfl with no wall at
// the feet, as while the swing carries them along the face faster than 0.4 m/s, and turns about the
// rope at their hip, all the way round.
//
// 1. On M00's face, 4 m below the top, p1 walks the wall to the left with its rifle in hand for
//    1.5 s and lets the key go. From 0.7 s after the release, while it swings back under the top
//    HOLDING and faster than 0.3 m/s, it is in agh_rope_rfl or agh_rope_swing_rfl, the rifle
//    up; a round fired in the swing leaves.
// 2. At M02's free hang, its feet 4 m above the ground and no face within the wall reach, p1 with
//    its pistol up in agh_rope_swing_pst turns by 180 degrees, which is taken, fires a round that leaves the way it
//    then faces, and turns by 90 more, to -90.

private _acc = call skd_lib_acceptance_m05;
(call (_acc get "begin")) params ["_top", "_anchor"];

["the rifle up in the swing back after a wall walk", {
    params ["_top"];
    private _acc = call skd_lib_acceptance_m05;
    ["rfl"] call (_acc get "takeOff");
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    [_top - 4, "down"] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["rfl", "at rest 4 m below the top"] call (_acc get "expectUp");
    ["p1", {
        call ((call skd_lib_acceptance_m02) get "log");
        call ((call skd_lib_acceptance_m05) get "statesLog");
        [player, "left"] call agh_fnc_setSideInput;
        acc_m05_walk0 = diag_tickTime;
        true
    }] call skd_fnc_on;
    ["p1", { diag_tickTime > acc_m05_walk0 + 1.5 }, "p1 walks the wall for 1.5 s", 5] call skd_fnc_waitUntil;
    private _t0 = ["p1", { [player, "none"] call agh_fnc_setSideInput; diag_tickTime }] call skd_fnc_on;
    // A round in the swing, once p1 holds the rifle up in it.
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" && { animationState player in ["agh_rope_rfl", "agh_rope_swing_rfl"] } }, "p1 holds its rifle up in the swing back", 3] call skd_fnc_tryWaitUntil;
    [1, "rfl in the swing back"] call (_acc get "fire");
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest under the top", 20] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t0"];
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _states = call ((call skd_lib_acceptance_m05) get "statesStop");
        private _stateAt = {
            private _t = _this;
            private _s = "";
            { if ((_x select 0) <= _t) then { _s = _x select 1 } } forEach _states;
            _s
        };
        private _rows = acc_m02_log select { (_x select 0) >= _t0 + 0.7 };
        private _fast = [];
        for "_i" from 1 to (count _rows - 1) do {
            private _a = _rows select (_i - 1);
            private _b = _rows select _i;
            private _dt = (_b select 0) - (_a select 0);
            if (_dt > 0 && { (_b select 1) isEqualTo "HOLDING" } && { (((_b select 2) distance (_a select 2)) / _dt) > 0.3 }) then {
                _fast pushBack [(_b select 0) - _t0, (_b select 0) call _stateAt];
            };
        };
        [_fast, _states]
    }, [_t0]] call skd_fnc_on;
    _r params ["_fast", "_states"];
    ["the swing back, HOLDING and faster than 0.3 m/s from 0.7 s after the release: [s from the release, state]", _fast] call skd_fnc_evidence;
    ["the states from the wall walk on: [tick, state, weapon, climb state]", _states] call skd_fnc_evidence;
    [count _fast, ">", 5, "p1 swings back under the top, HOLDING, after the wall walk"] call skd_fnc_expect;
    private _bad = _fast select { !((_x select 1) in ["agh_rope_rfl", "agh_rope_swing_rfl"]) };
    [count _bad, "==", 0, format ["swinging back, p1 holds its rifle up in every frame (%1 frames not: first %2)", count _bad, _bad select [0, 3]]] call skd_fnc_expect;
}, [_top]] call skd_fnc_step;

["turned all the way round, swung clear of any face", {
    private _acc = call skd_lib_acceptance_m05;
    private _m2 = call skd_lib_acceptance_m02;
    // M02's free hang puts p1 on its rope at the top: off the first rope first, by climbing over.
    ["p1", { [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 climbs up to the top", 30] call skd_fnc_expectOn;
    ["p1", { [player, "none"] call agh_fnc_setClimbInput; [player] call agh_fnc_climbOver; true }] call skd_fnc_on;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 climbs over", 10] call skd_fnc_expectOn;
    ["pst"] call (_acc get "takeOff");
    (call (_m2 get "freeHang")) params ["_top", "_anchor", "_g"];
    [_g + 4, "down"] call (_m2 get "holdAt");
    ["pst", "hanging clear, 4 m above the ground", 5, "agh_rope_swing_pst"] call (_acc get "expectUp");
    private _d0 = ["p1", { getDir player }] call skd_fnc_on;
    private _ret = ["p1", { [player, 180] call agh_fnc_ropeTurn }] call skd_fnc_on;
    private _want = (_d0 + 180) % 360;
    ["the turn by 180 degrees hanging clear: [direction before, returned]", [_d0, _ret]] call skd_fnc_evidence;
    ["p1", { [getDir player, _this select 0] call ((call skd_lib_acceptance_m05) get "angle") }, "<", 5, "hanging clear, p1 turns all the way round, by 180 degrees", 3, [_want]] call skd_fnc_expectOn;
    ["pst", "turned all the way round", 5, "agh_rope_swing_pst"] call (_acc get "expectUp");
    private _f = [1, "pst turned all the way round"] call (_acc get "fire");
    [[(_f select 1) select 0, _want] call (_acc get "angle"), "<", 15, "the round leaves the way p1 faces, behind where it faced"] call skd_fnc_expect;
    ["p1", { [player, 90] call agh_fnc_ropeTurn }] call skd_fnc_on;
    ["p1", { [getDir player, _this select 0] call ((call skd_lib_acceptance_m05) get "angle") }, "<", 5, "p1 turns by 90 more", 3, [(_d0 + 270) % 360]] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m05) get "onRope") }, "==", true, "p1 is still on the rope", 2] call skd_fnc_expectOn;
}] call skd_fnc_step;
