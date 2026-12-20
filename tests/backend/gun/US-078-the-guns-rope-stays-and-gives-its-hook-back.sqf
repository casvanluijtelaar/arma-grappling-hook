// @check US-078 The grapple gun's rope stays up when its shooter leaves it, counts as a rope, and gives back the gun hook fired, which loads and fires again
// @tags backend backend-m17 backend-gun US-078 GUN-03 ITM-04 RET-01
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-078 (docs/grapple-gun.md; docs/placed-rope.md). p1 carries a second long gun hook and fires the first at the face
// below lip A: the rope count is 1, and its item is the long gun hook. p1 lets go: the rope stays up, free, and p1 gets
// on it again and lets go. With the second hook p1 loads the gun and fires again while the first rope is up: the count
// is 2. p1 retrieves the first rope: it comes down, the count is 1, and p1 has the long gun hook back, as a magazine,
// which loads into the gun. With
// no uniform, vest or backpack, p1 retrieves the second rope: the hook it gives lies at p1's feet, as a magazine in a
// ground holder.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
// p1's kit as the check starts comes back at its end, the uniform, vest and backpack the last step takes off with it.
["p1", { bk_us078Kit = getUnitLoadout player; true }] call skd_fnc_on;
[{ if (!isNil "bk_us078Kit") then { player setUnitLoadout bk_us078Kit; bk_us078Kit = nil } }, [], "p1"] call skd_fnc_cleanup;

private _a = objNull;
["p1 fires at the face, lets go, and the rope stays up for anyone", {
    (["p1", _scene] call (bk_gun get "onFoot")) params ["_anchor"];
    _a = _anchor;
    ["p1", { (_this select 0) addMagazine "agh_gunhook_long"; true }, [_p1]] call skd_fnc_on;
    [["server", { agh_ropeCount }] call skd_fnc_on, "==", 1, "the gun's rope counts as one rope"] call skd_fnc_expect;
    [["server", { (_this select 0) getVariable ["agh_source", ""] }, [_a]] call skd_fnc_on, "==", "gun", "its source is the gun"] call skd_fnc_expect;
    [["server", { (_this select 0) getVariable ["agh_item", ""] }, [_a]] call skd_fnc_on, "==", "agh_gunhook_long", "its retrieval gives the long gun hook"] call skd_fnc_expect;
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) && { !isNull (_this select 0) } }, "the rope stays up, free", 5, [_a]] call skd_fnc_waitUntil;
    private _b = _scene get "belowA";
    ["p1", [_b select 0, (_b select 1) + 0.3, _b select 2], 0] call skd_fnc_place;
    ["server", { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 1 }, "the server has p1 at the foot of the rope", 10, [_p1, _b]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 gets on the gun's rope again", 10] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free again", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
}] call skd_fnc_step;

private _a2 = objNull;
["with the second hook p1 loads and fires again while the first rope is up", {
    private _stood = ["p1", _scene, 8] call (bk_gun get "stand");
    ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "load") }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) ammo "agh_gun") == 1 }, "the gun takes the second hook", 15, [_p1]] call skd_fnc_waitUntil;
    // At the face beside the first rope, 2 m to the east of lip A.
    private _target = ([_scene] call (bk_gun get "faceTarget")) vectorAdd [2, 0, 0];
    (["p1", _target] call (bk_gun get "shoot")) params ["_t", "_dec", "_anchors"];
    ["the second shot", _t] call skd_fnc_evidence;
    [_dec select [2, 2], "==", ["catch", ""], "the second hook catches"] call skd_fnc_expect;
    _a2 = _anchors param [0, objNull];
    [["server", { agh_ropeCount }] call skd_fnc_on, "==", 2, "two ropes are up"] call skd_fnc_expect;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "ON_FOOT" }, "p1 holds the second rope on foot", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the second rope is free", 10, [_a2]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 retrieves the first rope: the long gun hook back as a magazine, which loads into the gun", {
    ["p1", (_scene get "belowA") vectorAdd [0, 0.3, 0], 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 where p1 stands", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_retrieve; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { "agh_gunhook_long" in magazines (_this select 0) }, "p1 has the long gun hook back as a magazine", 10, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull (_this select 0) && { agh_ropeCount == 1 } }, "the first rope comes down and one rope is left up", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "agh_gunhook_long"] call (call skd_lib_backend_gun get "load") }, [_p1]] call skd_fnc_on;
    ["p1", { handgunMagazine (_this select 0) isEqualTo ["agh_gunhook_long"] && { ((_this select 0) ammo "agh_gun") == 1 } }, "the hook given back loads into the gun", 15, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["with no room on p1, the second rope's hook lies at p1's feet as a magazine", {
    private _b = (_scene get "belowA") vectorAdd [2, 0.3, 0];
    ["p1", _b, 0] call skd_fnc_place;
    ["server", { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 1 }, "the server has p1 at the foot of the second rope", 10, [_p1, _b]] call skd_fnc_waitUntil;
    ["p1", { params ["_u"]; removeUniform _u; removeVest _u; removeBackpack _u; [_u canAdd "agh_gunhook_long", true] select 1 }, [_p1]] call skd_fnc_on;
    [["p1", { (_this select 0) canAdd "agh_gunhook_long" }, [_p1]] call skd_fnc_on, "==", false, "p1 has no room for a hook"] call skd_fnc_expect;
    ["p1", { _this call agh_fnc_retrieve; true }, [_p1, _a2]] call skd_fnc_on;
    ["server", { isNull (_this select 0) && { agh_ropeCount == 0 } }, "the second rope comes down and the count is 0", 10, [_a2]] call skd_fnc_waitUntil;
    private _ground = ["server", {
        params ["_u"];
        (nearestObjects [_u, ["GroundWeaponHolder"], 3]) apply { magazineCargo _x }
    }, [_p1]] call skd_fnc_on;
    ["what the ground holders by p1 hold", _ground] call skd_fnc_evidence;
    [(_ground findIf { "agh_gunhook_long" in _x }) >= 0, "==", true, "the long hook lies at p1's feet as a magazine"] call skd_fnc_expect;
    ["server", { { deleteVehicle _x } forEach nearestObjects [_this select 0, ["GroundWeaponHolder"], 3]; true }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;
