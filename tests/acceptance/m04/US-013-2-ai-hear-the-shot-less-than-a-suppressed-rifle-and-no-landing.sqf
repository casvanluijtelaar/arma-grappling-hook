// @check US-013-2 AI hear the grapple gun's shot less than a suppressed rifle shot, the hook harms and frightens nobody where it lands, and a hook's catch or miss alerts no AI
// @tags acceptance acceptance-m04 US-013 SIG-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-013 criterion 2 and SIG-01. The game's hearing of a shot is its ammunition's audibleFire
// times the muzzle device's (docs/grapple-gun.md, "Sound"): on the server's config the gun's hook,
// agh_ammo_hook, is heard less than the 6.5 mm rifle round, B_65x39_Caseless, through the vanilla
// suppressor muzzle_snds_H (its ItemInfo >> AmmoCoef >> audibleFire), and the gun fits no muzzle
// device at all (no compatible items in its muzzle slot), so nothing can make it louder. The hook
// lands with no harm and no danger to AI (hit 0, dangerRadiusHit -1).
// Then the landing, in the game: an east soldier made by the server stands at ease (SAFE, its
// group's behaviour) 7 m behind the 9 m block, unseen from p1, who throws a hook at the block's
// lip from 6 m, which catches, and one at its face 4.5 m under the lip, which misses. Over 10 s
// after each, the soldier's behaviour stays SAFE, it knows nothing of p1 and its side no more
// (knowsAbout 0). The control: p1 fires a rifle, unsuppressed, 12 m off in the open, and within 20 s the
// soldier's behaviour leaves SAFE or it learns of p1, so the soldier can hear.

private _cfg = ["server", {
    private _hook = getNumber (configFile >> "CfgAmmo" >> "agh_ammo_hook" >> "audibleFire");
    private _rifle = getNumber (configFile >> "CfgAmmo" >> "B_65x39_Caseless" >> "audibleFire");
    private _coef = getNumber (configFile >> "CfgWeapons" >> "muzzle_snds_H" >> "ItemInfo" >> "AmmoCoef" >> "audibleFire");
    private _muzzle = getArray (configFile >> "CfgWeapons" >> "agh_gun" >> "WeaponSlotsInfo" >> "MuzzleSlot" >> "compatibleItems");
    private _muzzleClass = configProperties [configFile >> "CfgWeapons" >> "agh_gun" >> "WeaponSlotsInfo" >> "MuzzleSlot" >> "compatibleItems", "getNumber _x > 0", true];
    [_hook, _rifle, _coef, _muzzle + (_muzzleClass apply { configName _x }), compatibleItems ["agh_gun", "MuzzleSlot"], getNumber (configFile >> "CfgAmmo" >> "agh_ammo_hook" >> "hit"), getNumber (configFile >> "CfgAmmo" >> "agh_ammo_hook" >> "dangerRadiusHit")]
}] call skd_fnc_on;
_cfg params ["_hook", "_rifle", "_coef", "_muzzle", "_compat", "_hit", "_danger"];

["the shot is heard less than a suppressed rifle's, and the gun takes no suppressor", {
    params ["_hook", "_rifle", "_coef", "_muzzle", "_compat", "_hit", "_danger"];
    ["[hook audibleFire, 6.5 mm audibleFire, suppressor coefficient, the gun's muzzle items in config, compatibleItems, hit, dangerRadiusHit]", _this] call skd_fnc_evidence;
    [_rifle * _coef, ">", 0, "the suppressed rifle round is heard at all (the check's reading of the config)"] call skd_fnc_expect;
    [_hook, "<", _rifle * _coef, "AI hear the gun's shot less than the 6.5 mm round through the vanilla suppressor"] call skd_fnc_expect;
    [[_muzzle, _compat], "==", [[], []], "the gun fits no muzzle device"] call skd_fnc_expect;
    [[_hit, _danger], "==", [0, -1], "the hook does no harm and makes no AI take cover where it lands"] call skd_fnc_expect;
}, _cfg] call skd_fnc_step;

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
private _ai = ["server", {
    private _g = createGroup [east, true];
    private _s = _g createUnit ["O_Soldier_F", [100, 142.5, 0], [], 0, "CAN_COLLIDE"];
    _s setPosASL [100, 142.5, getTerrainHeightASL [100, 142.5]];
    _s setDir 0;
    _s disableAI "MOVE";
    _s disableAI "PATH";
    _g setBehaviour "SAFE";
    _g setCombatMode "GREEN";
    acc_m04_ai = _s;
    _s
}] call skd_fnc_on;
[{ if (!isNil "acc_m04_ai") then { deleteVehicle acc_m04_ai; acc_m04_ai = nil } }, [], "server"] call skd_fnc_cleanup;
// (body) [the soldier's behaviour, what it knows of p1, what its side knows of p1], on the server.
private _alert = { ["server", { params ["_s", "_u"]; [behaviour _s, _s knowsAbout _u, east knowsAbout _u] }, _this] call skd_fnc_on };
["server", { behaviour (_this select 0) isEqualTo "SAFE" }, "the soldier stands at ease", 10, [_ai]] call skd_fnc_waitUntil;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

{
    _x params ["_label", "_target", "_below", "_want"];
    [format ["a thrown hook's %1 alerts no AI", _label], {
        params ["_label", "_target", "_below", "_want", "_ai", "_unit", "_alert", "_block"];
        private _acc = call skd_lib_acceptance_m01;
        private _before = [_ai, _unit] call _alert;
        private _row = [_label, _block, _target, 180, _below, 6] call (_acc get "throwOnce");
        ["the throw [label, contact, decision, ...]", _row] call skd_fnc_evidence;
        [(_row select 2) select 2, "==", _want, format ["the hook %1es (the check's staging)", _want]] call skd_fnc_expect;
        [10, "server"] call ((call skd_lib_acceptance_m04) get "pass");
        private _after = [_ai, _unit] call _alert;
        ["[behaviour, soldier knows p1, east knows p1] before and 10 s after", [_before, _after]] call skd_fnc_evidence;
        [_after select [0, 2], "==", ["SAFE", 0], format ["the %1 leaves the soldier at ease, knowing nothing of p1", _label]] call skd_fnc_expect;
        // A side's knowledge outlives a session's reset, so the side is held to learn nothing new.
        [_after select 2, "<=", _before select 2, format ["the %1 tells the soldier's side nothing new of p1", _label]] call skd_fnc_expect;
    }, [_label, _target, _below, _want, _ai, _unit, _alert, ["server", { (allMissionObjects "Land_VR_Block_04_F") select 0 }] call skd_fnc_on]] call skd_fnc_step;
} forEach [
    ["catch", [100, _fy + 0.3, _top], (_top - getTerrainHeightASL [100, _fy - 6]), "catch"],
    ["miss", [100, _fy, _top - 4.5], (_top - 4.5 - getTerrainHeightASL [100, _fy - 6]), "miss"]
];

["the control: an unsuppressed rifle shot alerts the soldier", {
    params ["_ai", "_unit", "_alert"];
    ["p1", {
        // A weapon takes up a magazine the unit already carries when it is added.
        player addMagazine "30Rnd_65x39_caseless_mag";
        player addWeapon "arifle_MX_F";
        player selectWeapon "arifle_MX_F";
        true
    }] call skd_fnc_on;
    [{ player removeWeapon "arifle_MX_F" }, [], "p1"] call skd_fnc_cleanup;
    // In the open 12 m from the soldier, beside the block: a soldier behind the 9 m block from
    // a rifle on its far side does not stir within 20 s (the first runs), so the control fires
    // where nothing stands between them, to show the soldier hears at all.
    ["p1", [112, 142.5, getTerrainHeightASL [112, 142.5]], 90] call skd_fnc_place;
    ["p1", { (currentWeapon player) isEqualTo "arifle_MX_F" && { player ammo "arifle_MX_F" > 0 } }, "p1 holds a loaded rifle", 15] call skd_fnc_waitUntil;
    // The engine passes over a fire asked for while the weapon is still being raised, so the
    // trigger is pulled every half second until a round has left.
    ["p1", { acc_m04_rifleAt = 0; true }] call skd_fnc_on;
    ["p1", {
        if ((player ammo "arifle_MX_F") < 30) exitWith { true };
        if (diag_tickTime > acc_m04_rifleAt + 0.5) then { acc_m04_rifleAt = diag_tickTime; player forceWeaponFire ["arifle_MX_F", "Single"] };
        false
    }, "p1 fires the rifle", 15] call skd_fnc_waitUntil;
    private _heard = ["server", { params ["_s", "_u"]; behaviour _s isNotEqualTo "SAFE" || { (_s knowsAbout _u) > 0 } }, "the soldier hears the rifle", 20, [_ai, _unit]] call skd_fnc_tryWaitUntil;
    ["[behaviour, soldier knows p1, east knows p1] after the rifle", [_ai, _unit] call _alert] call skd_fnc_evidence;
    [_heard, "==", true, "the soldier hears an unsuppressed rifle 12 m off in the open (the control: it can hear)"] call skd_fnc_expect;
}, [_ai, _unit, _alert]] call skd_fnc_step;
