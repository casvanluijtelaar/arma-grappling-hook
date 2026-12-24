// @check CLB-03 The user watches an AI climber's rope states from beside the rope, sees AI near the rope move as usual, and judges the hook and gun models and pictures
// @tags G7 G7-m05
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M05's G7 (plan/milestones/m05.md; docs/milestones/m05.md, "G7"), from a watcher: a watcher who is a second
// player is the look carried to M06 (DEF-07), so the climber here is a soldier of p1's group on p1's machine,
// which runs the hold as a climber's own machine does. The check builds the stack of containers with a placed
// long rope, puts that soldier on it with an MX in hand, and has it climb, hold, switch to its P07, walk the
// wall, turn to both sides and push off in a loop the user watches. An AI patrol walks past the foot of the rope. On the ground in
// front of p1 lie a thrown hook, a placed hook, a missed hook and the grapple gun; p1 carries one of each.
// Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/CLB-03-a-climber-seen-and-the-models`.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;

["a long rope on the stack and a soldier of p1's group on it, going through the rope states in a loop", {
    private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    ["p1", {
        params ["_p1", "_a", "_at"];
        private _u = (group _p1) createUnit ["B_Soldier_F", ASLToAGL _at, [], 0, "CAN_COLLIDE"];
        _u disableAI "MOVE";
        _u disableAI "ANIM";
        [_u] call (call skd_lib_backend_weapons get "kit");
        _u selectWeapon primaryWeapon _u;
        bk_g7Climber = _u;
        [_u, _a] spawn {
            params ["_u", "_a"];
            private _s = call skd_lib_backend_swing;
            if !([_u, _a] call (_s get "getOn")) exitWith {};
            private _wait = { private _t = time; waitUntil { time - _t > _this || { isNil "agh_climb_hold" } } };
            // [degrees from facing the wall] call _turnTo: turns as fast as a player looks round, 90 degrees a second.
            private _turnTo = {
                params ["_to"];
                private _frame = diag_frameNo;
                private _t = time;
                waitUntil {
                    if (diag_frameNo > _frame && { !isNil "agh_climb_hold" }) then {
                        _frame = diag_frameNo;
                        private _left = _to - (agh_climb_hold get "turn");
                        private _step = 90 * diag_deltaTime;
                        [_u, (_left min _step) max -_step] call agh_fnc_ropeTurn;
                    };
                    isNil "agh_climb_hold" || { abs (_to - (agh_climb_hold get "turn")) < 1 } || { time - _t > 8 }
                };
            };
            while { !isNil "agh_climb_hold" } do {
                [_u, 14] call (_s get "toLen");
                6 call _wait;
                _u selectWeapon handgunWeapon _u;
                6 call _wait;
                _u selectWeapon primaryWeapon _u;
                4 call _wait;
                115 call _turnTo;
                2 call _wait;
                [_u, "up"] call agh_fnc_setClimbInput;
                3 call _wait;
                [_u, "none"] call agh_fnc_setClimbInput;
                -115 call _turnTo;
                2 call _wait;
                [_u, "down"] call agh_fnc_setClimbInput;
                3 call _wait;
                [_u, "none"] call agh_fnc_setClimbInput;
                0 call _turnTo;
                [_u, "left"] call agh_fnc_setSideInput;
                3 call _wait;
                [_u, "none"] call agh_fnc_setSideInput;
                6 call _wait;
                [_u] call agh_fnc_pushOff;
                8 call _wait;
                [_u, 8] call (_s get "toLen");
                [_u, "slide"] call agh_fnc_setClimbInput;
                2 call _wait;
                [_u, "none"] call agh_fnc_setClimbInput;
                6 call _wait;
            };
        };
        true
    }, [_p1, _a, _scene get "belowA"]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "the soldier is on the rope", 20] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["an AI patrol walks past the foot of the rope; the items lie in front of p1, who carries one of each", {
    ["server", {
        params ["_at"];
        private _g = createGroup [west, true];
        private _from = _at vectorAdd [-12, -3, 0];
        for "_i" from 0 to 1 do { _g createUnit ["B_Soldier_F", ASLToAGL (_from vectorAdd [0, -_i, 0]), [], 0, "CAN_COLLIDE"] };
        _g setBehaviour "SAFE";
        private _w1 = _g addWaypoint [ASLToAGL (_at vectorAdd [12, -3, 0]), 0];
        _w1 setWaypointType "MOVE";
        private _w2 = _g addWaypoint [ASLToAGL _from, 0];
        _w2 setWaypointType "CYCLE";
        true
    }, [_scene get "belowA"]] call skd_fnc_on;
    private _stand = (_scene get "belowA") vectorAdd [0, -8, 0];
    ["p1", _stand, 0] call skd_fnc_place;
    ["p1", {
        params ["_u", "_at"];
        {
            _x params ["_class", "_off", "_kind"];
            private _h = createVehicle ["GroundWeaponHolder", ASLToAGL (_at vectorAdd _off), [], 0, "CAN_COLLIDE"];
            switch (_kind) do {
                case "mag": { _h addMagazineCargoGlobal [_class, 1] };
                case "item": { _h addItemCargoGlobal [_class, 1] };
                default { _h addWeaponCargoGlobal [_class, 1] };
            };
        } forEach [["agh_hook_short", [-1, 2, 0], "mag"], ["agh_placed_long", [0, 2, 0], "item"], ["agh_gun", [1, 2, 0], "weapon"]];
        private _m = createVehicle ["agh_hook_holder", ASLToAGL (_at vectorAdd [2, 2, 0.3]), [], 0, "CAN_COLLIDE"];
        _m addMagazineCargoGlobal ["agh_hook_long", 1];
        _u addMagazine "agh_hook_short";
        _u addItem "agh_placed_short";
        true
    }, [_p1, _stand]] call skd_fnc_on;
    // magazinesAmmoFull, as magazines leaves out the thrown hook the game holds ready in its Throw muzzle.
    ["p1", {
        params ["_u"];
        "agh_placed_short" in items _u && { ((magazinesAmmoFull _u) findIf { (_x select 0) == "agh_hook_short" }) >= 0 }
    }, "p1 carries the thrown hook and the placed hook the text promises", 10, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1", [
    "A soldier of your group climbs the rope on the stack of containers ahead, in a loop: climbs, holds, switches to the pistol and back, turns to both sides and climbs turned, walks the wall, pushes off and swings, slides.",
    "1. Watch him from where you stand and from close by: he hangs from the rope at his hip, leans back with his feet on the wall and walks it up, down and sideways, his weapon in his hands throughout; turned to either side his feet stay on the wall and walk it while his hips and upper body turn. The rope runs to his hip and hangs down from it, and no move snaps into the next.",
    "2. Two soldiers patrol past the foot of the rope: they walk and turn as usual and never take a rope pose.",
    "3. On the ground in front of you lie a thrown hook, a placed hook, the grapple gun, and a missed hook a little to the right: each model reads as what it is.",
    "4. Open your inventory: the thrown hook and the placed hook you carry, and the gun on the ground, have pictures that read as a hook and a gun. Take the gun and look at it in your hands, first person and third person.",
    "5. Tell the round what you see."
]] call skd_fnc_handOver;
