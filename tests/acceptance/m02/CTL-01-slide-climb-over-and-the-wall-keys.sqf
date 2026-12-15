// @check CTL-01 Slide, climb over, move left, move right and push off are keybinds of the mod with their defaults; off a rope they change nothing and push off passes through to the game; on a rope push off keeps its press from the game; slide acts while held
// @tags acceptance acceptance-m02 CTL-01 US-014 US-067 CLB-11 CLB-12 CMP-06
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 30
//
// CTL-01, CLB-11, CLB-12, US-014 criteria 1 and 3 and US-067 criterion 8 for the keys M02 adds
// (M00's CTL-01 check holds climb up, climb down and let go). On every machine with a player, CBA
// finds agh_slide, agh_climbOver, agh_moveLeft, agh_moveRight and agh_pushOff under "Grappling
// hooks", which the game's addon controls list for rebinding: slide on the move-back key with
// Shift (the sprint modifier), climb over on Ctrl+C, move left and move right on the player's own
// first key for moving left and right (the game's TurnLeft and TurnRight, A and D, which move an
// infantry soldier sideways), and push off on the player's own first jump key, the game's "Step
// over" (GetOver, V in the default preset), with no modifier (CLB-12, the user's decision of
// 2026-12-15). None of the other seven is on Shift+V, Alt+V, V or Shift+X (CMP-06; push off is
// CLB-12's one exception). Off a rope, pressing the five changes nothing: p1 stays off any rope,
// where it stood, and no refusal is raised; push off's press and release there answer CBA with
// no true, so the game's own step over still gets the key (CLB-12, "off a rope it passes through
// to the game"). On a rope, at the top and hanging against the face, push off's press and
// release each answer true, which keeps the key from the game (CBA_fnc_addKeybind: a key's code
// that returns true blocks the input), so the game does not step over or vault with it; hanging
// against the face, the press pushes off. On a rope, slide acts while held and stops when let up.
// A check cannot send a real key to the game's window, so how the jump key reads on a rope is
// the user's in G7, with rebinding in the addon controls and the binding surviving a restart
// (US-014 criterion 2).

private _m0 = call skd_lib_acceptance_m00;
private _acc = call skd_lib_acceptance_m02;
private _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" };
call (_m0 get "cleanup");

// (p1) Runs push off's key code as a press and a release of the key it is bound to do, and
// returns [the climb state before, whether the press answered true, whether the release answered
// true, the climb state after the press].
private _jumpKey = {
    private _k = ["Grappling hooks", "agh_pushOff"] call CBA_fnc_getKeybind;
    private _key = _k select 5;
    private _args = [findDisplay 46, _key select 0] + (_key select 1);
    private _s0 = player getVariable ["agh_climbState", "OFF"];
    private _d = _args call (_k select 3);
    private _s1 = player getVariable ["agh_climbState", "OFF"];
    private _u = _args call (_k select 4);
    [_s0, !isNil "_d" && { _d isEqualTo true }, !isNil "_u" && { _u isEqualTo true }, _s1]
};

["the keybinds and their defaults on every machine with a player", {
    params ["_players"];
    [_players, {
        private _keys = {
            private _k = ["Grappling hooks", _this] call CBA_fnc_getKeybind;
            if (isNil "_k") then { [] } else { _k select 5 }
        };
        private _back = (actionKeys "MoveBack") select { _x < 256 };
        private _left = ((actionKeys "TurnLeft") + (actionKeys "MoveLeft")) select { _x < 256 };
        private _right = ((actionKeys "TurnRight") + (actionKeys "MoveRight")) select { _x < 256 };
        private _jump = (actionKeys "GetOver") select { _x < 256 };
        [
            ("agh_slide" call _keys) isEqualTo [_back select 0, [true, false, false]],
            ("agh_climbOver" call _keys) isEqualTo [46, [false, true, false]],
            ("agh_moveLeft" call _keys) isEqualTo [_left select 0, [false, false, false]],
            ("agh_moveRight" call _keys) isEqualTo [_right select 0, [false, false, false]],
            ("agh_pushOff" call _keys) isEqualTo [_jump select 0, [false, false, false]]
        ]
    }, "==", [true, true, true, true, true], "slide on Shift+move-back, climb over on Ctrl+C, move left and right on the player's own sideways keys, push off on the player's own jump key", 5] call skd_fnc_expectEach;
    [_players, {
        // DIK 47 is V, 45 is X; [shift, ctrl, alt].
        private _banned = [[47, [true, false, false]], [47, [false, false, true]], [47, [false, false, false]], [45, [true, false, false]]];
        ({
            private _k = ["Grappling hooks", _x] call CBA_fnc_getKeybind;
            !isNil "_k" && { (_k select 5) in _banned }
        } count ["agh_climbUp", "agh_climbDown", "agh_slide", "agh_letGo", "agh_climbOver", "agh_moveLeft", "agh_moveRight"])
    }, "==", 0, "no key of the mod but push off defaults to Shift+V, Alt+V, V or Shift+X", 5] call skd_fnc_expectEach;
    private _push = ["p1", { [(["Grappling hooks", "agh_pushOff"] call CBA_fnc_getKeybind) select 5, actionKeys "GetOver"] }] call skd_fnc_on;
    ["on p1: push off's default (DIK, [shift, ctrl, alt]), the game's GetOver keys", _push] call skd_fnc_evidence;
}, [_players]] call skd_fnc_step;

["off a rope, the keys change nothing and push off passes through to the game", {
    params ["_jumpKey"];
    ["p1", [100, 110, getTerrainHeightASL [100, 110]], 0] call skd_fnc_place;
    ["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
    private _before = ["p1", { getPosASL player }] call skd_fnc_on;
    {
        if (_x in ["agh_slide", "agh_moveLeft", "agh_moveRight"]) then {
            ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey;
            ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey;
        } else {
            ["p1", "Grappling hooks", _x] call skd_fnc_pressKey;
        };
    } forEach ["agh_slide", "agh_climbOver", "agh_moveLeft", "agh_moveRight", "agh_pushOff"];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull]), (getPosASL player) distance (_this select 0) < 0.1, count acc_m02_refused] }, "==", ["OFF", true, true, 0], "p1 stays off any rope, where it stood, with no refusal", 2, [_before]] call skd_fnc_expectOn;
    private _r = ["p1", _jumpKey] call skd_fnc_on;
    ["off a rope, push off's key: [state, press answered true, release answered true, state after the press]", _r] call skd_fnc_evidence;
    [[_r select 1, _r select 2], "==", [false, false], "off a rope, push off's press and release leave the key to the game"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "unlisten") }] call skd_fnc_on;
}, [_jumpKey]] call skd_fnc_step;

(call (_acc get "onRope")) params ["_top", "_anchor"];

["at the top, push off's key is kept from the game", {
    params ["_jumpKey"];
    private _r = ["p1", _jumpKey] call skd_fnc_on;
    ["at the top, push off's key: [state, press answered true, release answered true, state after the press]", _r] call skd_fnc_evidence;
    [_r select 0, "==", "AT_TOP", "p1 is at the top"] call skd_fnc_expect;
    [[_r select 1, _r select 2], "==", [true, true], "at the top, push off's press and release keep the key from the game"] call skd_fnc_expect;
}, [_jumpKey]] call skd_fnc_step;

["on a rope, slide acts while held", {
    params ["_top"];
    private _z = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_slide", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "SLIDING", "holding slide slides", 2] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) <= (_this select 0) - 3 }, "p1 slides 3 m while the key is held", 5, [_z]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_slide", "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "letting slide go holds", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 stays where it let the key go", 5] call skd_fnc_waitUntil;
}, [_top]] call skd_fnc_step;

["hanging against the face, push off's key pushes off and is kept from the game", {
    params ["_jumpKey"];
    private _r = ["p1", _jumpKey] call skd_fnc_on;
    ["against the face, push off's key: [state, press answered true, release answered true, state after the press]", _r] call skd_fnc_evidence;
    [_r select 0, "==", "HOLDING", "p1 hangs against the face"] call skd_fnc_expect;
    [[_r select 1, _r select 2], "==", [true, true], "on a rope, push off's press and release keep the key from the game"] call skd_fnc_expect;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "PUSHING_OFF", "the press pushes off", 3] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
}, [_jumpKey]] call skd_fnc_step;
