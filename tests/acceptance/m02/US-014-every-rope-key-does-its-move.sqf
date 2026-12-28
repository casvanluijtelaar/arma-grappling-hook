// @check US-014 The eight rope keys are keybinds of the mod with their defaults, each does its move on a rope and nothing off one, push off is kept from the game only on a rope, and a key bound anew works at once
// @tags acceptance acceptance-m02 US-014 US-067 CTL-01 CTL-02 CLB-11 CLB-12 CMP-06
// @setups sp-cba
// @timeout 240
//
// US-014 criteria 1 to 3 and US-067 criterion 8. A restart of the game and the addon controls' own screen are
// the user's to see.

private _m3 = call skd_lib_acceptance_m03;
[] call ((call skd_lib_acceptance_m14) get "begin");
["the defaults", {
    private _keys = ["p1", {
        private _first = { private _k = (actionKeys _this) select { _x < 256 }; _k param [0, -1] };
        private _want = createHashMapFromArray [
            ["agh_climbUp", ["MoveForward" call _first, [false, false, false]]],
            ["agh_climbDown", ["MoveBack" call _first, [false, false, false]]],
            ["agh_slide", ["MoveBack" call _first, [true, false, false]]],
            ["agh_letGo", [45, [false, true, false]]],
            ["agh_climbOver", [46, [false, true, false]]],
            ["agh_moveLeft", ["TurnLeft" call _first, [false, false, false]]],
            ["agh_moveRight", ["TurnRight" call _first, [false, false, false]]],
            ["agh_pushOff", ["GetOver" call _first, [false, false, false]]]
        ];
        (keys _want) select { private _k = ["Grappling hooks", _x] call CBA_fnc_getKeybind; isNil "_k" || { (_k select 5) isNotEqualTo (_want get _x) } }
    }] call skd_fnc_on;
    [_keys, "==", [], "every key has its default: the keys not as the story says"] call skd_fnc_expect;
}] call skd_fnc_step;

(call (_m3 get "rope")) params ["_top", "_anchor"];

// (p1) Push off's own key, pressed and released as CBA runs it: whether either keeps the key from the game.
private _jump = {
    private _k = ["Grappling hooks", "agh_pushOff"] call CBA_fnc_getKeybind;
    private _args = [findDisplay 46, (_k select 5) select 0] + ((_k select 5) select 1);
    private _d = _args call (_k select 3);
    private _u = _args call (_k select 4);
    [!isNil "_d" && { _d isEqualTo true }, !isNil "_u" && { _u isEqualTo true }]
};

["off a rope, no key does anything", {
    params ["_jump"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
    private _p = ["p1", { getPosASL player }] call skd_fnc_on;
    {
        ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey;
        ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey;
    } forEach ["agh_climbUp", "agh_climbDown", "agh_slide", "agh_letGo", "agh_climbOver", "agh_moveLeft", "agh_moveRight", "agh_pushOff"];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], (getPosASL player) distance (_this select 0) < 0.1, acc_m02_refused] }, "==", ["OFF", true, []], "p1 stands where it stood, off any rope", 2, [_p]] call skd_fnc_expectOn;
    [["p1", _jump] call skd_fnc_on, "==", [false, false], "the jump key stays the game's"] call skd_fnc_expect;
}, [_jump]] call skd_fnc_step;

["on the rope, every key and action does its move", {
    params ["_top", "_anchor", "_m3", "_jump"];
    private _r = [_top, _anchor] call (_m3 get "everyKey");
    ["[what, held, reading] for each", _r] call skd_fnc_evidence;
    { [_x select 1, "==", true, _x select 0] call skd_fnc_expect } forEach _r;
    [count _r, "==", 11, "every action and key was tried"] call skd_fnc_expect;
}, [_top, _anchor, _m3, _jump]] call skd_fnc_step;

["bound to another key, climb down acts on it at once", {
    params ["_top", "_jump"];
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    [["p1", _jump] call skd_fnc_on, "==", [true, true], "on a rope the jump key is kept from the game"] call skd_fnc_expect;
    // DIK 37 is K.
    private _old = ["p1", { (["Grappling hooks", "agh_climbDown"] call CBA_fnc_getKeybind) select 5 }] call skd_fnc_on;
    [{ private _k = ["Grappling hooks", "agh_climbDown"] call CBA_fnc_getKeybind; ["Grappling hooks", "agh_climbDown", _k select 2, _k select 3, _k select 4, _this select 0, true, 0, true] call CBA_fnc_addKeybind }, [_old], "p1"] call skd_fnc_cleanup;
    ["p1", { private _k = ["Grappling hooks", "agh_climbDown"] call CBA_fnc_getKeybind; ["Grappling hooks", "agh_climbDown", _k select 2, _k select 3, _k select 4, [37, [false, false, false]], true, 0, true] call CBA_fnc_addKeybind; true }] call skd_fnc_on;
    ["p1", { ((["Grappling hooks", "agh_climbDown"] call CBA_fnc_getKeybind) select 5) select 0 }, "==", 37, "climb down is bound to K", 3] call skd_fnc_expectOn;
    ["agh_climbDown", ["CLIMBING_DOWN"], 3] call ((call skd_lib_acceptance_m14) get "until");
}, [_top, _jump]] call skd_fnc_step;
