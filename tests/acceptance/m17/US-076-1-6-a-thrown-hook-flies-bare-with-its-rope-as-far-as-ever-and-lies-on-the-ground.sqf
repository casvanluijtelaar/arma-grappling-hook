// @check US-076-1 A thrown hook flies as the bare hook with a loose rope trailing from where it was thrown, goes as far as the reach settings say, and when it misses on the ground lies there with its rope
// @tags acceptance acceptance-m17 US-076 ROPE-11 THR-01 THR-03 M17-001 M17-008 M17-009
// @setups sp-cba
// @timeout 240
//
// US-076 criteria 1, 3 (on the ground) and 6 for a thrown hook, ROPE-11 with its bars (spec/04, section 1, "The
// loose rope as a check reads it"), THR-01's reach. The throw is the M01 way, aimed for the mouse
// (tests/acceptance/docs/m01-suite.md, "Aiming"):
// 1. On open ground at [100, 90] p1 throws the short hook at the ground agh_throwReachHorizontal
//    away, which the low arc at the reach speed meets at 45 degrees: the hook touches the ground
//    within the range tolerance, 1.5 m, of the target (the rope does not shorten the throw); a
//    loose rope trails from it within 0.1 s, its end at the hook within 0.3 m of the drawn hook
//    every frame, its other end starting within 0.5 m of where the hook left; the hook flies as
//    hook_bare_fly. It misses, lies laid, and within 5 s its rope is at rest and lies on the
//    ground as the bars say, as long as the short rope within 5 %.

private _m17 = call skd_lib_acceptance_m17;
[] call (_m17 get "begin");

["a throw on open ground", {
    private _m17 = call skd_lib_acceptance_m17;
    private _here = [100, 90, getTerrainHeightASL [100, 90]];
    [_here, 180] call (_m17 get "standAt");
    private _reach = ["p1", { agh_throwReachHorizontal }] call skd_fnc_on;
    private _target = [100, 90 - _reach, getTerrainHeightASL [100, 90 - _reach]];
    ["p1", { [] call ((call skd_lib_acceptance_m17) get "arm") }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", _target] call ((call skd_lib_acceptance_m01) get "throw");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the throw [fire, contact, aim]; the decision; the target", [_shot, _dec, _target]] call skd_fnc_evidence;
    [_dec select 2, "==", "miss", "the hook thrown at the ground misses"] call skd_fnc_expect;
    [((_shot select 1) select 2) distance2D _target, "<=", 1.5, format ["the hook goes as far as the reach, %1 m, within the range tolerance", _reach]] call skd_fnc_expect;
    private _f = ["p1", { call ((call skd_lib_acceptance_m17) get "flight") }] call skd_fnc_on;
    ["the flight: [first rope s, worst hook end m, its row, rope from where the hook left in its first frame m, rows with a rope, rows, rows with the projectile shown while bare, sample]", _f] call skd_fnc_evidence;
    private _h = [15, "agh_hook_short"] call (_m17 get "laid");
    ["the missed hook [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    ["p1", { _this call ((call skd_lib_acceptance_m17) get "still") }, "the loose rope is at rest", 5, [_h select 0]] call skd_fnc_waitUntil;
    private _r = ["p1", { params ["_h"]; private _pts = _h getVariable ["agh_looseRope", []]; [[_pts, agh_ropeLengthShort, _h] call ((call skd_lib_acceptance_m17) get "lies"), _pts] }, [_h select 0]] call skd_fnc_on;
    ["the rope lying: [what is wrong, points]", _r] call skd_fnc_evidence;
    [_r select 0, "==", [], "the loose rope lies on the ground, as long as the short rope"] call skd_fnc_expect;
    [(_f select 4) > 0 && { (_f select 0) <= 0.1 }, "==", true, "a loose rope trails from the thrown hook within 0.1 s"] call skd_fnc_expect;
    [((_f select 7) param [4, []]) param [0, ""], "==", "hook_bare_fly.p3d", "the thrown hook in flight is drawn as the bare hook"] call skd_fnc_expect;
    [_f select 3, "<=", 0.5, "the loose rope's other end starts within 0.5 m of where the hook left"] call skd_fnc_expect;
    [_f select 1, "<=", 0.3, "the loose rope's end at the hook lies within 0.3 m of the drawn hook every frame"] call skd_fnc_expect;
}] call skd_fnc_step;

