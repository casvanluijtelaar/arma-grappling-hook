// @check US-076-1 A thrown hook flies as the bare hook with the game's rope trailing from it, goes as far as its launch speed carries it, and when it misses on the ground lies there with that rope tied to it
// @tags acceptance acceptance-m17 US-076 ROPE-11 THR-01 THR-03 M17-001 M17-012 M17-014 M17-019
// @setups sp-cba
// @timeout 240
//
// US-076 criteria 1, 3 (on the ground) and 6 ("as far as its launch speed carries it") for a
// thrown hook, ROPE-11 with its bars (spec/04, section 1, "The loose rope as a check reads it"),
// THR-01's launch speed. The throw is the M01 way, aimed for the mouse
// (tests/acceptance/docs/m01-suite.md, "Aiming"):
// 1. On open ground at [100, 90] p1 throws the short hook at the ground agh_throwSpeed^2 / g away,
//    the flat range of a throw at 45 degrees at the launch speed, which the low arc at that speed
//    from the hand meets a little under 45 degrees: the hook touches the ground
//    within the range tolerance, 1.5 m, of the target (the rope does not shorten the throw); it
//    flies as hook_bare_fly, the projectile hidden; the game's own rope (agh_looseRope, a rope
//    object) is there in the first frame the bare hook is drawn, its end at the hook within
//    0.3 m of the drawn hook and within 2.5 m of the hook itself in every frame, as long as the
//    short rope. It misses and lies laid, its rope tied to it: hanging from agh_loose_end, its
//    end at the hook's eye, as long as the short rope within 5 % (lib "tiedTo"). Where the rest
//    of the rope flies and lies is the game's physics.

private _m17 = call skd_lib_acceptance_m17;
[] call (_m17 get "begin");

["a throw on open ground", {
    private _m17 = call skd_lib_acceptance_m17;
    private _here = [100, 90, getTerrainHeightASL [100, 90]];
    [_here, 180] call (_m17 get "standAt");
    // The flat range of a throw at 45 degrees at the launch speed, v^2 / g (THR-01, M17-019).
    private _reach = ["p1", { (agh_throwSpeed ^ 2) / 9.81 }] call skd_fnc_on;
    private _len = ["p1", { agh_ropeLengthShort }] call skd_fnc_on;
    private _target = [100, 90 - _reach, getTerrainHeightASL [100, 90 - _reach]];
    ["p1", { [] call ((call skd_lib_acceptance_m17) get "arm") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", _target] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the throw [fire, contact, aim]; the decision; the target", [_shot, _dec, _target]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the hook thrown at the ground misses"] call skd_fnc_expect;
    [((_shot select 1) select 2) distance2D _target, "<=", 1.5, format ["the hook goes as far as the launch speed carries it, %1 m, within the range tolerance", _reach]] call skd_fnc_expect;
    private _pairs = ["p1", { call ((call skd_lib_acceptance_m17) get "flight") }] call skd_fnc_on;
    private _f = createHashMapFromArray _pairs;
    ["the flight", _pairs] call skd_fnc_evidence;
    private _h = [15, "agh_hook_short"] call (_m17 get "laid");
    ["the missed hook [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    private _r = ["p1", { [_this select 0, agh_ropeLengthShort] call ((call skd_lib_acceptance_m17) get "tiedTo") }, [_h select 0]] call skd_fnc_on;
    ["the loose rope lying: [what is wrong, [rope, ends ASL, length, end object, holder ASL]]", _r] call skd_fnc_evidence;
    [_f get "model", "==", "hook_bare_fly.p3d", "the thrown hook in flight is drawn as the bare hook"] call skd_fnc_expect;
    [_f get "shown", "==", 0, "the projectile itself is hidden while the bare hook is drawn"] call skd_fnc_expect;
    [_f get "bareFirst", "==", true, "the game's rope is there in the first frame the hook is drawn"] call skd_fnc_expect;
    [_f get "toBare", "<=", 0.3, "the rope's end at the hook lies within 0.3 m of the drawn hook every frame"] call skd_fnc_expect;
    [_f get "overBar", "<=", 0, "the rope's end at the hook lies within 2.5 m of the hook itself, or a longer frame's travel, every frame"] call skd_fnc_expect;
    [(_f get "lengths") isNotEqualTo [] && { ((_f get "lengths") findIf { abs (_x - _len) > 0.05 * _len }) < 0 }, "==", true, format ["the loose rope is as long as the short rope, %1 m", _len]] call skd_fnc_expect;
    [_r select 0, "==", [], "the game's rope lies tied to the missed hook at its eye, as long as the short rope"] call skd_fnc_expect;
}] call skd_fnc_step;
