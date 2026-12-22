// @check US-078-1 The gun's rope is climbed by its shooter and then by another player, one at a time, every player draws it through the holder's hip as the server does, and the other player retrieves it and gets the gun hook fired
// @tags acceptance acceptance-m17 US-078 US-019 MP-01 MP-03 AUTH-04 AUTH-09 GUN-03 RET-01
// @setups dedicated-two-cba
// @timeout 300
//
// US-078 criteria 1, 2 and 4 for other players (DEF-07; plan/milestones/m17.md, "What only more
// machines show": "US-078 criterion 1 for other players"), MP-01 for the gun's rope between two
// players, US-019 and AUTH-04 on it, MP-03 and RET-01 by another player.
// 1. p1 fires the short gun hook at the "wall" scene 0.3 m under its lip, the rope hangs held by
//    nobody (GUN-02), p1 walks to its foot, gets on from the menu with the gun in hand and climbs
//    by motor about 2 m.
// 2. p1 and p2 each draw the gun's rope within 1 m of the server's rope (agh_fnc_ropePose, M03's
//    "seenAlike") and read p1 as its holder.
// 3. p2 at the rope's foot asks to get on (agh_fnc_getOn on its machine): refused "taken", the
//    server keeps p1 as the holder, p2 stays off the rope.
// 4. p1 lets go; p2 gets on from the menu and climbs by hand about 2 m; p1 and p2 draw the rope
//    within 1 m of the server's and read p2 as its holder.
// 5. p2 lets go, takes "Retrieve rope" at the foot, and gets the short gun hook, in its inventory
//    or, where it does not fit, lying at its feet as a missed hook (RET-01); the server's
//    rope count is one lower than with the rope up, and the rope is gone for every player.

private _m17 = call skd_lib_acceptance_m17;
private _m3 = call skd_lib_acceptance_m03;
(["agh_gunhook_short"] call (_m17 get "shotUp")) params ["_top", "_fy", "_g", "_a"];
private _p1 = ["p1"] call skd_fnc_player;
private _p2 = ["p2"] call skd_fnc_player;
private _countUp = ["server", { agh_ropeCount }] call skd_fnc_on;
[{
    call ((call skd_lib_acceptance_m02) get "unlisten");
    if ((player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF") then { [player] call agh_fnc_letGo };
    { player removeMagazine _x } forEach ((magazines player) select { _x in ["agh_gunhook_short", "agh_gunhook_long"] });
}, [], "p2"] call skd_fnc_cleanup;
[{
    { if ("agh_gunhook_short" in magazineCargo _x) then { deleteVehicle _x } } forEach (nearestObjects [[100, 123.5, 0], ["WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 10]);
}, [], "server"] call skd_fnc_cleanup;
["p2", [104, _fy - 6]] call (_m17 get "putAt");

// Climbs _who about 2 m up the rope _a by the climb-up input (agh_fnc_setClimbInput, the key's
// own function) from where it holds, and holds still.
private _climb2 = {
    params ["_who", "_unit"];
    private _z0 = [_who, { (getPosASL (_this select 0)) select 2 }, [_unit]] call skd_fnc_on;
    [_who, { [_this select 0, "up"] call agh_fnc_setClimbInput; true }, [_unit]] call skd_fnc_on;
    private _ok = [_who, { ((getPosASL (_this select 0)) select 2) >= (_this select 1) + 2 }, format ["%1 climbs 2 m", _who], 20, [_unit, _z0]] call skd_fnc_tryWaitUntil;
    [_who, { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_unit]] call skd_fnc_on;
    [_ok, "==", true, format ["%1 climbs 2 m up the gun's rope", _who]] call skd_fnc_expect;
    [_who, { (_this select 0) getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END", "AT_TOP"], format ["%1 holds still on the rope", _who], 5, [_unit]] call skd_fnc_expectOn;
};

private _alike = {
    params ["_a", "_holder", "_what"];
    // The holder settles before the drawn ropes are compared.
    [1, "server"] call ((call skd_lib_acceptance_m03) get "pass");
    private _seen = [_a, ["p1", "p2"]] call ((call skd_lib_acceptance_m03) get "seenAlike");
    [format ["%1: [machine, apart from the server's rope m, holder it reads]", _what], _seen] call skd_fnc_evidence;
    {
        _x params ["_who", "_apart", "_h"];
        [_apart, "<=", 1, format ["%1 draws the gun's rope within 1 m of the server's (%2)", _who, _what]] call skd_fnc_expect;
        [_h, "==", _holder, format ["%1 reads the holder the server has (%2)", _who, _what]] call skd_fnc_expect;
    } forEach _seen;
};

["p1, the shooter, gets on the gun's rope and climbs by motor", {
    params ["_a", "_fy", "_p1", "_climb2", "_alike"];
    [_a, _fy] call ((call skd_lib_acceptance_m17) get "walkOn");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p1, "the server has p1 as the holder", 5, [_a]] call skd_fnc_expectOn;
    ["p1", _p1] call _climb2;
    [_a, _p1, "p1 on it"] call _alike;
}, [_a, _fy, _p1, _climb2, _alike]] call skd_fnc_step;

["p2 asks to get on while p1 holds it and is refused", {
    params ["_a", "_p1", "_p2"];
    private _m3 = call skd_lib_acceptance_m03;
    private _foot = _m3 get "BESIDE";
    ["p2", _foot] call ((call skd_lib_acceptance_m17) get "putAt");
    ["p2", { call ((call skd_lib_acceptance_m02) get "listen"); true }] call skd_fnc_on;
    ["p2", { [_this select 0, _this select 1] call agh_fnc_getOn; true }, [_p2, _a]] call skd_fnc_on;
    ["p2", { acc_m02_refused isNotEqualTo [] }, "p2 is refused", 10] call skd_fnc_tryWaitUntil;
    [1, "p2"] call ((call skd_lib_acceptance_m03) get "pass");
    private _ev = ["p2", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on;
    ["agh_refused on p2 [unit, reason]", _ev] call skd_fnc_evidence;
    [_ev, "==", [[_p2, "taken"]], "p2 is refused once, with taken"] call skd_fnc_expect;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p1, "the server keeps p1 as the holder", 3, [_a]] call skd_fnc_expectOn;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p2 stays off the rope", 3] call skd_fnc_expectOn;
}, [_a, _p1, _p2]] call skd_fnc_step;

["p1 lets go, and p2 gets on and climbs", {
    params ["_a", "_p1", "_p2", "_climb2", "_alike"];
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free after p1 lets go", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p1", [96, 120, getTerrainHeightASL [96, 120]], 30] call skd_fnc_place;
    ["p2", (call skd_lib_acceptance_m03) get "BESIDE"] call ((call skd_lib_acceptance_m17) get "putAt");
    ["p2", _p2, "Get on rope", 10] call skd_fnc_useAction;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p2 holds the rope from its foot", 10] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p2, "the server has p2 as the holder", 5, [_a]] call skd_fnc_expectOn;
    ["p2", _p2] call _climb2;
    [_a, _p2, "p2 on it"] call _alike;
}, [_a, _p1, _p2, _climb2, _alike]] call skd_fnc_step;

["p2 lets go and retrieves the gun's rope, and gets the gun hook fired", {
    params ["_a", "_p2", "_countUp"];
    ["p2", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free after p2 lets go", 10, [_a]] call skd_fnc_waitUntil;
    ["p2", { call ((call skd_lib_acceptance_m00) get "landed") }, "p2 lands", 15] call skd_fnc_waitUntil;
    (["p2", { [{ _x isEqualTo "agh_gunhook_short" } count (magazines player), player canAdd "agh_gunhook_short"] }] call skd_fnc_on) params ["_before", "_fits"];
    private _foot = (call skd_lib_acceptance_m03) get "BESIDE";
    ["p2", _foot] call ((call skd_lib_acceptance_m17) get "putAt");
    ["p2", _p2, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { isNull (_this select 0) }, "the gun's rope is down on the server", 10, [_a]] call skd_fnc_waitUntil;
    ["p2", { ({ _x isEqualTo "agh_gunhook_short" } count (magazines player)) > (_this select 0) || { ((nearestObjects [player, ["agh_hook_holder", "WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 2]) findIf { "agh_gunhook_short" in magazineCargo _x }) >= 0 } }, "the gun hook reaches p2", 10, [_before]] call skd_fnc_tryWaitUntil;
    // RET-01: "the player gets the item the rope came from ... If it does not fit in their
    // inventory it lies at their feet as a missed hook does." Whether it fits is the game's own
    // canAdd, read before the retrieve; at the feet is a holder on the ground within 2 m of p2.
    private _got = ["p2", {
        params ["_before"];
        [({ _x isEqualTo "agh_gunhook_short" } count (magazines player)) > _before,
         ((nearestObjects [player, ["agh_hook_holder", "WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 2]) findIf { "agh_gunhook_short" in magazineCargo _x }) >= 0]
    }, [_before]] call skd_fnc_on;
    private _where = ["p2", {
        [{ _x isEqualTo "agh_gunhook_short" } count (magazines player), load player, (nearestObjects [player, ["agh_hook_holder", "WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 5]) apply { [typeOf _x, magazineCargo _x, _x distance2D player] }]
    }] call skd_fnc_on;
    ["p2 before the retrieve: [short gun hooks carried, it fits (canAdd)]; after: [carried, load, holders within 5 m: [class, cargo, m]]; [in the inventory, at the feet]", [_before, _fits, _where, _got]] call skd_fnc_evidence;
    if (_fits) then {
        [_got select 0, "==", true, "p2, with room for it, gets the short gun hook p1 fired in its inventory"] call skd_fnc_expect;
    } else {
        [(_got select 0) || { _got select 1 }, "==", true, "p2, with no room for it, gets the short gun hook p1 fired at its feet"] call skd_fnc_expect;
    };
    ["server", { agh_ropeCount }, "==", _countUp - 1, "the server's rope count is one lower", 5] call skd_fnc_expectOn;
    { [_x, { isNull (_this select 0) || { ((_this select 0) getVariable ["agh_ropeDrawn", []]) isEqualTo [] } }, "==", true, format ["%1 no longer draws the gun's rope", _x], 10, [_a]] call skd_fnc_expectOn } forEach ["p1", "p2"];
}, [_a, _p2, _countUp]] call skd_fnc_step;
