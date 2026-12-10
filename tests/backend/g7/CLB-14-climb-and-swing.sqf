// @check CLB-14 The user climbs, slides, swings, walks the wall, pushes off and steps onto a ledge from the climber's seat
// @tags backend backend-m02 G7 CLB-14 CLB-11 CLB-12 CLB-15 CLB-01 CLB-04 CTL-01 FB-04
// @setups sp-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// M02's G7 from the climber's seat (plan/milestones/m02.md, exit criteria; docs/milestones/m02.md, "G7").
// p1 places the long rope at the south lip of the stack of seven containers (docs/testing.md); beside it, to
// the west, three containers run out from the face as a ledge 7.8 m up. p1 gets on from the foot of the face
// and hangs 10 m below the top; the check waits until p1 rests there and hands p1's window to the user, who
// binds push off and picks its default. Run it alone with the user at the machine:
// `shakedown run --setup sp-cba backend/g7/CLB-14-climb-and-swing`.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

private _first = ["Land_Cargo20_military_green_F", [995.7, 1035.7, getTerrainHeightASL [995.7, 1035.7]], 90] call skd_fnc_create;
_first enableSimulationGlobal false;
private _base = getPosASL _first;
private _bb = boundingBoxReal _first;
private _h = ((_bb select 1) select 2) - ((_bb select 0) select 2);
for "_i" from 1 to 2 do {
    private _c = ["Land_Cargo20_military_green_F", _base vectorAdd [0, 0, _i * _h], 90] call skd_fnc_create;
    _c enableSimulationGlobal false;
    _c setPosASL (_base vectorAdd [0, 0, _i * _h]);
};

["p1 gets on from the foot of the face and hangs 10 m below the top, at rest", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 10] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [10, 0.1], "p1 hangs 10 m below the top"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1", [
    "You hang 10 m below the top of a rope down a container stack. A lower stack to your left is a ledge.",
    "First: Esc > Options > Controls > Configure Addons > Grappling hooks: bind Push off the wall to the key you want as its default (none of Shift+V, Alt+V, V, Shift+X), and tell us the key.",
    "Climb up and down with your move-forward and move-back keys; slide with move-back and sprint. Do they feel right at the default speeds?",
    "Hold on: you hang still, feet at the wall. Walk the wall with your strafe keys: you walk until gravity holds you about 30 degrees off, and swing back under the top when you let go.",
    "Push off: you swing out about 2 m and back onto the wall in about 3.5 s, and stop against it with no bounce. Push off with a strafe key held swings you to the side; with slide held you bound down the wall.",
    "Does the swing feel like hanging on a rope? Gravity, damping, the wall-walk push, the push-off speed, the keep-out at the wall and round the corner?",
    "Swing to the ledge on your left: Climb over is offered (Ctrl+C, or the scroll menu) and steps you onto it, crouched.",
    "Climb back up until you tire: climbing stops with Too tired to climb, as sprinting does; rest and climb again. Climb to the top, wait, and climb over into a crouch.",
    "The key hint shows for 5 s each time you get on: is it readable, and does it name keys you rebound?",
    "Let go mid-swing: you leave the rope moving as you swung."
]] call skd_fnc_handOver;
