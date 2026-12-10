// @check US-029 The user ends the game of a player who holds the rope they put up; the server frees it once it drops the player, and the rope stays
// @tags backend backend-m03 G7 US-029 US-031 MP-02 PLAT-09 DEF-05
// @setups dedicated-hc-cba
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The crash half of US-029 1, US-031 1 and PLAT-09, which a check cannot cause under Shakedown 0.2.1, done
// by hand in M03's G7: DEF-05's fallback (plan/deferred/05-a-crash-a-check-can-cause.md;
// docs/milestones/m03.md, "G7"). p1 places the long rope A and hangs on it 4 m up. The server starts a
// watch that writes to its log, with the time since the hand over: AGH-G7|US-029|held while p1 holds the
// rope, once; AGH-G7|US-029|free|<seconds>|<count>|<up> when the rope reads free, with the rope count and
// whether the anchor is still up; and AGH-G7|US-029|gone if the rope comes down. The user ends p1's game
// process in the Task Manager (End task on the game p1's window belongs to), which the server sees as a
// crash: no disconnect message, the player dropped at the server's timeout. Then the round reads
// `shakedown logs --machine server --grep "AGH-G7"`, and stops the session. Run it alone with the user at
// the machine: `shakedown run --setup dedicated-hc-cba backend/g7/US-029-crash-while-holding`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on and hangs 4 m up; the server watches the rope", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 is on the rope", 10] call skd_fnc_waitUntil;
    ["p1", { [player, "up", 4] call (call skd_lib_backend_rope get "climb"); true }, [], 30] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p1 holds the rope", 10, [_a, _p1]] call skd_fnc_waitUntil;
    diag_log text "AGH-G7|US-029|held";
    // Looked at ten times a second, for at most 30 minutes.
    [{
        (_this select 0) params ["_a", "_t0"];
        private _done = true;
        switch (true) do {
            case (isNull _a): { diag_log text "AGH-G7|US-029|gone" };
            case (isNull (_a getVariable ["agh_holder", objNull])): {
                diag_log text format ["AGH-G7|US-029|free|%1|%2|%3", round ((diag_tickTime - _t0) * 10) / 10, agh_ropeCount, !isNull _a];
            };
            case (diag_tickTime - _t0 > 1800): { diag_log text "AGH-G7|US-029|timeout" };
            default { _done = false };
        };
        if (_done) then { [_this select 1] call CBA_fnc_removePerFrameHandler };
    }, 0.1, [_a, diag_tickTime]] call CBA_fnc_addPerFrameHandler;
}] call skd_fnc_step;

["p1", [
    "You hang 4 m up a rope you put up, on a dedicated server.",
    "Open the Task Manager and end this game's process (End task), as a crash would.",
    "Tell the round when it is done: it reads the server's log for AGH-G7|US-029|free, which says how long after the hand over the server freed the rope and that the rope is still up.",
    "The server frees the rope only once it drops the crashed player, at its own timeout, which can take a minute or more."
]] call skd_fnc_handOver;
