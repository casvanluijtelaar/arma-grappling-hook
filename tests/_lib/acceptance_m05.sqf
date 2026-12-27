// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M05, compiled on every machine as skd_lib_acceptance_m05.
// `call skd_lib_acceptance_m05` returns a HashMap of code. Written from the contract alone:
// spec/07-tech-stack.md, section 6, docs/climbing.md, "Weapons on the rope", docs/animations.md
// and US-008 (tests/acceptance/docs/m05-suite.md says how the suite uses the weapons).
//
// The scene is M00's face, 18 m high at [100, 130], its south face the plane y = 124.75, with the
// long rope placed from its top (M02's "onRope"). A climber at rest faces the face, north.
// Keys marked (body) run in a check's body; (p1) on p1's machine; (any) on any machine.

private _m = createHashMap;

// (p1) Arms p1 as a rifleman with a sidearm: the MX and the P07, each loaded, with three spare
// rifle magazines and two spare pistol magazines (M00's kit takes the spare rifle magazines away).
// A magazine goes in before its weapon, so the weapon takes it up. Returns [rifle, pistol].
_m set ["arm", {
    if (primaryWeapon player isEqualTo "") then { player addMagazine "30Rnd_65x39_caseless_mag"; player addWeapon "arifle_MX_F" };
    if (handgunWeapon player isEqualTo "") then { player addMagazine "16Rnd_9x21_Mag"; player addWeapon "hgun_P07_F" };
    while { ({ _x isEqualTo "30Rnd_65x39_caseless_mag" } count magazines player) < 3 && { player canAdd "30Rnd_65x39_caseless_mag" } } do { player addMagazine "30Rnd_65x39_caseless_mag" };
    while { ({ _x isEqualTo "16Rnd_9x21_Mag" } count magazines player) < 2 && { player canAdd "16Rnd_9x21_Mag" } } do { player addMagazine "16Rnd_9x21_Mag" };
    [primaryWeapon player, handgunWeapon player]
}];

// (any) The weapon class of kind "rfl" or "pst" that _unit carries.
_m set ["weaponOf", {
    params ["_unit", "_kind"];
    [handgunWeapon _unit, primaryWeapon _unit] select (_kind isEqualTo "rfl")
}];

// (body) p1, off the rope, takes the weapon of kind _kind in hand, as its weapon key does
// (selectWeapon, the script's stand-in for the key), and stands still with it, the game's switch
// gesture played out: no gesture named for a move ("amov...") plays, while the game's own idle
// gestures ("aidl...") may. The reset between checks can leave a switch playing, and a climber
// who gets on while it plays cannot fire on the rope (M05-003; US-008-2-4 gets on during it on
// purpose).
_m set ["takeOff", {
    params ["_kind"];
    ["p1", { player selectWeapon ([player, _this select 0] call ((call skd_lib_acceptance_m05) get "weaponOf")); true }, [_kind]] call skd_fnc_on;
    ["p1", {
        private _w = [player, _this select 0] call ((call skd_lib_acceptance_m05) get "weaponOf");
        currentWeapon player isEqualTo _w && { ((animationState player) select [0, 4]) isEqualTo "amov" } && { vectorMagnitude velocity player < 0.05 } && { ((toLower gestureState player) select [0, 4]) isNotEqualTo "amov" }
    }, format ["p1 stands with its %1 in hand, its switch played out", _kind], 15, [_kind]] call skd_fnc_waitUntil;
}];

// (p1) Starts logging each state p1 passes through and the weapon in its hands: acc_m05_states
// holds [tick, animation state, current weapon, climb state] for each change, at most 2000 rows.
_m set ["statesLog", {
    acc_m05_states = [];
    if (!isNil "acc_m05_statesEh") then { removeMissionEventHandler ["EachFrame", acc_m05_statesEh] };
    acc_m05_statesEh = addMissionEventHandler ["EachFrame", {
        private _r = [animationState player, currentWeapon player, player getVariable ["agh_climbState", "OFF"]];
        if (count acc_m05_states < 2000 && { count acc_m05_states == 0 || { ((acc_m05_states select (count acc_m05_states - 1)) select [1, 3]) isNotEqualTo _r } }) then {
            acc_m05_states pushBack ([diag_tickTime] + _r);
        };
    }];
    true
}];

// (p1) Ends the state log and returns it.
_m set ["statesStop", {
    if (!isNil "acc_m05_statesEh") then { removeMissionEventHandler ["EachFrame", acc_m05_statesEh] };
    acc_m05_statesEh = nil;
    acc_m05_states
}];

// (body) p1, on the rope and holding still, switches to the weapon of kind _kind as its weapon
// key does (selectWeapon), and US-008 criterion 2's switch holds: within 6 s it holds that weapon
// up, in the mod's weapon-up state of it (agh_rope_rfl or agh_rope_pst, docs/climbing.md), on the
// rope all the way, and it went through the mod's switch states (docs/animations.md).
_m set ["switchOn", {
    params ["_kind"];
    ["p1", { call ((call skd_lib_acceptance_m05) get "statesLog") }] call skd_fnc_on;
    ["p1", { player selectWeapon ([player, _this select 0] call ((call skd_lib_acceptance_m05) get "weaponOf")); true }, [_kind]] call skd_fnc_on;
    private _ok = ["p1", {
        private _w = [player, _this select 0] call ((call skd_lib_acceptance_m05) get "weaponOf");
        currentWeapon player isEqualTo _w && { animationState player isEqualTo ("agh_rope_" + (_this select 0)) }
    }, format ["p1 switches to its %1 on the rope and holds it up", _kind], 6, [_kind]] call skd_fnc_tryWaitUntil;
    private _log = ["p1", { call ((call skd_lib_acceptance_m05) get "statesStop") }] call skd_fnc_on;
    [format ["the switch to the %1: [tick, state, weapon, climb state] at each change", _kind], _log] call skd_fnc_evidence;
    [_ok, "==", true, format ["p1 switches to its %1 on the rope and holds it up in agh_rope_%1 within 6 s", _kind]] call skd_fnc_expect;
    [_log findIf { (_x select 3) isEqualTo "OFF" }, "==", -1, "p1 stays on the rope through the switch"] call skd_fnc_expect;
    private _via = ["agh_rope_pst_rfl", "agh_rope_rfl_pst"] select (_kind isEqualTo "pst");
    [_log findIf { ((_x select 1) select [0, count _via]) isEqualTo _via }, ">=", 0, format ["the switch goes through the mod's switch state %1", _via]] call skd_fnc_expect;
}];

// (body) p1 looks through the sights of the weapon in hand, as its sights key does (switchCamera
// "GUNNER", the script's stand-in, asked again each 0.5 s), and back. Holds that the game lets
// it: within 3 s the view is the sights'. Returns [view, state, weapon, climb state] while it looked through them.
_m set ["sights", {
    params ["_what"];
    // As a key pressed while the last move or gesture plays out, the order can be passed over: it
    // is asked again each 0.5 s, at most 6 times, 3 s in all.
    private _ok = false;
    private _asks = 0;
    while { !_ok && { _asks < 6 } } do {
        ["p1", { player switchCamera "GUNNER"; true }] call skd_fnc_on;
        _asks = _asks + 1;
        _ok = ["p1", { cameraView isEqualTo "GUNNER" }, "p1 looks through the sights", 0.5] call skd_fnc_tryWaitUntil;
    };
    [format ["the sights (%1): orders until the view was the sights'", _what], _asks] call skd_fnc_evidence;
    private _r = ["p1", { private _r = [cameraView, animationState player, currentWeapon player, player getVariable ["agh_climbState", "OFF"]]; player switchCamera "INTERNAL"; _r }] call skd_fnc_on;
    [format ["the sights (%1): [view, state, weapon, climb state]", _what], _r] call skd_fnc_evidence;
    [_ok, "==", true, format ["p1 looks through the sights of the weapon in hand (%1)", _what]] call skd_fnc_expect;
    _r
}];

// (body) p1 fires _n rounds of the weapon in hand, as its trigger does (forceWeaponFire on the
// weapon's first fire mode), asking again each 0.4 s until each round has left, at most 4 s a
// round. Returns [rounds that left, [each round's heading in degrees, from its velocity as it
// left the muzzle], ammo before, ammo after, [the climb state and the animation state as each left]].
_m set ["fire", {
    params ["_n", "_what"];
    ["p1", {
        acc_m05_shots = [];
        if (!isNil "acc_m05_firedEh") then { player removeEventHandler ["Fired", acc_m05_firedEh] };
        acc_m05_firedEh = player addEventHandler ["Fired", {
            params ["", "", "", "", "", "", "_p"];
            private _v = velocity _p;
            acc_m05_shots pushBack [(_v select 0) atan2 (_v select 1), diag_tickTime, player getVariable ["agh_climbState", "OFF"], animationState player];
        }];
        acc_m05_ammo0 = player ammo currentWeapon player;
        acc_m05_asks = [];
        true
    }] call skd_fnc_on;
    for "_i" from 1 to _n do {
        private _t = 0;
        while { _t < 10 && { (["p1", { count acc_m05_shots }] call skd_fnc_on) < _i } } do {
            ["p1", {
                private _w = currentWeapon player;
                private _modes = getArray (configFile >> "CfgWeapons" >> _w >> "modes");
                private _mode = if (_modes isEqualTo [] || { (_modes select 0) isEqualTo "this" }) then { _w } else { _modes select 0 };
                acc_m05_asks pushBack [diag_tickTime, weaponState player, animationState player, player getVariable ["agh_climbState", "OFF"], gestureState player, weaponLowered player];
                player forceWeaponFire [_w, _mode];
                true
            }] call skd_fnc_on;
            ["p1", { count acc_m05_shots >= (_this select 0) }, "the round leaves", 0.4, [_i]] call skd_fnc_tryWaitUntil;
            _t = _t + 1;
        };
    };
    private _r = ["p1", {
        player removeEventHandler ["Fired", acc_m05_firedEh];
        acc_m05_firedEh = nil;
        [count acc_m05_shots, acc_m05_shots apply { ((_x select 0) + 360) % 360 }, acc_m05_ammo0, player ammo currentWeapon player, acc_m05_shots apply { [_x select 2, _x select 3] }]
    }] call skd_fnc_on;
    [format ["fire %1 (%2): [rounds, headings, ammo before, ammo after, [climb state, state] at each]", _n, _what], _r] call skd_fnc_evidence;
    if ((_r select 0) < _n) then {
        [format ["fire %1 (%2): at each ask, [tick, weapon state, state, climb state, gesture, weapon lowered]", _n, _what], ["p1", { acc_m05_asks }] call skd_fnc_on] call skd_fnc_evidence;
    };
    [_r select 0, "==", _n, format ["p1 fires %1 rounds (%2)", _n, _what]] call skd_fnc_expect;
    _r
}];

// (body) p1 reloads the weapon in hand, as its reload key does: the game's "LoadMagazine" action
// with a spare magazine of the one in the weapon, which plays the game's reload gesture (the
// engine's `reload` reloads every weapon that is not full, the one in hand or not). The magazine
// is first set to 3 rounds; the reload is timed from the order to a full magazine. Returns the
// seconds, or -1 when the magazine is not full within 10 s.
_m set ["reload", {
    params ["_what"];
    private _full = ["p1", {
        private _w = currentWeapon player;
        private _mag = currentMagazine player;
        private _full = getNumber (configFile >> "CfgMagazines" >> _mag >> "count");
        player setAmmo [_w, 3];
        private _spare = (magazinesAmmoFull player) select { (_x select 0) isEqualTo _mag && { !(_x select 2) } };
        if (_spare isEqualTo []) exitWith { -1 };
        acc_m05_reloadAsk = [_mag, _w];
        _full
    }] call skd_fnc_on;
    [_full, ">", 0, format ["p1 carries a spare magazine for the weapon in hand (%1)", _what]] call skd_fnc_expect;
    // The game passes over the order while the unit's last move or gesture plays out, as a key
    // pressed then: it is asked again each second until the reload gesture plays, at most 5 times.
    private _asks = 0;
    private _started = false;
    while { !_started && { _asks < 5 } } do {
        ["p1", {
            acc_m05_reloadAsk params ["_mag", "_w"];
            private _s = ((magazinesAmmoFull player) select { (_x select 0) isEqualTo _mag && { !(_x select 2) } }) select 0;
            acc_m05_reload0 = diag_tickTime;
            player action ["LoadMagazine", player, player, _s select 6, _s select 5, _w, _w];
            true
        }] call skd_fnc_on;
        _asks = _asks + 1;
        _started = ["p1", { ("reload" in toLower gestureState player) || { player ammo currentWeapon player > 3 } }, "the reload starts", 1] call skd_fnc_tryWaitUntil;
    };
    [format ["the reload (%1): orders until it started", _what], _asks] call skd_fnc_evidence;
    private _ok = ["p1", { player ammo currentWeapon player == (_this select 0) }, "the magazine is full again", 10, [_full]] call skd_fnc_tryWaitUntil;
    private _r = ["p1", { [diag_tickTime - acc_m05_reload0, player ammo currentWeapon player, animationState player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
    [format ["the reload (%1): [s, ammo, state, climb state]", _what], _r] call skd_fnc_evidence;
    [_ok, "==", true, format ["p1 reloads the weapon in hand to a full magazine of %1 (%2)", _full, _what]] call skd_fnc_expect;
    [-1, _r select 0] select _ok
}];

// (any) The smallest angle between two headings, degrees.
_m set ["angle", {
    params ["_a", "_b"];
    private _d = abs ((_a - _b) % 360);
    _d min (360 - _d)
}];

// (body) The scene and the rope: M00's cleanup, p1 rested, M00's face with the long rope placed
// from its top, and p1 armed ("arm"). p1 is left standing on the top. Returns [top ASL, anchor].
_m set ["begin", {
    private _m0 = call skd_lib_acceptance_m00;
    call (_m0 get "cleanup");
    ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
    private _top = call (_m0 get "scene");
    private _anchor = [_top] call (_m0 get "putUp");
    ["p1", { call ((call skd_lib_acceptance_m05) get "arm") }] call skd_fnc_on;
    [_top, _anchor]
}];

// (body) p1, on the rope, holds still and holds the weapon of kind _kind up, within _secs s, in
// the mod's weapon-up state of it: agh_rope_<kind> with the feet on a wall, or the state named in
// _state (agh_rope_swing_<kind> with no wall at the feet; docs/climbing.md).
_m set ["expectUp", {
    params ["_kind", "_what", ["_secs", 5], ["_state", ""]];
    if (_state isEqualTo "") then { _state = "agh_rope_" + _kind };
    ["p1", {
        params ["_kind"];
        private _w = [player, _kind] call ((call skd_lib_acceptance_m05) get "weaponOf");
        [currentWeapon player isEqualTo _w, animationState player, [player] call agh_fnc_weaponKind, call ((call skd_lib_acceptance_m05) get "onRope")]
    }, "==", [true, _state, _kind, true], format ["p1 holds its %1 up on the rope, in %3 (%2): [weapon in hand, state, kind, on the rope]", _kind, _what, _state], _secs, [_kind]] call skd_fnc_expectOn;
}];

// (body) p1, on the rope at M00's face, has its feet on the wall (US-008 criterion 2, CLB-01):
// each foot's drawn joint lies within 0.3 m out from the face and no more than 0.02 m in it, the
// depth of a boot's tread. At rest facing the face they lie some 5 to 11 cm out.
_m set ["expectFeetOn", {
    params ["_what"];
    // The check's turn comes in one frame, which no mouse does, and a still pose is put for a turn
    // at most once in 0.15 s (docs/animations.md, "What other machines see of a put"): the feet
    // have 0.5 s to come to rest. The feet while p1 turns are US-008-2-5's.
    ["p1", {
        private _o = (call skd_lib_acceptance_m02) get "FY";
        (["leftfoot", "rightfoot"] findIf { private _d = _o - ((player modelToWorldVisualWorld (player selectionPosition _x)) select 1); _d > 0.3 || { _d < -0.02 } }) < 0
    }, "the feet come to rest on the wall", 0.5] call skd_fnc_tryWaitUntil;
    private _f = ["p1", {
        private _o = (call skd_lib_acceptance_m02) get "FY";
        ["leftfoot", "rightfoot"] apply { _o - ((player modelToWorldVisualWorld (player selectionPosition _x)) select 1) }
    }] call skd_fnc_on;
    [format ["the feet out from the face, m (%1): [left, right]", _what], _f] call skd_fnc_evidence;
    [(_f findIf { _x > 0.3 || { _x < -0.02 } }), "==", -1, format ["p1's feet are on the wall (%1): %2 m out", _what, _f]] call skd_fnc_expect;
}];

// (body) p1, off the rope after a leave of kind _how, holds the weapon of kind _kind: it is the
// weapon in hand, p1 is in the game's own state of that weapon (standing, or crouching with
// _crouch), and a round of it fires.
_m set ["expectHolds", {
    params ["_kind", "_how", ["_crouch", false]];
    private _acc = call skd_lib_acceptance_m05;
    ["p1", {
        params ["_kind"];
        private _w = [player, _kind] call ((call skd_lib_acceptance_m05) get "weaponOf");
        [currentWeapon player isEqualTo _w, player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])]
    }, "==", [true, "OFF", true], format ["after %1 p1 is off the rope holding its %2: [weapon in hand, climb state, no rope held]", _how, _kind], 5, [_kind]] call skd_fnc_expectOn;
    private _st = ["p1", {
        params ["_kind", "_crouch"];
        private _s = animationState player;
        ((_s select [0, 4]) isEqualTo "amov")
            && { (["w" + _kind, toLower _s] call BIS_fnc_inString) }
            && { (_s select [4, 4]) isEqualTo (["perc", "pknl"] select _crouch) }
    }, format ["after %1 p1 is in the game's own %2 state of its %3", _how, ["standing", "crouching"] select _crouch, _kind], 5, [_kind, _crouch]] call skd_fnc_tryWaitUntil;
    private _s = ["p1", { [animationState player, stance player, currentWeapon player] }] call skd_fnc_on;
    [format ["after %1: [state, stance, weapon]", _how], _s] call skd_fnc_evidence;
    [_st, "==", true, format ["after %1 p1 is in the game's own %2 state of its %3, %4", _how, ["standing", "crouching"] select _crouch, _kind, _s select 0]] call skd_fnc_expect;
    [1, format ["%1 after %2", _kind, _how]] call (_acc get "fire");
}];

// (p1) Whether p1 is on a rope: a climb state but OFF and an anchor held.
_m set ["onRope", {
    (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" && { !isNull (player getVariable ["agh_onRope", objNull]) }
}];

_m
