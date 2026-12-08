// @check CTL-02 The user lets go of the rope from the scroll menu while held
// @tags backend backend-m00 G7 CTL-02 PR-09
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M00's G7, the user's second look at "Let go of the rope" in the scroll menu (CTL-02; plan/milestones/
// m00.md, "G7 results"; docs/milestones/m00.md, "The user's second look"). p1 places the long rope at the
// south lip of the container stack, gets on from the foot of the face and climbs 4 m up; the check waits
// until p1 holds there with the action offered, and hands p1's window to the user. Run it alone with the
// user at the machine: `shakedown run --setup sp-cba backend/g7/CTL-02-let-go-in-the-scroll-menu`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the foot of the face and climbs 4 m up", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p1 is HOLDING", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "up", 4] call (call skd_lib_backend_rope get "climb") }, [_p1], 30] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" }, "p1 holds 4 m up", 5, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "Let go of the rope"] call (call skd_lib_backend_rope get "offered") }, "==", true, "Let go of the rope is offered", 10, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1", [
    "You hang on a rope 4 m up the face of a container stack.",
    "Open the scroll menu (mouse wheel): Let go of the rope is there.",
    "Choose it: you drop at once and land at the foot of the face.",
    "Off the rope, the scroll menu does not offer Let go of the rope.",
    "To try again: Get on rope at the foot, climb with your move-forward key, then let go from the menu.",
    "If the scroll menu does not open while you hang, say so; Ctrl+X still lets go."
]] call skd_fnc_handOver;
