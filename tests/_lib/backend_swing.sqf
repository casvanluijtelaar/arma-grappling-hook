// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The backend's helpers for the climber's swing (docs/testing.md, "The backend's checks"). Compiled on every
// machine as skd_lib_backend_swing; `call skd_lib_backend_swing` defines bk_swing on the machine that calls it
// and returns it, a HashMap of code. Every helper runs where the climber is local, inside code sent there,
// unless it says "body". They read the hold, agh_climb_hold, which the climber's machine keeps.

bk_swing = createHashMapFromArray [
    // number call r: rounded to the centimetre.
    ["r", { round (_this * 100) / 100 }],
    ["r3", { round (_this * 1000) / 1000 }],

    // [unit, anchor, ceiling] call getOn: gets on from where the unit stands and waits until it is held.
    ["getOn", {
        params ["_u", "_a", ["_ceiling", 10]];
        [_u, _a] call agh_fnc_getOn;
        private _t = diag_tickTime;
        waitUntil { !isNil "agh_climb_hold" && { (_u getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF" } || { diag_tickTime - _t > _ceiling } };
        !isNil "agh_climb_hold"
    }],

    // [unit, len, speed] call toLen: climbs up or down at the speed, set for the climb only, until the length
    // of rope above the hip is len, then holds and waits until the climber is at rest. Returns the length.
    ["toLen", {
        params ["_u", "_len", ["_speed", 2]];
        if (isNil "agh_climb_hold") exitWith { -1 };
        private _up = agh_speedUp;
        private _down = agh_speedDown;
        agh_speedUp = _speed;
        agh_speedDown = _speed;
        _len = (_len max ((agh_climb_hold get "lenTop") + 0.001)) min ((agh_climb_hold get "lenMax") - 0.001);
        bk_swingLen = _len;
        private _dirUp = (agh_climb_hold get "len") > _len;
        bk_swingLenEh = addMissionEventHandler ["EachFrame", {
            if (isNil "agh_climb_hold") exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; bk_swingLenEh = nil };
            private _l = agh_climb_hold get "len";
            private _in = agh_climb_hold get "input";
            if ((_in isEqualTo "up" && { _l <= bk_swingLen }) || { _in isEqualTo "down" && { _l >= bk_swingLen } }) then {
                [agh_climb_hold get "unit", "none"] call agh_fnc_setClimbInput;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                // A handler gone by itself is forgotten, so cleanup removes no other handler given its number again.
                bk_swingLenEh = nil;
            };
        }];
        [_u, ["down", "up"] select _dirUp] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { (agh_climb_hold get "input") isEqualTo "none" } || { diag_tickTime - _t > 60 } };
        agh_speedUp = _up;
        agh_speedDown = _down;
        _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { agh_climb_hold get "atRest" } || { diag_tickTime - _t > 20 } };
        if (isNil "agh_climb_hold") exitWith { -1 };
        agh_climb_hold get "len"
    }],

    // [seconds] call waitGame: waits that long in game time, with a ceiling of three times it in real time.
    ["waitGame", {
        params ["_s"];
        private _g = time;
        private _t = diag_tickTime;
        waitUntil { time - _g >= _s || { diag_tickTime - _t > 3 * _s + 5 } };
        true
    }],

    // [] call cleanup (body): registers on the machines with a player what ends a hold and a climb to a length.
    ["cleanup", {
        {
            [{
                if (!isNil "bk_swingLenEh") then { removeMissionEventHandler ["EachFrame", bk_swingLenEh]; bk_swingLenEh = nil };
                if (!isNil "agh_climb_hold") then { [agh_climb_hold get "unit", "removed"] call agh_fnc_holdEnd };
                player setStamina 60;
                player enableSimulation true;
            }, [], _x] call skd_fnc_cleanup;
        } forEach ((call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" });
    }]
];
bk_swing
