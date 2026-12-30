// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M07, compiled on every machine as skd_lib_acceptance_m07.
// `call skd_lib_acceptance_m07` returns a HashMap of code: how p1 loads and fires the 40mm round
// (tests/acceptance/docs/m07-suite.md). Written from the contract alone: spec/07-tech-stack.md,
// section 6, docs/grapple-round.md and the stories. Every key runs in a check's body.

private _m = createHashMap;

// p1 has the weapon _weapon, empty and in hand with its launcher muzzle _muzzle chosen, the magazines _mags and nothing else.
_m set ["kit", {
    ["p1", {
        params ["_weapon", "_muzzle", ["_mags", []]];
        removeAllWeapons player;
        { player removeMagazine _x } forEach (magazines player);
        player addWeapon _weapon;
        { player addMagazine _x } forEach _mags;
        player selectWeapon _muzzle;
        true
    }, _this] call skd_fnc_on;
    ["p1", { (currentMuzzle player) isEqualTo (_this select 0) }, format ["p1 has the %1 of the %2 in hand", _this select 1, _this select 0], 10, [_this select 1]] call skd_fnc_waitUntil;
}];

// p1 loads the launcher _muzzle in hand with the game's reload, asked again while the game passes over it, at most
// five times, and it holds the 40mm grapple round.
_m set ["load", {
    params ["_muzzle"];
    private _ok = false;
    for "_i" from 1 to 5 do {
        if (!_ok) then {
            ["p1", { params ["_mz"]; if ((currentMuzzle player) isNotEqualTo _mz) then { player selectWeapon _mz }; reload player; true }, [_muzzle]] call skd_fnc_on;
            _ok = ["p1", { (player ammo (_this select 0)) == 1 }, "the launcher holds a round", 1.5, [_muzzle]] call skd_fnc_tryWaitUntil;
        };
    };
    [_ok, "==", true, format ["p1 loads the %1 with the game's reload", _muzzle]] call skd_fnc_expect;
    ["p1", { ((toLower gestureState player) find "reload") < 0 }, "the reload has played out", 8] call skd_fnc_waitUntil;
    ["p1", { [currentMagazine player, "agh_40mm" in magazines player] }, "==", ["agh_40mm", false], "it holds the one round p1 carried", 2] call skd_fnc_expectOn;
}];

// p1 fires the launcher _muzzle, loaded and in hand, at _target, a place ASL or an elevation in degrees (M17's
// "arm"), with the engine's own fire, asked again while the game passes over it, at most ten times. Returns M17's shot
// [fire, contact or [], aim] once the hook has touched something, or after 15 s.
_m set ["fire", {
    params ["_muzzle", "_target"];
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "arm") }, [_target]] call skd_fnc_on;
    private _fired = false;
    for "_n" from 1 to 10 do {
        if (!_fired) then {
            ["p1", {
                params ["_mz"];
                private _mode = (getArray (configFile >> "CfgWeapons" >> currentWeapon player >> _mz >> "modes")) param [0, "this"];
                if (_mode isEqualTo "this") then { _mode = _mz };
                if (isNil { acc_m17_shot get "fire" }) then { player forceWeaponFire [_mz, _mode] };
                true
            }, [_muzzle]] call skd_fnc_on;
            _fired = ["p1", { !isNil { acc_m17_shot get "fire" } }, "the launcher fires", 0.5] call skd_fnc_tryWaitUntil;
        };
    };
    [_fired, "==", true, format ["p1 fires the %1", _muzzle]] call skd_fnc_expect;
    ["p1", { !isNil { acc_m17_shot get "contact" } }, "the hook touches something", 15] call skd_fnc_tryWaitUntil;
    ["p1", { [acc_m17_shot get "fire", acc_m17_shot getOrDefault ["contact", []], acc_m17_shot getOrDefault ["aim", []]] }] call skd_fnc_on
}];

// p1 retrieves the rope _a from where it stands with the scroll menu, and carries one more _item.
_m set ["back", {
    params ["_a", "_item"];
    private _count = { params ["_i"]; { _x isEqualTo _i } count (magazines player) };
    private _n = ["p1", _count, [_item]] call skd_fnc_on;
    ["p1", ["p1"] call skd_fnc_player, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { isNull (_this select 0) }, "==", true, "the rope is gone", 5, [_a]] call skd_fnc_expectOn;
    ["p1", _count, "==", _n + 1, format ["p1 has %1 back", _item], 5, [_item]] call skd_fnc_expectOn;
}];

_m
