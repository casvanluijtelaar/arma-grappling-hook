// @check CTL-01 Slide, climb over, move left, move right and push off are keybinds of the mod with their defaults; off a rope they change nothing; slide acts while held
// @tags acceptance acceptance-m02 CTL-01 US-014 CLB-11 CLB-12 CMP-06
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// CTL-01, CLB-11, CLB-12 and US-014 criterion 1 for the keys M02 adds (M00's CTL-01 check holds
// climb up, climb down and let go). On every machine with a player, CBA finds agh_slide,
// agh_climbOver, agh_moveLeft, agh_moveRight and agh_pushOff under "Grappling hooks", which the
// game's addon controls list for rebinding: slide on the move-back key with Shift (the sprint
// modifier), climb over on Ctrl+C, move left and move right on the player's own first key for
// moving left and right (the game's TurnLeft and TurnRight, A and D, which move an infantry
// soldier sideways), and none of the eight on Shift+V, Alt+V, V or Shift+X (CMP-06). Push off's
// default is the key the user chooses in M02's in-game check (CLB-12): until then the check holds
// only that it is not one of those four; the chosen key is the G7's. Off a rope, pressing the
// five changes nothing: p1 stays off any rope, where it stood, and no refusal is raised. On a
// rope, slide acts while held and stops when let up. Rebinding in the addon controls and the
// binding surviving a restart are the user's in G7 (US-014 criteria 2 and 3).

private _m0 = call skd_lib_acceptance_m00;
private _acc = call skd_lib_acceptance_m02;
private _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" };
call (_m0 get "cleanup");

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
        [
            ("agh_slide" call _keys) isEqualTo [_back select 0, [true, false, false]],
            ("agh_climbOver" call _keys) isEqualTo [46, [false, true, false]],
            ("agh_moveLeft" call _keys) isEqualTo [_left select 0, [false, false, false]],
            ("agh_moveRight" call _keys) isEqualTo [_right select 0, [false, false, false]],
            count ("agh_pushOff" call _keys) == 2
        ]
    }, "==", [true, true, true, true, true], "slide on Shift+move-back, climb over on Ctrl+C, move left and right on the player's own sideways keys, push off registered", 5] call skd_fnc_expectEach;
    [_players, {
        // DIK 47 is V, 45 is X; [shift, ctrl, alt].
        private _banned = [[47, [true, false, false]], [47, [false, false, true]], [47, [false, false, false]], [45, [true, false, false]]];
        ({
            private _k = ["Grappling hooks", _x] call CBA_fnc_getKeybind;
            !isNil "_k" && { (_k select 5) in _banned }
        } count ["agh_climbUp", "agh_climbDown", "agh_slide", "agh_letGo", "agh_climbOver", "agh_moveLeft", "agh_moveRight", "agh_pushOff"])
    }, "==", 0, "no key of the mod defaults to Shift+V, Alt+V, V or Shift+X", 5] call skd_fnc_expectEach;
    private _push = ["p1", { (["Grappling hooks", "agh_pushOff"] call CBA_fnc_getKeybind) select 5 }] call skd_fnc_on;
    ["push off's default on p1 (DIK, [shift, ctrl, alt]); -1 is no key, the G7's to choose", _push] call skd_fnc_evidence;
}, [_players]] call skd_fnc_step;

["off a rope, the keys change nothing", {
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
    ["p1", { call ((call skd_lib_acceptance_m02) get "unlisten") }] call skd_fnc_on;
}] call skd_fnc_step;

(call (_acc get "onRope")) params ["_top", "_anchor"];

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
