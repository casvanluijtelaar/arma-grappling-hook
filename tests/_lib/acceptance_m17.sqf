// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M17, compiled on every machine as skd_lib_acceptance_m17.
// `call skd_lib_acceptance_m17` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/grapple-gun.md, docs/thrown-hook.md, "The loose rope",
// docs/climbing.md, "Ground under the feet", docs/milestones/m17.md and the stories
// (tests/acceptance/docs/m17-suite.md says how the suite fires the gun, walks and reads the
// loose rope).
//
// The scenes. "wall": one VR block at [100, 130], 9 m high, its south face the plane y = 124.75
// (M00's face one block high), p1 on the ground south of it. "roofs": M00's face, 18 m high, and
// a VR block at [100, 108.5], 9 m high, whose north face, y = 113.75, looks at it across an
// 11 m gap; p1 stands on its roof. The rope's top a holder swings about and is held to is 0.71 m
// out from the lip (docs/climbing.md, "The swing"). Keys marked (body) run in a check's body;
// (p1) on p1's machine; (server) on the server; (any) on any machine.

private _m = createHashMap;

_m set ["FY", 124.75];
_m set ["OUT", 0.71];
_m set ["HIP", 1.0];

// (body) The scene "wall": the block, made with M02's "make". Returns [top ASL, face y, ground].
_m set ["wall", {
    private _g = getTerrainHeightASL [100, 118];
    ["Land_VR_Block_04_F", [100, 130, _g]] call ((call skd_lib_acceptance_m02) get "make");
    [_g + 9, 124.75, _g]
}];

// (body) The scene "roofs": M00's face and the lower roof. Returns [top of the face ASL, top of
// the lower roof ASL, ground ASL].
_m set ["roofs", {
    private _g = getTerrainHeightASL [100, 118];
    ["Land_VR_Block_04_F", [100, 130, _g]] call ((call skd_lib_acceptance_m02) get "make");
    ["Land_VR_Block_04_F", [100, 130, _g + 9]] call ((call skd_lib_acceptance_m02) get "make");
    ["Land_VR_Block_04_F", [100, 108.5, _g]] call ((call skd_lib_acceptance_m02) get "make");
    [_g + 18, _g + 9, _g]
}];

// (p1) p1's kit for the gun: every weapon and magazine goes, then with _rifle the MX and a
// magazine in it and a spare, then the gun, empty, and the hooks _mags in the inventory. The gun is in hand.
// Returns [handgun, primary, magazines].
_m set ["kit", {
    params [["_mags", []], ["_rifle", false]];
    removeAllWeapons player;
    { player removeMagazine _x } forEach (magazines player);
    if (_rifle) then { player addMagazine "30Rnd_65x39_caseless_mag"; player addWeapon "arifle_MX_F"; player addMagazine "30Rnd_65x39_caseless_mag" };
    player addWeapon "agh_gun";
    { player addMagazine _x } forEach _mags;
    player selectWeapon "agh_gun";
    [handgunWeapon player, primaryWeapon player, magazines player]
}];

// (body) p1 loads the gun as the game's reload key does with it in hand: the engine's own
// `reload` (spec/07-tech-stack.md, section 6.5: "the game's own reload key reloads the gun as any
// handgun, with the gun hook the game picks"; the game's reload a check gives with `reload`).
// Every other weapon in a kit of "kit" is full, so `reload` reloads the gun alone. Asked again
// each second as a player presses the key again while the game passes over it, at most five
// times, until the gun holds a hook. With _expect false the check expects nothing and only tries.
// Returns the hook it holds.
_m set ["load", {
    // Called bare (call X) it sees its caller's _this, so only a boolean first is taken as _expect.
    private _expect = !(_this isEqualType [] && { _this isNotEqualTo [] } && { (_this select 0) isEqualTo false });
    private _ok = false;
    for "_i" from 1 to 5 do {
        if (!_ok) then {
            ["p1", { if ((currentWeapon player) isNotEqualTo "agh_gun") then { player selectWeapon "agh_gun" }; reload player; true }] call skd_fnc_on;
            _ok = ["p1", { (player ammo "agh_gun") == 1 }, "the gun holds a hook", 1.5] call skd_fnc_tryWaitUntil;
        };
    };
    if (_expect) then { [_ok, "==", true, "p1 loads the gun with the game's reload"] call skd_fnc_expect };
    ["p1", { ((toLower gestureState player) find "reload") < 0 }, "the reload has played out", 5] call skd_fnc_waitUntil;
    ["p1", { handgunMagazine player }] call skd_fnc_on
}];

// (body) p1 loads the gun by the mod's reload by script, agh_fnc_gunReload [unit]
// (spec/07-tech-stack.md, section 6.5; docs/grapple-gun.md, "Loading"), asked again each second
// while the game passes over it, at most five times, until the gun holds a hook. With _expect
// false the check expects nothing and only tries. Returns the hook it holds.
_m set ["scriptLoad", {
    // Called bare (call X) it sees its caller's _this, so only a boolean first is taken as _expect.
    private _expect = !(_this isEqualType [] && { _this isNotEqualTo [] } && { (_this select 0) isEqualTo false });
    private _ok = false;
    for "_i" from 1 to 5 do {
        if (!_ok) then {
            ["p1", { if ((currentWeapon player) isNotEqualTo "agh_gun") then { player selectWeapon "agh_gun" }; [player] call agh_fnc_gunReload; true }] call skd_fnc_on;
            _ok = ["p1", { (player ammo "agh_gun") == 1 }, "the gun holds a hook", 1.5] call skd_fnc_tryWaitUntil;
        };
    };
    if (_expect) then { [_ok, "==", true, "p1 loads the gun with agh_fnc_gunReload"] call skd_fnc_expect };
    ["p1", { ((toLower gestureState player) find "reload") < 0 }, "the reload has played out", 5] call skd_fnc_waitUntil;
    ["p1", { handgunMagazine player }] call skd_fnc_on
}];

// (body) p1 drags the magazine _mag from its inventory onto the gun, as the inventory's drag
// does: the game's LoadMagazine action (tests/acceptance/docs/m17-suite.md, "Loading"), asked
// again each second while the game passes over it, at most five times, until the gun holds it.
// Returns the gun's magazine after.
_m set ["drag", {
    params ["_mag", ["_expect", true]];
    private _ok = false;
    for "_i" from 1 to 5 do {
        if (!_ok) then {
            ["p1", {
                params ["_mag"];
                // The magazine carried, not the one in the gun.
                private _s = (magazinesAmmoFull player) select { (_x select 0) isEqualTo _mag && { !((_x select 4) isEqualTo "agh_gun") } };
                if (_s isNotEqualTo []) then { _s = _s select 0; player action ["LoadMagazine", player, player, _s select 6, _s select 5, "agh_gun", "agh_gun"] };
                true
            }, [_mag]] call skd_fnc_on;
            _ok = ["p1", { ("reload" in toLower gestureState player) || { (handgunMagazine player) isEqualTo [_this select 0] } }, "the load starts", 1, [_mag]] call skd_fnc_tryWaitUntil;
            if (_ok) then { _ok = ["p1", { (handgunMagazine player) isEqualTo [_this select 0] && { (player ammo "agh_gun") == 1 } }, format ["the gun holds %1", _mag], 5, [_mag]] call skd_fnc_tryWaitUntil };
        };
    };
    ["p1", { ((toLower gestureState player) find "reload") < 0 }, "the reload has played out", 5] call skd_fnc_waitUntil;
    ["p1", { handgunMagazine player }] call skd_fnc_on
}];

// (body) p1 drops the gun to the ground, as the inventory's drag to the ground does: the game's
// DropWeapon into a ground holder at its feet, asked again each second while the game passes over
// it, at most five times, until p1 has no handgun.
_m set ["dropGun", {
    private _ok = false;
    for "_i" from 1 to 5 do {
        if (!_ok) then {
            ["p1", {
                private _h = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
                player action ["DropWeapon", _h, "agh_gun"];
                true
            }] call skd_fnc_on;
            _ok = ["p1", { (handgunWeapon player) isEqualTo "" }, "p1 drops the gun", 1.5] call skd_fnc_tryWaitUntil;
        };
    };
    [_ok, "==", true, "p1 drops the gun"] call skd_fnc_expect;
}];

// (body) p1, on a rope, climbs down as the climb-down key does (agh_fnc_setClimbInput "down")
// until it stands on something tied (ON_FOOT), lets go of the rope, or its feet pass _z ASL; the
// input is set to none in the frame that happens. Each frame goes into acc_m17_down [tick, climb
// state, feet]. Returns [climb state, feet, the climb states seen].
_m set ["downTo", {
    params ["_z", ["_ceiling", 30]];
    ["p1", {
        params ["_z"];
        acc_m17_down = [];
        acc_m17_downZ = _z;
        [player, "down"] call agh_fnc_setClimbInput;
        if (!isNil "acc_m17_downEh") then { removeMissionEventHandler ["EachFrame", acc_m17_downEh] };
        acc_m17_downEh = addMissionEventHandler ["EachFrame", {
            private _s = player getVariable ["agh_climbState", "OFF"];
            acc_m17_down pushBack [diag_tickTime, _s, getPosASL player];
            if (_s in ["ON_FOOT", "OFF", "AT_END"] || { ((getPosASL player) select 2) <= acc_m17_downZ }) then {
                if !(_s in ["ON_FOOT", "OFF"]) then { [player, "none"] call agh_fnc_setClimbInput };
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                acc_m17_downEh = nil;
            };
        }];
        true
    }, [_z]] call skd_fnc_on;
    ["p1", { isNil "acc_m17_downEh" }, format ["p1 climbs down to stand or to feet at %1 m", _z], _ceiling] call skd_fnc_waitUntil;
    ["p1", { private _s = acc_m17_down apply { _x select 1 }; [player getVariable ["agh_climbState", "OFF"], getPosASL player, _s arrayIntersect _s] }] call skd_fnc_on
}];

// (body) The ledge of US-079: M00's 18 m face, five 1 m cubes side by side against it under the
// rope, x 98 to 102, their tops 8 m above the ground with room above; the long rope placed from
// the top, p1 with the gun in hand on it from the top, climbing down until it stands on the ledge.
// Returns [top ASL, ground ASL, anchor, what "downTo" returned].
_m set ["ledge", {
    private _m17 = call skd_lib_acceptance_m17;
    private _m0 = call skd_lib_acceptance_m00;
    [] call (_m17 get "begin");
    private _top = call (_m0 get "scene");
    private _g = _top - 18;
    { ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _g + 7]] call ((call skd_lib_acceptance_m02) get "make") } forEach [98, 99, 100, 101, 102];
    private _a = [_top] call (_m0 get "putUp");
    ["p1", { player selectWeapon "agh_gun"; (currentWeapon player) isEqualTo "agh_gun" }, "p1 has the gun in hand", 10] call skd_fnc_waitUntil;
    [_top] call (_m0 get "getOnTop");
    private _r = [_g + 6] call (_m17 get "downTo");
    ["climbed down onto the ledge: [climb state, feet, climb states seen]", _r] call skd_fnc_evidence;
    [_r select 0, "==", "ON_FOOT", "p1 stands up on the ledge, still tied"] call skd_fnc_expect;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    [_top, _g, _a, _r]
}];

// (p1) Arms the next hook p1 fires or throws: a one-shot Fired handler for agh_ammo_hook keeps,
// in acc_m17_shot, "fire" [tick, the hook's position ASL as it leaves, its velocity, magazine,
// weapon, p1's feet ASL], "rows" each frame of its flight [tick, hook ASL, velocity, the loose
// rope's points this machine has on the hook (agh_looseRope), the bare hook it draws: [model,
// position ASL, vectorDir, vectorUp] of the nearest simple object of hook_bare_fly within 6 m,
// whether the projectile is hidden], and "contact" its first touch [tick, kind, position ASL,
// normal, object, velocity] by its own HitPart, Deflected or Deleted event.
// With _target, a hook fired from the gun is aimed at it in the first frame after the shot,
// the low arc through the target at the hook's own speed: the mod sets a gun's hook out along
// the player's view in the frame of the shot (docs/grapple-gun.md, "Firing"), which a check
// cannot turn, so it stands in for the mouse (tests/acceptance/docs/m17-suite.md, "Aiming").
_m set ["arm", {
    params [["_target", []]];
    acc_m17_target = _target;
    acc_m17_shot = createHashMap;
    if (!isNil "acc_m17_firedEh") then { player removeEventHandler ["Fired", acc_m17_firedEh] };
    acc_m17_firedEh = player addEventHandler ["Fired", {
        params ["", "_weapon", "", "", "_ammo", "_mag", "_proj"];
        if !(_ammo isEqualTo "agh_ammo_hook") exitWith {};
        player removeEventHandler ["Fired", _thisEventHandler];
        acc_m17_firedEh = nil;
        acc_m17_shot set ["fire", [diag_tickTime, getPosASL _proj, velocity _proj, _mag, _weapon, getPosASL player]];
        acc_m17_shot set ["proj", _proj];
        acc_m17_shot set ["rows", []];
        acc_m17_shot set ["aimed", acc_m17_target isEqualTo [] || { _weapon isNotEqualTo "agh_gun" }];
        _proj addEventHandler ["HitPart", {
            params ["", "_hit", "", "_pos", "_vel", "_normal"];
            if (isNil { acc_m17_shot get "contact" }) then { acc_m17_shot set ["contact", [diag_tickTime, "hit", _pos, _normal, _hit, _vel]] };
        }];
        _proj addEventHandler ["Deflected", {
            params ["_p", "_pos", "_vel", "_hit"];
            if (isNil { acc_m17_shot get "contact" }) then { acc_m17_shot set ["contact", [diag_tickTime, "deflected", _pos, surfaceNormal _pos, _hit, _vel]] };
        }];
        _proj addEventHandler ["Deleted", {
            params ["_p"];
            if (isNil { acc_m17_shot get "contact" }) then { acc_m17_shot set ["contact", [diag_tickTime, "deleted", getPosASL _p, [0, 0, 1], objNull, velocity _p]] };
        }];
        if (!isNil "acc_m17_trackEh") then { removeMissionEventHandler ["EachFrame", acc_m17_trackEh] };
        acc_m17_trackEh = addMissionEventHandler ["EachFrame", {
            private _p = acc_m17_shot getOrDefault ["proj", objNull];
            private _rows = acc_m17_shot get "rows";
            if (isNull _p || { count _rows > 900 }) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m17_trackEh = nil };
            if !(acc_m17_shot get "aimed") then {
                acc_m17_shot set ["aimed", true];
                private _g = 9.81;
                private _p0 = getPosASL _p;
                private _v = (vectorMagnitude velocity _p) max 1;
                private _d = acc_m17_target vectorDiff _p0;
                private _dx = sqrt (((_d select 0) ^ 2) + ((_d select 1) ^ 2));
                private _dz = _d select 2;
                private _disc = (_v ^ 4) - _g * (_g * (_dx ^ 2) + 2 * _dz * (_v ^ 2));
                private _th = if (_disc < 0) then { _dz atan2 (_dx max 0.01) } else { atan (((_v ^ 2) - sqrt _disc) / (_g * (_dx max 0.01))) };
                private _az = (_d select 0) atan2 (_d select 1);
                _p setVelocity [_v * (cos _th) * (sin _az), _v * (cos _th) * (cos _az), _v * (sin _th)];
                acc_m17_shot set ["aim", [_p0, velocity _p]];
            };
            private _pos = getPosASL _p;
            private _bare = (allSimpleObjects []) select { "hook_bare_fly" in toLower ((getModelInfo _x) select 0) };
            _bare = _bare apply { [_x distance _pos, _x] };
            _bare sort true;
            private _b = if (_bare isEqualTo []) then { [] } else { private _o = (_bare select 0) select 1; [(getModelInfo _o) select 0, getPosASL _o, vectorDir _o, vectorUp _o] };
            _rows pushBack [diag_tickTime, _pos, velocity _p, +(_p getVariable ["agh_looseRope", []]), _b, isObjectHidden _p];
        }];
    }];
    true
}];

// (body) p1 fires the gun, loaded and in hand, at _target ([] for where it points) with the
// engine's own fire, as the trigger does, asked again each 0.5 s while the game passes over it,
// at most ten times. Returns the shot [fire, contact or [], aim or []] once the hook has touched
// something, or after _wait s (a hook that runs out of rope touches nothing until it falls).
_m set ["fire", {
    params [["_target", []], ["_wait", 3]];
    ["p1", { if ((currentWeapon player) isNotEqualTo "agh_gun") then { player selectWeapon "agh_gun" }; (currentWeapon player) isEqualTo "agh_gun" && { (player ammo "agh_gun") == 1 } }, "the loaded gun is in hand", 10] call skd_fnc_waitUntil;
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "arm") }, [_target]] call skd_fnc_on;
    private _fired = false;
    for "_n" from 1 to 10 do {
        if (!_fired) then {
            ["p1", { if (isNil { acc_m17_shot get "fire" }) then { player forceWeaponFire ["agh_gun", "agh_single"] }; true }] call skd_fnc_on;
            _fired = ["p1", { !isNil { acc_m17_shot get "fire" } }, "the gun fires", 0.5] call skd_fnc_tryWaitUntil;
        };
    };
    if (!_fired) then { ["p1, which did not fire: [state, weapon, ammo, gesture, climb state]", ["p1", { [animationState player, currentWeapon player, player ammo "agh_gun", gestureState player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on] call skd_fnc_evidence };
    [_fired, "==", true, "p1 fires the gun with the engine's own fire"] call skd_fnc_expect;
    ["p1", { !isNil { acc_m17_shot get "contact" } }, "the hook touches something", _wait] call skd_fnc_tryWaitUntil;
    ["p1", { [acc_m17_shot get "fire", acc_m17_shot getOrDefault ["contact", []], acc_m17_shot getOrDefault ["aim", []]] }] call skd_fnc_on
}];

// (body) p1, healed and standing still, is put at _pos ASL facing _dir.
_m set ["standAt", {
    params ["_pos", ["_dir", 0]];
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p1", _pos, _dir] call skd_fnc_place;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands still where it is put", 15] call skd_fnc_waitUntil;
}];

// (body) p1 fires its loaded gun from where it stands at the face _fy, 0.3 m below the lip _top,
// _side m east, and the hook catches: the check's staging. Needs agh_decided recorded on the
// server. Returns [anchor, shot, decision, p1's feet at the shot].
_m set ["catch", {
    params ["_top", "_fy", ["_side", 0]];
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = [[100 + _side, _fy, _top - 0.3]] call ((call skd_lib_acceptance_m17) get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the shot that is to catch: [fire, contact, aim], the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the gun's hook catches on the lip (the check's staging)"] call skd_fnc_expect;
    // The rope the shot put up: the one p1 holds, or else the newest.
    private _unit = ["p1"] call skd_fnc_player;
    ["server", { (allMissionObjects "agh_anchor") findIf { ((_x getVariable ["agh_holder", objNull]) isEqualTo (_this select 0)) } >= 0 }, "the server has the rope up, held by p1", 5, [_unit]] call skd_fnc_tryWaitUntil;
    private _a = ["server", { private _all = allMissionObjects "agh_anchor"; private _i = _all findIf { (_x getVariable ["agh_holder", objNull]) isEqualTo (_this select 0) }; if (_i >= 0) then { _all select _i } else { _all select (count _all - 1) } }, [_unit]] call skd_fnc_on;
    ["p1", { !isNil { (_this select 0) getVariable "agh_holder" } }, "p1 has the rope's state", 10, [_a]] call skd_fnc_waitUntil;
    [_a, _shot, _dec, (_shot select 0) select 5]
}];

// (any) The rope's top a holder is held to: 0.71 m out over the drop from the anchor, the way
// agh_facing points (docs/climbing.md, "The swing").
_m set ["ropeTop", {
    params ["_a"];
    private _f = _a getVariable ["agh_facing", 180];
    (getPosASL _a) vectorAdd [0.71 * sin _f, 0.71 * cos _f, 0]
}];

// (p1) From the anchor's rope top to p1's hip, 1 m above its feet (docs/climbing.md), m.
_m set ["reach", {
    params ["_a"];
    (((getPosASL player) vectorAdd [0, 0, 1]) distance ([_a] call ((call skd_lib_acceptance_m17) get "ropeTop")))
}];

// (p1) Starts p1 walking the way _dir by the game's own movement: its walk state of the weapon in
// hand, asked each frame while acc_m17_walk is true, which the game moves the unit by as it does
// with a held move key (tests/acceptance/docs/m17-suite.md, "Walking"). Each frame goes into
// acc_m17_walkLog: [tick, feet ASL, climb state, animation state, velocity].
_m set ["walk", {
    params ["_dir", ["_pace", "wlk"]];
    player setDir _dir;
    acc_m17_walk = true;
    acc_m17_walkLog = [];
    private _w = ["non", "pst", "rfl"] select (([handgunWeapon player, primaryWeapon player] find (currentWeapon player)) + 1);
    private _st = ["Snon", "Sras", "Sras"] select (["non", "pst", "rfl"] find _w);
    acc_m17_walkMove = format ["AmovPercM%1%2W%3Df", _pace, _st, _w];
    if (!isNil "acc_m17_walkEh") then { removeMissionEventHandler ["EachFrame", acc_m17_walkEh] };
    acc_m17_walkEh = addMissionEventHandler ["EachFrame", {
        if (acc_m17_walk) then { player playMove acc_m17_walkMove };
        if (count acc_m17_walkLog < 6000) then {
            acc_m17_walkLog pushBack [diag_tickTime, getPosASL player, player getVariable ["agh_climbState", "OFF"], animationState player, velocity player];
        };
    }];
    acc_m17_walkMove
}];

// (p1) Stops the walk: p1 stands still in its standing state of the weapon in hand.
_m set ["stop", {
    acc_m17_walk = false;
    if (!isNil "acc_m17_walkEh") then { removeMissionEventHandler ["EachFrame", acc_m17_walkEh]; acc_m17_walkEh = nil };
    if ((player getVariable ["agh_climbState", "OFF"]) in ["OFF", "ON_FOOT"]) then {
        private _w = ["non", "pst", "rfl"] select (([handgunWeapon player, primaryWeapon player] find (currentWeapon player)) + 1);
        player playMoveNow (["AmovPercMstpSnonWnonDnon", "AmovPercMstpSrasWpstDnon", "AmovPercMstpSrasWrflDnon"] select (["non", "pst", "rfl"] find _w));
    };
    true
}];

// (body) p1 walks the way _dir until _until holds on p1 (code, with _args) or _secs pass, and
// stops. Returns [whether _until held, the walk's log].
_m set ["walkUntil", {
    params ["_dir", "_until", "_secs", ["_args", []], ["_pace", "wlk"]];
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "walk") }, [_dir, _pace]] call skd_fnc_on;
    private _ok = ["p1", _until, format ["p1 walks toward %1 degrees", _dir], _secs, _args] call skd_fnc_tryWaitUntil;
    private _log = ["p1", { call ((call skd_lib_acceptance_m17) get "stop"); acc_m17_walkLog }] call skd_fnc_on;
    [_ok, _log]
}];

// (body) The cleanups every check of M17 registers: M00's (ACE's fatal injuries never for the
// check, a let go, the ropes retrieved from the foot of M00's face); on p1 the check's handlers
// end, the walk stops and p1 takes damage again; on the server every missed hook goes.
_m set ["cleanup", {
    call ((call skd_lib_acceptance_m00) get "cleanup");
    [{
        if (!isNil "acc_m17_firedEh") then { player removeEventHandler ["Fired", acc_m17_firedEh]; acc_m17_firedEh = nil };
        if (!isNil "acc_m17_trackEh") then { removeMissionEventHandler ["EachFrame", acc_m17_trackEh]; acc_m17_trackEh = nil };
        if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh]; acc_m17_watchEh = nil };
        call ((call skd_lib_acceptance_m17) get "stop");
        call ((call skd_lib_acceptance_m02) get "logStop");
        call ((call skd_lib_acceptance_m02) get "unlisten");
        call ((call skd_lib_acceptance_m01) get "unlisten");
        player allowDamage true;
    }, [], "p1"] call skd_fnc_cleanup;
    [{
        call ((call skd_lib_acceptance_m01) get "unlisten");
        { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
    }, [], "server"] call skd_fnc_cleanup;
}];

// (body) The start of every check of M17: the cleanups, agh_decided recorded on the server, p1
// rested, and p1 with the gun, empty, the hooks _mags and with _rifle the MX.
_m set ["begin", {
    params [["_mags", []], ["_rifle", false]];
    call ((call skd_lib_acceptance_m17) get "cleanup");
    ["server", "agh_decided"] call skd_fnc_record;
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "kit") }, [_mags, _rifle]] call skd_fnc_on;
}];

// (body) p1 on foot tied to the gun's rope at the "wall" scene: it stands _dist m south of the
// face, loads the gun hook _mag, fires at the face 0.3 m below the lip and is ON_FOOT on the rope.
// Returns [top, face y, ground, anchor, shot, feet at the shot].
_m set ["tied", {
    params [["_mag", "agh_gunhook_short"], ["_dist", 10], ["_rifle", false]];
    private _m17 = call skd_lib_acceptance_m17;
    [[_mag], _rifle] call (_m17 get "begin");
    (call (_m17 get "wall")) params ["_top", "_fy", "_g"];
    [[100, _fy - _dist, getTerrainHeightASL [100, _fy - _dist]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ([_top, _fy] call (_m17 get "catch")) params ["_a", "_shot", "_dec", "_feet"];
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "ON_FOOT", "p1 is tied to the rope on foot", 3] call skd_fnc_expectOn;
    [_top, _fy, _g, _a, _shot, _feet]
}];

// (body) p1 on a placed rope with the gun in hand: the cleanups, p1 with the gun, the hooks _mags
// and with _rifle the MX, M00's face 18 m high with the long rope placed from its top, and p1
// on it from the top, AT_TOP. Returns [top ASL, anchor].
_m set ["placed", {
    params [["_mags", []], ["_rifle", false]];
    private _m0 = call skd_lib_acceptance_m00;
    [_mags, _rifle] call ((call skd_lib_acceptance_m17) get "begin");
    private _top = call (_m0 get "scene");
    private _a = [_top] call (_m0 get "putUp");
    ["p1", { player selectWeapon "agh_gun"; (currentWeapon player) isEqualTo "agh_gun" }, "p1 has the gun in hand", 10] call skd_fnc_waitUntil;
    [_top] call (_m0 get "getOnTop");
    [_top, _a]
}];

// (body) p1, on the rope, holds the climb key _key for _secs s or until it stops, with M02's
// frame log and M05's state log running, and the climb is read: [the rate, as M04's "rate" reads
// it over the rows in _states, the states seen, the stamina at the first and last row in
// _states, its least and most there]. Rows are [tick, climb state, feet, stamina, ...].
_m set ["climb", {
    params ["_key", "_secs", "_states"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log"); call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    ([_key, _secs] call ((call skd_lib_acceptance_m04) get "ride")) params ["_t0", "_t1"];
    ["p1", {
        params ["_t0", "_t1", "_states"];
        private _r = [_t0, _t1, _states] call ((call skd_lib_acceptance_m04) get "rate");
        private _rows = acc_m02_log select { (_x select 0) >= _t0 && { (_x select 0) <= _t1 } && { (_x select 1) in _states } };
        private _st = _rows apply { _x select 3 };
        private _seen = call ((call skd_lib_acceptance_m05) get "statesStop");
        call ((call skd_lib_acceptance_m02) get "logStop");
        [_r, _seen apply { _x select 1 }, if (_st isEqualTo []) then { [] } else { [_st select 0, _st select (count _st - 1), selectMin _st, selectMax _st] }]
    }, [_t0, _t1, _states]] call skd_fnc_on
}];

// (p1) The loose rope in the flight "arm" logged, against ROPE-11's bars (spec/04, section 1,
// "The loose rope as a check reads it"): the rope's end at the hook within 0.3 m of the hook as
// drawn (the bare hook simple object, or the projectile where none is drawn), its other end
// starting within 0.5 m of where the hook left (read as: in the first frame with a rope, its last point
// lies within 0.5 m of there; tests/acceptance/docs/m17-suite.md), and the rope there within
// 0.1 s of the hook leaving.
// Returns [the first row with a rope, s after the shot; the most the hook end lay from the drawn
// hook, m, and the row; how far the rope lay from where the hook left in its first frame, m; rows with a
// rope; rows; rows with the projectile not hidden while a bare hook is drawn; a sample row].
_m set ["flight", {
    private _fire = acc_m17_shot get "fire";
    private _rows = acc_m17_shot getOrDefault ["rows", []];
    private _t0 = _fire select 0;
    private _origin = _fire select 1;
    private _first = -1; private _worstHook = 0; private _worstRow = []; private _worstEnd = 0; private _with = 0; private _shown = 0; acc_m17_endRow = [];
    {
        _x params ["_t", "_pos", "", "_pts", "_bare", "_hidden"];
        if (count _pts >= 2) then {
            _with = _with + 1;
            if (_first < 0) then { _first = _t - _t0 };
            private _drawn = if (_bare isEqualTo []) then { _pos } else { _bare select 1 };
            private _dh = (_pts select 0) distance _drawn;
            if (_dh > _worstHook) then { _worstHook = _dh; _worstRow = [_t - _t0, _pts select 0, _pts select (count _pts - 1), _drawn, _pos, count _pts] };
            // The loose end starts where the hook left: in the first frame with a rope, the rope's
            // last point, its loose end, lies within reach of there; from then on it falls
            // (section 1, "The loose rope's fall").
            if (_with == 1) then {
                private _end = _pts select (count _pts - 1);
                _worstEnd = _end distance _origin; acc_m17_endRow = [_t - _t0, _worstEnd, count _pts, _end, _origin];
            };
        };
        if (_bare isNotEqualTo [] && { !_hidden }) then { _shown = _shown + 1 };
    } forEach _rows;
    [_first, _worstHook, _worstRow, _worstEnd, _with, count _rows, _shown, if (_rows isEqualTo []) then { [] } else { private _r = +(_rows select ((count _rows) min 3) - 1); _r set [3, count (_r select 3)]; _r }, missionNamespace getVariable ["acc_m17_endRow", []]]
}];

// (body) Waits for the missed hook _proj left to lie, as the server says (agh_hook_laid), and
// returns [the holder, its position ASL, its magazine cargo, agh_origin, the time since the shot
// until laid]. The holder is the one not yet seen by an earlier "laid" of the check, holding _mag
// when given.
_m set ["laid", {
    params [["_ceiling", 15], ["_mag", ""]];
    ["server", { (_this call ((call skd_lib_acceptance_m17) get "unseen")) isNotEqualTo [] && { ((_this call ((call skd_lib_acceptance_m17) get "unseen")) select 0) getVariable ["agh_hook_laid", false] } }, "the missed hook lies, laid flat", _ceiling, [_mag]] call skd_fnc_waitUntil;
    ["server", { private _h = (_this call ((call skd_lib_acceptance_m17) get "unseen")) select 0; _h setVariable ["acc_m17_seen", true]; [_h, getPosASL _h, magazineCargo _h, _h getVariable ["agh_origin", []], vectorUp _h] }, [_mag]] call skd_fnc_on
}];

// (server) The missed hooks not yet seen by "laid", holding _mag when given.
_m set ["unseen", {
    params [["_mag", ""]];
    (allMissionObjects "agh_hook_holder") select { !(_x getVariable ["acc_m17_seen", false]) && { _mag isEqualTo "" || { _mag in magazineCargo _x } } }
}];

// (p1) Watches, each frame, whether a loose rope (rope.p3d simple objects not hidden, less the
// pieces of the anchors' drawn ropes, one fewer than their points) and an anchor's drawn rope
// are there: acc_m17_swap [tick, loose pieces, drawn points].
_m set ["swapWatch", {
    acc_m17_swap = [];
    if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh] };
    acc_m17_watchEh = addMissionEventHandler ["EachFrame", {
        private _loose = { !isObjectHidden _x && { "rope.p3d" isEqualTo toLower ((getModelInfo _x) select 0) } } count (allSimpleObjects []);
        private _drawn = 0;
        { _drawn = _drawn + count (_x getVariable ["agh_ropeDrawn", []]) } forEach (allMissionObjects "agh_anchor");
        // A posed rope is drawn with the same pieces, one fewer than its points.
        private _posed = 0;
        { _posed = _posed + ((count (_x getVariable ["agh_ropeDrawn", []]) - 1) max 0) } forEach (allMissionObjects "agh_anchor");
        _loose = (_loose - _posed) max 0;
        acc_m17_swap pushBack [diag_tickTime, _loose, _drawn];
        if (count acc_m17_swap > 3000) then { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m17_watchEh = nil };
    }];
    true
}];

// (p1) Reads acc_m17_swap from tick _fire to 2 s after tick _touch: [the first loose rope, s after
// the shot; the first drawn rope, s after the touch; the longest stretch of both, s; of neither,
// s, after the first loose rope; frames].
_m set ["swapRead", {
    params ["_fire", "_touch"];
    if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh]; acc_m17_watchEh = nil };
    private _rows = acc_m17_swap select { (_x select 0) >= _fire && { (_x select 0) <= _touch + 2 } };
    private _i = _rows findIf { (_x select 1) > 0 };
    private _j = _rows findIf { (_x select 2) > 0 };
    private _longest = {
        params ["_rows", "_bad"];
        private _best = 0; private _from = -1;
        { if (_x call _bad) then { if (_from < 0) then { _from = _x select 0 }; _best = _best max ((_x select 0) - _from) } else { _from = -1 } } forEach _rows;
        _best
    };
    private _after = if (_i < 0) then { [] } else { _rows select [_i, count _rows] };
    [
        if (_i < 0) then { -1 } else { ((_rows select _i) select 0) - _fire },
        if (_j < 0) then { -1 } else { ((_rows select _j) select 0) - _touch },
        [_after, { (_this select 1) > 0 && { (_this select 2) > 0 } }] call _longest,
        [_after, { (_this select 1) == 0 && { (_this select 2) == 0 } }] call _longest,
        count _rows
    ]
}];

// (any) Whether the loose rope on _h has held its points for 0.5 s, polled: each call keeps the
// points and when they were first seen in acc_m17_still.
_m set ["still", {
    params ["_h"];
    private _p = _h getVariable ["agh_looseRope", []];
    if (isNil "acc_m17_still" || { (acc_m17_still select 0) isNotEqualTo _p }) then { acc_m17_still = [+_p, diag_tickTime] };
    count _p > 1 && { diag_tickTime - (acc_m17_still select 1) >= 0.5 }
}];

// (any) What is wrong with the rope this machine draws for _a to a holder on foot, _unit, as
// ROPE-01 says: from the lip straight to the hip, every point of it up to the hip within 0.1 m
// of the straight line from the first point to the hip, the hip within 0.3 m of the end of that
// line, and the length that is left hanging straight down from the hip and lying on the ground at
// the holder's feet (within 0.15 m of the ground, within 2 m of the feet across). [] when nothing
// is wrong.
_m set ["toHip", {
    params ["_a", "_unit"];
    private _pts = _a getVariable ["agh_ropeDrawn", []];
    if (count _pts < 3) exitWith { [format ["%1 points drawn", count _pts]] };
    private _hip = (getPosASLVisual _unit) vectorAdd [0, 0, 1];
    private _p0 = _pts select 0;
    private _bad = [];
    if ((_p0 distance (getPosASL _a)) > 0.9) then { _bad pushBack format ["the first point %1 is %2 m from the anchor", _p0, _p0 distance (getPosASL _a)] };
    // The points up to the one nearest the hip.
    private _near = 0; private _dn = 1e9;
    { if ((_x distance _hip) < _dn) then { _dn = _x distance _hip; _near = _forEachIndex } } forEach _pts;
    if (_dn > 0.3) then { _bad pushBack format ["no point lies within 0.3 m of the hip, the nearest %1 m", _dn] };
    private _u = vectorNormalized (_hip vectorDiff _p0);
    for "_i" from 1 to _near do {
        private _w = (_pts select _i) vectorDiff _p0;
        private _off = vectorMagnitude (_w vectorDiff (_u vectorMultiply (_w vectorDotProduct _u)));
        if (_off > 0.1) exitWith { _bad pushBack format ["point %1 lies %2 m off the line from the lip to the hip", _i, _off] };
    };
    private _feet = getPosASLVisual _unit;
    private _rest = _pts select [_near + 1, count _pts];
    // From the hip the rope hangs straight down to the ground at the feet, and lies there.
    private _air = _rest select { ((_x select 2) - getTerrainHeightASL _x) > 0.15 && { ((_x select 2) - (_feet select 2)) > 0.15 } && { ([_x select 0, _x select 1] distance2D _hip) > 0.15 || { (_x select 2) > (_hip select 2) + 0.05 } } };
    if (_air isNotEqualTo []) then { _bad pushBack format ["%1 points of the length left are off the ground, as %2", count _air, _air select 0] };
    private _far = _rest select { ([_x select 0, _x select 1] distance2D _feet) > 2 };
    if (_far isNotEqualTo []) then { _bad pushBack format ["%1 points of the length left lie more than 2 m from the feet, as %2", count _far, _far select 0] };
    _bad
}];

// (any) What is wrong with a loose rope lying, _pts, against ROPE-11's bars (spec/04, section 1,
// "The loose rope as a check reads it"): no point more than 0.1 m under the surface below it nor
// more than 0.3 m above it, but where it crosses an edge, a point whose surface below lies more
// than 0.3 m below its neighbour's; and as long as _len within 5 %. The surface below a point is
// found by a ray down on the geometry LOD from 0.5 m above it, as the edge check looks. The surface
// a rope lies on is the world's, so the ray passes through the rope's own drawn pieces (the game's
// rope segment, rope.p3d, spec/07, section 6.1) and the bare hook the machine draws: a rope that
// hangs down a face and turns onto the ground has its own piece above its first point on the ground.
// [] when nothing is wrong. Also returns, in acc_m17_lieRows, [point, surface z, models passed
// through] per point.
_m set ["lies", {
    params ["_pts", "_len", ["_skip", objNull]];
    private _bad = [];
    if (count _pts < 2) exitWith { [format ["%1 points", count _pts]] };
    private _own = {
        params ["_o"];
        if (isNull _o) exitWith { false };
        private _model = toLower ((getModelInfo _o) select 1);
        ("rope.p3d" in _model) || { "hook_bare" in _model }
    };
    private _passed = [];
    private _surf = _pts apply {
        private _p = _x;
        private _hits = lineIntersectsSurfaces [_p vectorAdd [0, 0, 0.5], _p vectorAdd [0, 0, -30], _skip, objNull, true, 16, "GEOM", "VIEW"];
        private _mine = [];
        private _h = [];
        { if ([_x select 2] call _own) then { _mine pushBackUnique ((getModelInfo (_x select 2)) select 0) } else { if (_h isEqualTo []) then { _h = _x } } } forEach _hits;
        _passed pushBack _mine;
        if (_h isEqualTo []) then { getTerrainHeightASL _p } else { (_h select 0) select 2 }
    };
    acc_m17_lieRows = [];
    private _total = 0;
    {
        private _z = _surf select _forEachIndex;
        acc_m17_lieRows pushBack [_x, _z, _passed select _forEachIndex];
        if (_forEachIndex > 0) then { _total = _total + (_x distance (_pts select (_forEachIndex - 1))) };
        private _d = (_x select 2) - _z;
        private _edge = false;
        { if (_x >= 0 && { _x < count _surf } && { abs ((_surf select _x) - _z) > 0.3 }) then { _edge = true } } forEach [_forEachIndex - 1, _forEachIndex + 1];
        if (_d < -0.1) then { _bad pushBack format ["point %1 lies %2 m under the surface below it", _forEachIndex, -_d] };
        if (_d > 0.3 && { !_edge }) then { _bad pushBack format ["point %1 lies %2 m above the surface below it, away from any edge", _forEachIndex, _d] };
    } forEach _pts;
    if (abs (_total - _len) > 0.05 * _len) then { _bad pushBack format ["the rope is %1 m long, its item's rope %2 m", _total, _len] };
    _bad
}];

_m
