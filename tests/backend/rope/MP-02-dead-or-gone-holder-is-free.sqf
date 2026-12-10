// @check MP-02 A rope whose holder is dead or gone without the server freeing it is free the moment the next player asks
// @tags backend backend-m03 backend-rope MP-02 US-029 C7
// @setups sp-cba sp-cba-ace
// @timeout 60

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// MP-02 and US-029 2 (docs/multiplayer.md, "Disconnect"): if the server missed that the holder left, the
// rope is free the moment the next player asks. The holder is written straight onto the anchor, as a
// missed event would leave it, without the server's watch: once a dead soldier, once a soldier then
// deleted. Each time p1, at the foot of the face, is offered get on and gets on at once.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
["p1", _scene get "belowA", 0] call skd_fnc_place;

{
    _x params ["_how", "_end"];
    [format ["the holder is %1; p1 asks and gets on", _how], {
        private _ai = (createGroup west) createUnit ["B_Soldier_F", ASLToAGL ((_scene get "belowA") vectorAdd [3, -3, 0]), [], 0, "CAN_COLLIDE"];
        _a setVariable ["agh_holder", _ai, true];
        _ai call _end;
        ["p1", { [player, "Get on rope"] call (call skd_lib_backend_rope get "offered") }, "==", true, "get on is offered at the rope", 5] call skd_fnc_expectOn;
        ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
        ["p1", { !isNil "agh_climb_hold" }, "p1 is on the rope", 5] call skd_fnc_waitUntil;
        [_a getVariable ["agh_holder", objNull], "==", _p1, "p1 holds the rope"] call skd_fnc_expect;
        ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
        ["p1", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free again", 5, [_a]] call skd_fnc_waitUntil;
        ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
        deleteVehicle _ai;
    }] call skd_fnc_step;
} forEach [["dead", { _this setDamage 1 }], ["gone", { deleteVehicle _this }]];

["p1 retrieves the rope", {
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
