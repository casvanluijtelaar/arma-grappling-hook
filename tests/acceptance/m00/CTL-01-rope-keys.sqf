// @check CTL-01 Climb up, climb down and let go are CBA keybinds with their defaults, act while held, and act only on a rope
// @tags acceptance acceptance-m00 CTL-01 US-009
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// On every machine with a player, CBA finds agh_climbUp, agh_climbDown and agh_letGo under the
// mod name "Grappling hooks", which the game's addon controls list for rebinding: climb up on the
// player's own move-forward key, climb down on the move-back key, let go on Ctrl+X, and none on
// Shift+V, Alt+V, V or Shift+X (CMP-06). Off a rope, pressing them changes nothing. On a rope,
// climb up and climb down act while held and stop when let up. Slide and climb over come with
// M02 (plan/milestones/m02.md), so this check holds the three keys M00 builds.

private _acc = call skd_lib_acceptance_m00;
private _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" };

call (_acc get "cleanup");

["the keybinds and their defaults on every machine with a player", {
    params ["_players"];
    [_players, {
        private _keys = {
            private _k = ["Grappling hooks", _this] call CBA_fnc_getKeybind;
            if (isNil "_k") then { [] } else { _k select 5 }
        };
        private _fwd = (actionKeys "MoveForward") select { _x < 256 };
        private _back = (actionKeys "MoveBack") select { _x < 256 };
        [
            ("agh_climbUp" call _keys) isEqualTo [_fwd select 0, [false, false, false]],
            ("agh_climbDown" call _keys) isEqualTo [_back select 0, [false, false, false]],
            ("agh_letGo" call _keys) isEqualTo [45, [false, true, false]]
        ]
    }, "==", [true, true, true], "climb up on move-forward, climb down on move-back, let go on Ctrl+X", 5] call skd_fnc_expectEach;
    [_players, {
        // DIK 47 is V, 45 is X; [shift, ctrl, alt].
        private _banned = [[47, [true, false, false]], [47, [false, false, true]], [47, [false, false, false]], [45, [true, false, false]]];
        ({
            private _k = ["Grappling hooks", _x] call CBA_fnc_getKeybind;
            !isNil "_k" && { (_k select 5) in _banned }
        } count ["agh_climbUp", "agh_climbDown", "agh_letGo"])
    }, "==", 0, "no key of the mod defaults to Shift+V, Alt+V, V or Shift+X", 5] call skd_fnc_expectEach;
}, [_players]] call skd_fnc_step;

["off a rope, the keys change nothing", {
    params ["_acc"];
    ["p1", [100, 110, getTerrainHeightASL [100, 110]], 0] call skd_fnc_place;
    private _before = ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull]), getPosASL player] }] call skd_fnc_on;
    {
        ["p1", "Grappling hooks", _x] call skd_fnc_pressKey;
    } forEach ["agh_letGo", "agh_climbUp", "agh_climbDown"];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull]), (getPosASL player) distance (_this select 0) < 0.1] }, "==", ["OFF", true, true], "p1 stays off any rope, where it stood", 2, [_before select 2]] call skd_fnc_expectOn;
}, [_acc]] call skd_fnc_step;

private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");

["on a rope, climb up and climb down act while held", {
    params ["_acc"];
    call (_acc get "getOnBelow");
    private _h = { ["p1", { ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player }] call skd_fnc_on };
    private _h0 = call _h;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_UP", "holding climb up climbs up", 2] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player >= (_this select 0) + 1 }, "p1 climbs 1 m while the key is held", 10, [_h0]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "letting climb up go holds", 2] call skd_fnc_expectOn;
    private _h1 = call _h;
    ["p1", { abs (((getPosASL player) select 2) - getTerrainHeightASL getPosASL player - (_this select 0)) }, "<", 0.05, "p1 stays where it let the key go", 2, [_h1]] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "CLIMBING_DOWN", "holding climb down climbs down", 2] call skd_fnc_expectOn;
    ["p1", { ((getPosASL player) select 2) - getTerrainHeightASL getPosASL player <= (_this select 0) - 0.5 }, "p1 climbs 0.5 m down while the key is held", 10, [_h1]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "letting climb down go holds", 2] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" } }, "p1 let go and stands", 10] call skd_fnc_waitUntil;
}, [_acc]] call skd_fnc_step;

call (_acc get "takeDown");
