// @check CTL-02 Every player's unit has the rope's scroll-menu actions, the three keys and the climb state OFF
// @tags backend backend-m00 backend-rope CTL-01 CTL-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The actions of C6 and CTL-02 and the keys of CTL-01 (spec/07-tech-stack.md, 6.3), on every machine with
// a player; none on the headless client.

call skd_lib_backend_rope;
private _players = call (bk_rope get "players");

["every player's unit has the five actions", {
    [_players, {
        private _titles = (actionIDs player) apply { (player actionParams _x) select 0 };
        ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"] select { !(_x in _titles) }
    }, "==", [], "no action of the mod is missing from the player's unit"] call skd_fnc_expectEach;
}] call skd_fnc_step;

["off a rope with no hook and no rope near, none of them is offered", {
    {
        private _u = [_x] call skd_fnc_player;
        [_x, { _this call (call skd_lib_backend_rope get "give") }, [_u, []]] call skd_fnc_on;
    } forEach _players;
    [_players, {
        private _offered = call skd_lib_backend_rope get "offered";
        ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"] select { [player, _x] call _offered }
    }, "==", [], "no action of the mod is offered"] call skd_fnc_expectEach;
}] call skd_fnc_step;

["the keys climb up, climb down and let go are registered under Grappling hooks, let go on Ctrl+X", {
    [_players, {
        [
            !isNil { ["Grappling hooks", "agh_climbUp"] call CBA_fnc_getKeybind },
            !isNil { ["Grappling hooks", "agh_climbDown"] call CBA_fnc_getKeybind },
            (["Grappling hooks", "agh_letGo"] call CBA_fnc_getKeybind) param [5, []]
        ]
    }, "==", [true, true, [45, [false, true, false]]], "the three keys, let go's default Ctrl+X"] call skd_fnc_expectEach;
}] call skd_fnc_step;

["a key off a rope passes through to the game", {
    [_players, {
        private _bind = ["Grappling hooks", "agh_letGo"] call CBA_fnc_getKeybind;
        [[findDisplay 46, 45, false, true, false] call (_bind select 3), player getVariable ["agh_climbState", ""]]
    }, "==", [false, "OFF"], "let go off a rope returns false and the climb state is OFF"] call skd_fnc_expectEach;
}] call skd_fnc_step;

if ((call skd_fnc_setup) get "mode" == "dedicated") then {
    ["the headless client has no player and adds no action", {
        ["hc1", { [hasInterface, isNil "agh_climb_hold", count agh_rope_list] }, "==", [false, true, 0],
            "the headless client runs no player code"] call skd_fnc_expectOn;
    }] call skd_fnc_step;
};
