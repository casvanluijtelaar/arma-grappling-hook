// SPDX-License-Identifier: GPL-2.0-or-later
// The test developer's helpers of M07, compiled on every machine as skd_lib_acceptance_m07.
// `call skd_lib_acceptance_m07` returns a HashMap of code: how p1 loads and fires the 40mm round and
// walks up to an edge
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

// p1 loads the weapon muzzle _muzzle in hand with the game's reload and pulls the trigger in every frame from the round
// being in, so it fires in the first frame the game lets it, and nothing of the shot is touched: no aim is set. Returns
// [the magazine fired, the gestures played from the load until 1 s after the shot, s from the round being in until the
// shot, its speed in the frame after it left, m/s, and how far off the way p1 looks it went, degrees].
_m set ["snap", {
    params ["_muzzle"];
    [{ if (!isNil "acc_m07_snapEh") then { removeMissionEventHandler ["EachFrame", acc_m07_snapEh]; acc_m07_snapEh = nil }; if (!isNil "acc_m07_firedEh") then { player removeEventHandler ["Fired", acc_m07_firedEh]; acc_m07_firedEh = nil } }, [], "p1"] call skd_fnc_cleanup;
    ["p1", {
        params ["_mz"];
        private _own = configFile >> "CfgWeapons" >> currentWeapon player;
        if (isClass (_own >> _mz)) then { _own = _own >> _mz };
        private _mode = (getArray (_own >> "modes")) param [0, "this"];
        acc_m07_mz = [_mz, if (_mode isEqualTo "this") then { _mz } else { _mode }];
        acc_m07_snap = createHashMapFromArray [["gestures", []], ["in", -1], ["fired", -1], ["asked", -1]];
        acc_m07_firedEh = player addEventHandler ["Fired", {
            params ["", "", "", "", "", "_mag", "_proj"];
            player removeEventHandler ["Fired", _thisEventHandler];
            acc_m07_firedEh = nil;
            acc_m07_snap set ["mag", _mag];
            acc_m07_snap set ["fired", diag_tickTime];
            acc_m07_snap set ["proj", _proj];
            acc_m07_snap set ["looks", (AGLToASL positionCameraToWorld [0, 0, 1]) vectorDiff (AGLToASL positionCameraToWorld [0, 0, 0])];
        }];
        acc_m07_snapEh = addMissionEventHandler ["EachFrame", {
            private _s = acc_m07_snap;
            private _gesture = toLower gestureState player;
            (_s get "gestures") pushBackUnique _gesture;
            if ((_s get "fired") >= 0) exitWith {
                private _p = _s get "proj";
                if (!isNull _p && { !("velocity" in _s) } && { vectorMagnitude velocity _p > 1 }) then { _s set ["velocity", velocity _p] };
                if (diag_tickTime > (_s get "fired") + 1) then { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m07_snapEh = nil; _s set ["done", true] };
            };
            if ((player ammo (acc_m07_mz select 0)) == 1) exitWith {
                if ((_s get "in") < 0) then { _s set ["in", diag_tickTime] };
                player forceWeaponFire acc_m07_mz;
            };
            // The reload key pressed again while the game passes over it.
            if (diag_tickTime > (_s get "asked") + 1.5 && { (_gesture find "reload") < 0 }) then { _s set ["asked", diag_tickTime]; reload player };
        }];
        true
    }, [_muzzle]] call skd_fnc_on;
    ["p1", { "done" in acc_m07_snap }, format ["p1 loads the %1 and fires it at once", _muzzle], 15] call skd_fnc_waitUntil;
    private _r = ["p1", {
        private _v = acc_m07_snap getOrDefault ["velocity", [0, 0, 0]];
        [acc_m07_snap get "mag", acc_m07_snap get "gestures", (acc_m07_snap get "fired") - (acc_m07_snap get "in"), vectorMagnitude _v, acos (((vectorNormalized _v) vectorDotProduct (vectorNormalized (acc_m07_snap get "looks"))) min 1 max -1)]
    }] call skd_fnc_on;
    [format ["%1 fired as soon as it was loaded: [magazine, gestures, s after the load, m/s, degrees off the view]", _muzzle], _r] call skd_fnc_evidence;
    _r
}];

// Holds of a "snap" _r that the weapon fired the magazine _mag as a weapon does: no throw is played, and it leaves where p1 looks.
_m set ["firedNotThrown", {
    params ["_r", "_mag", "_what"];
    [_r select 0, "==", _mag, format ["%1: it leaves", _what]] call skd_fnc_expect;
    [(_r select 1) select { ("throw" in _x) || { "grenade" in _x } }, "==", [], format ["%1: p1 plays no throw", _what]] call skd_fnc_expect;
    // The frame after it leaves has gravity in it, some 0.4 degrees of a round at 22 m/s.
    [_r select 4, "<", 2, format ["%1: it leaves where p1 looks, degrees off", _what]] call skd_fnc_expect;
}];

// p1, unarmed and standing, walks on its own feet the way it faces, north or south, until it has come to y = _y, and
// stops. Every frame until 1.5 s after the stop is kept in acc_m07_walk: [s from the stop, y, whether each title of
// _titles is offered]. Returns the rows.
_m set ["walkTo", {
    params ["_y", "_titles"];
    [{ if (!isNil "acc_m07_walkEh") then { removeMissionEventHandler ["EachFrame", acc_m07_walkEh]; acc_m07_walkEh = nil } }, [], "p1"] call skd_fnc_cleanup;
    ["p1", {
        params ["_y", "_titles"];
        acc_m07_walk = [];
        acc_m07_walkArgs = [_y, _titles, (cos getDir player) > 0];
        acc_m07_walkStop = -1;
        acc_m07_walkEh = addMissionEventHandler ["EachFrame", {
            acc_m07_walkArgs params ["_y", "_titles", "_north"];
            private _at = (getPosASL player) select 1;
            acc_m07_walk pushBack [diag_tickTime, _at, _titles apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") }];
            if (acc_m07_walkStop < 0) then {
                if ((_north && { _at >= _y }) || { !_north && { _at <= _y } }) then {
                    acc_m07_walkStop = diag_tickTime;
                    player playMoveNow "AmovPercMstpSnonWnonDnon";
                } else {
                    if ((toLower animationState player) isNotEqualTo "amovpercmwlksnonwnondf") then { player playMoveNow "AmovPercMwlkSnonWnonDf" };
                };
            };
            if (acc_m07_walkStop >= 0 && { diag_tickTime > acc_m07_walkStop + 1.5 }) then { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m07_walkEh = nil };
        }];
        true
    }, [_y, _titles]] call skd_fnc_on;
    ["p1", { isNil "acc_m07_walkEh" }, format ["p1 walks to y = %1", _y], 20] call skd_fnc_waitUntil;
    ["p1", { acc_m07_walk apply { [(_x select 0) - acc_m07_walkStop, _x select 1, _x select 2] } }] call skd_fnc_on
}];

_m
