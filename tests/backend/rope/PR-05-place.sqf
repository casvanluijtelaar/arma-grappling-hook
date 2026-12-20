// @check PR-05 A placed hook puts a rope up at an edge, read and drawn alike on every machine, and none on open ground
// @tags backend backend-m00 backend-rope PR-05 PLC-01 ROPE-01 ROPE-05 MP-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PR-05 (docs/placed-rope.md, "Placing" and "How the rope is drawn"). p1 places on open ground, which is
// refused with noEdge, and then at the top's south lip: the long rope reaches the ground; every machine
// with a player reads the same state from one join entry and draws it within 1 m of the server's rope,
// each object the rope model at its own size (ROPE-05); the headless client lists and draws nothing.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _players = call (bk_rope get "players");
private _dedicated = (call skd_fnc_setup) get "mode" == "dedicated";
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["all", "agh_ropeUp"] call skd_fnc_record;
["all", "agh_refused"] call skd_fnc_record;

["placing on open ground is refused with noEdge and the hook stays", {
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, ["agh_placed_long"]]] call skd_fnc_on;
    ["p1", _scene get "open", 0] call skd_fnc_place;
    ["p1", { _this call agh_fnc_placeHook; true }, [_p1, "agh_placed_long"]] call skd_fnc_on;
    private _args = ["p1", "agh_refused", 10] call skd_fnc_waitEvent;
    [_args, "==", [_p1, "noEdge"], "agh_refused names p1's unit and noEdge"] call skd_fnc_expect;
    ["p1", { "agh_placed_long" in items (_this select 0) }, "==", true, "p1 still carries the hook", 10, [_p1]] call skd_fnc_expectOn;
    [agh_ropeCount, "==", 0, "no rope is up"] call skd_fnc_expect;
}] call skd_fnc_step;

private _a = ["placing at the top's south lip puts the long rope up", {
    private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    ["p1", { !("agh_placed_long" in items (_this select 0)) }, "p1's hook is taken", 10, [_p1]] call skd_fnc_waitUntil;
    [agh_ropeCount, "==", 1, "the server counts one rope"] call skd_fnc_expect;
    [_a getVariable ["agh_length", -1], "==", agh_ropeLengthLong, "the rope is the long length"] call skd_fnc_expect;
    [_a getVariable ["agh_item", ""], "==", "agh_placed_long", "the rope gives the long hook back"] call skd_fnc_expect;
    [_a getVariable ["agh_source", ""], "==", "placed", "the rope's source is placed"] call skd_fnc_expect;
    [_a getVariable ["agh_facing", -1], "~=", [180, 1], "the rope faces south, out over the drop"] call skd_fnc_expect;
    [_a getVariable ["agh_holder", 0], "==", objNull, "nobody holds the rope"] call skd_fnc_expect;
    [((_a getVariable ["agh_bottomASL", [0, 0, 0]]) select 2), "~=", [_scene get "ground", 0.3], "the rope reaches the ground"] call skd_fnc_expect;
    [(getPosASL _a) select 2, "~=", [_scene get "topZ", 0.1], "the anchor lies on the top"] call skd_fnc_expect;
    _a
}] call skd_fnc_step;

["every machine with a player reads the rope as the server, from one join entry", {
    [_a, _players] call (bk_rope get "expectAgree");
    [_players, { (agh_rope_list select { _x isEqualTo (_this select 0) }) isNotEqualTo [] }, "==", true, "the rope is listed", 10, [_a]] call skd_fnc_expectEach;
    {
        private _ups = (([_x, "agh_ropeUp"] call skd_fnc_events) apply { (_x get "args") select 0 }) select { _x isEqualTo _a };
        [count _ups, "==", 1, format ["%1 raised agh_ropeUp once for the rope", _x]] call skd_fnc_expect;
    } forEach _players;
}] call skd_fnc_step;

["every machine with a player draws the rope as the server's rope, hanging down the face with a coil on the ground", {
    private _ref = [_a, _players] call (bk_rope get "expectDrawn");
    private _eye = ([_a] call agh_fnc_lipHook) select 2;
    ([_ref, (_a getVariable "agh_bottomASL") select 2] call (bk_rope get "coil")) params ["_onGround"];
    [((count _ref) - 1) * 0.3, "~=", [agh_ropeLengthLong, 0.3], "the server's rope is the rope's length"] call skd_fnc_expect;
    [_onGround, ">", 10, "the server's rope lays its spare length on the ground"] call skd_fnc_expect;
    [(_ref select 0) distance _eye, "<", 0.01, "the server's rope starts at the bare hook's eye on the lip (ROPE-05)"] call skd_fnc_expect;
}] call skd_fnc_step;

["every machine with a player draws each object of it as the rope model at its own size (ROPE-05)", {
    [_players, {
        (call (call skd_lib_backend_rope get "drawnAs")) params ["_n", "_refused", "_other", "_scaled"];
        [_n > 0, _refused, _other, _scaled]
    }, "==", [true, 0, 0, 0], "objects drawn, none refused as a feature, all of the rope model, none scaled"] call skd_fnc_expectEach;
}] call skd_fnc_step;

if (_dedicated) then {
    ["the headless client lists no rope, draws none and records no event", {
        ["hc1", { [count agh_rope_list, count agh_rope_drawn, isNil { (_this select 0) getVariable "agh_ropeDrawn" }] }, "==", [0, 0, true],
            "the headless client has no rope", 5, [_a]] call skd_fnc_expectOn;
        [count (["hc1", "agh_ropeUp"] call skd_fnc_events), "==", 0, "the headless client raised no agh_ropeUp"] call skd_fnc_expect;
        [count (["server", "agh_ropeUp"] call skd_fnc_events), "==", 0, "the dedicated server raised no agh_ropeUp"] call skd_fnc_expect;
    }] call skd_fnc_step;
};

["p1 retrieves the rope from the top", {
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
