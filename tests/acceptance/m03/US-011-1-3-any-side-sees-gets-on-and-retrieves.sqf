// @check US-011-1-3 A rope a west player puts up is drawn for, got on and retrieved by a player of the east, and got on by a soldier of the independent side
// @tags acceptance acceptance-m03 US-011 ROPE-04 ROPE-05 PLC-02 MP-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-011 criteria 1 and 3, ROPE-04 "any player of any side" and ROPE-05 "for every player of every
// side". p1, of the west, puts the long rope up from the top. The player of another side is p2
// switched to the east where p2 is in the game, else p1 switched to the east after placing it
// (nothing of the rope reads a side, docs/multiplayer.md). That player: draws the rope within 1 m
// of the server's rope (MP-01); at the top within reach of the anchor is offered "Get on rope" and
// gets on from the top (PLC-02), AT_TOP, the server having them as the holder; climbs over back
// onto the top; at the rope's foot gets on from the menu and lets go with the key. A soldier of
// the independent side, local to that player's machine, gets on with agh_fnc_getOn and lets go.
// Then the east player retrieves the rope from the menu and carries the long hook.

private _m3 = call skd_lib_acceptance_m03;
private _m0 = call skd_lib_acceptance_m00;
(call (_m3 get "rope")) params ["_top", "_anchor"];
[[100, 125.6, _top]] call ((call skd_lib_acceptance_m02) get "cleanupAt");
private _who = ["p1", "p2"] select ("p2" in (call skd_fnc_machines));
private _unit = [_who] call skd_fnc_player;

["the player of the east draws the rope", {
    params ["_who", "_anchor", "_m3"];
    private _side = [_who, { [player] joinSilent (createGroup [east, true]); str side group player }] call skd_fnc_on;
    [{ [player] joinSilent (createGroup [west, true]) }, [], _who] call skd_fnc_cleanup;
    [_side, "==", "EAST", format ["%1 plays for the east", _who]] call skd_fnc_expect;
    [_who, { !((_this select 0) getVariable ["agh_ropeDrawn", []] isEqualTo []) }, format ["%1 draws the rope", _who], 15, [_anchor]] call skd_fnc_waitUntil;
    private _seen = [_anchor, [_who]] call (_m3 get "seenAlike");
    ["[machine, drawn apart from the server's rope m, holder]", _seen] call skd_fnc_evidence;
    [(_seen select 0) select 1, "<", 1, format ["%1, of the east, draws the rope within 1 m of the server's", _who]] call skd_fnc_expect;
}, [_who, _anchor, _m3]] call skd_fnc_step;

["the player of the east gets on from the top and climbs over", {
    params ["_who", "_unit", "_anchor", "_top"];
    if (_who isEqualTo "p2") then { ["p1", [104, 119, getTerrainHeightASL [104, 119]], 0] call skd_fnc_place };
    [_who, { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    [_who, [100, 125.6, _top], 180] call skd_fnc_place;
    [_who, _unit, "Get on rope", 10] call skd_fnc_useAction;
    [_who, { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "the east player holds the rope at its top", 10] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, "the server has the east player as the holder", 5, [_anchor]] call skd_fnc_expectOn;
    [_who, "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    [_who, { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { ((getPosASL player) select 2) > (_this select 0) - 0.5 } }, "the east player climbs over onto the top", 20, [_top]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the rope is free again", 5, [_anchor]] call skd_fnc_expectOn;
}, [_who, _unit, _anchor, _top]] call skd_fnc_step;

["the player of the east gets on at the foot and lets go", {
    params ["_who", "_unit", "_anchor", "_m3"];
    [_who] call (_m3 get "getOnFoot");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, "the server has the east player as the holder", 5, [_anchor]] call skd_fnc_expectOn;
    [_who, "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the east player lets go", 5, [_anchor]] call skd_fnc_expectOn;
}, [_who, _unit, _anchor, _m3]] call skd_fnc_step;

["a soldier of the independent side gets on", {
    params ["_who", "_anchor", "_m3"];
    private _s = [_who, {
        private _g = createGroup [independent, true];
        private _s = _g createUnit ["I_soldier_F", [100, 120, 0], [], 0, "CAN_COLLIDE"];
        _s disableAI "MOVE"; _s disableAI "PATH";
        acc_m03_indep = _s;
        // By net id: a unit made a moment ago that has not reached the server would arrive there
        // as a null object for good.
        netId _s
    }] call skd_fnc_on;
    ["server", { !isNull objectFromNetId (_this select 0) }, "the server has the independent soldier", 10, [_s]] call skd_fnc_waitUntil;
    _s = objectFromNetId _s;
    [{ if (!isNil "acc_m03_indep") then { if ((acc_m03_indep getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF") then { [acc_m03_indep] call agh_fnc_letGo }; deleteVehicle acc_m03_indep } }, [], _who] call skd_fnc_cleanup;
    private _b = _m3 get "BESIDE";
    [_who, [_b select 0, _b select 1, getTerrainHeightASL _b], 0] call skd_fnc_place;
    [_who, _s, _anchor, [100, 123.0]] call (_m3 get "otherOn");
    [_who, { str side group (_this select 0) }, "==", "GUER", "the soldier on the rope is of the independent side", 2, [_s]] call skd_fnc_expectOn;
    [_who, _s, _anchor] call (_m3 get "otherOff");
}, [_who, _anchor, _m3]] call skd_fnc_step;

["the player of the east retrieves the rope", {
    params ["_who", "_unit", "_m3"];
    private _f = _m3 get "FOOT";
    private _fits = [_who, { player removeItems "agh_placed_long"; player canAdd "agh_placed_long" }] call skd_fnc_on;
    [_who, [_f select 0, _f select 1, getTerrainHeightASL _f], 0] call skd_fnc_place;
    [_who, _unit, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "the rope is down", 10] call skd_fnc_expectOn;
    // RET-01: "If it does not fit in their inventory it lies at their feet as a missed hook does."
    // Whether it fits is the game's canAdd, read before the retrieve; p2's soldier of the
    // generated mission has no room for it (tests/acceptance/docs/m03-suite.md).
    [_who, { "agh_placed_long" in items player || { ((nearestObjects [player, ["agh_hook_holder", "WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 2]) findIf { "agh_placed_long" in ((itemCargo _x) + (magazineCargo _x)) }) >= 0 } }, format ["the east player gets the long hook (it fits: %1)", _fits], 10] call skd_fnc_tryWaitUntil;
    private _got = [_who, { ["agh_placed_long" in items player, ((nearestObjects [player, ["agh_hook_holder", "WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 2]) findIf { "agh_placed_long" in ((itemCargo _x) + (magazineCargo _x)) }) >= 0] }] call skd_fnc_on;
    ["the long hook fits (canAdd); [carried, at the feet]", [_fits, _got]] call skd_fnc_evidence;
    if (_fits) then {
        [_got select 0, "==", true, "the east player, with room for it, carries the long hook"] call skd_fnc_expect;
    } else {
        [(_got select 0) || { _got select 1 }, "==", true, "the east player, with no room for it, gets the long hook at its feet"] call skd_fnc_expect;
    };
}, [_who, _unit, _m3]] call skd_fnc_step;
