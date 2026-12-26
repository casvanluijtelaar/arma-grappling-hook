// @check US-031 The user, at a second client on a dedicated server, ends the game of the player who put a rope up, and finds the rope up and free to climb
// @tags G7 G7-m06
// @setups dedicated-two-cba
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M03's look with a second player, carried to M06 (DEF-07; US-031 criterion 1, PLAT-09): the crash of a player who
// put a rope up, which stays for another player, done by hand as DEF-05's fallback, since a check cannot make a client
// crash under Shakedown 0.2.1 (plan/deferred/05-a-crash-a-check-can-cause.md). p1 places the long rope A on the stack's
// top and stands there; p2 stands at the foot of the face below it. The server writes AGH-G7|US-031|up once, and
// AGH-G7|US-031|gone if the rope comes down within 30 minutes, to its log. The user, at p2's window, ends p1's game
// process in the Task Manager by its process id, which `shakedown status` shows for p1; then gets on the rope with p2,
// climbs and retrieves it. The round reads `shakedown logs --machine server --grep "AGH-G7"` and stops the session.
// Run it alone with the user at the machine:
// `shakedown run --setup dedicated-two-cba backend/g7/US-031-a-placer-s-crash-leaves-the-rope-for-another-player`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
call (bk_rope get "g7NoThrowables");
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 stands on the top by its rope, p2 at the foot of the face; the server watches the rope", {
    ["p2", _scene get "belowA", 0] call skd_fnc_place;
    ["server", {
        params ["_a"];
        diag_log text "AGH-G7|US-031|up";
        [{
            (_this select 0) params ["_a", "_t0"];
            private _done = true;
            switch (true) do {
                case (isNull _a || { _a getVariable ["agh_rope_removed", false] }): { diag_log text format ["AGH-G7|US-031|gone|%1", round (diag_tickTime - _t0)] };
                case (diag_tickTime - _t0 > 1800): { diag_log text "AGH-G7|US-031|timeout" };
                default { _done = false };
            };
            if (_done) then { [_this select 1] call CBA_fnc_removePerFrameHandler };
        }, 0.5, [_a, diag_tickTime]] call CBA_fnc_addPerFrameHandler;
        true
    }, [_a]] call skd_fnc_on;
}] call skd_fnc_step;

["p2", [
    "You stand at the foot of a container stack on a dedicated server. p1, another player, stands on its top beside the long rope p1 put up, which hangs down the face in front of you.",
    "1. Open the Task Manager and end p1's game process (End task), as a crash would: the round tells you its process id, which `shakedown status` shows for p1. Do not end your own (p2's).",
    "2. Wait until p1 is gone from the game, which can take a minute or more, as the server drops a crashed player at its own timeout. The rope stays up and hangs as before.",
    "3. Get on the rope, climb it to the top, climb over, and retrieve it there: every action works, as on any rope nobody holds (US-031).",
    "4. Tell the round what you see; it reads the server's log for AGH-G7|US-031, where no gone line comes before your retrieve."
]] call skd_fnc_handOver;
