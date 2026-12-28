// @check US-008 Got on in the middle of a weapon switch, p1 has its rifle up on the rope, aims, fires where it is turned and reloads, holding still, climbing down, sliding and walking the wall, switches to its pistol and does the same, and holds the pistol after it climbs over
// @tags acceptance acceptance-m05 US-008 CLB-03 CLB-09 CLB-14 M05-001 M05-003
// @setups sp-cba sp-cba-ace
// @timeout 240
//
// US-008 criteria 1 to 3. The feet on the wall through a turn (M06-016) are
// US-008-2-5-my-feet-stay-on-the-wall-while-i-turn's. The engine's commands stand in for the weapon keys
// (tests/acceptance/docs/m05-suite.md).

private _m5 = call skd_lib_acceptance_m05;
[] call ((call skd_lib_acceptance_m14) get "begin");
(call (_m5 get "begin")) params ["_top", "_anchor"];
[{ player playActionNow "GestureNod" }, [], "p1"] call skd_fnc_cleanup;

["on the rope in the middle of a switch to the rifle", {
    params ["_top"];
    ["pst"] call ((call skd_lib_acceptance_m05) get "takeOff");
    ["p1", { player selectWeapon primaryWeapon player; true }] call skd_fnc_on;
    ["p1", { "rfldnon" in toLower (gestureState player) }, "the switch to the rifle plays", 3] call skd_fnc_waitUntil;
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    [_top - 3] call ((call skd_lib_acceptance_m02) get "holdAt");
}, [_top]] call skd_fnc_step;

{
    [format ["the %1 on the rope", _x select 0], {
        params ["_kind", "_other", "_top"];
        private _m5 = call skd_lib_acceptance_m05;
        [_kind, "holding still"] call (_m5 get "expectUp");
        ["holding still"] call (_m5 get "sights");
        [1, "holding still"] call (_m5 get "fire");
        [["holding still"] call (_m5 get "reload"), ">", 0, format ["p1 reloads its %1", _kind]] call skd_fnc_expect;
        ["p1", { [player, 60] call agh_fnc_ropeTurn }] call skd_fnc_on;
        ["p1", { [getDir player, 60] call ((call skd_lib_acceptance_m05) get "angle") }, "<", 5, "p1 turns 60 degrees to its right", 3] call skd_fnc_expectOn;
        private _f = [1, "turned"] call (_m5 get "fire");
        [[(_f select 1) select 0, 60] call (_m5 get "angle"), "<", 15, "the round leaves the way p1 faces"] call skd_fnc_expect;
        ["p1", { [player, -60] call agh_fnc_ropeTurn }] call skd_fnc_on;
        {
            _x params ["_key", "_state"];
            ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
            ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["p1 is %1", _state], 3] call skd_fnc_expectOn;
            private _m = [1, _state] call (_m5 get "fire");
            ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
            [(_m select 4) apply { _x select 0 }, "==", [_state], format ["p1 fires its %1 while %2", _kind, _state]] call skd_fnc_expect;
        } forEach [["agh_climbDown", "CLIMBING_DOWN"], ["agh_moveRight", "MOVING_SIDEWAYS"], ["agh_slide", "SLIDING"], ["agh_climbUp", "CLIMBING_UP"]];
        // M05-001: swinging back from the walk, the weapon is up and fires.
        ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
        ["p1", { ((getPosASL player) select 0) > 101.5 }, "p1 walks the wall", 15] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
        [1, "swinging back"] call (_m5 get "fire");
        ["p1", { call ((call skd_lib_acceptance_m05) get "onRope") }, "==", true, "p1 is still on the rope", 1] call skd_fnc_expectOn;
        call ((call skd_lib_acceptance_m14) get "rest");
        [_top - 3] call ((call skd_lib_acceptance_m02) get "holdAt");
        if (_other isNotEqualTo "") then { [_other] call (_m5 get "switchOn") };
    }, _x + [_top]] call skd_fnc_step;
} forEach [["rfl", "pst"], ["pst", ""]];

["over the top, p1 still holds its pistol", {
    ["agh_climbUp", ["AT_TOP"], 20] call ((call skd_lib_acceptance_m14) get "until");
    call ((call skd_lib_acceptance_m14) get "over");
    ["p1", { [player getVariable ["agh_climbState", "OFF"], currentWeapon player isEqualTo handgunWeapon player] }, "==", ["OFF", true], "p1 is over with its pistol in hand", 12] call skd_fnc_expectOn;
}] call skd_fnc_step;
