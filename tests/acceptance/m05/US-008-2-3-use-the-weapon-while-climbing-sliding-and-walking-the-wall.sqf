// @check US-008-2 While p1 climbs down, climbs up, slides and walks the wall its rifle and its sidearm stay up and work: it looks through the sights, fires, reloads and switches weapons with the move going on
// @tags acceptance acceptance-m05 US-008 CLB-03 CLB-09 CLB-01
// @setups sp-cba sp-cba-ace
// @timeout 240
//
// US-008 criterion 2, "while I climb, slide and walk the wall", and CLB-03: both hands are free of
// the rope, so the weapon in hand stays up and works while p1 moves as while it holds still, and a
// switch plays in every move. docs/climbing.md, "Weapons on the rope": moving, p1 is in the state
// of the move and of the weapon, agh_rope_<move>_rfl or agh_rope_<move>_pst with the pace after it.
// The weapon keys are played by the engine's commands that stand in for them
// (tests/acceptance/docs/m05-suite.md). For the rifle, then the pistol:
// 1. climbing down from 2 m below the top with the key held: the sights, two rounds and a reload,
//    and p1 is still CLIMBING_DOWN after it, in agh_rope_down_<weapon>;
// 2. walking the wall with the key held: the sights and two rounds, MOVING_SIDEWAYS at each;
// 3. sliding: a round, SLIDING as it leaves;
// 4. climbing up with the key held: the sights and a round, CLIMBING_UP at each, and then the switch
//    to the other weapon, which goes through the mod's switch state with p1 CLIMBING_UP in every
//    frame of it, and ends with p1 climbing up with the other weapon up.
// Every round leaves in a state with that weapon up. Turning at a wall is US-008-2's.

private _acc = call skd_lib_acceptance_m05;
(call (_acc get "begin")) params ["_top", "_anchor"];
["rfl"] call (_acc get "takeOff");
[_top] call ((call skd_lib_acceptance_m00) get "getOnTop");

// (body) p1 holds _key and is _climb with the weapon _kind up in the move's own state.
private _start = {
    params ["_key", "_climb", "_kind", "_state"];
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], (_this select 0) in animationState player] }, "==", [_climb, true], format ["p1 is %1 with its %2 up, in %3", _climb, _kind, _state], 3, [_state]] call skd_fnc_expectOn;
};
// (body) The sights and _n rounds in the move _climb, each with the weapon _kind up.
private _use = {
    params ["_what", "_climb", "_kind", "_n", ["_sights", true]];
    private _acc = call skd_lib_acceptance_m05;
    if (_sights) then {
        private _s = [_what] call (_acc get "sights");
        [_s select 3, "==", _climb, format ["p1 is still %1 looking through the sights (%2)", _climb, _what]] call skd_fnc_expect;
    };
    private _f = [_n, _what] call (_acc get "fire");
    private _bad = (_f select 4) select { (_x select 0) isNotEqualTo _climb || { !(("_" + _kind) in (_x select 1)) } };
    [_bad, "==", [], format ["every round leaves with p1 %1 and its %2 up (%3)", _climb, _kind, _what]] call skd_fnc_expect;
};

{
    _x params ["_kind", "_other"];
    [format ["the %1 while moving", _kind], {
        params ["_kind", "_other", "_top", "_start", "_use"];
        private _acc = call skd_lib_acceptance_m05;
        private _m2 = call skd_lib_acceptance_m02;
        [_top - 2] call (_m2 get "holdAt");
        [_kind, "at rest before the moves"] call (_acc get "expectUp");

        ["agh_climbDown", "CLIMBING_DOWN", _kind, "agh_rope_down_" + _kind] call _start;
        [format ["%1 climbing down", _kind], "CLIMBING_DOWN", _kind, 2] call _use;
        [format ["%1 climbing down", _kind]] call (_acc get "reload");
        ["p1", { [player getVariable ["agh_climbState", "OFF"], (_this select 0) in animationState player] }, "==", ["CLIMBING_DOWN", true], format ["p1 still climbs down with its %1 up after the reload", _kind], 2, ["agh_rope_down_" + _kind]] call skd_fnc_expectOn;
        ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;

        ["agh_moveRight", "MOVING_SIDEWAYS", _kind, "agh_rope_side_right_" + _kind] call _start;
        [format ["%1 walking the wall", _kind], "MOVING_SIDEWAYS", _kind, 2] call _use;
        ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 25] call skd_fnc_waitUntil;

        [_top - 3] call (_m2 get "holdAt");
        ["agh_slide", "SLIDING", _kind, "agh_rope_slide_" + _kind] call _start;
        [format ["%1 sliding", _kind], "SLIDING", _kind, 1, false] call _use;
        ["p1", "Grappling hooks", "agh_slide", "up"] call skd_fnc_pressKey;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;

        ["agh_climbUp", "CLIMBING_UP", _kind, "agh_rope_up_" + _kind] call _start;
        [format ["%1 climbing up", _kind], "CLIMBING_UP", _kind, 1] call _use;
        ["p1", { call ((call skd_lib_acceptance_m05) get "statesLog"); player selectWeapon ([player, _this select 0] call ((call skd_lib_acceptance_m05) get "weaponOf")); true }, [_other]] call skd_fnc_on;
        private _ok = ["p1", {
            params ["_other"];
            currentWeapon player isEqualTo ([player, _other] call ((call skd_lib_acceptance_m05) get "weaponOf")) && { ("agh_rope_up_" + _other) in animationState player }
        }, format ["p1 climbs up with its %1 up after the switch", _other], 6, [_other]] call skd_fnc_tryWaitUntil;
        private _log = ["p1", { call ((call skd_lib_acceptance_m05) get "statesStop") }] call skd_fnc_on;
        ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
        [format ["the switch to the %1 climbing up: [tick, state, weapon, climb state] at each change", _other], _log] call skd_fnc_evidence;
        [_ok, "==", true, format ["p1 switches to its %1 climbing up and holds it up within 6 s", _other]] call skd_fnc_expect;
        [(_log select { (_x select 3) isNotEqualTo "CLIMBING_UP" }) apply { _x select 3 }, "==", [], "p1 climbs up all through the switch"] call skd_fnc_expect;
        private _via = ["agh_rope_pst_rfl", "agh_rope_rfl_pst"] select (_other isEqualTo "pst");
        [_log findIf { _via in (_x select 1) }, ">=", 0, format ["the switch goes through the mod's switch state %1", _via]] call skd_fnc_expect;
        ["p1", { call ((call skd_lib_acceptance_m05) get "onRope") }, "==", true, "p1 is still on the rope", 2] call skd_fnc_expectOn;
    }, [_kind, _other, _top, _start, _use]] call skd_fnc_step;
} forEach [["rfl", "pst"], ["pst", "rfl"]];
