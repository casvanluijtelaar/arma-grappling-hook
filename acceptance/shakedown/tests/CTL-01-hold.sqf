// @check CTL-01 On a rope climb down and climb up act while held and let go drops the player; off a rope each key passes through
// @tags CTL-01 CTL-01-hold m00
// @setups sp-cba
// @timeout 120

// Ported from the M00 suite's CTL-01-hold (acceptance/README.md). On a rope the keys are pressed through
// skd_fnc_pressKey, the keybind's own code with its first bound key; off a rope each key's down handler is called
// as CBA calls it on a press, to read that it returns false and so passes the key through to the game. The climb
// speeds are the defaults.

// ---------------------------------------------------------------- the rope kit
// tests/_lib/kit.sqf defines the acc_fnc_ helpers on p1 once _rope runs it there; tests/_lib/rope.sqf holds the body's
// helpers, taken here under the names they call one another by (acceptance/docs/shakedown-suite.md, "The rope kit").
private _ropeKit = call skd_lib_rope;
private _rope = _ropeKit get "rope";
private _standTop = _ropeKit get "standTop";
private _getOnTop = _ropeKit get "getOnTop";
private _descendTo = _ropeKit get "descendTo";
private _fast = _ropeKit get "fast";
private _refusals = _ropeKit get "refusals";
// ---------------------------------------------------------------- end of the rope kit

([] call _rope) params ["_a", "_topPos"];
// No check here is about damage; the player lands before the next check.
["p1", { player allowDamage false }] call skd_fnc_on;
[{ player allowDamage true }] call skd_fnc_cleanup;

["get on from the top", { [] call _getOnTop }] call skd_fnc_step;

["climb down acts while held", {
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", ""]) == "CLIMBING_DOWN" }, "p1 is CLIMBING_DOWN", 3] call skd_fnc_waitUntil;
    private _z1 = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", { (getPosASL player) select 2 }, "<", _z1 - 0.5, "p1 climbs down 0.5 m while the key is held", 5] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", ""] }, "==", "HOLDING", "p1 holds still once climb down is released", 3] call skd_fnc_expectOn;
}] call skd_fnc_step;

["climb up acts while held", {
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", ""]) == "CLIMBING_UP" }, "p1 is CLIMBING_UP", 3] call skd_fnc_waitUntil;
    private _z3 = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    ["p1", { (getPosASL player) select 2 }, ">", _z3 + 0.15, "p1 climbs up 0.15 m while the key is held", 5] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", ""] }, "==", "HOLDING", "p1 holds still once climb up is released", 3] call skd_fnc_expectOn;
}] call skd_fnc_step;

["let go drops the player", {
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", ""] }, "==", "OFF", "p1 is off the rope after the let go key", 2] call skd_fnc_expectOn;
}] call skd_fnc_step;

["off a rope each key passes through", {
    private _off = ["p1", {
        private _kb = { (["Grappling hooks", _this] call CBA_fnc_getKeybind) select 3 };
        private _disp = findDisplay 46;
        [
            [_disp, 17, false, false, false] call ("agh_climbUp" call _kb),
            [_disp, 31, false, false, false] call ("agh_climbDown" call _kb),
            [_disp, 45, false, true, false] call ("agh_letGo" call _kb),
            player getVariable ["agh_climbState", "OFF"]
        ]
    }] call skd_fnc_on;
    ["off rope [up, down, letGo, state]", _off] call skd_fnc_evidence;
    [_off, "==", [false, false, false, "OFF"], "off a rope the up, down and let go handlers return false and the state stays OFF"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1", { player call acc_fnc_settle }, [], 15] call skd_fnc_on;
