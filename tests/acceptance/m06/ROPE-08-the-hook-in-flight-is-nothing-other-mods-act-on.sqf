// @check ROPE-08 The bare hook in flight is of the mod's own class, not simulated, with no inventory, unharmed by a blast and no kind of thing other mods act on, and the end of the loose rope holds no inventory either
// @tags acceptance acceptance-m06 ROPE-08 ROPE-11 US-055 M06-005
// @setups sp-cba sp-cba-ace
// @timeout 90
//
// ROPE-08: "the bare hook in flight beside it is a local object of the mod's own class with no
// inventory, no damage and its simulation off", "not a static weapon, vehicle, unit or other class
// ACE or other mods act on", and spec/07-tech-stack.md, section 6.1: agh_hook_flying, of the kind
// ThingX. On open ground p1 throws the short hook; in the first frame p1's machine draws one in
// flight it is read. With ACE, its dragging, carrying and cargo are asked of
// the object as ACE's own interaction asks them.
// 1. It is of the class agh_hook_flying, its simulation off, with no room for weapons,
//    magazines, backpacks or passengers, no crew and no action of its config's.
// 2. The loose rope's end, agh_loose_end, "a transport class of the mod's own with an empty model and
//    no damage, crew or cargo", takes no damage, has no room, no crew and no action either.
//    With the missed hook at rest it has no load to give (maxLoad) and takes in no magazine, weapon,
//    item or backpack (canAdd), where the missed hook's own holder, a container, takes in each.
//    Whether the inventory opens on it is not asked by script: the Gear action opens on whatever
//    object it is given, a road cone too. What a player's own key and scroll menu offer beside it
//    is a look by hand (US-055 criterion 3; tests/acceptance/docs/m06-suite.md).
// 3. The missed hook lies with its item, and no hook in flight is left then.
// 4. No damage: a Mk 82 bomb set off 3 m from a hook in flight as the machine draws one, local and
//    its simulation off, and 1 m from a loose end leaves both at damage 0, and wrecks a car 5 m off.
//    The hook's own damage flag (isDamageAllowed), which is on, is in the evidence.
// That it is local to each machine shows where there are two (acceptance/m17/US-076-4).

private _m17 = call skd_lib_acceptance_m17;
[] call (_m17 get "begin");
[[100, 90, getTerrainHeightASL [100, 90]], 180] call (_m17 get "standAt");
["p1", {
    acc_m06_fly = [];
    acc_m06_flyEh = addMissionEventHandler ["EachFrame", {
        if (acc_m06_fly isNotEqualTo []) exitWith {};
        private _o = ([getPosASL player, 60] call ((call skd_lib_acceptance_m17) get "bareHooks")) param [0, objNull];
        if (isNull _o) exitWith {};
        private _kinds = ["StaticWeapon", "LandVehicle", "Air", "Ship", "CAManBase", "ReammoBox_F", "ReammoBox", "WeaponHolder", "Building", "Static"] select { _o isKindOf _x };
        private _c = configOf _o;
        private _room = { (getNumber (_this >> "transportSoldier")) + (getNumber (_this >> "transportMaxWeapons")) + (getNumber (_this >> "transportMaxMagazines")) + (getNumber (_this >> "transportMaxBackpacks")) };
        private _e = configFile >> "CfgVehicles" >> "agh_loose_end";
        private _ace = if (isNil "ace_dragging_fnc_canDrag") then { [] } else { [[player, _o] call ace_dragging_fnc_canDrag, [player, _o] call ace_dragging_fnc_canCarry, getNumber (_c >> "ace_cargo_canLoad")] };
        private _end = (nearestObjects [getPosATL _o, ["agh_loose_end"], 60]) param [0, objNull];
        acc_m06_fly = [typeOf _o, isDamageAllowed _o, simulationEnabled _o, _kinds, _c call _room, count ("true" configClasses (_c >> "UserActions")), count crew _o, _e call _room, count ("true" configClasses (_e >> "UserActions")), _ace, !isNull _end, isDamageAllowed _end, count crew _end];
    }];
    true
}] call skd_fnc_on;
["p1", "agh_hook_short", [100, 75, getTerrainHeightASL [100, 75]]] call ((call skd_lib_acceptance_m01) get "throw");
private _h = [20] call (_m17 get "laid");
private _r = ["p1", { removeMissionEventHandler ["EachFrame", acc_m06_flyEh]; acc_m06_fly }] call skd_fnc_on;
["the hook in flight: [class, damage allowed, simulated, kinds, cargo room, actions, crew, the loose end's cargo room, its actions, with ACE [can drag, can carry, can load], the loose end is there, its damage allowed, its crew]; the missed hook", [_r, _h]] call skd_fnc_evidence;
[count _r, ">", 0, "p1's machine draws a hook in flight"] call skd_fnc_expect;
[_r select 0, "==", "agh_hook_flying", "the hook in flight is of the mod's own class"] call skd_fnc_expect;
[_r select 2, "==", false, "the hook in flight is not simulated"] call skd_fnc_expect;
[_r select 3, "==", [], "the hook in flight is no weapon, vehicle, unit, box or building"] call skd_fnc_expect;
[(_r select [4, 3]) + [_r select 8], "==", [0, 0, 0, 0], "it has no inventory, crew or action, nor the loose rope's end an action"] call skd_fnc_expect;
if ((_r select 9) isNotEqualTo []) then { [_r select 9, "==", [false, false, 0], "ACE offers to drag, carry or load neither"] call skd_fnc_expect };
[_r select [10, 3], "==", [true, false, 0], "the loose rope's end is there, is allowed no damage and has no crew"] call skd_fnc_expect;
[_h select 2, "==", ["agh_hook_short"], "the hook lies with its item"] call skd_fnc_expect;
["a blast harms neither", {
    [{ { deleteVehicle _x } forEach (missionNamespace getVariable ["acc_m06_blast", []]); acc_m06_blast = nil }, [], "p1"] call skd_fnc_cleanup;
    ["p1", {
        private _f = "agh_hook_flying" createVehicleLocal [140, 92, 0];
        _f setPosATL [140, 92, 1];
        _f enableSimulation false;
        private _e = createVehicle ["agh_loose_end", [140, 96, 0], [], 0, "CAN_COLLIDE"];
        private _c = "C_Offroad_01_F" createVehicle [140, 100, 0];
        acc_m06_blast = [_f, _e, _c];
        private _b = "Bo_Mk82" createVehicle [140, 95, 3];
        _b setVelocity [0, 0, -30];
        true
    }] call skd_fnc_on;
    ["p1", { !alive (acc_m06_blast select 2) }, "the blast wrecks the car", 10] call skd_fnc_waitUntil;
    private _d = ["p1", { acc_m06_blast apply { [typeOf _x, damage _x] } }] call skd_fnc_on;
    ["p1", { { deleteVehicle _x } forEach acc_m06_blast; acc_m06_blast = []; true }] call skd_fnc_on;
    ["damage after the blast", _d] call skd_fnc_evidence;
    [(_d select [0, 2]) apply { _x select 1 }, "==", [0, 0], "the blast damages neither the hook in flight nor the loose rope's end"] call skd_fnc_expect;
}] call skd_fnc_step;
["the loose rope's end holds nothing", {
    params ["_h"];
    private _r = ["p1", {
        params ["_h"];
        [_h getVariable ["agh_loose_end", objNull], _h] apply {
            private _o = _x;
            [typeOf _o, maxLoad _o, ["30Rnd_65x39_caseless_mag", "arifle_MX_F", "FirstAidKit", "B_AssaultPack_khk"] apply { _o canAdd _x }]
        }
    }, [_h]] call skd_fnc_on;
    ["the loose end at rest, then its missed hook: [class, the load it has room for, takes in a magazine, a weapon, an item, a backpack]", _r] call skd_fnc_evidence;
    [_r select 0, "==", ["agh_loose_end", 0, [false, false, false, false]], "the loose rope's end has room for nothing and takes no magazine, weapon, item or backpack in"] call skd_fnc_expect;
    [(_r select 1) select 2, "==", [true, true, true, true], "the missed hook's holder, a container, takes each of them in"] call skd_fnc_expect;
}, [_h select 0]] call skd_fnc_step;
["p1", { ([getPosASL player, 100] call ((call skd_lib_acceptance_m17) get "bareHooks")) isEqualTo [] }, "==", true, "no hook in flight is left once it lies", 5] call skd_fnc_expectOn;
