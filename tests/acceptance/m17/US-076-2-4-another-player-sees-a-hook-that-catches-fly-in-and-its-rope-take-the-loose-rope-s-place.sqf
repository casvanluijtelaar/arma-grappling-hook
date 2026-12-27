// @check US-076-2-4 Another player sees a hook that catches fly in and stay on the lip as one hook in every frame, its hanging rope shown with it and never beside the loose rope, nor neither, for more than 0.1 s
// @tags acceptance acceptance-m17 US-076 ROPE-11 FB-01 MP-01 M06-015
// @setups dedicated-two-cba
// @timeout 240
//
// ROPE-11 for a second player (spec/04, section 1, "The loose rope as a check reads it"): "The
// hanging rope waits for the hook, on each machine by the hook that machine draws, since it is the
// end of the same rope: it shows in the frame the loose rope goes, within the second of FB-01 ... it
// and the rope that takes its place are never both there, nor both gone, for more than 0.1 s"; "a
// player sees one hook in every frame, never two"; US-076 criterion 4: "from the catch on, the
// climbing rope is the same for everyone". On the "wall" scene p1 fires the gun's short hook below the
// lip and it catches; p2, 20 m off, is read in every frame it draws (lib "catchWatch"):
// 1. The two ropes are never both there nor both gone for more than 0.1 s, and the hanging one shows
//    within 1 s of the first frame p2 has the anchor's state, which follows the touch.
// 2. p2 shows one hook in every frame from the first it shows, and nothing of the hanging rope, its
//    pieces or the hook on its lip, before the frame that draws it, which shows it whole with that hook.
// 3. The rope then hangs on p2 as on the server, within 1 m (M03's "seenAlike").
// The loose rope is p1's machine's, and goes on p2 as the engine brings it, so the frame it goes in is
// held to the 0.1 s and not to p2's own frame.

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short"]] call (_m17 get "begin");
[{ if (!isNil "acc_m17_catchEh") then { removeMissionEventHandler ["Draw3D", acc_m17_catchEh]; acc_m17_catchEh = nil } }, [], "p2"] call skd_fnc_cleanup;
(call (_m17 get "wall")) params ["_top", "_fy", "_g"];
[[100, _fy - 10, getTerrainHeightASL [100, _fy - 10]], 0] call (_m17 get "standAt");
call (_m17 get "load");
["p2", [115, _fy - 15], 315] call (_m17 get "putAt");
["p2", { _this call ((call skd_lib_acceptance_m17) get "catchWatch") }, [[100, _fy, _top], 25]] call skd_fnc_on;
([_top, _fy] call (_m17 get "catch")) params ["_a"];
["p2", { count ((_this select 0) getVariable ["agh_ropeDrawn", []]) > 1 }, "p2 draws the gun's rope", 5, [_a]] call skd_fnc_waitUntil;
[2, "p2"] call ((call skd_lib_acceptance_m03) get "pass");
private _pairs = ["p2", { call ((call skd_lib_acceptance_m17) get "catchRead") }] call skd_fnc_on;
["the ropes and hooks p2 drew", _pairs] call skd_fnc_evidence;
private _r = createHashMapFromArray _pairs;
[_r get "loose", "==", true, "p2 has the loose rope of the hook"] call skd_fnc_expect;
[(_r get "shownAt") - (_r get "anchorAt"), "<=", 1, "the hanging rope shows on p2 within 1 s"] call skd_fnc_expect;
[_r get "bothFor", "<=", 0.1, "p2 never has both ropes for more than 0.1 s"] call skd_fnc_expect;
[_r get "neitherFor", "<=", 0.1, "p2 never has neither rope for more than 0.1 s"] call skd_fnc_expect;
[_r get "not1", "==", 0, "p2 sees one hook in every frame from the first it shows"] call skd_fnc_expect;
[_r get "piecesWaiting", "==", 0, "no piece of the hanging rope shows on p2 before the rope does"] call skd_fnc_expect;
[_r get "lipBefore", "==", 0, "no hook shows on the lip on p2 before the rope does"] call skd_fnc_expect;
[_r get "hooksShown", "==", ["lip"], "the hanging rope shows on p2 with the hook on its lip"] call skd_fnc_expect;
[(_r get "piecesShown") > 0 && { (_r get "piecesShown") == (_r get "piecesEnd") }, "==", true, "the hanging rope shows whole on p2"] call skd_fnc_expect;
private _seen = [_a, ["p1", "p2"]] call ((call skd_lib_acceptance_m03) get "seenAlike");
["p1 and p2: [machine, m from the server's rope, holder]", _seen] call skd_fnc_evidence;
{ [_x select 1, "<=", 1, format ["%1 draws the hanging rope within 1 m of the server's", _x select 0]] call skd_fnc_expect } forEach _seen;
