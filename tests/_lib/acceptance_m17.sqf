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

// (any) From the frames of a hook in flight as [where the rope is drawn to start, its end by
// ropeEndPosition], both ASL, in order, the first in which the machine draws the rope, or -1. The
// engine draws a rope in flight some 0.1 s of its travel behind that end, on the way the end came
// (spec/04, section 1, "The loose rope as a check reads it"; docs/thrown-hook.md, "In flight": up to
// 4.2 m for the gun's hook). So a place further than 5 m from the end, or more than 0.5 m off the
// way from the rope's first end to this one, is no place on the rope but the map's origin or one on
// the way from there, which crosses the scene in a frame.
_m set ["firstDrawn", {
    params ["_rows"];
    if (_rows isEqualTo []) exitWith { -1 };
    private _p0 = (_rows select 0) select 1;
    _rows findIf {
        _x params ["_start", "_end"];
        _start isNotEqualTo [] && { (_start distance _end) <= 5 && { (_start distance _p0) + (_start distance _end) - (_p0 distance _end) <= 0.5 } }
    }
}];

// (p1) Watches the hooks a player sees from the next hook p1 throws or fires until _secs s later, in
// every frame p1's machine draws: acc_m17_one rows [tick, the hooks shown within 60 m of the hook's last place as
// [kind, place ASL], where the loose rope is drawn to start or [], the rope's end by ropeEndPosition
// or [], whether the projectile is there]. A kind is "fly", the bare hook in flight
// (agh_hook_flying), "lip", any other object of a bare hook's model, or "missed", the missed or
// falling hook (agh_hook_holder, agh_hook_falling). A bare hook's place is its eye ("bareEye"), a missed hook's its origin. An
// object hidden on this machine is not shown. The touch is kept in acc_m17_oneTouch [tick, place].
_m set ["oneWatch", {
    params [["_secs", 6]];
    acc_m17_one = [];
    acc_m17_oneSecs = _secs;
    acc_m17_oneTouch = [];
    acc_m17_oneRope = objNull;
    if (!isNil "acc_m17_oneFiredEh") then { player removeEventHandler ["Fired", acc_m17_oneFiredEh] };
    acc_m17_oneFiredEh = player addEventHandler ["Fired", {
        params ["", "", "", "", "_ammo", "", "_proj"];
        if !(_ammo isEqualTo "agh_ammo_hook") exitWith {};
        player removeEventHandler ["Fired", _thisEventHandler];
        acc_m17_oneFiredEh = nil;
        acc_m17_oneProj = _proj;
        acc_m17_oneAt = getPosASL _proj;
        acc_m17_oneT0 = diag_tickTime;
        {
            _x params ["_ev", "_i"];
            _proj addEventHandler [_ev, compile format ["if (acc_m17_oneTouch isEqualTo []) then { acc_m17_oneTouch = [diag_tickTime, %1] }", _i]];
        } forEach [["HitPart", "_this select 3"], ["Deflected", "_this select 1"], ["Deleted", "getPosASL (_this select 0)"]];
        if (!isNil "acc_m17_oneEh") then { removeMissionEventHandler ["Draw3D", acc_m17_oneEh] };
        acc_m17_oneEh = addMissionEventHandler ["Draw3D", {
            if (diag_tickTime > acc_m17_oneT0 + acc_m17_oneSecs || { count acc_m17_one > 3000 }) exitWith { removeMissionEventHandler ["Draw3D", _thisEventHandler]; acc_m17_oneEh = nil };
            if (!isNull acc_m17_oneProj) then {
                acc_m17_oneAt = getPosASLVisual acc_m17_oneProj;
                private _r = acc_m17_oneProj getVariable ["agh_looseRope", objNull];
                if (_r isEqualType objNull && { !isNull _r }) then { acc_m17_oneRope = _r };
            };
            acc_m17_one pushBack [
                diag_tickTime,
                [acc_m17_oneAt, 60] call ((call skd_lib_acceptance_m17) get "hooksShown"),
                if (isNull acc_m17_oneRope) then { [] } else { [acc_m17_oneRope] call ((call skd_lib_acceptance_m17) get "ropeStart") },
                if (isNull acc_m17_oneRope) then { [] } else { AGLToASL ((ropeEndPosition acc_m17_oneRope) select 0) },
                !isNull acc_m17_oneProj
            ];
        }];
    }];
    true
}];

// (any machine with a player) The hooks this machine shows within _radius m of _pos ASL, as
// "oneWatch" says: [kind, place ASL] each.
_m set ["hooksShown", {
    params ["_pos", "_radius"];
    private _lib = call skd_lib_acceptance_m17;
    private _fly = [_pos, _radius] call (_lib get "bareHooks");
    private _lip = (allSimpleObjects []) select { ((getModelInfo _x) select 0) in ["hook_bare.p3d", "hook_bare_fly.p3d"] && { (_x distance (ASLToAGL _pos)) <= _radius } };
    private _missed = ((allMissionObjects "agh_hook_holder") + (allMissionObjects "agh_hook_falling")) select { (_x distance (ASLToAGL _pos)) <= _radius };
    ((_fly select { !isObjectHidden _x }) apply { ["fly", [_x] call (_lib get "bareEye")] })
    + (((_lip - _fly) select { !isObjectHidden _x }) apply { ["lip", [_x] call (_lib get "bareEye")] })
    + ((_missed select { !isObjectHidden _x }) apply { ["missed", getPosASLVisual _x] })
}];

// (p1) Ends "oneWatch" and reads it, as [key, value] pairs: "rows" from the first with a hook shown;
// "drawnAfter" how long after that the rope is first drawn, s; "not1" the rows of those with none or more than one hook shown, [s after the touch, hooks];
// "kinds" the kinds shown, in the order first shown; "flyLast" the last row that shows the hook in
// flight [s after the touch, its place, m from the touch]; "next" the first row after it [s after
// the touch, hooks]; "gap" from the one place to the other, m; "short" how far "flyLast" was from
// the touch beyond what the hook, at the speed the machine drew it last, flies until the next row, m; "apart" the most the hook in flight
// was from where the rope is drawn to start in the rows that draw it, m, with "apartRow"; "back" the
// most a row draws the hook in flight nearer to where it left than a row before it, m; "early" the
// rows before the touch that show another kind; "after" each row from 0.1 s before the touch until
// 0.8 s after it [s, hooks, drawn start, end].
_m set ["oneRead", {
    if (!isNil "acc_m17_oneEh") then { removeMissionEventHandler ["Draw3D", acc_m17_oneEh]; acc_m17_oneEh = nil };
    private _i = acc_m17_one findIf { (_x select 1) isNotEqualTo [] };
    if (_i < 0 || { acc_m17_oneTouch isEqualTo [] }) exitWith { [["rows", 0]] };
    acc_m17_oneTouch params ["_tt", "_at"];
    private _rows = acc_m17_one select [_i, count acc_m17_one];
    private _kinds = [];
    { { _kinds pushBackUnique (_x select 0) } forEach (_x select 1) } forEach _rows;
    private _isFly = { ((_this select 1) findIf { (_x select 0) isEqualTo "fly" }) >= 0 };
    private _flyAt = { private _h = _this select 1; (_h select (_h findIf { (_x select 0) isEqualTo "fly" })) select 1 };
    private _last = -1;
    { if (_x call _isFly) then { _last = _forEachIndex } } forEach _rows;
    private _flying = _rows select { _x call _isFly };
    if (_last < 0) exitWith { [["rows", count _rows], ["kinds", _kinds]] };
    private _from = (_flying select 0) call _flyAt;
    private _roped = _flying select { (_x select 3) isNotEqualTo [] };
    private _fd = [_roped apply { [_x select 2, _x select 3] }] call ((call skd_lib_acceptance_m17) get "firstDrawn");
    private _tDrawn = if (_fd < 0) then { 1e12 } else { (_roped select _fd) select 0 };
    private _far = 0; private _back = 0; private _apart = 0; private _apartRow = [];
    // "step": the longer of the hook's last two steps forward before it went back the furthest.
    private _step = 0; private _s1 = 0; private _s2 = 0; private _gone = 0;
    {
        private _p = _x call _flyAt;
        private _g = _p distance2D _from;
        if (_far - _g > _back) then { _back = _far - _g; _step = _s1 max _s2 };
        if (_g > _gone) then { _s2 = _s1; _s1 = _g - _gone };
        _gone = _g;
        _far = _far max _g;
        if ((_x select 0) >= _tDrawn && { (_x select 2) isNotEqualTo [] }) then {
            private _d = _p distance (_x select 2);
            if (_d > _apart) then { _apart = _d; _apartRow = [(_x select 0) - _tt, _p, _x select 2, _x select 3] };
        };
    } forEach _flying;
    private _lastRow = _rows select _last;
    private _place = _lastRow call _flyAt;
    private _next = _rows param [_last + 1, []];
    // A machine that draws no frame for a while cannot show where the hook comes in: what the hook
    // flies in that time counts as flown.
    private _flown = 0;
    if (_last > 0 && { _next isNotEqualTo [] } && { (_rows select (_last - 1)) call _isFly }) then {
        private _before = _rows select (_last - 1);
        _flown = (_place distance (_before call _flyAt)) * ((_next select 0) - (_lastRow select 0)) / (((_lastRow select 0) - (_before select 0)) max 0.001);
    };
    [
        ["rows", count _rows], ["drawnAfter", _tDrawn - ((_flying select 0) select 0)],
        ["not1", (_rows select { count (_x select 1) != 1 }) apply { [(_x select 0) - _tt, _x select 1] }],
        ["kinds", _kinds],
        ["flyLast", [(_lastRow select 0) - _tt, _place, _place distance _at]],
        ["next", if (_next isEqualTo []) then { [] } else { [(_next select 0) - _tt, _next select 1] }],
        ["gap", if (_next isEqualTo [] || { (_next select 1) isEqualTo [] }) then { -1 } else { _place distance (((_next select 1) select 0) select 1) }],
        ["short", (_place distance _at) - _flown],
        ["apart", _apart], ["apartRow", _apartRow], ["back", _back], ["step", _step],
        ["early", { (_x select 0) < _tt && { ((_x select 1) findIf { (_x select 0) isNotEqualTo "fly" }) >= 0 } } count _rows],
        ["touch", _at],
        ["after", (_rows select { (_x select 0) - _tt > -0.1 && { (_x select 0) - _tt < 0.8 } }) apply { [(round (((_x select 0) - _tt) * 1000)) / 1000, _x select 1, _x select 2, _x select 3] }]
    ]
}];

// (any machine with a player) For DEF-07's second player and late joiner: watches, in every frame
// this machine draws, for _secs s, the hook in flight it draws (the bare hook, "bareHooks" within
// 300 m of its player, read at its eye) and the game's ropes it has hanging from agh_loose_end objects (spec/07, sections
// 6.1 and 6.4), each read where this machine draws it to start ("ropeStart"). acc_m17_lw rows:
// [tick, bare hooks drawn, from the first bare hook to the nearest rope's drawn start, m (-1 with no
// bare hook or no rope), the ropes drawn to start within 1 m of that bare hook, their lengths, the most ropes on one end object, the
// ropes on every end object, the first bare hook's drawn position ASL or [], the nearest rope's
// length (-1 for none), the bare hooks this machine has but hides]. A hidden bare hook is not one
// this machine draws: every machine but the thrower's shows it from the first frame it draws the
// rope there, and hides it until then (docs/thrown-hook.md, "The loose rope").
_m set ["looseWatch", {
    params [["_secs", 20]];
    acc_m17_lw = [];
    acc_m17_lwEnd = diag_tickTime + _secs;
    if (!isNil "acc_m17_lwEh") then { removeMissionEventHandler ["Draw3D", acc_m17_lwEh] };
    acc_m17_lwEh = addMissionEventHandler ["Draw3D", {
        if (diag_tickTime > acc_m17_lwEnd || { count acc_m17_lw > 3000 }) exitWith { removeMissionEventHandler ["Draw3D", _thisEventHandler]; acc_m17_lwEh = nil };
        private _all = [getPosASL player, 300] call ((call skd_lib_acceptance_m17) get "bareHooks");
        private _bare = _all select { !isObjectHidden _x };
        private _ropes = [];
        private _most = 0;
        { private _rs = ropes _x; _most = _most max (count _rs); _ropes append _rs } forEach (allMissionObjects "agh_loose_end");
        private _nearest = -1;
        private _nearestLen = -1;
        private _near = [];
        private _b = if (_bare isEqualTo []) then { [] } else { [_bare select 0] call ((call skd_lib_acceptance_m17) get "bareEye") };
        if (_bare isNotEqualTo [] && { _ropes isNotEqualTo [] }) then {
            {
                private _start = [_x] call ((call skd_lib_acceptance_m17) get "ropeStart");
                if (_start isNotEqualTo []) then {
                    private _d = _start distance _b;
                    if (_nearest < 0 || { _d < _nearest }) then { _nearest = _d; _nearestLen = (round ((ropeLength _x) * 100)) / 100 };
                    if (_d <= 1) then { _near pushBack ((round ((ropeLength _x) * 100)) / 100) };
                };
            } forEach _ropes;
        };
        acc_m17_lw pushBack [diag_tickTime, count _bare, _nearest, count _near, _near, _most, count _ropes, _b, _nearestLen, (count _all) - (count _bare)];
    }];
    true
}];

// (that machine) Ends "looseWatch" and reads it, as [key, value] pairs: "rows"; "drawn" rows with
// a bare hook drawn; "fly" of those, the rows in flight: the bare hook drawn more than 0.01 m from
// where the row before drew it ("in flight", spec/04, section 1); "withRope" of those, rows with a
// rope; "worst" the farthest the nearest rope's drawn start lay from the drawn bare hook in a row in
// flight with both, m; "worstRow" that row; "over" the rows in flight where it lay beyond 0.3 m;
// "firstFly" and "firstRope" the ticks of the first row in flight and of the first with a rope;
// "near" the least and the most ropes within 1 m of the bare hook in a row in flight; "lengths"
// the lengths of the nearest rope in the rows in flight with one; "most" the most ropes on one end object in any row; "series" each
// row with a bare hook drawn as [s from the first, the nearest rope's drawn start m, in flight]; "hidden"
// the rows in which this machine had a bare hook but drew none.
_m set ["looseRead", {
    if (!isNil "acc_m17_lwEh") then { removeMissionEventHandler ["Draw3D", acc_m17_lwEh]; acc_m17_lwEh = nil };
    private _drawn = acc_m17_lw select { (_x select 1) > 0 };
    private _prev = [];
    private _fly = [];
    private _series = [];
    private _t0 = if (_drawn isEqualTo []) then { 0 } else { (_drawn select 0) select 0 };
    {
        private _b = _x select 7;
        private _moving = _prev isNotEqualTo [] && { (_b distance _prev) > 0.01 };
        if (_moving) then { _fly pushBack _x };
        _series pushBack [(round (((_x select 0) - _t0) * 1000)) / 1000, (round ((_x select 2) * 100)) / 100, _moving];
        _prev = _b;
    } forEach _drawn;
    private _with = _fly select { (_x select 2) >= 0 };
    private _worst = -1; private _worstRow = [];
    { if ((_x select 2) > _worst) then { _worst = _x select 2; _worstRow = _x } } forEach _with;
    private _lens = [];
    { _lens pushBackUnique (_x select 8) } forEach _with;
    private _nears = _fly apply { _x select 3 };
    [
        ["rows", count acc_m17_lw], ["drawn", count _drawn], ["fly", count _fly], ["withRope", count _with], ["worst", _worst], ["worstRow", _worstRow],
        ["over", { (_x select 2) > 0.3 } count _with], ["series", _series],
        ["firstFly", if (_fly isEqualTo []) then { -1 } else { (_fly select 0) select 0 }],
        ["firstRope", if (_with isEqualTo []) then { -1 } else { (_with select 0) select 0 }],
        ["near", if (_nears isEqualTo []) then { [] } else { [selectMin _nears, selectMax _nears] }],
        ["lengths", _lens],
        ["most", selectMax ([0] + (acc_m17_lw apply { _x select 5 }))],
        ["hidden", { (_x select 1) == 0 && { (_x param [9, 0]) > 0 } } count acc_m17_lw]
    ]
}];

// (any machine with a player) Watches a catch in every frame this machine draws, for _secs s from
// now, around _at ASL, with no other rope up: acc_m17_catch rows [tick, the hooks it shows
// ("hooksShown"), the loose ropes it has (the ropes of every agh_loose_end), the points of the
// hanging rope it draws (agh_ropeDrawn), the pieces of the hanging rope it shows (simple objects of
// the rope model, not hidden), whether it has the anchor's state, the rope's holder]. With _getOn
// this machine's player asks for the rope (agh_fnc_getOn) in the first frame it has the anchor.
_m set ["catchWatch", {
    params ["_at", ["_secs", 12], ["_getOn", false]];
    acc_m17_catch = [];
    acc_m17_catchAt = _at;
    acc_m17_catchEnd = diag_tickTime + _secs;
    acc_m17_catchGetOn = _getOn;
    if (!isNil "acc_m17_catchEh") then { removeMissionEventHandler ["Draw3D", acc_m17_catchEh] };
    acc_m17_catchEh = addMissionEventHandler ["Draw3D", {
        if (diag_tickTime > acc_m17_catchEnd || { count acc_m17_catch > 3000 }) exitWith { removeMissionEventHandler ["Draw3D", _thisEventHandler]; acc_m17_catchEh = nil };
        private _anchors = (allMissionObjects "agh_anchor") select { !isNil { _x getVariable "agh_holder" } };
        private _loose = 0;
        { _loose = _loose + count ((ropes _x) select { !isNull _x }) } forEach (allMissionObjects "agh_loose_end");
        private _points = 0;
        { _points = _points + count (_x getVariable ["agh_ropeDrawn", []]) } forEach _anchors;
        acc_m17_catch pushBack [
            diag_tickTime,
            [acc_m17_catchAt, 60] call ((call skd_lib_acceptance_m17) get "hooksShown"),
            _loose,
            _points,
            { !isObjectHidden _x && { "rope.p3d" in toLower ((getModelInfo _x) select 1) } } count (allSimpleObjects []),
            _anchors isNotEqualTo [],
            if (_anchors isEqualTo []) then { objNull } else { (_anchors select 0) getVariable ["agh_holder", objNull] }
        ];
        if (acc_m17_catchGetOn && { _anchors isNotEqualTo [] }) then {
            acc_m17_catchGetOn = false;
            [player, _anchors select 0] call agh_fnc_getOn;
        };
    }];
    true
}];

// (that machine) Ends "catchWatch" and reads it, as [key, value] pairs: "rows"; "loose" whether a
// loose rope was there; "shownAt" the tick of the first row that draws the hanging rope, or -1, and
// "anchorAt" of the first with the anchor's state; "waited" the rows with the anchor and no hanging
// rope drawn; "both" and "neither" the rows, from the first loose rope on, with the loose and the
// hanging rope or with none, and "bothFor" and "neitherFor" their longest stretch, s; "piecesWaiting"
// the most pieces of a hanging rope shown before "shownAt", "piecesShown" those in its row and
// "piecesEnd" in the last; "lipBefore" the rows before it that show a hook on a lip, "hooksShown" the
// kinds of hook in its row; "not1" the rows from the first with a hook that show none or more than
// one; "holdAt" the tick of the first row with a holder, or -1, and "heldUndrawn" the rows with a
// holder and no hanging rope drawn; "around" the rows from 0.3 s before "shownAt" to 0.1 s after it
// [s from it, kinds of hook, loose ropes, points, pieces, anchor, held].
_m set ["catchRead", {
    if (!isNil "acc_m17_catchEh") then { removeMissionEventHandler ["Draw3D", acc_m17_catchEh]; acc_m17_catchEh = nil };
    private _rows = acc_m17_catch;
    private _longest = {
        params ["_rows", "_bad"];
        private _best = 0; private _from = -1;
        { if (_x call _bad) then { if (_from < 0) then { _from = _x select 0 }; _best = _best max ((_x select 0) - _from) } else { _from = -1 } } forEach _rows;
        _best
    };
    private _tick = { params ["_i"]; if (_i < 0) then { -1 } else { (_rows select _i) select 0 } };
    private _l = _rows findIf { (_x select 2) > 0 };
    private _s = _rows findIf { (_x select 3) > 0 };
    private _h = _rows findIf { (_x select 1) isNotEqualTo [] };
    private _after = if (_l < 0) then { [] } else { _rows select [_l, count _rows] };
    private _before = if (_s < 0) then { _rows } else { _rows select [0, _s] };
    private _hooked = if (_h < 0) then { [] } else { _rows select [_h, count _rows] };
    private _isBoth = { (_this select 2) > 0 && { (_this select 3) > 0 } };
    private _isNeither = { (_this select 2) == 0 && { (_this select 3) == 0 } };
    private _shownAt = [_s] call _tick;
    [
        ["rows", count _rows], ["loose", _l >= 0], ["shownAt", _shownAt],
        ["anchorAt", [_rows findIf { _x select 5 }] call _tick],
        ["waited", { (_x select 5) && { (_x select 3) == 0 } } count _rows],
        ["both", { _x call _isBoth } count _after], ["neither", { _x call _isNeither } count _after],
        ["bothFor", [_after, _isBoth] call _longest], ["neitherFor", [_after, _isNeither] call _longest],
        ["piecesWaiting", selectMax ([0] + (_before apply { _x select 4 }))],
        ["piecesShown", if (_s < 0) then { 0 } else { (_rows select _s) select 4 }],
        ["piecesEnd", if (_rows isEqualTo []) then { 0 } else { (_rows select (count _rows - 1)) select 4 }],
        ["lipBefore", { ((_x select 1) findIf { (_x select 0) isEqualTo "lip" }) >= 0 } count _before],
        ["hooksShown", if (_s < 0) then { [] } else { ((_rows select _s) select 1) apply { _x select 0 } }],
        ["not1", { count (_x select 1) != 1 } count _hooked],
        ["holdAt", [_rows findIf { !isNull (_x select 6) }] call _tick],
        ["heldUndrawn", { !isNull (_x select 6) && { (_x select 3) == 0 } } count _rows],
        ["around", (_rows select { (_x select 0) > _shownAt - 0.3 && { (_x select 0) < _shownAt + 0.1 } }) apply { [(round (((_x select 0) - _shownAt) * 1000)) / 1000, (_x select 1) apply { _x select 0 }, _x select 2, _x select 3, _x select 4, _x select 5, !isNull (_x select 6)] }]
    ]
}];

_m
