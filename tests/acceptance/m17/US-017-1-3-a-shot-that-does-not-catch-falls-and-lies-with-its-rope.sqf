// @check US-017-1 A grapple gun shot that does not catch flies as the bare hook with the game's rope behind it, falls and lies with that rope tied to it at the foot of the wall, the miss sound plays once, and the shooter is not moved
// @tags acceptance acceptance-m17 US-017 US-076 GUN-02 GUN-04 ROPE-11 FB-01 FB-02 THR-03 M17-001 M17-012 M17-014
// @setups sp-cba
// @timeout 180
//
// US-017 criteria 1 and 3, US-076 criteria 1 and 3 (on the ground) for the gun, GUN-04, ROPE-11
// with its bars (spec/04, section 1, "The loose rope as a check reads it"), FB-01 and FB-02.
// On the "wall" scene p1 stands 10 m south of the 9 m face with the short hook loaded and fires
// at the face 4 m above the ground, where there is no edge.
// 1. The server decides a miss; no rope goes up, p1 is not on a rope and stands within 0.05 m of
//    where it fired; the gun is empty (US-028).
// 2. The flight: the hook flies as the bare hook (an agh_hook_flying of the model hook_bare_fly, the
//    projectile hidden) with the game's own rope on this machine (agh_looseRope, a rope object),
//    there in the first frame the bare hook is drawn, its end at the hook within 0.3 m of the
//    drawn hook and within 2.5 m of the projectile, or the frame's travel in a longer frame, in
//    every frame (m17-suite.md, "How the loose rope is read"), as long as the short rope.
// 3. The hook lies at the foot of the wall, within 2 m of the face and 0.3 m of the ground,
//    laid (agh_hook_laid), holding agh_gunhook_short, its loose rope tied to it: the game's rope
//    (agh_looseRope on the holder) hanging from agh_loose_end, its end at the hook's eye, as long
//    as the short rope within 5 % (lib "tiedTo"). Where the rest of it lies is the game's.
// 4. The server plays the miss sound (agh_snd_miss) exactly once, within 2 m of where the hook
//    touched, and no catch sound.

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short"]] call (_m17 get "begin");
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];
[[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
call (_m17 get "load");
["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
private _seen = count (["server", "agh_decided"] call skd_fnc_events);
private _feet = ["p1", { getPosASL player }] call skd_fnc_on;
private _shot = [[100, _fy, _g + 4]] call (_m17 get "fire");

["the server decides a miss and p1 is not moved", {
    params ["_seen", "_feet", "_shot"];
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["the shot [fire, contact, aim], the decision", [_shot, _dec]] call skd_fnc_evidence;
    [_dec select [1, 2], "==", ["agh_gunhook_short", "miss"], "the server decides the short hook missed"] call skd_fnc_expect;
    [["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on, "==", 0, "no rope goes up"] call skd_fnc_expect;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], player ammo "agh_gun"] }] call skd_fnc_on;
    ["p1 after the miss: [feet, climb state, ammo]", _r] call skd_fnc_evidence;
    [(_r select 0) distance _feet, "<", 0.05, "p1 is not moved"] call skd_fnc_expect;
    [_r select 1, "==", "OFF", "p1 is not on a rope"] call skd_fnc_expect;
    [_r select 2, "==", 0, "the gun is empty"] call skd_fnc_expect;
}, [_seen, _feet, _shot]] call skd_fnc_step;

["the hook lies at the foot of the wall with its rope tied to it", {
    params ["_fy", "_g"];
    private _h = [] call ((call skd_lib_acceptance_m17) get "laid");
    ["the missed hook: [holder, position, cargo, origin, up]", _h] call skd_fnc_evidence;
    _h params ["_holder", "_pos", "_cargo"];
    [abs ((_pos select 1) - _fy) <= 2 && { abs ((_pos select 2) - _g) <= 0.3 }, "==", true, "the hook lies on the ground at the foot of the wall"] call skd_fnc_expect;
    [_cargo, "==", ["agh_gunhook_short"], "the missed hook holds the short hook"] call skd_fnc_expect;
    private _r = ["p1", { [_this select 0, agh_ropeLengthShort] call ((call skd_lib_acceptance_m17) get "tiedTo") }, [_holder]] call skd_fnc_on;
    ["the loose rope lying: [what is wrong, [rope, ends ASL, length, end object, holder ASL]]", _r] call skd_fnc_evidence;
    [_r select 0, "==", [], "the game's rope lies tied to the missed hook at its eye, as long as the short rope"] call skd_fnc_expect;
}, [_fy, _g]] call skd_fnc_step;

["the miss sound plays once", {
    params ["_shot"];
    [2, "server"] call ((call skd_lib_acceptance_m03) get "pass");
    private _s = ["server", { ["agh_soundPlayed"] call ((call skd_lib_acceptance_m01) get "heard") }] call skd_fnc_on;
    ["the sounds the server played [tick, [class, position]]; where the hook touched", [_s, _shot select 1]] call skd_fnc_evidence;
    private _miss = _s select { ((_x select 1) select 0) isEqualTo "agh_snd_miss" };
    [count _miss, "==", 1, "the server plays the miss sound once"] call skd_fnc_expect;
    [_s select { ((_x select 1) select 0) isEqualTo "agh_snd_catch" }, "==", [], "no catch sound plays"] call skd_fnc_expect;
    if ((_shot select 1) isNotEqualTo [] && { count _miss == 1 }) then {
        [((_miss select 0) select 1 select 1) distance ((_shot select 1) select 2), "<=", 2, "the miss sound plays where the hook touched"] call skd_fnc_expect;
    };
}, [_shot]] call skd_fnc_step;

["the hook flies bare with the game's rope behind it", {
    private _pairs = ["p1", { call ((call skd_lib_acceptance_m17) get "flight") }] call skd_fnc_on;
    private _f = createHashMapFromArray _pairs;
    private _len = ["p1", { agh_ropeLengthShort }] call skd_fnc_on;
    ["the flight's frames: [s, hook, [rope ends, length], bare hook, hidden]", ["p1", { private _t0 = (acc_m17_shot get "fire") select 0; (acc_m17_shot get "rows") apply { [(_x select 0) - _t0, _x select 1, _x select 3, _x select 4, _x select 5] } }] call skd_fnc_on] call skd_fnc_evidence;
    ["the flight", _pairs] call skd_fnc_evidence;
    [_f get "bareRows", ">", 0, "this machine draws the hook in flight"] call skd_fnc_expect;
    [_f get "model", "==", "hook_bare_fly.p3d", "the hook in flight is drawn as the bare hook"] call skd_fnc_expect;
    [_f get "shown", "==", 0, "the projectile itself is hidden while the bare hook is drawn"] call skd_fnc_expect;
    [_f get "bareFirst", "==", true, "the game's rope is there in the first frame the hook is drawn"] call skd_fnc_expect;
    [_f get "toBare", "<=", 0.3, "the rope's end at the hook lies within 0.3 m of the drawn hook every frame"] call skd_fnc_expect;
    [_f get "overBar", "<=", 0, "the rope's end at the hook lies within 2.5 m of the hook itself, or a longer frame's travel, every frame"] call skd_fnc_expect;
    [(_f get "lengths") isNotEqualTo [] && { ((_f get "lengths") findIf { abs (_x - _len) > 0.05 * _len }) < 0 }, "==", true, format ["the loose rope is as long as the short rope, %1 m", _len]] call skd_fnc_expect;
}] call skd_fnc_step;
