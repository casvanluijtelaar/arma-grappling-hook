// @check US-070 On a dedicated server the server and hc1 draw a climber who swings into an opening, slides and lets go inside without jumps
// @tags acceptance US-070 MP-06 M02-011 M02-012 DEF-08
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90
//
// US-070 criterion 5 and MP-06 from the machines this machine runs (a second player waits on
// DEF-07). It waits on DEF-08 (plan/deferred/08-a-held-frame-just-over-the-jump-bar.md), so it
// carries DEF-08 and not acceptance-m02: G6 leaves it out, and `--tag DEF-08` runs it for DEF-08's
// acceptance criterion 2 (spec/07-tech-stack.md, section 6.7, "The filter"). Criteria 1 to 3 are
// acceptance/m02/US-070-1-3-swing-in-and-let-go.
// In the library's "opening", p1 hangs with its feet 0.3 m above the gap, pushes off, 0.3 s later
// slides until its feet are 0.7 m above the gap's floor, and lets go once its drawn feet are 0.3 m
// inside the face plane, moving in (US-070-1-3). The server and hc1 log, each frame, where they
// draw p1's feet (the middle of the drawn leftfoot and rightfoot), from when p1 hangs above the
// gap until it has landed: over the frames p1 moves faster than 0.3 m/s, no change of a frame's
// step is over 0.1 m, SPK-08's "without jumps" (tests/acceptance/docs/m02-suite.md, "Climbing and
// reading a swing"). Where p1 landed is evidence, held by US-070-1-3.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "opening")) params ["_g", "_top", "_FY"];
private _unit = ["p1"] call skd_fnc_player;

["swinging in and letting go, as the server and hc1 draw it", {
    params ["_g", "_top", "_FY", "_unit"];
    private _watchers = ["server", "hc1"];
    private _r = ["in", _g, _top, _FY, _watchers, _unit] call ((call skd_lib_acceptance_m02) get "swingIn");
    ["let go swinging in: [[drawn feet, their speed in, the unit's origin], at the let go], landed feet, the fall's hits (read, not dealt)", _r] call skd_fnc_evidence;
    private _w = _watchers apply { [_x, { call ((call skd_lib_acceptance_m02) get "watchStop") }] call skd_fnc_on };
    ["the watchers server, hc1: [largest change of a frame's step, largest step, moving frames, fps]", _w] call skd_fnc_evidence;
    { [(_x select 0), "<=", 0.1, format ["%1 draws the swing in and the landing without jumps", _watchers select _forEachIndex]] call skd_fnc_expect } forEach _w;
}, [_g, _top, _FY, _unit]] call skd_fnc_step;
