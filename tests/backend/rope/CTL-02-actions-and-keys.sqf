// @check CTL-02 Every player's unit has the rope's scroll-menu actions, the eight keys and the climb state OFF
// @tags backend backend-m00 backend-m02 backend-rope CTL-01 CTL-02 CLB-11 CLB-12 US-014
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The actions of C6 and CTL-02 and the keys of CTL-01 (spec/07-tech-stack.md, 6.3), on every machine with
// a player; none on the headless client. The keys' defaults: climb up, climb down, move left and move right
// on the player's own move keys, slide on move back with sprint, let go on Ctrl+X, climb over on Ctrl+C, push
// off on the player's own jump key, the game's GetOver (CLB-12).

call skd_lib_backend_rope;
private _players = call (bk_rope get "players");

["every player's unit has the twelve actions", {
    [_players, {
        private _titles = (actionIDs player) apply { (player actionParams _x) select 0 };
        ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope", "Climb over",
            "Climb up the rope", "Climb down the rope", "Slide down the rope", "Move left along the wall", "Move right along the wall",
            "Push off the wall"] select { !(_x in _titles) }
    }, "==", [], "no action of the mod is missing from the player's unit"] call skd_fnc_expectEach;
}] call skd_fnc_step;

["off a rope with no hook and no rope near, none of them is offered", {
    {
        private _u = [_x] call skd_fnc_player;
        [_x, { _this call (call skd_lib_backend_rope get "give") }, [_u, []]] call skd_fnc_on;
    } forEach _players;
    [_players, {
        private _offered = call skd_lib_backend_rope get "offered";
        ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope", "Climb over",
            "Climb up the rope", "Climb down the rope", "Slide down the rope", "Move left along the wall", "Move right along the wall",
            "Push off the wall"] select { [player, _x] call _offered }
    }, "==", [], "no action of the mod is offered"] call skd_fnc_expectEach;
}] call skd_fnc_step;

["the eight keys are registered under Grappling hooks with their defaults", {
    [_players, {
        private _key = {
            params ["_action", "_fallback"];
            private _keys = (actionKeys _action) select { _x < 256 };
            [_fallback, _keys select 0] select (_keys isNotEqualTo [])
        };
        private _none = [false, false, false];
        private _names = ["agh_climbUp", "agh_climbDown", "agh_slide", "agh_letGo", "agh_climbOver", "agh_moveLeft", "agh_moveRight", "agh_pushOff"];
        private _want = [
            [["MoveForward", 17] call _key, _none], [["MoveBack", 31] call _key, _none], [["MoveBack", 31] call _key, [true, false, false]],
            [45, [false, true, false]], [46, [false, true, false]], [["TurnLeft", 30] call _key, _none], [["TurnRight", 32] call _key, _none],
            [["GetOver", 47] call _key, _none]
        ];
        private _wrong = [];
        {
            private _got = (["Grappling hooks", _x] call CBA_fnc_getKeybind) param [5, []];
            if (_got isNotEqualTo (_want select _forEachIndex)) then { _wrong pushBack [_x, _got, _want select _forEachIndex] };
        } forEach _names;
        _wrong
    }, "==", [], "the eight keys with their defaults: none is missing or bound otherwise"] call skd_fnc_expectEach;
}] call skd_fnc_step;

["a key off a rope passes through to the game", {
    [_players, {
        private _bind = ["Grappling hooks", "agh_letGo"] call CBA_fnc_getKeybind;
        [[findDisplay 46, 45, false, true, false] call (_bind select 3), player getVariable ["agh_climbState", ""]]
    }, "==", [false, "OFF"], "let go off a rope returns false and the climb state is OFF"] call skd_fnc_expectEach;
    [_players, {
        private _bind = ["Grappling hooks", "agh_pushOff"] call CBA_fnc_getKeybind;
        private _k = (_bind select 5) select 0;
        [[findDisplay 46, _k, false, false, false] call (_bind select 3), [findDisplay 46, _k, false, false, false] call (_bind select 4)]
    }, "==", [false, false], "push off on the jump key, off a rope, returns false on press and release: the game steps over with it"] call skd_fnc_expectEach;
}] call skd_fnc_step;

if ((call skd_fnc_setup) get "mode" == "dedicated") then {
    ["the headless client has no player and adds no action", {
        ["hc1", { [hasInterface, isNil "agh_climb_hold", count agh_rope_list] }, "==", [false, true, 0],
            "the headless client runs no player code"] call skd_fnc_expectOn;
    }] call skd_fnc_step;
};
