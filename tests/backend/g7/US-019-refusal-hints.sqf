// @check US-019 The user reads the hints of a rope someone is on and of a rope out of reach
// @tags backend backend-m03 G7 US-019 US-026 FB-03
// @setups sp-cba
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M03's G7, the refusal hints (plan/milestones/m03.md; docs/milestones/m03.md, "G7"). The long rope A
// hangs at the south lip of the container stack, a soldier holds it, and p1 stands at the foot of the
// face. A scroll-menu entry of this check's own, "Test: ask for the rope from here", sends get on for the
// rope from wherever p1 stands, so the user can see the out-of-reach hint, which the mod's own action, offered
// only in reach, does not raise. Another, "Test: free the rope", takes the soldier off. Run it alone with
// the user at the machine: `shakedown run --setup sp-cba backend/g7/US-019-refusal-hints`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _ai = (createGroup west) createUnit ["B_Soldier_F", ASLToAGL ((_scene get "belowA") vectorAdd [1.5, -1, 0]), [], 0, "CAN_COLLIDE"];
_ai disableAI "MOVE";

["a soldier holds the rope and p1 stands at the foot of the face", {
    [_a, _ai] call agh_fnc_setHolder;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", {
        params ["_a", "_ai"];
        player addAction ["Test: ask for the rope from here", { [player, _this select 3] call agh_fnc_getOn }, _a, 0];
        player addAction ["Test: free the rope", { [(_this select 3), objNull] call agh_fnc_setHolder }, _a, 0];
        true
    }, [_a, _ai]] call skd_fnc_on;
    ["p1", { [player, "Get on rope"] call (call skd_lib_backend_rope get "offered") }, "==", true, "Get on rope is offered at the held rope", 10] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1", [
    "A soldier holds the rope in front of you, on the face of a container stack.",
    "Choose Get on rope: the hint reads Someone is on this rope.",
    "Choose Retrieve rope: the same hint, and the rope stays with the soldier on it.",
    "Walk 10 m away and choose Test: ask for the rope from here: the hint reads Too far from the rope.",
    "Choose Test: free the rope, then Get on rope at the foot: you get on.",
    "Say whether each hint reads well, how long it stays, and whether it is clear why you were refused."
]] call skd_fnc_handOver;
