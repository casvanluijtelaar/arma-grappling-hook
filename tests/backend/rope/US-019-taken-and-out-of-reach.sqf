// @check US-019 A player is refused get on and retrieve with taken while another holds the rope and with outOfReach from afar, and gets on and retrieves once it is free
// @tags backend backend-m03 backend-rope US-019 US-026 ROPE-04 RET-02 FB-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-019 1 and 2, US-026 1 and 2, and the "rope taken" and "out of reach" hints of FB-03. p1 places the
// long rope A. A soldier of the server's holds it, as the server writes a holder. From the foot of the
// face, p1 asks to get on and to retrieve: each is refused with taken (agh_refused on p1), the rope stays
// up with the soldier on it on every machine. From open ground 30 m off, both are refused with
// outOfReach. Each reason's hint reads as FB-03 says in English. Once the soldier is off, p1 gets on from
// the foot of the face, lets go, and retrieves the rope. The second player of the same refusal is
// backend/climb/PR-07-get-on-climb-let-go and backend/rope/US-036-two-players-grab-at-once, in the setups
// with two players (DEF-07).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _players = call (bk_rope get "players");
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _ai = (createGroup west) createUnit ["B_Soldier_F", ASLToAGL (_scene get "belowA") vectorAdd [1.5, -1, 0], [], 0, "CAN_COLLIDE"];
[{ deleteVehicle (_this select 0) }, [_ai], "server"] call skd_fnc_cleanup;
// p1 keeps each agh_refused it raises in bk_refused.
["p1", {
    bk_refused = [];
    bk_refusedEh = ["agh_refused", { bk_refused pushBack _this }] call CBA_fnc_addEventHandler;
    true
}] call skd_fnc_on;
[{ ["agh_refused", bk_refusedEh] call CBA_fnc_removeEventHandler }, [], "p1"] call skd_fnc_cleanup;

// p1 asks for get on and for retrieve where it stands; each is refused with the reason.
private _askRefused = {
    params ["_reason", "_why"];
    private _pos = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 where p1 stands", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    {
        _x params ["_fn", "_what"];
        private _n = ["p1", { count bk_refused }] call skd_fnc_on;
        ["p1", { (_this select 0) call (missionNamespace getVariable (_this select 1)); true }, [[_p1, _a], _fn]] call skd_fnc_on;
        ["p1", { count bk_refused > (_this select 0) }, format ["p1 hears back on %1", _what], 5, [_n]] call skd_fnc_waitUntil;
        private _ev = ["p1", { bk_refused select (_this select 0) }, [_n]] call skd_fnc_on;
        [_ev, "==", [_p1, _reason], format ["p1's %1 is refused with %2 (%3)", _what, _reason, _why]] call skd_fnc_expect;
    } forEach [["agh_fnc_getOn", "get on"], ["agh_fnc_retrieve", "retrieve"]];
};

["a soldier holds the rope; from the foot of the face p1 is refused get on and retrieve with taken", {
    [_a, _ai] call agh_fnc_setHolder;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [[player, "Get on rope"] call (call skd_lib_backend_rope get "offered"), [player, "Retrieve rope"] call (call skd_lib_backend_rope get "offered")] },
        "==", [true, true], "get on and retrieve are offered at the held rope, for the server to refuse", 5] call skd_fnc_expectOn;
    ["taken", "someone is on this rope"] call _askRefused;
    [_a, _players] call (bk_rope get "expectAgree");
    [[isNull _a, _a getVariable ["agh_holder", objNull], agh_ropeCount], "==", [false, _ai, 1], "the rope stays up with the soldier on it"] call skd_fnc_expect;
    ["p1", { [(_this select 0) getVariable ["agh_climbState", ""], isNil "agh_climb_hold"] }, "==", ["OFF", true], "p1 is not moved onto the rope", 5, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["from open ground p1 is refused get on and retrieve with outOfReach", {
    ["p1", _scene get "open", 0] call skd_fnc_place;
    ["outOfReach", "too far from the rope"] call _askRefused;
}] call skd_fnc_step;

["each refusal's hint reads as FB-03 says", {
    ["p1", { [localize "STR_agh_common_hint_taken", localize "STR_agh_common_hint_outOfReach"] }, "==",
        ["Someone is on this rope.", "Too far from the rope."], "the hints of taken and outOfReach", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;

["once the soldier is off, p1 gets on from the foot of the face, lets go and retrieves the rope", {
    [_a, objNull] call agh_fnc_setHolder;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot of the face", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p1 holds the rope", 10, [_a, _p1]] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free again", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
