// @check CTL-02 In every rope state the climber can act in, with the rifle, the pistol or climbing, the state is no ladder state and "Let go of the rope" is offered in the scroll menu, and chosen from it with the pistol up it drops p1
// @tags acceptance acceptance-m05 CTL-02 CLB-03 US-009
// @setups sp-cba sp-cba-ace
// @timeout 180
//
// M05's exit criterion on the scroll menu: on a rope it opens in every state the player can act
// in and offers the actions of CTL-02, "Let go of the rope" among them, which a ladder state does
// not allow (docs/animations.md: no rope state is a ladder state, onLadder = 0). p1 gets on from
// below with the rifle and climbs to 6 m; in each of the states below the check reads p1's state,
// its onLadder in the game's config and whether "Let go of the rope" is offered, in one frame:
// the rifle up, the pistol up, climbing up, climbing down, sliding, walking the wall and pushing
// off. Then, 2 m up with the pistol up, p1 chooses "Let go of the rope" and drops.

private _acc = call skd_lib_acceptance_m05;
private _m0 = call skd_lib_acceptance_m00;
(call (_acc get "begin")) params ["_top", "_anchor"];

["rfl"] call (_acc get "takeOff");
call (_m0 get "getOnBelow");
[6] call (_m0 get "climbTo");

private _read = {
    params ["_what", "_climb"];
    private _r = ["p1", {
        private _s = animationState player;
        private _c = configFile >> "CfgMovesMaleSdr" >> "States" >> _s;
        [_s, isClass _c, getNumber (_c >> "onLadder"), ["Let go of the rope"] call ((call skd_lib_acceptance_m00) get "offered"), player getVariable ["agh_climbState", "OFF"]]
    }] call skd_fnc_on;
    [format ["%1: [state, a state of the game's config, onLadder, let go offered, climb state]", _what], _r] call skd_fnc_evidence;
    [_r select 4, "==", _climb, format ["%1: p1 is %2", _what, _climb]] call skd_fnc_expect;
    [(_r select 0) select [0, 9], "==", "agh_rope_", format ["%1: p1 is in a rope state of the mod's own, %2", _what, _r select 0]] call skd_fnc_expect;
    [[_r select 1, _r select 2], "==", [true, 0], format ["%1: %2 is no ladder state", _what, _r select 0]] call skd_fnc_expect;
    [_r select 3, "==", true, format ["%1: 'Let go of the rope' is offered", _what]] call skd_fnc_expect;
};

// A moving state is read once the climb state shows it and the game has left the holding state
// for it, at most 1.5 s on (docs/animations.md: a state not reached within 0.6 s is put at once).
private _during = {
    params ["_what", "_climb", "_read", "_start", "_stop"];
    ["p1", _start] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo (_this select 0) }, format ["p1 is %1", _climb], 5, [_climb]] call skd_fnc_waitUntil;
    ["p1", { !((animationState player) in ["agh_rope_rfl", "agh_rope_pst", "agh_rope_hold", "agh_rope_swing_rfl", "agh_rope_swing_pst", "agh_rope_swing"]) || { (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo (_this select 0) } }, format ["p1 leaves the holding state for %1", _climb], 1.5, [_climb]] call skd_fnc_tryWaitUntil;
    [_what, _climb] call _read;
    ["p1", _stop] call skd_fnc_on;
};

["the rifle up", {
    params ["_read"];
    ["rfl", "at rest 6 m up"] call ((call skd_lib_acceptance_m05) get "expectUp");
    ["the rifle up", "HOLDING"] call _read;
}, [_read]] call skd_fnc_step;

["the pistol up", {
    params ["_read"];
    ["pst"] call ((call skd_lib_acceptance_m05) get "switchOn");
    ["the pistol up", "HOLDING"] call _read;
}, [_read]] call skd_fnc_step;

["the moves", {
    params ["_read", "_during"];
    ["climbing up", "CLIMBING_UP", _read, { [player, "up"] call agh_fnc_setClimbInput; true }, { [player, "none"] call agh_fnc_setClimbInput; true }] call _during;
    ["climbing down", "CLIMBING_DOWN", _read, { [player, "down"] call agh_fnc_setClimbInput; true }, { [player, "none"] call agh_fnc_setClimbInput; true }] call _during;
    ["sliding", "SLIDING", _read, { [player, "slide"] call agh_fnc_setClimbInput; true }, { [player, "none"] call agh_fnc_setClimbInput; true }] call _during;
    ["walking the wall", "MOVING_SIDEWAYS", _read, { [player, "left"] call agh_fnc_setSideInput; true }, { [player, "none"] call agh_fnc_setSideInput; true }] call _during;
    ["pushing off", "PUSHING_OFF", _read, { [player] call agh_fnc_pushOff; true }, { true }] call _during;
}, [_read, _during]] call skd_fnc_step;

["let go from the scroll menu with the pistol up", {
    private _m0 = call skd_lib_acceptance_m00;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest after the push off", 20] call skd_fnc_waitUntil;
    [2] call (_m0 get "climbTo");
    ["pst", "at rest 2 m up"] call ((call skd_lib_acceptance_m05) get "expectUp");
    ["p1", ["p1"] call skd_fnc_player, "Let go of the rope", 5] call skd_fnc_useAction;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 lets go from the scroll menu", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { currentWeapon player isEqualTo handgunWeapon player }, "==", true, "p1 holds its pistol after the let go", 3] call skd_fnc_expectOn;
}] call skd_fnc_step;
