// @check GUN-02 A grapple gun catch ties the shooter to the rope on foot, holds them back at the rope's length, and lets them go or get on
// @tags backend backend-m17 backend-gun GUN-02 GUN-05 ROPE-11 ROPE-05
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-02 and GUN-05 (docs/grapple-gun.md, "On foot"). p1 stands 8 m below lip A with the long gun hook in the gun
// and fires at the face: the hook catches, the rope shows the bare hook on its lip hanging down the face, p1 is
// its holder ON_FOOT, the anchor's agh_onFoot is true on the server, and no loose rope is left. p1 is pushed
// away from the face, 1 m/s for 30 s: tied at the rope's whole length (M17-002), the hip reaches it and stays within
// it plus 0.1 m of its top. p1 lets go:
// OFF, the rope free. p1 fires again and walks to the face: climb up gets them on the rope, HOLDING.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
["p1", "agh_onFootEnd"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

["p1 fires at the face: the hook catches and p1 holds the rope on foot", {
    (["p1", _scene] call (bk_gun get "onFoot")) params ["_a"];
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) && { (_this select 0) getVariable ["agh_onFoot", false] } }, "the server has p1 the holder on foot", 5, [_a, _p1]] call skd_fnc_waitUntil;
    private _seen = ["p1", {
        params ["_a"];
        private _e = agh_rope_drawn getOrDefault [netId _a, []];
        private _hook = _e param [7, objNull];
        [isNull _hook, if (isNull _hook) then { [] } else { vectorUp _hook }, count ((values agh_loose) select { (_x get "state") isNotEqualTo "lying" })]
    }, [_a]] call skd_fnc_on;
    ["the lip's bare hook: missing, its up vector; the loose ropes of a hook in flight left", _seen] call skd_fnc_evidence;
    [_seen select 0, "==", false, "the rope shows the bare hook on its lip (ROPE-05)"] call skd_fnc_expect;
    [((_seen select 1) param [2, 0]), "<", -0.9, "its shank hangs down the face"] call skd_fnc_expect;
    [_seen select 2, "==", 0, "the rope that went up took the loose rope's place (ROPE-11)"] call skd_fnc_expect;

    private _r = ["p1", {
        params ["_u", "_a"];
        private _top = (getPosASL _a) vectorAdd ([sin (_a getVariable ["agh_facing", 0]), cos (_a getVariable ["agh_facing", 0]), 0] vectorMultiply 0.71);
        private _len = agh_foot_hold get "len";
        bk_pushLog = [];
        private _max = 0;
        private _t = diag_tickTime;
        waitUntil {
            _u setVelocity [0, -1, (velocity _u) select 2];
            _max = _max max (((getPosASL _u) vectorAdd [0, 0, 1]) distance _top);
            if (!isNil "agh_foot_hold") then { bk_pushLog pushBack [round ((((getPosASL _u) vectorAdd [0, 0, 1]) distance _top) * 100) / 100, round ((((getPosASL _u) select 2) - getTerrainHeightASL getPosASL _u) * 100) / 100, (velocity _u) apply { round (_x * 100) / 100 }, agh_foot_hold getOrDefault ["air", -2]]; if (count bk_pushLog > 12) then { bk_pushLog deleteAt 0 } };
            diag_tickTime - _t > 30 || { isNil "agh_foot_hold" }
        };
        [_len, _max, !isNil "agh_foot_hold", bk_pushLog]
    }, [_p1, _a], 60] call skd_fnc_on;
    ["the hold's length, the hip's furthest from the top, still held", _r] call skd_fnc_evidence;
    [_r select 2, "==", true, "p1 still holds the rope"] call skd_fnc_expect;
    [_r select 0, "==", ["server", { agh_ropeLengthLong }] call skd_fnc_on, "p1 is tied at the long rope's whole length (M17-002)"] call skd_fnc_expect;
    [_r select 1, ">=", (_r select 0) - 0.3, "pushed away, the hip reaches the rope's whole length"] call skd_fnc_expect;
    [_r select 1, "<=", (_r select 0) + 0.1, "the hip stays within the rope's length plus 0.1 m of its top"] call skd_fnc_expect;

    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p1 lets go: OFF", 5, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 5, [_a]] call skd_fnc_waitUntil;
    // The rope comes down, so the next shot meets the face and not the rope hanging down it.
    ["server", { [_this select 0, "retrieved"] call agh_fnc_ropeRemove; true }, [_a]] call skd_fnc_on;
    ["p1", { isNull (_this select 0) || { isNil { (_this select 0) getVariable "agh_ropeDrawn" } } }, "p1 draws the rope no more", 10, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 fires again, walks to the face and climbs up onto the rope", {
    (["p1", _scene, 8] call (bk_gun get "onFoot")) params ["_a"];
    private _b = _scene get "belowA";
    ["p1", [_b select 0, (_b select 1) + 0.3, _b select 2], 0] call skd_fnc_place;
    ["p1", { !isNil "agh_foot_hold" && { [_this select 0, agh_foot_hold get "anchor"] call agh_fnc_footAtWall } }, "p1 is at the wall", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "up"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) in ["HOLDING", "CLIMBING_UP", "AT_TOP"] && { !isNil "agh_climb_hold" } }, "p1 gets on the rope", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;
