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

// (body) p1, on a rope, climbs down as the climb-down key does (agh_fnc_setClimbInput "down"), or
// slides with _how "slide", until it is off the rope (OFF: solid ground under its feet, CLB-16, or
// the rope's foot), stops at the rope's end, or its feet pass _z ASL; the input is set to none in
// the frame that happens while it is still on the rope. Each frame goes into acc_m17_down [tick,
// climb state, feet]. Returns [climb state, feet, the climb states seen].
_m set ["downTo", {
    params ["_z", ["_ceiling", 30], ["_how", "down"]];
    ["p1", {
        params ["_z", "_how"];
        acc_m17_down = [];
        acc_m17_downZ = _z;
        [player, _how] call agh_fnc_setClimbInput;
        if (!isNil "acc_m17_downEh") then { removeMissionEventHandler ["EachFrame", acc_m17_downEh] };
        acc_m17_downEh = addMissionEventHandler ["EachFrame", {
            private _s = player getVariable ["agh_climbState", "OFF"];
            acc_m17_down pushBack [diag_tickTime, _s, getPosASL player];
            if (_s in ["OFF", "AT_END"] || { ((getPosASL player) select 2) <= acc_m17_downZ }) then {
                if (_s isNotEqualTo "OFF") then { [player, "none"] call agh_fnc_setClimbInput };
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                acc_m17_downEh = nil;
            };
        }];
        true
    }, [_z, _how]] call skd_fnc_on;
    ["p1", { isNil "acc_m17_downEh" }, format ["p1 climbs down until off the rope or to feet at %1 m", _z], _ceiling] call skd_fnc_waitUntil;
    ["p1", { private _s = acc_m17_down apply { _x select 1 }; [player getVariable ["agh_climbState", "OFF"], getPosASL player, _s arrayIntersect _s] }] call skd_fnc_on
}];

// (body) Watches p1 for _secs s from now: its feet each frame. Returns [climb state, stance, feet,
// the most its feet moved from the first frame, the lowest its feet went, frames, the rope it holds].
_m set ["steady", {
    params [["_secs", 2]];
    ["p1", {
        acc_m17_steady = [];
        if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh] };
        acc_m17_watchEh = addMissionEventHandler ["EachFrame", { if (count acc_m17_steady < 3000) then { acc_m17_steady pushBack getPosASL player } }];
        true
    }] call skd_fnc_on;
    [_secs, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", {
        removeMissionEventHandler ["EachFrame", acc_m17_watchEh]; acc_m17_watchEh = nil;
        private _p0 = acc_m17_steady select 0;
        [player getVariable ["agh_climbState", "OFF"], stance player, getPosASL player, selectMax (acc_m17_steady apply { _x distance _p0 }), selectMin (acc_m17_steady apply { _x select 2 }), count acc_m17_steady, player getVariable ["agh_onRope", objNull]]
    }] call skd_fnc_on
}];

// (body) The rope _a as the server has it: [up, holder, length, bottom ASL, anchor ASL].
_m set ["ropeState", {
    params ["_a"];
    ["server", { params ["_a"]; [!isNull _a, _a getVariable ["agh_holder", objNull], _a getVariable ["agh_length", -1], _a getVariable ["agh_bottomASL", []], getPosASL _a] }, [_a]] call skd_fnc_on
}];

// (body) The ledge of US-080: M00's 18 m face, five 1 m cubes side by side against it under the
// rope, x 98 to 102, their tops 8 m above the ground with room above; the long rope placed from
// the top, p1 with the gun in hand on it from the top, climbing down (or sliding with _how
// "slide") until solid ground under its feet takes it off the rope onto the ledge (CLB-16).
// p1 carries the hooks _mags and with _rifle the MX. Returns [top ASL, ground ASL, anchor, what
// "downTo" returned, the rope as "ropeState" read it before the climb down].
_m set ["ledge", {
    params [["_mags", []], ["_rifle", false], ["_how", "down"]];
    private _m17 = call skd_lib_acceptance_m17;
    private _m0 = call skd_lib_acceptance_m00;
    [_mags, _rifle] call (_m17 get "begin");
    private _top = call (_m0 get "scene");
    private _g = _top - 18;
    { ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _g + 7]] call ((call skd_lib_acceptance_m02) get "make") } forEach [98, 99, 100, 101, 102];
    private _a = [_top] call (_m0 get "putUp");
    private _before = [_a] call (_m17 get "ropeState");
    ["p1", { player selectWeapon "agh_gun"; (currentWeapon player) isEqualTo "agh_gun" }, "p1 has the gun in hand", 10] call skd_fnc_waitUntil;
    [_top] call (_m0 get "getOnTop");
    private _r = [_g + 6, 40, _how] call (_m17 get "downTo");
    [format ["%1 onto the ledge: [climb state, feet, climb states seen]", _how], _r] call skd_fnc_evidence;
    [_r select 0, "==", "OFF", format ["p1 is off the rope on the ledge (%1)", _how]] call skd_fnc_expect;
    [_top, _g, _a, _r, _before]
}];

// (p1) Arms the next hook p1 fires or throws: a one-shot Fired handler for agh_ammo_hook keeps,
// in acc_m17_shot, "fire" [tick, the hook's position ASL as it leaves, its velocity, magazine,
// weapon, p1's feet ASL], "rows" each drawn frame of its flight [tick, hook ASL, velocity, the loose
// rope this machine has on the hook (agh_looseRope) as [its two ends ASL, its length] or [],
// and in "rope" the rope object itself, the bare hook it draws: [model,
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
            if (isNull _p || { acc_m17_shot get "aimed" }) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m17_trackEh = nil };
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
        }];
        // The rows are read as the frame is drawn (Draw3D, the visual positions), since the
        // promise is about what the machine draws in a frame: read earlier in the frame (EachFrame)
        // the bare hook and the rope's end lie up to a frame's travel apart, 1.2 m at the gun's
        // speed, which the drawn frame does not show (tests/acceptance/docs/m17-suite.md).
        if (!isNil "acc_m17_drawEh") then { removeMissionEventHandler ["Draw3D", acc_m17_drawEh] };
        acc_m17_drawEh = addMissionEventHandler ["Draw3D", {
            private _p = acc_m17_shot getOrDefault ["proj", objNull];
            private _rows = acc_m17_shot get "rows";
            if (isNull _p || { count _rows > 900 }) exitWith { removeMissionEventHandler ["Draw3D", _thisEventHandler]; acc_m17_drawEh = nil };
            private _pos = getPosASLVisual _p;
            private _bare = (allSimpleObjects []) select { "hook_bare_fly" in toLower ((getModelInfo _x) select 0) };
            _bare = _bare apply { [_x distance _pos, _x] };
            _bare sort true;
            private _b = if (_bare isEqualTo []) then { [] } else { private _o = (_bare select 0) select 1; [(getModelInfo _o) select 0, getPosASLVisual _o, vectorDirVisual _o, vectorUpVisual _o] };
            // The loose rope this machine has on the hook (agh_looseRope, the game's rope object,
            // spec/07, section 6.4): [its two ends ASL, its length], or [] with none.
            private _r = _p getVariable ["agh_looseRope", objNull];
            private _ri = [];
            if (_r isEqualType objNull && { !isNull _r }) then {
                acc_m17_shot set ["rope", _r];
                _ri = [(ropeEndPosition _r) apply { AGLToASL _x }, ropeLength _r];
            };
            _rows pushBack [diag_tickTime, _pos, velocity _p, _ri, _b, isObjectHidden _p];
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
// server. The rope a catch puts up ties nobody (GUN-02). Returns [anchor, shot, decision, p1's
// feet at the shot]; the anchor is the one the shot put up, the newest.
_m set ["catch", {
    params ["_top", "_fy", ["_side", 0]];
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _before = ["server", { allMissionObjects "agh_anchor" }] call skd_fnc_on;
    private _shot = [[100 + _side, _fy, _top - 0.3]] call ((call skd_lib_acceptance_m17) get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the shot that is to catch: [fire, contact, aim], the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the gun's hook catches on the lip (the check's staging)"] call skd_fnc_expect;
    ["server", { ((allMissionObjects "agh_anchor") - (_this select 0)) isNotEqualTo [] }, "the server has the shot's rope up", 5, [_before]] call skd_fnc_waitUntil;
    private _a = ["server", { ((allMissionObjects "agh_anchor") - (_this select 0)) select 0 }, [_before]] call skd_fnc_on;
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
    if ((player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF") then {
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
        if (!isNil "acc_m17_drawEh") then { removeMissionEventHandler ["Draw3D", acc_m17_drawEh]; acc_m17_drawEh = nil };
        if (!isNil "acc_m17_swapFiredEh") then { player removeEventHandler ["Fired", acc_m17_swapFiredEh]; acc_m17_swapFiredEh = nil };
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

// (body) The gun's rope up at the "wall" scene: p1 stands _dist m south of the face, loads the
// gun hook _mag, fires at the face 0.3 m below the lip, and the rope hangs there, held by nobody
// (GUN-02). Returns [top, face y, ground, anchor, shot, feet at the shot].
_m set ["shotUp", {
    params [["_mag", "agh_gunhook_short"], ["_dist", 10], ["_rifle", false]];
    private _m17 = call skd_lib_acceptance_m17;
    [[_mag], _rifle] call (_m17 get "begin");
    (call (_m17 get "wall")) params ["_top", "_fy", "_g"];
    [[100, _fy - _dist, getTerrainHeightASL [100, _fy - _dist]], 0] call (_m17 get "standAt");
    call (_m17 get "load");
    ([_top, _fy] call (_m17 get "catch")) params ["_a", "_shot", "_dec", "_feet"];
    [_top, _fy, _g, _a, _shot, _feet]
}];

// (body) p1 walks from where it stands to the foot of the rope _a at the face _fy, by the game's
// own movement, and gets on it as the player's choice, "Get on rope" (spec/07, section 6.7,
// "Actions are called, not pressed"), with the weapon it holds in hand. Returns p1's climb state
// once it is on.
_m set ["walkOn", {
    params ["_a", "_fy"];
    private _m17 = call skd_lib_acceptance_m17;
    private _w = [0, { ((getPosASL player) select 1) >= (_this select 0) - 1.0 }, 25, [_fy]] call (_m17 get "walkUntil");
    [_w select 0, "==", true, "p1 walks to the foot of the gun's rope"] call skd_fnc_expect;
    ["p1", { vectorMagnitude velocity player < 0.05 }, "p1 stands still at the rope's foot", 5] call skd_fnc_waitUntil;
    // The menu works out the rope in reach at most five times a second (m02-suite.md, getOnAt).
    [0.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", ["p1"] call skd_fnc_player, "Get on rope", 10] call skd_fnc_useAction;
    ["p1", { (player getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0) && { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] } }, "p1 gets on the gun's rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }] call skd_fnc_on
}];

// (any) From M05's state log _log (rows [tick, state, weapon, climb state] at each change), the
// animation states p1 was in while in the climb state _climb from 0.5 s after it first went into
// it ("after the first 0.5 s", spec/04, section 1, "The grapple gun as a check times it") to
// tick _t1. Returns [the tick it first went into _climb, or -1; the states, in order].
_m set ["climbPoses", {
    params ["_log", "_climb", "_t1"];
    private _i = _log findIf { (_x select 3) isEqualTo _climb };
    if (_i < 0) exitWith { [-1, []] };
    private _tc = (_log select _i) select 0;
    private _from = _tc + 0.5;
    private _out = [];
    private _at = [];
    { if ((_x select 0) <= _from) then { _at = _x } } forEach _log;
    if (_at isNotEqualTo [] && { (_at select 3) isEqualTo _climb }) then { _out pushBack (_at select 1) };
    { if ((_x select 0) > _from && { (_x select 0) <= _t1 } && { (_x select 3) isEqualTo _climb }) then { _out pushBack (_x select 1) } } forEach _log;
    [_tc, _out]
}];

// The motor's poses (GUN-07; docs/grapple-gun.md, "The motor"; docs/climbing.md, "Weapons on the
// rope"): agh_rope_motor on the wall and agh_rope_swing_climb_gun with no wall at the feet.
_m set ["MOTOR", ["agh_rope_motor", "agh_rope_swing_climb_gun"]];

// (any) Whether the animation state _s is a hand climb's: climbing up or down, on the wall or
// hanging free, not the motor's (docs/climbing.md, "Weapons on the rope").
_m set ["handClimb", {
    params ["_s"];
    _s = toLower _s;
    !(_s in ["agh_rope_motor", "agh_rope_swing_climb_gun"]) && { (_s select [0, 12]) in ["agh_rope_up_", "agh_rope_dow"] || { (_s select [0, 20]) isEqualTo "agh_rope_swing_climb" } }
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
// "The loose rope as a check reads it"): the game's own rope (agh_looseRope, a rope object),
// there in the first frame the hook is drawn after it leaves, in flight its end at the hook
// within 0.3 m of the bare hook the machine draws in every frame and within 2.5 m of the hook
// itself (the projectile), as long as the item's rope. The end at the hook is the rope's first
// end, the one at the object it hangs from (ropeEndPosition; spec/07, section 6.4: "from the
// hook's eye to its free end"). Where the rest of it flies is the game's physics, and no bar
// holds it.
// Returns, as [key, value] pairs: "first" the first row with a rope, s after the shot (-1 for none);
// "bareFirst" whether the first row with a bare hook drawn has the rope; "toBare" and "toHook"
// the most the hook end lay from the drawn bare hook and from the projectile, m, and "worstBare",
// "worstHook" their rows [s, hook end, free end, bare hook, projectile]; "lengths" the rope
// lengths read; "with" rows with a rope; "rows"; "bareRows" rows with a bare hook drawn; "shown"
// rows with the projectile not hidden while a bare hook is drawn; "model" the drawn hook's model
// in the first row with one; "overBar" the most the hook end lay beyond its bar to the projectile,
// 2.5 m or the hook's travel since the frame before and 0.3 m if more, m (at most 0 holds), and "worstBar"
// that row with [bar, frame time] after it.
_m set ["flight", {
    private _fire = acc_m17_shot get "fire";
    private _rows = acc_m17_shot getOrDefault ["rows", []];
    private _t0 = _fire select 0;
    private _out = createHashMapFromArray [["first", -1], ["bareFirst", false], ["toBare", 0], ["toHook", 0], ["worstBare", []], ["worstHook", []], ["lengths", []], ["with", 0], ["rows", count _rows], ["bareRows", 0], ["shown", 0], ["model", ""], ["overBar", -1e9], ["worstBar", []]];
    private _tPrev = _t0;
    private _pPrev = _fire select 1;
    {
        _x params ["_t", "_pos", "_vel", "_ri", "_bare", "_hidden"];
        // The bar to the hook itself is 2.5 m, "a frame's travel at the gun's speed" (spec/04,
        // section 1), with the end held 0.3 m behind the hook ("The loose rope's physics"): where
        // the hook went further than 2.2 m since the frame drawn before, that frame's travel and
        // the 0.3 m (tests/acceptance/docs/m17-suite.md, "How the loose rope is read"; finding
        // M17-014), and 0.01 m for the rounding of positions read in different frames. The first
        // drawn frame's travel runs from where the hook left.
        private _dtF = _t - _tPrev;
        private _travel = _pos distance _pPrev;
        _tPrev = _t;
        _pPrev = _pos;
        private _bar = 2.5 max (_travel + 0.3 + 0.01);
        if (_bare isNotEqualTo []) then {
            if ((_out get "bareRows") == 0) then { _out set ["bareFirst", _ri isNotEqualTo []]; _out set ["model", _bare select 0] };
            _out set ["bareRows", (_out get "bareRows") + 1];
            if (!_hidden) then { _out set ["shown", (_out get "shown") + 1] };
        };
        if (_ri isNotEqualTo []) then {
            _ri params ["_ends", "_len"];
            _out set ["with", (_out get "with") + 1];
            if ((_out get "first") < 0) then { _out set ["first", _t - _t0] };
            (_out get "lengths") pushBackUnique ((round (_len * 100)) / 100);
            private _end = _ends select 0;
            private _row = [_t - _t0, _end, _ends select 1, if (_bare isEqualTo []) then { [] } else { _bare select 1 }, _pos];
            if (_bare isNotEqualTo []) then {
                private _d = _end distance (_bare select 1);
                if (_d > (_out get "toBare")) then { _out set ["toBare", _d]; _out set ["worstBare", _row] };
            };
            private _dp = _end distance _pos;
            if (_dp > (_out get "toHook")) then { _out set ["toHook", _dp]; _out set ["worstHook", _row] };
            if ((_dp - _bar) > (_out get "overBar")) then { _out set ["overBar", _dp - _bar]; _out set ["worstBar", _row + [_bar, _dtF]] };
        };
    } forEach _rows;
    // As [key, value] pairs, which pass between machines as any array does; a check takes them
    // back with createHashMapFromArray.
    (keys _out) apply { [_x, _out get _x] }
}];

// (any) The loose rope lying at the missed hook's holder _h, against ROPE-11's bars (spec/04,
// section 1, "The loose rope as a check reads it"): the game's own rope (agh_looseRope on the
// holder, a rope object; spec/07, section 6.4) hanging from agh_loose_end, its end there within
// 0.3 m of the missed hook's eye, as long as _len within 5 %. The eye is not in the contract: it
// lies on the hook, about 0.4 m tall and centred on its origin (docs/assets.md), so the end is
// held within 0.3 m + 0.4 m of the holder's position. Where the rest of it lies is the game's
// physics, and no bar holds it.
// Returns [what is wrong, [the rope, its ends ASL, its length, the end object, the holder ASL]];
// what is wrong is [] when nothing is.
_m set ["tiedTo", {
    params ["_h", "_len"];
    private _r = _h getVariable ["agh_looseRope", objNull];
    private _e = _h getVariable ["agh_loose_end", objNull];
    if !(_r isEqualType objNull) exitWith { [[format ["agh_looseRope is %1, not an object", _r]], []] };
    if (isNull _r) exitWith { [["the missed hook has no loose rope"], [_r, [], 0, _e, getPosASL _h]] };
    private _ends = (ropeEndPosition _r) apply { AGLToASL _x };
    private _l = ropeLength _r;
    private _bad = [];
    if (count _ends < 2) then { _bad pushBack format ["the rope has %1 ends", count _ends] };
    if (isNull _e) then { _bad pushBack "the missed hook has no agh_loose_end" } else {
        if !(_r in (ropes _e)) then { _bad pushBack "the loose rope does not hang from agh_loose_end" };
    };
    if (count _ends >= 1 && { ((_ends select 0) distance (getPosASL _h)) > 0.7 }) then { _bad pushBack format ["the rope's end lies %1 m from the missed hook", (_ends select 0) distance (getPosASL _h)] };
    if (abs (_l - _len) > 0.05 * _len) then { _bad pushBack format ["the rope is %1 m long, its item's rope %2 m", _l, _len] };
    [_bad, [_r, _ends, _l, _e, getPosASL _h]]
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

// (p1) Watches, each frame, whether a loose rope and an anchor's drawn rope are there:
// acc_m17_swap [tick, loose ropes, drawn points]. The loose rope is the game's rope object on the
// next hook p1 throws or fires (agh_looseRope on the hook in flight, local to the machine that
// made it, p1's; spec/07, section 6.4), kept from the first frame it is seen, so that it is
// still watched once the hook in flight is gone, and the one on any missed hook's holder.
_m set ["swapWatch", {
    acc_m17_swap = [];
    acc_m17_swapProj = objNull;
    acc_m17_swapRopes = [];
    if (!isNil "acc_m17_swapFiredEh") then { player removeEventHandler ["Fired", acc_m17_swapFiredEh] };
    acc_m17_swapFiredEh = player addEventHandler ["Fired", {
        params ["", "", "", "", "_ammo", "", "_proj"];
        if !(_ammo isEqualTo "agh_ammo_hook") exitWith {};
        player removeEventHandler ["Fired", _thisEventHandler];
        acc_m17_swapFiredEh = nil;
        acc_m17_swapProj = _proj;
    }];
    if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh] };
    acc_m17_watchEh = addMissionEventHandler ["EachFrame", {
        private _r = acc_m17_swapProj getVariable ["agh_looseRope", objNull];
        if (_r isEqualType objNull && { !isNull _r }) then { acc_m17_swapRopes pushBackUnique _r };
        { private _h = _x getVariable ["agh_looseRope", objNull]; if (_h isEqualType objNull && { !isNull _h }) then { acc_m17_swapRopes pushBackUnique _h } } forEach (allMissionObjects "agh_hook_holder");
        private _loose = { !isNull _x } count acc_m17_swapRopes;
        private _drawn = 0;
        { _drawn = _drawn + count (_x getVariable ["agh_ropeDrawn", []]) } forEach (allMissionObjects "agh_anchor");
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

_m
