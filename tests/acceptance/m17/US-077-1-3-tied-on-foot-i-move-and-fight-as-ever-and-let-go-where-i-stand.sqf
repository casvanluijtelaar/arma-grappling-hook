// @check US-077-1 Tied on foot to the gun's rope, the shooter walks, runs, crouches, switches weapons, shoots and reloads as without a rope with the rope drawn from the edge to their hip, and letting go takes the rope off where they stand and leaves it up and free
// @tags acceptance acceptance-m17 US-077 GUN-02 ROPE-01 ROPE-04 CLB-05
// @setups sp-cba
// @timeout 240
//
// US-077 criteria 1 (on the shooter's own machine; every other player's view is DEF-07's) and 3,
// GUN-02, ROPE-01 for a holder on foot, ROPE-04. p1, with the MX and the gun, is tied on foot to
// the short hook's rope 10 m south of the 9 m face (the "wall" scene). The moves are the game's
// own (tests/acceptance/docs/m17-suite.md, "Walking"):
// 1. It walks 2 s toward the wall and runs 1.5 s east, along it: it moves at least 1.5 m and
//    1.5 m, and stays ON_FOOT.
// 2. It crouches (the game's Crouch action): its stance is CROUCH, ON_FOOT, and its machine
//    draws the rope from the lip straight to its hip and the rest at its feet; it stands again.
// 3. It takes the MX in hand, fires a round with the engine's own fire and reloads with the
//    game's reload: a round leaves, the magazine is full again, ON_FOOT throughout; it takes the
//    gun in hand again.
// 4. It lets go (agh_fnc_letGo): it is OFF, its feet within 0.1 m of where they were, the rope
//    still up on the server with no holder.

private _m17 = call skd_lib_acceptance_m17;
(["agh_gunhook_short", 10, true] call (_m17 get "tied")) params ["_top", "_fy", "_g", "_a"];
private _unit = ["p1"] call skd_fnc_player;

["p1 walks and runs tied", {
    params ["_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    ([0, { false }, 2] call (_m17 get "walkUntil")) params ["", "_log"];
    private _p1 = ["p1", { getPosASL player }] call skd_fnc_on;
    ([90, { false }, 1.5, [], "run"] call (_m17 get "walkUntil")) params ["", "_log2"];
    private _p2 = ["p1", { getPosASL player }] call skd_fnc_on;
    private _states = (_log + _log2) apply { _x select 2 };
    ["walked and ran: feet before, after the walk, after the run; climb states seen", [_p0, _p1, _p2, _states arrayIntersect _states]] call skd_fnc_evidence;
    [(_p1 select 1) - (_p0 select 1), ">=", 1.5, "p1 walks toward the wall tied"] call skd_fnc_expect;
    [(_p2 select 0) - (_p1 select 0), ">=", 1.5, "p1 runs along the wall tied"] call skd_fnc_expect;
    [_states arrayIntersect _states, "==", ["ON_FOOT"], "p1 stays tied on foot while it walks and runs"] call skd_fnc_expect;
}, [_fy]] call skd_fnc_step;

["p1 crouches tied, the rope to its hip", {
    params ["_a", "_unit"];
    ["p1", { player playActionNow "PlayerCrouch"; true }] call skd_fnc_on;
    ["p1", { stance player isEqualTo "CROUCH" && { vectorMagnitude velocity player < 0.05 } }, "p1 crouches", 5] call skd_fnc_waitUntil;
    [0.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], _this call ((call skd_lib_acceptance_m17) get "toHip"), (_this select 0) getVariable ["agh_ropeDrawn", []], getPosASL player] }, [_a, _unit]] call skd_fnc_on;
    ["crouched: [climb state, what is wrong with the rope, the rope drawn, feet]", _r] call skd_fnc_evidence;
    [_r select 0, "==", "ON_FOOT", "p1 stays tied on foot crouched"] call skd_fnc_expect;
    [_r select 1, "==", [], "p1's machine draws the rope from the lip straight to p1's hip crouched, the rest at its feet"] call skd_fnc_expect;
    ["p1", { player playActionNow "PlayerStand"; true }] call skd_fnc_on;
    ["p1", { stance player isEqualTo "STAND" }, "p1 stands up", 5] call skd_fnc_waitUntil;
}, [_a, _unit]] call skd_fnc_step;

["p1 switches to the MX, shoots and reloads tied", {
    ["p1", { player selectWeapon (primaryWeapon player); true }] call skd_fnc_on;
    ["p1", { (currentWeapon player) isEqualTo (primaryWeapon player) && { ((toLower gestureState player) find "reload") < 0 } }, "p1 has the MX in hand", 10] call skd_fnc_waitUntil;
    [1.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _before = ["p1", { player ammo (primaryWeapon player) }] call skd_fnc_on;
    for "_n" from 1 to 10 do {
        if ((["p1", { player ammo (primaryWeapon player) }] call skd_fnc_on) == _before) then {
            ["p1", { player forceWeaponFire [primaryWeapon player, "Single"]; true }] call skd_fnc_on;
            ["p1", { (player ammo (primaryWeapon player)) < (_this select 0) }, "the MX fires", 0.5, [_before]] call skd_fnc_tryWaitUntil;
        };
    };
    private _after = ["p1", { player ammo (primaryWeapon player) }] call skd_fnc_on;
    ["p1", { reload player; true }] call skd_fnc_on;
    private _full = ["p1", { (player ammo (primaryWeapon player)) == 30 }, "the MX is reloaded", 10] call skd_fnc_tryWaitUntil;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], player ammo (primaryWeapon player)] }] call skd_fnc_on;
    ["the MX: rounds before, after the shot; after the reload [climb state, rounds]", [_before, _after, _r]] call skd_fnc_evidence;
    [_after, "<", _before, "p1 fires the MX tied"] call skd_fnc_expect;
    [_full, "==", true, "p1 reloads the MX tied"] call skd_fnc_expect;
    [_r select 0, "==", "ON_FOOT", "p1 stays tied on foot after shooting and reloading"] call skd_fnc_expect;
    ["p1", { player selectWeapon "agh_gun"; (currentWeapon player) isEqualTo "agh_gun" }, "p1 takes the gun in hand again", 10] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 lets go where it stands", {
    params ["_a"];
    ["p1", { vectorMagnitude velocity player < 0.05 }, "p1 stands still", 10] call skd_fnc_waitUntil;
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 is off the rope", 3] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free on the server", 3, [_a]] call skd_fnc_waitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _p1 = ["p1", { getPosASL player }] call skd_fnc_on;
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull], missionNamespace getVariable ["agh_ropeCount", -1]] }, [_a]] call skd_fnc_on;
    ["let go: feet before and after; the rope on the server [up, holder, rope count]", [_p0, _p1, _s]] call skd_fnc_evidence;
    [_p1 distance _p0, "<", 0.1, "the rope comes off p1 where it stands"] call skd_fnc_expect;
    [_s, "==", [true, objNull, 1], "the rope stays up and free"] call skd_fnc_expect;
}, [_a]] call skd_fnc_step;
