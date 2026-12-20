// @check US-076-5 Beside a missed hook's loose rope nobody is offered to get on it or retrieve it, and the grapple gun dropped, tied to its rope or not, leaves the rope as it is
// @tags acceptance acceptance-m17 US-076 US-028 ROPE-11 GUN-02 ITM-04
// @setups sp-cba
// @timeout 240
//
// US-076 criterion 5 (the picking up that takes the rope away is US-017-2-4's) and US-028
// criterion 4 for dropping (handing over needs a second player, DEF-07). At the "wall" scene:
// 1. p1 fires the short hook at the face 4 m above the ground, where it misses; standing on the
//    lying rope, halfway along it, and beside the missed hook, it is offered neither "Get on rope"
//    nor "Retrieve rope".
// 2. p1 fires another short hook and is tied on foot; it drops the gun (the game's DropWeapon):
//    the gun is on the ground, p1 is still ON_FOOT on the rope, the rope up with p1 its holder.
// 3. It picks the gun up again (TakeWeapon), lets go, and drops the gun again: the rope stays up
//    and free.

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short", "agh_gunhook_short"]] call (_m17 get "begin");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];

["no rope action on a loose rope", {
    params ["_fy", "_g"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player removeMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    [[100, _fy, _g + 4]] call (_m17 get "fire");
    private _h = [15, "agh_gunhook_short"] call (_m17 get "laid");
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "still") }, "the loose rope is at rest", 5, [_h select 0]] call skd_fnc_waitUntil;
    private _pts = ["p1", { (_this select 0) getVariable ["agh_looseRope", []] }, [_h select 0]] call skd_fnc_on;
    private _seen = [];
    {
        [_x vectorAdd [0, 0, 0.05], 0] call (_m17 get "standAt");
        _seen pushBack (["p1", { [getPosASL player, ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered"), ["Retrieve rope"] call ((call skd_lib_acceptance_m00) get "offered")] }] call skd_fnc_on);
    } forEach [_pts select (floor (count _pts / 2)), ((_h select 1) vectorAdd [0, -0.8, 0]) apply { _x }];
    ["offered beside the loose rope: [feet, Get on rope, Retrieve rope]", _seen] call skd_fnc_evidence;
    [_seen apply { _x select [1, 2] }, "==", [[false, false], [false, false]], "neither Get on rope nor Retrieve rope is offered at a loose rope"] call skd_fnc_expect;
}, [_fy, _g]] call skd_fnc_step;

["the gun dropped while tied leaves the rope as it is", {
    params ["_top", "_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    [[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ([_top, _fy] call (_m17 get "catch")) params ["_a"];
    missionNamespace setVariable ["acc_m17_a", _a];
    private _unit = ["p1"] call skd_fnc_player;
    call ((call skd_lib_acceptance_m17) get "dropGun");
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull]] }] call skd_fnc_on;
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull]] }, [_a]] call skd_fnc_on;
    ["dropped tied: p1 [climb state, rope]; the rope [up, holder]", [_r, _s]] call skd_fnc_evidence;
    [_r, "==", ["ON_FOOT", _a], "p1 stays tied on foot with the gun dropped"] call skd_fnc_expect;
    [_s, "==", [true, _unit], "the rope stays up with p1 its holder"] call skd_fnc_expect;
}, [_top, _fy]] call skd_fnc_step;

["the gun dropped untied leaves the rope up and free", {
    private _a = missionNamespace getVariable ["acc_m17_a", objNull];
    ["p1", {
        private _h = (nearestObjects [player, ["WeaponHolder", "GroundWeaponHolder", "WeaponHolderSimulated"], 5]) select { "agh_gun" in weaponCargo _x };
        if (_h isNotEqualTo []) then { player action ["TakeWeapon", _h select 0, "agh_gun"] };
        true
    }] call skd_fnc_on;
    ["p1", { (handgunWeapon player) isEqualTo "agh_gun" }, "p1 picks the gun up", 10] call skd_fnc_waitUntil;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 3, [_a]] call skd_fnc_waitUntil;
    call ((call skd_lib_acceptance_m17) get "dropGun");
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull], missionNamespace getVariable ["agh_ropeCount", -1]] }, [_a]] call skd_fnc_on;
    ["dropped untied: the rope [up, holder, rope count]", _s] call skd_fnc_evidence;
    [_s, "==", [true, objNull, 1], "the rope stays up and free"] call skd_fnc_expect;
}] call skd_fnc_step;
