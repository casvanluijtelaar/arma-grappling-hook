// @check US-008-2 On the rope p1 switches between rifle and sidearm, turns, looks through the sights, fires where it faces and reloads as standing still allows, and stays on the rope
// @tags acceptance acceptance-m05 US-008 CLB-03 CLB-14 M05-001
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-008 criterion 2, CLB-03. p1 first reloads each weapon standing on the top, which times what
// standing still allows. On the rope, 4 m below the top and at rest against the face, with its
// rifle up: the sights; three rounds, each leaving the way p1 faces; a reload no slower than
// standing's by more than 1 s; a turn of 60 degrees each way, with a round fired each way; a turn
// that would put its back into the face, which is not taken (CLB-14, docs/climbing.md); then the
// switch to the pistol and the same with it, and the switch back. p1 stays on the rope throughout.
// The keys and the mouse are played by the engine's commands that stand in for them
// (tests/acceptance/docs/m05-suite.md).

private _acc = call skd_lib_acceptance_m05;
private _m2 = call skd_lib_acceptance_m02;
(call (_acc get "begin")) params ["_top", "_anchor"];

private _standing = createHashMap;
{
    [_x] call (_acc get "takeOff");
    _standing set [_x, [format ["%1, standing on the top", _x]] call (_acc get "reload")];
} forEach ["pst", "rfl"];
["reload standing, s", _standing] call skd_fnc_evidence;

[_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
[_top - 4, "down"] call (_m2 get "holdAt");

private _use = {
    params ["_kind", "_standing"];
    private _acc = call skd_lib_acceptance_m05;
    [_kind, "at rest 4 m below the top"] call (_acc get "expectUp");
    [format ["%1 on the rope", _kind]] call (_acc get "sights");
    private _dir = ["p1", { getDir player }] call skd_fnc_on;
    private _f = [3, format ["%1 on the rope, facing the face", _kind]] call (_acc get "fire");
    {
        [[_x, _dir] call (_acc get "angle"), "<", 15, format ["a round of the %1 leaves the way p1 faces, %2 degrees, within 15: %3", _kind, _dir, _x]] call skd_fnc_expect;
    } forEach (_f select 1);
    private _t = [format ["%1 on the rope", _kind]] call (_acc get "reload");
    [_t, "<=", (_standing get _kind) + 1, format ["the %1 reloads on the rope as standing still allows, within 1 s of standing's %2 s", _kind, _standing get _kind]] call skd_fnc_expect;
    // agh_fnc_ropeTurn takes the turn as the mouse gives it, by how much, and returns where the
    // climber ends, from facing the face (docs/climbing.md): +60 to 60, then -120 to -60.
    {
        _x params ["_by", "_turn"];
        private _r = ["p1", { [player, _this select 0] call agh_fnc_ropeTurn }, [_by]] call skd_fnc_on;
        private _want = (_turn + 360) % 360;
        [_r, "==", _turn, format ["the turn by %1 degrees returns %2 degrees from facing the face", _by, _turn]] call skd_fnc_expect;
        ["p1", { [getDir player, _this select 0] call ((call skd_lib_acceptance_m05) get "angle") }, "<", 5, format ["p1 turns to %1 degrees from facing the face (it returned %2)", _turn, _r], 3, [_want]] call skd_fnc_expectOn;
        [_kind, format ["turned %1 degrees", _turn]] call (_acc get "expectUp");
        private _g = [1, format ["%1 turned %2 degrees", _kind, _turn]] call (_acc get "fire");
        [[(_g select 1) select 0, _want] call (_acc get "angle"), "<", 15, format ["turned %1 degrees, the round of the %2 leaves that way", _turn, _kind]] call skd_fnc_expect;
    } forEach [[60, 60], [-120, -60]];
    ["p1", { [player, 60] call agh_fnc_ropeTurn }] call skd_fnc_on;
    ["p1", { [getDir player, 0] call ((call skd_lib_acceptance_m05) get "angle") }, "<", 5, "p1 turns back to face the face", 3] call skd_fnc_expectOn;
    // At rest against the face, a turn that would put the back into the face is not taken.
    private _before = ["p1", { getDir player }] call skd_fnc_on;
    private _ret = ["p1", { [player, 180] call agh_fnc_ropeTurn }] call skd_fnc_on;
    private _after = ["p1", { [getDir player, call ((call skd_lib_acceptance_m05) get "onRope")] }] call skd_fnc_on;
    ["the turn by 180 degrees against the face: [direction before, returned, direction after, on the rope]", [_before, _ret, _after]] call skd_fnc_evidence;
    [[(_after select 0), 180] call (_acc get "angle"), ">", 90, "a turn that would put p1's back into the face is not taken"] call skd_fnc_expect;
    ["p1", { [getDir player, 0] call ((call skd_lib_acceptance_m05) get "angle") }, "<", 5, "p1 turns back to face the face", 3] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m05) get "onRope") }, "==", true, format ["p1 is still on the rope after using its %1", _kind], 2] call skd_fnc_expectOn;
};

["the rifle on the rope", { _this call (_this select 2) }, ["rfl", _standing, _use]] call skd_fnc_step;
["switch to the pistol", { ["pst"] call ((call skd_lib_acceptance_m05) get "switchOn") }] call skd_fnc_step;
["the pistol on the rope", { _this call (_this select 2) }, ["pst", _standing, _use]] call skd_fnc_step;
["switch back to the rifle", { ["rfl"] call ((call skd_lib_acceptance_m05) get "switchOn") }] call skd_fnc_step;
["p1", { [call ((call skd_lib_acceptance_m05) get "onRope"), player getVariable ["agh_climbState", "OFF"]] }, "==", [true, "HOLDING"], "p1 is still holding the rope at the end", 3] call skd_fnc_expectOn;
