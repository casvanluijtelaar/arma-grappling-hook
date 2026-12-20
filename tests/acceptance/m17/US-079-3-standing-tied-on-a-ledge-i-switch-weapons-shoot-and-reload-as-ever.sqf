// @check US-079-3 Standing tied on a ledge, the climber switches weapons, shoots and reloads as without a rope, stays tied throughout, and their own machine draws the rope to their hip
// @tags acceptance acceptance-m17 US-079 CLB-16 CLB-09 ROPE-01 M17-012
// @setups sp-cba
// @timeout 240
//
// US-079 criterion 3 on the climber's own machine (every other player's view is DEF-07's; the
// walk is US-079-4's, the crouch US-079-1's). p1, with the MX and the gun, stands tied on the
// ledge of US-079 (M00's 18 m face, the ledge 8 m up, lib "ledge"):
// 1. Its machine draws the rope through its hip, 1 m above its feet (docs/climbing.md, "The rope
//    at the hip"): a point of agh_ropeDrawn within 0.3 m of it.
// 2. It takes the MX in hand (selectWeapon, as its weapon key does), fires a round with the
//    engine's own fire and reloads with the game's reload: a round leaves, the magazine is full
//    again, ON_FOOT on the rope throughout.
// 3. It takes the gun in hand again: ON_FOOT still.

private _m17 = call skd_lib_acceptance_m17;
([[], true] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["p1's machine draws the rope to its hip", {
    params ["_a"];
    private _r = ["p1", {
        params ["_a"];
        private _hip = (getPosASLVisual player) vectorAdd [0, 0, 1];
        private _pts = _a getVariable ["agh_ropeDrawn", []];
        [if (_pts isEqualTo []) then { 1e9 } else { selectMin (_pts apply { _x distance _hip }) }, _hip, _pts]
    }, [_a]] call skd_fnc_on;
    ["the rope p1's machine draws: [nearest point to the hip, m; hip; points]", _r] call skd_fnc_evidence;
    [_r select 0, "<=", 0.3, "p1's machine draws the rope through p1's hip"] call skd_fnc_expect;
}, [_a]] call skd_fnc_step;

["p1 switches to the MX, shoots and reloads tied", {
    params ["_a"];
    // A spare magazine to reload with: where p1 has no room for one, a bandolier gives it room
    // (the check's staging).
    ["p1", { if !("30Rnd_65x39_caseless_mag" in magazines player) then { if ((vest player) isEqualTo "") then { player addVest "V_BandollierB_rgr" }; player addMagazine "30Rnd_65x39_caseless_mag" }; true }] call skd_fnc_on;
    [["p1", { "30Rnd_65x39_caseless_mag" in magazines player }] call skd_fnc_on, "==", true, "p1 carries a spare MX magazine (the check's staging)"] call skd_fnc_expect;
    ["p1", { player selectWeapon (primaryWeapon player); true }] call skd_fnc_on;
    ["p1", { (currentWeapon player) isEqualTo (primaryWeapon player) && { ((toLower gestureState player) find "reload") < 0 } }, "p1 has the MX in hand", 10] call skd_fnc_waitUntil;
    [1.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    private _before = ["p1", { player ammo (primaryWeapon player) }] call skd_fnc_on;
    for "_n" from 1 to 10 do {
        if ((["p1", { player ammo (primaryWeapon player) }] call skd_fnc_on) == _before) then {
            ["p1", { player forceWeaponFire [primaryWeapon player, "Single"]; true }] call skd_fnc_on;
            ["p1", { (player ammo (primaryWeapon player)) < (_this select 0) }, "the MX fires", 0.5, [_before]] call skd_fnc_tryWaitUntil;
        };
    };
    private _after = ["p1", { player ammo (primaryWeapon player) }] call skd_fnc_on;
    // The game's reload (spec/07, section 6.5), asked again each 2 s, at most five times, as a
    // player presses the key again while the game passes over it (m17-suite.md, "load").
    private _full = false;
    private _tries = 0;
    for "_n" from 1 to 5 do {
        if (!_full) then {
            _tries = _tries + 1;
            ["p1", { reload player; true }] call skd_fnc_on;
            _full = ["p1", { (player ammo (primaryWeapon player)) == 30 }, "the MX is reloaded", 2] call skd_fnc_tryWaitUntil;
        };
    };
    if (!_full) then { _full = ["p1", { (player ammo (primaryWeapon player)) == 30 }, "the MX is reloaded", 6] call skd_fnc_tryWaitUntil };
    private _log = ["p1", { call ((call skd_lib_acceptance_m05) get "statesStop") }] call skd_fnc_on;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], player ammo (primaryWeapon player), magazines player, gestureState player] }] call skd_fnc_on;
    ["the MX: rounds before, after the shot; after the reload [climb state, rope, rounds, magazines, gesture]; reloads asked; the states [tick, state, weapon, climb state]", [_before, _after, _r, _tries, _log]] call skd_fnc_evidence;
    [_after, "<", _before, "p1 fires the MX standing tied"] call skd_fnc_expect;
    [_full, "==", true, "p1 reloads the MX standing tied"] call skd_fnc_expect;
    [_log findIf { (_x select 3) isNotEqualTo "ON_FOOT" }, "==", -1, "p1 stays tied on foot while it shoots and reloads"] call skd_fnc_expect;
    [_r select [0, 2], "==", ["ON_FOOT", _a], "p1 is still tied on foot to the rope"] call skd_fnc_expect;
}, [_a]] call skd_fnc_step;

["p1 takes the gun in hand again, still tied", {
    params ["_a"];
    ["p1", { player selectWeapon "agh_gun"; true }] call skd_fnc_on;
    ["p1", { (currentWeapon player) isEqualTo "agh_gun" && { ((toLower gestureState player) find "reload") < 0 } }, "p1 has the gun in hand", 10] call skd_fnc_waitUntil;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull]] }] call skd_fnc_on;
    ["with the gun again: [climb state, rope]", _r] call skd_fnc_evidence;
    [_r, "==", ["ON_FOOT", _a], "p1 is still tied on foot with the gun in hand"] call skd_fnc_expect;
}, [_a]] call skd_fnc_step;
