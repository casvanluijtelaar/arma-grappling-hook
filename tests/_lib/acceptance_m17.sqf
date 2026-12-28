// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M17, compiled on every machine as skd_lib_acceptance_m17.
// `call skd_lib_acceptance_m17` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/grapple-gun.md, docs/thrown-hook.md, docs/climbing.md,
// docs/milestones/m17.md and the stories (tests/acceptance/docs/m17-suite.md says how the suite
// loads and fires the gun).
//
// The scenes. "wall": one VR block at [100, 130], 9 m high, its south face the plane y = 124.75
// (M00's face one block high), p1 on the ground south of it. "placed": M00's face,
// 18 m high, with the long rope placed from its top and p1 on it. Keys marked (body) run in a check's body;
// (p1) on p1's machine; (server) on the server; (any) on any machine.

private _m = createHashMap;

// (body) The scene "wall": the block, made with M02's "make". Returns [top ASL, face y, ground].
_m set ["wall", {
    private _g = getTerrainHeightASL [100, 118];
    ["Land_VR_Block_04_F", [100, 130, _g]] call ((call skd_lib_acceptance_m02) get "make");
    [_g + 9, 124.75, _g]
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

// (any machine with a player) The bare hooks in flight this machine has within _radius m of _pos
// ASL, nearest first, the ones it hides among them: local objects of the mod's own class
// agh_hook_flying (spec/07-tech-stack.md, section 6.1, "Loose rope"; docs/thrown-hook.md, "The
// loose rope").
_m set ["bareHooks", {
    params ["_pos", "_radius"];
    nearestObjects [ASLToAGL _pos, ["agh_hook_flying"], _radius]
}];

// (any machine with a player) The eye of the bare hook in flight _o as this machine draws it, ASL,
// the point its rope is tied to: 0.17 m up its shank from the middle of its model's box
// (docs/milestones/m06.md, "A hook in flight near many ropes").
_m set ["bareEye", {
    params ["_o"];
    _o modelToWorldVisualWorld [0, 0, 0.17 - ((boundingCenter _o) select 2)]
}];

// (any machine with a player) Where this machine draws the loose rope _r to start, ASL: the drawn
// place of its first segment (spec/04, section 1, "The loose rope as a check reads it"), or [] with
// no segment. In a rope's first frames the engine draws it nowhere, which reads as the map's origin
// or a place on the way from there.
_m set ["ropeStart", {
    params ["_r"];
    private _s = ropeSegments _r;
    if (_s isEqualTo [] || { isNull (_s select 0) }) exitWith { [] };
    getPosASLVisual (_s select 0)
}];

// (p1) Arms the next hook p1 fires or throws: a one-shot Fired handler for agh_ammo_hook keeps,
// in acc_m17_shot, "fire" [tick, the hook's position ASL as it leaves, its velocity, magazine,
// weapon, p1's feet ASL], "rows" each drawn frame of its flight [tick, hook ASL, velocity, the loose
// rope this machine has on the hook (agh_looseRope) as [its two ends ASL, its length, where this
// machine draws it to start ASL ("ropeStart")] or [],
// and in "rope" the rope object itself, the bare hook it draws: [model,
// its eye ASL, vectorDir, vectorUp] of the nearest "bareHooks" within 50 m,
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
            private _bare = ([_pos, 50] call ((call skd_lib_acceptance_m17) get "bareHooks")) select { !isObjectHidden _x };
            private _b = if (_bare isEqualTo []) then { [] } else { private _o = _bare select 0; [(getModelInfo _o) select 0, [_o] call ((call skd_lib_acceptance_m17) get "bareEye"), vectorDirVisual _o, vectorUpVisual _o] };
            // The loose rope this machine has on the hook (agh_looseRope, the game's rope object,
            // spec/07, section 6.4): [its two ends ASL, its length, "ropeStart"], or [] with none.
            private _r = _p getVariable ["agh_looseRope", objNull];
            private _ri = [];
            if (_r isEqualType objNull && { !isNull _r }) then {
                acc_m17_shot set ["rope", _r];
                _ri = [(ropeEndPosition _r) apply { AGLToASL _x }, ropeLength _r, [_r] call ((call skd_lib_acceptance_m17) get "ropeStart")];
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
        if (!isNil "acc_m17_oneFiredEh") then { player removeEventHandler ["Fired", acc_m17_oneFiredEh]; acc_m17_oneFiredEh = nil };
        if (!isNil "acc_m17_oneEh") then { removeMissionEventHandler ["Draw3D", acc_m17_oneEh]; acc_m17_oneEh = nil };
        if (!isNil "acc_m17_catchEh") then { removeMissionEventHandler ["Draw3D", acc_m17_catchEh]; acc_m17_catchEh = nil };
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

// (body) Puts the player of _who, healed and still, at _at (x, y on the ground), facing _dir,
// and waits until the server has it there. Where skd_fnc_place also waits for the server to see
// the facing, this waits for the place alone: a second player's game window can hold the focus
// on this machine, where the mouse turns its unit (tests/acceptance/docs/m17-suite.md, "The second
// player and the late joiner").
_m set ["putAt", {
    params ["_who", "_at", ["_dir", 0]];
    private _u = [_who] call skd_fnc_player;
    [_who, { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    [_who, { call ((call skd_lib_acceptance_m00) get "standing") }, format ["%1 is on its feet before it is put", _who], 15] call skd_fnc_waitUntil;
    private _p = [_at select 0, _at select 1, getTerrainHeightASL [_at select 0, _at select 1]];
    [_who, { params ["_p", "_dir"]; player setVelocity [0, 0, 0]; player setDir _dir; player setPosASL _p; true }, [_p, _dir]] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 0.2 }, format ["the server has %1 where it is put", _who], 10, [_u, _p]] call skd_fnc_waitUntil;
    [_who, { vectorMagnitude velocity player < 0.05 }, format ["%1 stands still where it is put", _who], 10] call skd_fnc_waitUntil;
}];

_m
