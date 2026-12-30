// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's helpers for the grapple gun and the 40mm launchers (docs/testing.md, "The backend's checks"). Compiled on every
// machine as skd_lib_backend_gun; `call skd_lib_backend_gun` defines bk_gun on the machine that calls it and
// returns it, a HashMap of code. The helpers marked "body" call skd_fnc_* functions and run only in a check's
// body; every other helper runs on any machine, inside code sent there.

bk_gun = createHashMapFromArray [
    // --- on any machine -----------------------------------------------------------------------------

    // [unit, magazine, weapon, muzzle] call load, where the unit is local: loads the first hook of that version in the
    // unit's inventory into the grapple gun, or the weapon's muzzle given, with the game's own loadMagazine action, the one
    // the inventory's drag onto the weapon runs (ITM-04). Returns whether there was one to load.
    ["load", {
        params ["_u", "_mag", ["_weapon", "agh_gun"], ["_muzzle", "agh_gun"]];
        private _name = getText (configFile >> "CfgMagazines" >> _mag >> "displayName");
        private _d = (magazinesDetail _u) select { (_x find _name) == 0 };
        if (_d isEqualTo []) exitWith { false };
        private _ids = ((_d select 0) select [((_d select 0) find "id/cr:") + 6]) splitString "/]";
        _u action ["loadMagazine", _u, _u, parseNumber (_ids select 1), parseNumber (_ids select 0), _weapon, _muzzle];
        true
    }],

    // [unit, magazine] call arm, scheduled where the unit is local: the grapple gun in the handgun slot and in hand,
    // a backpack, and the hook given loaded into the gun from the inventory as the player loads it (ITM-04). The
    // game drops an action given while a weapon switch plays, so it is given once the gun is in hand, and again
    // each 2 s while the gun stays empty, up to three times. Returns whether the gun holds the hook.
    ["arm", {
        params ["_u", ["_mag", "agh_gunhook_long"]];
        if (handgunWeapon _u isNotEqualTo "") then { _u removeWeapon handgunWeapon _u };
        { _u removeMagazines _x } forEach ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"];
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        _u addWeapon "agh_gun";
        _u selectWeapon "agh_gun";
        _u addMagazine _mag;
        private _t = diag_tickTime;
        waitUntil { (currentWeapon _u isEqualTo "agh_gun" && { (toLowerANSI animationState _u) find "wpst" >= 0 }) || { diag_tickTime - _t > 5 } };
        private _n = 0;
        waitUntil {
            _n = _n + 1;
            [_u, _mag] call (call skd_lib_backend_gun get "load");
            _t = diag_tickTime;
            waitUntil { (_u ammo "agh_gun") > 0 || { diag_tickTime - _t > 2 } };
            (_u ammo "agh_gun") > 0 || { _n >= 3 }
        };
        (_u ammo "agh_gun") > 0
    }],

    // [unit, weapon, muzzle] call armLauncher, scheduled where the unit is local: the rifle with a 40mm launcher in hand,
    // its launcher chosen, and one 40mm grapple round loaded into it from the inventory (GL-01). Returns whether it is loaded.
    ["armLauncher", {
        params ["_u", "_weapon", "_muzzle"];
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        _u removeMagazines "agh_40mm";
        if (primaryWeapon _u isNotEqualTo _weapon) then { _u addWeapon _weapon };
        _u selectWeapon _muzzle;
        private _t = diag_tickTime;
        waitUntil { currentMuzzle _u isEqualTo _muzzle && { (toLowerANSI animationState _u) find "wrfl" >= 0 } || { diag_tickTime - _t > 5 } };
        if ((_u ammo _muzzle) > 0) exitWith { true };
        _u addMagazine "agh_40mm";
        private _n = 0;
        waitUntil {
            _n = _n + 1;
            [_u, "agh_40mm", _weapon, _muzzle] call (call skd_lib_backend_gun get "load");
            _t = diag_tickTime;
            waitUntil { (_u ammo _muzzle) > 0 || { diag_tickTime - _t > 5 } };
            (_u ammo _muzzle) > 0 || { _n >= 3 }
        };
        (_u ammo _muzzle) > 0
    }],

    // [unit, launcher, magazine] call snap, scheduled where the unit is local: the launcher, [weapon, muzzle, fire mode], in
    // hand and empty, the magazine loaded as the player loads it, and the trigger pulled in every frame from the load on, so
    // the shot leaves as soon as the game allows one, whatever the load's gesture still does. Returns the pairs of a HashMap,
    // read in the shot's own event: fired, thrown (whether the game lists the loaded round among the throwables), loadS (from the load until the round is
    // in), shotS and frames (from there until the shot), gestures (each the unit played from the load on), view, barrel
    // and shot (where the player looks, the launcher points and the round goes), speed.
    ["snap", {
        params ["_u", "_launcher", ["_mag", "agh_40mm"]];
        _launcher params ["_weapon", "_muzzle", "_mode"];
        if (backpack _u isEqualTo "") then { _u addBackpack "B_AssaultPack_rgr" };
        if (primaryWeapon _u isNotEqualTo _weapon) then { _u addWeapon _weapon };
        { _u removePrimaryWeaponItem _x } forEach (primaryWeaponMagazine _u select { _x isEqualTo _mag });
        _u removeMagazines _mag;
        _u selectWeapon _muzzle;
        private _t = diag_tickTime;
        waitUntil { (currentMuzzle _u isEqualTo _muzzle && { (toLowerANSI animationState _u) find "wrfl" >= 0 } && { gestureState _u find "eload" < 0 }) || { diag_tickTime - _t > 6 } };
        _u addMagazine _mag;
        bk_snap = createHashMapFromArray [["fired", false], ["thrown", false], ["loadS", -1], ["shotS", -1], ["frames", 0], ["gestures", []], ["muzzle", _muzzle]];
        private _eh = _u addEventHandler ["FiredMan", {
            params ["_u", "", "_m", "", "", "", "_p"];
            if (_m != (bk_snap get "muzzle") || { bk_snap get "fired" }) exitWith {};
            bk_snap set ["fired", true];
            bk_snap set ["view", vectorNormalized ((AGLToASL (positionCameraToWorld [0, 0, 1])) vectorDiff (AGLToASL (positionCameraToWorld [0, 0, 0])))];
            bk_snap set ["barrel", _u weaponDirection _m];
            bk_snap set ["shot", vectorNormalized velocity _p];
            bk_snap set ["speed", vectorMagnitude velocity _p];
        }];
        private _from = diag_tickTime;
        [_u, _mag, _weapon, _muzzle] call (call skd_lib_backend_gun get "load");
        private _in = -1;
        waitUntil {
            private _g = toLowerANSI gestureState _u;
            (bk_snap get "gestures") pushBackUnique _g;
            if (_in < 0 && { (_u ammo _muzzle) > 0 }) then {
                _in = diag_tickTime;
                bk_snap set ["loadS", _in - _from];
                bk_snap set ["thrown", ((throwables _u) findIf { (_x select 0) == _mag }) >= 0];
            };
            if (_in >= 0) then { bk_snap set ["frames", (bk_snap get "frames") + 1] };
            _u forceWeaponFire [_muzzle, _mode];
            (bk_snap get "fired") || { diag_tickTime - _from > 12 }
        };
        if (_in >= 0) then { bk_snap set ["shotS", diag_tickTime - _in] };
        _u removeEventHandler ["FiredMan", _eh];
        bk_snap apply { [_x, _y] }
    }],

    // [unit, targetASL, launcher] call fire, scheduled where the unit is local: pulls the gun's trigger with the engine's own
    // fire (forceWeaponFire), up to four tries a second apart while nothing leaves. A script cannot aim, so a frame
    // after the hook leaves the muzzle it is turned, where it is, onto the low arc to the target at the speed it left with; with targetASL []
    // it flies as fired, and with a number in its place it flies at that elevation, degrees, the way it was fired. With
    // launcher, [weapon, muzzle, fire mode], that one fires its 40mm round in place of the gun. A fired hook can read no velocity in the frames after the shot; its speed is then its travel since
    // the shot over the time, as agh_fnc_looseFrame takes it, so a turned hook is never stopped by a reading of 0. Returns the pairs of a HashMap: fired, tries, origin (as the mod recorded it), speed (a
    // frame after the shot), looseAtShot (whether this machine drew a loose rope at the hook in flight), goneS
    // (seconds from the shot until the hook is gone), last (its last position), ammo (rounds left in the gun), hit (its
// first HitPart: where, what, its model, or []).
    ["fire", {
        params ["_u", ["_target", []], ["_launcher", ["agh_gun", "agh_gun", "agh_single"]]];
        _launcher params ["_weapon", "_muzzle", "_mode"];
        bk_gunState = createHashMapFromArray [["muzzle", _muzzle], ["proj", objNull], ["aim", _target], ["speed", 0], ["loose", false]];
        private _eh = _u addEventHandler ["FiredMan", {
            params ["_u", "", "_m", "", "_ammo", "", "_p"];
            if (_m != (bk_gunState get "muzzle")) exitWith {};
            bk_gunState set ["proj", _p];
            _p addEventHandler ["HitPart", {
                if ((bk_gunState getOrDefault ["hit", []]) isEqualTo []) then {
                    bk_gunState set ["hit", [_this select 3, str (_this select 1), (getModelInfo (_this select 1)) select 0]];
                };
            }];
            [{
                params ["_p", "_from"];
                isNull _p || { vectorMagnitude velocity _p > 0.5 } || { (getPosASL _p) distance _from > 0.1 }
            }, {
                params ["_p", "_from", "_at"];
                if (isNull _p) exitWith {};
                private _speed = vectorMagnitude velocity _p;
                if (_speed < 0.5) then { _speed = ((getPosASL _p) distance _from) / ((time - _at) max 0.001) };
                bk_gunState set ["speed", _speed];
                bk_gunState set ["loose", !isNull (_p getVariable ["agh_looseRope", objNull])];
                private _target = bk_gunState get "aim";
                private _rec = _p getVariable ["agh_throw", []];
                // Turned where it is: put back to where it left, it would sweep through its own loose rope. It is
                // aimed on the low arc that reaches the target at the speed it left with, as the hook falls on its
                // way (GUN-06); a target that speed cannot reach is aimed at straight.
                if (_target isEqualType 0) exitWith {
                    private _v = vectorNormalized [(velocity _p) select 0, (velocity _p) select 1, 0];
                    if (_v isEqualTo [0, 0, 0]) then { _v = [0, -1, 0] };
                    _p setVelocity [(_v select 0) * _speed * cos _target, (_v select 1) * _speed * cos _target, _speed * sin _target];
                };
                if (_target isNotEqualTo [] && { _rec isNotEqualTo [] }) then {
                    private _d = _target vectorDiff (getPosASL _p);
                    private _dx = vectorMagnitude [_d select 0, _d select 1, 0];
                    private _y = _d select 2;
                    private _g = 9.81;
                    private _disc = _speed ^ 4 - _g * (_g * _dx * _dx + 2 * _y * _speed * _speed);
                    private _dir = vectorNormalized _d;
                    if (_dx > 0.1 && { _disc >= 0 }) then {
                        private _ang = atan ((_speed * _speed - sqrt _disc) / (_g * _dx));
                        private _h = vectorNormalized [_d select 0, _d select 1, 0];
                        _dir = [(_h select 0) * cos _ang, (_h select 1) * cos _ang, sin _ang];
                    };
                    _p setVelocity (_dir vectorMultiply _speed);
                };
            }, [_p, getPosASL _p, time], 1] call CBA_fnc_waitUntilAndExecute;
        }];
        _u selectWeapon _muzzle;
        // The engine fires the way the gun points, which the load's gesture raises for a while: up to 5 s for it to
        // come down near level.
        private _t0 = diag_tickTime;
        waitUntil { abs ((_u weaponDirection _weapon) select 2) < 0.3 || { diag_tickTime - _t0 > 5 } };
        private _n = 0;
        waitUntil {
            _n = _n + 1;
            _u forceWeaponFire [_muzzle, _mode];
            private _t = diag_tickTime;
            waitUntil { !isNull (bk_gunState get "proj") || { diag_tickTime - _t > 1 } };
            !isNull (bk_gunState get "proj") || { _n >= 4 }
        };
        _u removeEventHandler ["FiredMan", _eh];
        private _out = createHashMapFromArray [["fired", false], ["tries", _n], ["origin", []], ["speed", 0], ["looseAtShot", false], ["goneS", -1], ["last", []], ["top", 0], ["ammo", _u ammo _muzzle]];
        private _p = bk_gunState get "proj";
        if (isNull _p) exitWith { _out apply { [_x, _y] } };
        private _origin = (_p getVariable ["agh_throw", []]) param [2, []];
        private _t0 = diag_tickTime;
        private _last = getPosASL _p;
        private _top = _last select 2;
        waitUntil { if (!isNull _p) then { _last = getPosASL _p; _top = _top max (_last select 2) }; isNull _p || { diag_tickTime - _t0 > 10 } };
        _out set ["fired", true];
        _out set ["origin", _origin];
        _out set ["speed", bk_gunState get "speed"];
        _out set ["looseAtShot", bk_gunState get "loose"];
        _out set ["goneS", diag_tickTime - _t0];
        _out set ["last", _last];
        _out set ["top", _top];
        _out set ["ammo", _u ammo _muzzle];
        _out set ["hit", bk_gunState getOrDefault ["hit", []]];
        _out apply { [_x, _y] }
    }],

    // --- in the body ---------------------------------------------------------------------------------

    // [machine, targetASL] call shoot (body): the machine's player fires the gun at the target and the server
    // decides it within 8 s; returns [the shot's HashMap, the agh_decided arguments, the anchors new on the
    // server, the agh_soundPlayed arguments new on the server, the holders new on the server]. Needs
    // agh_decided and agh_soundPlayed recorded on the server.
    ["shoot", {
        params ["_m", "_target"];
        private _u = [_m] call skd_fnc_player;
        private _a0 = allMissionObjects "agh_anchor";
        private _h0 = allMissionObjects "agh_hook_holder";
        private _d0 = count (["server", "agh_decided"] call skd_fnc_events);
        private _s0 = count (["server", "agh_soundPlayed"] call skd_fnc_events);
        private _t = [_m, { _this call (call skd_lib_backend_gun get "fire") }, [_u, _target], 30] call skd_fnc_on;
        _t = createHashMapFromArray _t;
        [_t get "fired", "==", true, format ["%1 fires the grapple gun", _m]] call skd_fnc_expect;
        private _dec = ["server", "agh_decided", 8, _d0] call skd_fnc_waitEvent;
        private _snd = ((["server", "agh_soundPlayed"] call skd_fnc_events) select [_s0]) apply { _x get "args" };
        [_t, _dec, (allMissionObjects "agh_anchor") - _a0, _snd, (allMissionObjects "agh_hook_holder") - _h0]
    }],

    // [machine, scene, back] call stand (body): the machine's player stands back m south of the stack's south
    // face, below lip A, facing it, at rest, and the server has them there. Returns where they stand.
    ["stand", {
        params ["_m", "_scene", ["_back", 8]];
        private _u = [_m] call skd_fnc_player;
        private _b = _scene get "belowA";
        private _pos = [_b select 0, (_b select 1) - _back, getTerrainHeightASL [_b select 0, (_b select 1) - _back]];
        [_m, _pos, 0] call skd_fnc_place;
        [_m, { isTouchingGround (_this select 0) && { vectorMagnitude velocity (_this select 0) < 0.1 } }, format ["%1 stands still", _m], 10, [_u]] call skd_fnc_waitUntil;
        ["server", { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 1 }, format ["the server has %1 where %1 stands", _m], 10, [_u, _pos]] call skd_fnc_waitUntil;
        [_m, { getPosASL (_this select 0) }, [_u]] call skd_fnc_on
    }],

    // [scene] call faceTarget (body): a point on the stack's south face 0.3 m below lip A, where a hook that
    // touches catches on the lip above (ROPE-03).
    ["faceTarget", {
        params ["_scene"];
        private _b = _scene get "belowA";
        [_b select 0, 1040 - 1.24 + 0.05, (_scene get "topZ") - 0.3]
    }],

    // [machine, scene, back] call catch (body): the machine's player, armed with the long hook, stands back m below
    // lip A and fires at the face; the hook catches and the rope hangs free, the shooter tied to nothing (GUN-02).
    // Returns [the anchor, where the player stood, the shot's HashMap].
    ["catch", {
        params ["_m", "_scene", ["_back", 8]];
        private _u = [_m] call skd_fnc_player;
        private _stood = [_m, _scene, _back] call (bk_gun get "stand");
        [_m, { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "arm") }, [_u], 20] call skd_fnc_on;
        [_m, { currentWeapon (_this select 0) isEqualTo "agh_gun" && { ((_this select 0) ammo "agh_gun") == 1 } }, format ["%1 holds the loaded gun", _m], 10, [_u]] call skd_fnc_waitUntil;
        ([_m, [_scene] call (bk_gun get "faceTarget")] call (bk_gun get "shoot")) params ["_t", "_dec", "_anchors"];
        ["the shot at the face, and where it was aimed", [_t, [_scene] call (bk_gun get "faceTarget")]] call skd_fnc_evidence;
        [_dec select [2, 2], "==", ["catch", ""], "the grapple gun's hook catches"] call skd_fnc_expect;
        [count _anchors, "==", 1, "one rope is up"] call skd_fnc_expect;
        private _a = _anchors param [0, objNull];
        [["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, [_a]] call skd_fnc_on, "==", true, "the rope hangs free, held by nobody (GUN-02)"] call skd_fnc_expect;
        [[_m, { (_this select 0) getVariable ["agh_climbState", "OFF"] }, [_u]] call skd_fnc_on, "==", "OFF", format ["%1 is tied to nothing (GUN-02)", _m]] call skd_fnc_expect;
        [_a, _stood, _t]
    }],

    // [machines] call cleanup (body): registers what puts the gun back as the session started: on each machine
    // with a player, or those given, the player carries no grapple gun and no hook.
    ["cleanup", {
        params [["_machines", call (call skd_lib_backend_rope get "players")]];
        {
            [{
                if (!isNull player) then {
                    if (handgunWeapon player isEqualTo "agh_gun") then { player removeWeapon "agh_gun" };
                    { player removeMagazines _x } forEach ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"];
                    if (alive player && { stance player isNotEqualTo "STAND" }) then { player switchMove "AmovPercMstpSrasWrflDnon" };
                };
            }, [], _x] call skd_fnc_cleanup;
        } forEach _machines;
    }]
];
bk_gun
