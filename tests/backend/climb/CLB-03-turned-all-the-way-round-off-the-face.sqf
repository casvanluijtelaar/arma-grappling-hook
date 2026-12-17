// @check CLB-03 Turned to every side of the rope against a wall, with the rifle, the sidearm and empty hands, no part of the climber's drawn body enters the wall and the rope stays at the hip
// @tags backend backend-m05 backend-climb CLB-03 CLB-14 US-008 US-072
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-03 and CLB-14 (docs/climbing.md, "Turning"). p1 hangs at rest against the stack's face, with the MX in hand,
// then the P07, then nothing, and turns round the rope 30 degrees at a time. At each turn every joint of the body
// the game draws, from the toes to the head, hands aside, less what the body reaches round it, is measured from
// the face (bodyRoom, tests/_lib/backend_weapons.sqf). The least over each whole turn is no more than 2 cm in the
// face, the depth of a boot's tread, and the rope is drawn within 5 cm of the hip. The turn and joint of the least
// are the evidence.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;

["p1 gets on with the MX in hand and hangs at rest with 8 m of rope above its hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_w"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _w] call (_k get "take")) exitWith { "not taken" };
        if !([_u, _a] call (_s get "getOn")) exitWith { "not on" };
        [_u, 8] call (_s get "toLen");
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        "on"
    }, [_p1, _a, _kit select 0], 60] call skd_fnc_on;
    [_r, "==", "on", "p1 is on the rope with the MX"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    _x params ["_name", "_weapon"];
    [format ["with %1, p1 turns all the way round, clear of the face", _name], {
        private _r = ["p1", {
            params ["_u", "_a", "_weapon"];
            private _k = call skd_lib_backend_weapons;
            private _rope = call skd_lib_backend_rope;
            private _s = call skd_lib_backend_swing;
            if (_weapon isEqualTo "") then { _u action ["SwitchWeapon", _u, _u, -1] } else { _u selectWeapon _weapon };
            private _t = diag_tickTime;
            waitUntil { currentWeapon _u isEqualTo _weapon || { diag_tickTime - _t > 10 } };
            private _rows = [];
            private _far = 0;
            for "_i" from 0 to 11 do {
                if (_i > 0) then { [_u, 30] call agh_fnc_ropeTurn };
                // The least over the second in which the pose follows the turn and comes to its rest.
                [0.8] call (_s get "waitGame");
                private _least = [9, ""];
                _t = time;
                waitUntil {
                    private _room = [_u] call (_k get "bodyRoom");
                    if (_room select 0 < _least select 0) then { _least = _room };
                    _far = _far max ([getPosASLVisual _u vectorAdd [0, 0, 1], _a getVariable ["agh_ropeDrawn", []]] call (_rope get "distLine"));
                    time - _t > 0.4
                };
                _rows pushBack [_i * 30, (_least select 0) call (_s get "r"), _least select 1, animationState _u];
            };
            [_u, 30] call agh_fnc_ropeTurn;
            [currentWeapon _u, _rows, _far call (_s get "r3"), _u getVariable ["agh_climbState", ""]]
        }, [_p1, _a, _weapon], 60] call skd_fnc_on;
        ["weapon, each turn with the least room and its joint, the rope's furthest from the hip, climb state", _r] call skd_fnc_evidence;
        _r params ["_held", "_rows", "_far", "_state"];
        [_held, "==", _weapon, format ["p1 holds %1", _name]] call skd_fnc_expect;
        [selectMin (_rows apply { _x select 1 }), ">=", -0.02, "no part of the drawn body is in the face at any turn"] call skd_fnc_expect;
        [_far, "<", 0.05, "the rope is drawn at the hip throughout"] call skd_fnc_expect;
        [_state, "in", ["HOLDING", "AT_END"], "p1 still holds on"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach [["the MX", _kit select 0], ["the P07", _kit select 1], ["nothing in hand", ""]];

["p1 lets go and retrieves the rope", {
    ["p1", { [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
