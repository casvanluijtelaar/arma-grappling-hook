// @check GUN-07 On the rope the player's own weapon keys switch between the grapple gun and the main weapon, holding still and while the motor or the hands climb, and the climb follows the weapon in hand
// @tags backend backend-m17 backend-gun GUN-07 CLB-04 CTL-01 US-003
// @setups sp-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-07 and CTL-01 (docs/grapple-gun.md, "The motor"; docs/climbing.md, "Keys"), the user's look at US-003 of
// 2026-12-20: with the grapple gun in hand on the rope, the player's key for the primary weapon did not switch to it.
// The game's own key queues a weapon move that the still rope poses never end, so the hold reads the player's keys
// for the primary weapon and the sidearm (SwitchPrimary, SwitchHandgun) and takes each press to agh_fnc_weaponKey;
// pressing a key is the user's to look at in G7 (backend/g7/US-003-the-motor-and-the-balcony), and this test drives
// agh_fnc_weaponKey, the path a press takes. p1, with an MX, fires the long gun hook at lip A from 8 m out and gets
// on the rope at the face's foot, the gun in hand. Holding still, the primary key's press switches to the MX through
// the switch's own move (agh_rope_pst_rfl) to the still rifle pose (agh_rope_rfl), still HOLDING. Climbing up by hand,
// the sidearm key's press brings the gun back, and the motor's pose (agh_rope_motor) takes over the climb. Climbing up
// by motor, the primary key's press brings the MX, and the climb goes on hand over hand (agh_rope_up). A key for the
// weapon already in hand does nothing.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _scene = call (bk_rope get "scene");

// [key, input] call _press on p1: sets the climb input, waits 0.8 s, presses the key, and logs the weapon in hand and
// the animation for 3 s. Returns [the key's answer, the weapon in hand then, the animations seen, the climb state, the
// primary weapon].
private _press = {
    params ["_key", "_input"];
    ["p1", {
        params ["_u", "_key", "_input"];
        [_u, _input] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 0.8 };
        private _did = [_u, _key] call agh_fnc_weaponKey;
        private _anims = [];
        _t = diag_tickTime;
        waitUntil { _anims pushBackUnique (toLowerANSI animationState _u); diag_tickTime - _t > 3 || { isNil "agh_climb_hold" } };
        [_u, "none"] call agh_fnc_setClimbInput;
        [_did, currentWeapon _u, _anims select { _x find "agh_rope" == 0 }, _u getVariable ["agh_climbState", ""], primaryWeapon _u]
    }, [_p1, _key, _input], 20] call skd_fnc_on
};

["p1 fires the gun at lip A and gets on its rope, an MX on the back", {
    ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit"); true }, [_p1], 20] call skd_fnc_on;
    (["p1", _scene, 8] call (bk_gun get "catch")) params ["_a"];
    private _b = _scene get "belowA";
    ["p1", [_b select 0, (_b select 1) + 0.3, _b select 2], 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands at the face's foot", 10] call skd_fnc_waitUntil;
    ["p1", { if (currentWeapon (_this select 0) isNotEqualTo "agh_gun") then { (_this select 0) selectWeapon "agh_gun" }; true }, [_p1]] call skd_fnc_on;
    private _on = ["p1", { _this call ((call skd_lib_backend_swing) get "getOn") }, [_p1, _a], 20] call skd_fnc_on;
    [_on, "==", true, "p1 gets on the gun's rope"] call skd_fnc_expect;
    ["p1", { currentWeapon (_this select 0) isEqualTo "agh_gun" && { primaryWeapon (_this select 0) isNotEqualTo "" } && { toLowerANSI animationState (_this select 0) isEqualTo "agh_rope_pst" } }, "the gun is in hand on the rope and the MX on the back", 10, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["holding still, the primary key switches to the MX", {
    private _r = ["primary", "none"] call _press;
    ["the key's answer, the weapon in hand, the animations, the climb state, the primary weapon", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "the key takes the switch"] call skd_fnc_expect;
    [_r select 1, "==", _r select 4, "the MX is in hand"] call skd_fnc_expect;
    [("agh_rope_pst_rfl" in (_r select 2)) && { "agh_rope_rfl" in (_r select 2) }, "==", true, "the switch's move plays, to the still rifle pose"] call skd_fnc_expect;
    [_r select 3, "==", "HOLDING", "p1 still holds on"] call skd_fnc_expect;
    [((["primary", "none"] call _press) select 0), "==", false, "the key for the weapon in hand does nothing"] call skd_fnc_expect;
}] call skd_fnc_step;

["climbing up by hand, the sidearm key brings the gun back and the motor takes over", {
    private _r = ["handgun", "up"] call _press;
    ["the key's answer, the weapon in hand, the animations, the climb state, the primary weapon", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "the key takes the switch"] call skd_fnc_expect;
    [_r select 1, "==", "agh_gun", "the gun is in hand"] call skd_fnc_expect;
    ["agh_rope_motor" in (_r select 2), "==", true, "the motor's pose takes over the climb"] call skd_fnc_expect;
    [(_r select 3) in ["HOLDING", "CLIMBING_UP"], "==", true, "p1 stays on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["climbing up by motor, the primary key brings the MX and the hands climb on", {
    private _r = ["primary", "up"] call _press;
    ["the key's answer, the weapon in hand, the animations, the climb state, the primary weapon", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "the key takes the switch"] call skd_fnc_expect;
    [_r select 1, "==", _r select 4, "the MX is in hand"] call skd_fnc_expect;
    [(_r select 2) findIf { _x find "agh_rope_up" == 0 }, ">=", 0, "the climb goes on hand over hand"] call skd_fnc_expect;
    [(_r select 3) in ["HOLDING", "CLIMBING_UP"], "==", true, "p1 stays on the rope"] call skd_fnc_expect;
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;
