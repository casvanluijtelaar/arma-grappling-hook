// @check GUN-01 Firing the grapple gun with either gun hook plays no throw and the hook leaves in the frame of the trigger or the next, and the throwables list no gun hook
// @tags backend backend-m17 backend-gun GUN-01 GUN-08 ITM-04 DEF-13
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-01, GUN-08 and DEF-13's acceptance criteria (docs/grapple-gun.md). The game's config as loaded: the gun hooks
// are magazines of agh_gun and of no muzzle of the game's Throw, and the thrown hooks are no magazine of the gun.
// p1, armed with the short gun hook, pulls the trigger with the engine's own fire (forceWeaponFire), as DEF-13's
// experiments did: every frame from the trigger to 1.5 s after, p1's gesture is read, and none is a throw
// (gesturethrow*); the hook leaves (FiredMan) in the frame of the trigger or the next. The same for the long gun hook.
// Then p1 carries one gun hook loaded and one in the backpack and no throwable: the game's throwable is none of them,
// and magazinesAmmoFull counts no gun hook loaded anywhere but in the gun.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;

["the game's config: the gun hooks belong to the gun alone, and the thrown hooks not to the gun", {
    private _c = ["p1", {
        private _throw = [];
        { _throw append getArray (configFile >> "CfgWeapons" >> "Throw" >> _x >> "magazines") } forEach getArray (configFile >> "CfgWeapons" >> "Throw" >> "muzzles");
        [(compatibleMagazines "agh_gun") apply { toLowerANSI _x }, _throw apply { toLowerANSI _x }]
    }] call skd_fnc_on;
    ["the gun's magazines", _c select 0] call skd_fnc_evidence;
    [_c select 0, "==", ["agh_gunhook_short", "agh_gunhook_long"], "the gun takes the short and the long gun hook and nothing else"] call skd_fnc_expect;
    [(_c select 1) select { _x in ["agh_gunhook_short", "agh_gunhook_long"] }, "==", [], "no muzzle of the throw takes a gun hook"] call skd_fnc_expect;
    [(_c select 1) select { _x in ["agh_hook_short", "agh_hook_long"] }, "==", ["agh_hook_short", "agh_hook_long"], "the throw takes the thrown hooks"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    private _mag = _x;
    [format ["p1 fires the %1: no throw is played and the hook leaves in the frame of the trigger or the next", _mag], {
        ["p1", _scene, 8] call (bk_gun get "stand");
        private _armed = ["p1", { _this call (call skd_lib_backend_gun get "arm") }, [_p1, _mag], 30] call skd_fnc_on;
        [_armed, "==", true, format ["the gun holds the %1", _mag]] call skd_fnc_expect;
        private _r = ["p1", {
            params ["_u"];
            // The load plays the pistol's reload gesture, during which the gun does not fire: up to 5 s for it to end
            // and the gun to come down near level.
            private _t0 = diag_tickTime;
            waitUntil { ((toLowerANSI gestureState _u) find "reload" < 0 && { abs ((_u weaponDirection "agh_gun") select 2) < 0.3 }) || { diag_tickTime - _t0 > 5 } };
            bk_gun01 = createHashMapFromArray [["fired", -1], ["gestures", []]];
            private _fh = _u addEventHandler ["FiredMan", { if ((_this select 1) == "agh_gun" && { (bk_gun01 get "fired") < 0 }) then { bk_gun01 set ["fired", diag_frameNo] } }];
            private _ef = addMissionEventHandler ["EachFrame", { (bk_gun01 get "gestures") pushBackUnique toLowerANSI gestureState player }];
            // The trigger, again a second later while nothing has left, up to three times: the frame of the pull the
            // hook left on is the one measured.
            private _trigger = -1;
            private _n = 0;
            waitUntil {
                _n = _n + 1;
                _trigger = diag_frameNo;
                _u forceWeaponFire ["agh_gun", "agh_single"];
                _t0 = diag_tickTime;
                waitUntil { (bk_gun01 get "fired") >= 0 || { diag_tickTime - _t0 > 1 } };
                (bk_gun01 get "fired") >= 0 || { _n >= 3 }
            };
            _t0 = diag_tickTime;
            waitUntil { diag_tickTime - _t0 > 1.5 };
            _u removeEventHandler ["FiredMan", _fh];
            removeMissionEventHandler ["EachFrame", _ef];
            [_trigger, bk_gun01 get "fired", bk_gun01 get "gestures", gestureState _u, _u ammo "agh_gun", _n]
        }, [_p1], 30] call skd_fnc_on;
        ["the trigger's frame, the shot's frame, the gestures played, the gesture after, rounds left, pulls", _r] call skd_fnc_evidence;
        _r params ["_trigger", "_fired", "_gestures"];
        [_fired, ">=", 0, "the hook leaves"] call skd_fnc_expect;
        [_fired - _trigger, "<=", 1, "the hook leaves in the frame of the trigger or the next"] call skd_fnc_expect;
        [_gestures select { (_x find "gesturethrow") == 0 }, "==", [], "no throw is played"] call skd_fnc_expect;
        ["server", "agh_decided", 10] call skd_fnc_waitEvent;
    }] call skd_fnc_step;
} forEach ["agh_gunhook_short", "agh_gunhook_long"];

["with one gun hook in the gun and one in the backpack, the throwables show none", {
    private _r = ["p1", {
        params ["_u"];
        [_u, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm");
        { _u removeMagazines _x } forEach ["HandGrenade", "MiniGrenade", "SmokeShell", "SmokeShellGreen", "Chemlight_green"];
        _u addMagazine "agh_gunhook_short";
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 0.5 };
        [_u ammo "agh_gun", currentThrowable _u, magazinesAmmoFull _u select { (toLowerANSI (_x select 0)) in ["agh_gunhook_short", "agh_gunhook_long"] }]
    }, [_p1], 30] call skd_fnc_on;
    ["rounds in the gun, the game's throwable, the gun hooks magazinesAmmoFull lists", _r] call skd_fnc_evidence;
    [_r select 0, "==", 1, "the gun is loaded"] call skd_fnc_expect;
    [(_r select 1) param [0, ""], "!=", "agh_gunhook_short", "the game's throwable is no gun hook"] call skd_fnc_expect;
    [count (_r select 2), "==", 2, "two gun hooks are listed"] call skd_fnc_expect;
    [(_r select 2) select { (_x select 2) && { (toLowerANSI (_x select 4)) isNotEqualTo "agh_gun" } }, "==", [], "no gun hook is loaded anywhere but in the gun"] call skd_fnc_expect;
}] call skd_fnc_step;
