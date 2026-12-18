// @check US-008-2 Got on the rope while a weapon switch on the ground still plays, p1 fires the weapon it switched to, holding still and climbing down
// @tags acceptance acceptance-m05 US-008 CLB-03 M05-003
// @setups sp-cba sp-cba-ace
// @timeout 120
//
// US-008 criterion 2 and CLB-03: on the rope the weapon in hand stays up and works, holding still
// and in every move. A player who switches from the pistol to the rifle on the roof and takes the
// rope before the switch has played out, as a player in a hurry does, is a player on the rope
// with the rifle in hand. p1 stands with the pistol up, switches to the rifle as its weapon key
// does (selectWeapon), and while the game's switch gesture plays gets on at the top; it holds 2 m
// below the top for 3 s, more than the switch takes on the ground, and then fires one round
// holding still and one climbing down, each asked as its trigger does, again each 0.4 s, 4 s at
// most (tests/acceptance/docs/m05-suite.md). Each round leaves. Before the expects, the check
// records the gesture the game plays and the weapon's state at each ask, and whether a switch to
// the pistol and back on the rope lets the rifle fire.

private _acc = call skd_lib_acceptance_m05;
(call (_acc get "begin")) params ["_top", "_anchor"];
// The gesture the check leaves playing outlasts the reset, and switchGesture "" leaves it; a nod
// played over it ends it, so the next check starts without it.
[{ player playActionNow "GestureNod" }, [], "p1"] call skd_fnc_cleanup;
private _g = { ["p1", { [gestureState player, animationState player, player getVariable ["agh_climbState", "OFF"], currentWeapon player] }] call skd_fnc_on };
// (body) Asks p1 to fire the weapon in hand each 0.4 s, at most 10 times, until a round leaves.
// Returns [rounds that left, [[gesture, state, weapon state] at each ask]].
private _try = {
    ["p1", {
        acc_m05_n = 0;
        acc_m05_eh = player addEventHandler ["Fired", { acc_m05_n = acc_m05_n + 1 }];
        acc_m05_asks = [];
        true
    }] call skd_fnc_on;
    private _t = 0;
    while { _t < 10 && { (["p1", { acc_m05_n }] call skd_fnc_on) < 1 } } do {
        ["p1", {
            private _w = currentWeapon player;
            private _modes = getArray (configFile >> "CfgWeapons" >> _w >> "modes");
            private _mode = if (_modes isEqualTo [] || { (_modes select 0) isEqualTo "this" }) then { _w } else { _modes select 0 };
            acc_m05_asks pushBack [gestureState player, animationState player, weaponState player];
            player forceWeaponFire [_w, _mode];
            true
        }] call skd_fnc_on;
        ["p1", { acc_m05_n > 0 }, "the round leaves", 0.4] call skd_fnc_tryWaitUntil;
        _t = _t + 1;
    };
    ["p1", { player removeEventHandler ["Fired", acc_m05_eh]; [acc_m05_n, acc_m05_asks] }] call skd_fnc_on
};

["pst"] call (_acc get "takeOff");
["p1", { player selectWeapon primaryWeapon player; true }] call skd_fnc_on;
["p1", { "rfldnon" in toLower (gestureState player) }, "the game plays its switch to the rifle", 3] call skd_fnc_waitUntil;
private _log = [["switching to the rifle", call _g]];
[_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
_log pushBack ["on at the top", call _g];
[_top - 2] call ((call skd_lib_acceptance_m02) get "holdAt");
["p1", { false }, "3 s on the rope", 3] call skd_fnc_tryWaitUntil;
_log pushBack ["3 s held 2 m below the top", call _g];
private _hold = call _try;
["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "CLIMBING_DOWN" }, "p1 climbs down", 3] call skd_fnc_waitUntil;
private _down = call _try;
["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
_log pushBack ["after the rounds", call _g];
["p1", { player selectWeapon handgunWeapon player; true }] call skd_fnc_on;
["p1", { currentWeapon player isEqualTo handgunWeapon player && { (animationState player) isEqualTo "agh_rope_pst" } }, "p1 holds the pistol up on the rope", 6] call skd_fnc_tryWaitUntil;
["p1", { player selectWeapon primaryWeapon player; true }] call skd_fnc_on;
["p1", { currentWeapon player isEqualTo primaryWeapon player && { (animationState player) isEqualTo "agh_rope_rfl" } }, "p1 holds the rifle up on the rope again", 6] call skd_fnc_tryWaitUntil;
private _again = call _try;
_log pushBack ["switched to the pistol and back on the rope", call _g];

["[moment, [gesture, state, climb state, weapon]]", _log] call skd_fnc_evidence;
["holding still: [rounds, [gesture, state, weapon state] at each ask]", _hold] call skd_fnc_evidence;
["climbing down: [rounds, [gesture, state, weapon state] at each ask]", _down] call skd_fnc_evidence;
["after a switch to the pistol and back on the rope: [rounds, asks]", _again] call skd_fnc_evidence;
[_hold select 0, ">=", 1, "got on while the switch played, p1 fires its rifle holding still on the rope (US-008 criterion 2, CLB-03)"] call skd_fnc_expect;
[_down select 0, ">=", 1, "got on while the switch played, p1 fires its rifle climbing down (US-008 criterion 2, CLB-03)"] call skd_fnc_expect;
