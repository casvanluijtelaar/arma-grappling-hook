// @check US-070-1-3 A push off and a slide swing p1 into an opening in the wall below it; let go swinging in, it lands inside, let go swinging out, it falls outside
// @tags acceptance acceptance-m02 US-070 CLB-12 CLB-14 CLB-02 M02-006
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 60
//
// US-070 criteria 1, 2 and 3; criterion 4, the window, is US-070-4, and criterion 5, how the
// server and the headless client draw the swing in, is US-070-swing-in-through-an-opening, which
// waits on DEF-08. The opening is the library's "opening": a gap 2.5 m high and 10.5 m wide in a
// wall of two VR blocks, the face plane y = 134.75, its floor 9 m above the ground, the long hook
// on the upper block's lip. p1 hangs with its feet 0.3 m above the gap, on the upper face, pushes
// off and, 0.3 s later, slides until its feet are 0.7 m above the gap's floor: coming back, the
// swing carries its body past the face plane into the gap. "Me" in the swing is the body the game
// draws, which the player and every other player see and a let go puts the climber at
// (docs/climbing.md, "The swing"), read as the middle of the drawn feet, not the unit's origin,
// which hangs 0.55 m behind it (tests/acceptance/docs/m02-suite.md, "Readings the spec leaves
// open"). Once the drawn feet are 0.3 m inside the plane, moving in, it lets go (agh_fnc_letGo,
// the let go key's function, so the moment is a frame's): it lands on the floor inside, past the
// plane, at the floor's height within 0.3 m, under the game's own fall (read, not dealt). Then
// the same, letting go once the drawn feet swing back out past 0.5 m outside the plane, moving
// out: it lands on the ground outside, out from the plane.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "opening")) params ["_g", "_top", "_FY"];

["swinging in, let go lands inside", {
    params ["_g", "_top", "_FY"];
    private _r = ["in", _g, _top, _FY] call ((call skd_lib_acceptance_m02) get "swingIn");
    ["let go swinging in: [[drawn feet, their speed in, the unit's origin], at the let go], landed feet, the fall's hits (read, not dealt)", _r] call skd_fnc_evidence;
    private _p = _r select 1;
    [(_p select 1) - _FY, ">", 0, "p1 lands inside the opening"] call skd_fnc_expect;
    [abs ((_p select 2) - (_g + 9)), "<", 0.3, "p1 lands on the opening's floor"] call skd_fnc_expect;
}, [_g, _top, _FY]] call skd_fnc_step;

["swinging out, let go falls outside", {
    params ["_g", "_top", "_FY"];
    private _r = ["out", _g, _top, _FY] call ((call skd_lib_acceptance_m02) get "swingIn");
    ["let go swinging out: [[drawn feet, their speed in, the unit's origin], at the let go], landed feet, the fall's hits (read, not dealt)", _r] call skd_fnc_evidence;
    private _p = _r select 1;
    [(_p select 1) - _FY, "<=", -0.5, "p1 falls outside"] call skd_fnc_expect;
    [abs ((_p select 2) - _g), "<", 0.3, "p1 lands on the ground outside"] call skd_fnc_expect;
}, [_g, _top, _FY]] call skd_fnc_step;
