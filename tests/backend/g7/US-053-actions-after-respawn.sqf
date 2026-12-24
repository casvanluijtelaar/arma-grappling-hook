// @check US-053 The user, respawned after dying on a rope on a dedicated server, finds every rope action in the menu and the keys working
// @tags G7 G7-m03
// @setups dedicated-hc-cba
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M03's G7, every action after a respawn (plan/milestones/m03.md; docs/milestones/m03.md, "G7"). On the
// dedicated server, p1 places the long rope A, gets on it, dies on it and respawns. The check waits until
// the rope is free, carries p1 to the foot of the face with a short placed hook in its inventory, and
// hands p1's window to the user. Run it alone with the user at the machine:
// `shakedown run --setup dedicated-hc-cba backend/g7/US-053-actions-after-respawn`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _old = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on, dies on the rope and respawns", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_old, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_old, _a]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p1 holds the rope", 10, [_a, _old]] call skd_fnc_waitUntil;
    ["p1", { player setDamage 1; true }] call skd_fnc_on;
    ["p1", { player isNotEqualTo (_this select 0) && { alive player } }, "p1 respawns in a new unit", 30, [_old]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    private _new = ["p1", { player }] call skd_fnc_on;
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_new, ["agh_placed_short"]]] call skd_fnc_on;
    ["p1", { "agh_placed_short" in items player }, "p1 carries the short placed hook the text promises", 10] call skd_fnc_waitUntil;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player, "Get on rope"] call (call skd_lib_backend_rope get "offered") }, "==", true, "Get on rope is offered to the new unit", 10] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1", [
    "You died on this rope and respawned; you stand at its foot with a short placed hook.",
    "The scroll menu offers Get on rope, Retrieve rope and Place hook (15 m) (place hook works only at an edge, such as the top of the stack).",
    "Get on: climb with your move-forward and move-back keys, slide, walk the wall with your strafe keys, let go with Ctrl+X.",
    "Each climbing action is also in the scroll menu while you hang.",
    "Say whether any action or key is missing or does nothing."
]] call skd_fnc_handOver;
