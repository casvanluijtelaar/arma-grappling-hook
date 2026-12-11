// @check US-030-1-3 A player who joins while a rope is up and held sees it as the others do, with its holder, and can use every rope action and key as a player who was there from the start
// @tags acceptance acceptance-m04 US-030 PLAT-08 MP-01 ROPE-05
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 600
//
// US-030 criteria 1 and 3, PLAT-08's "every rope up, with its holder". p1 places the long rope on
// M00's face (M03's "rope"); p2, in the game (joined first where the setup has it out), holds it
// from its foot. p1 leaves the mission and joins again, so that p1 is the player who joins with a
// rope up. Before it acts, p1's machine reads the rope's state as the server has it (anchor,
// holder p2, length, bottom, item, source, facing and the rope count, M03's "state": the same
// length and the same spare on the ground) and draws it within 1 m of the server's rope, from the
// anchor (MP-01, M03's "seenAlike"). Then p2 lets go, and p1 uses every rope action and key as a
// player does (M03's "everyKey": get on and retrieve offered, get on from the menu, climb up,
// climb down, slide, move right, move left, push off, let go, get on from the top, climb over),
// each doing what docs/climbing.md says.

private _m3 = call skd_lib_acceptance_m03;
if !("p2" in (call skd_fnc_machines)) then { ["p2"] call skd_fnc_join };
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _p2 = ["p2"] call skd_fnc_player;
["p2", _p2, _anchor] call (_m3 get "otherOn");
[{ if ((player getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF") then { [player] call agh_fnc_letGo } }, [], "p2"] call skd_fnc_cleanup;

["p1 joins with the rope up and held, and sees it as it is", {
    params ["_anchor", "_p2", "_m3"];
    ["p1"] call skd_fnc_leave;
    ["p1"] call skd_fnc_join;
    ["p1", { ((_this select 0) getVariable ["agh_ropeDrawn", []]) isNotEqualTo [] }, "p1 draws the rope after it joins", 30, [_anchor]] call skd_fnc_waitUntil;
    private _srv = [_anchor] call (_m3 get "srvState");
    ["the server's rope state", _srv] call skd_fnc_evidence;
    [_srv select 1, "==", _p2, "the server has p2 as the holder (the check's staging)"] call skd_fnc_expect;
    ["p1", { _this call ((call skd_lib_acceptance_m03) get "state") }, "==", _srv, "p1 reads the rope as the server has it: length, spare on the ground and p2 on it", 5, [_anchor]] call skd_fnc_expectOn;
    private _seen = [_anchor, ["p1", "p2"]] call (_m3 get "seenAlike");
    ["[machine, apart from the server's rope m, holder it reads]", _seen] call skd_fnc_evidence;
    {
        _x params ["_who", "_apart", "_holder"];
        [_apart, "<=", 1, format ["%1 draws the rope within 1 m of the server's", _who]] call skd_fnc_expect;
        [_holder, "==", _p2, format ["%1 reads p2 on the rope", _who]] call skd_fnc_expect;
    } forEach _seen;
}, [_anchor, _p2, _m3]] call skd_fnc_step;

["p1, who joined late, uses every rope action and key", {
    params ["_top", "_anchor", "_p2", "_m3"];
    ["p2", _p2, _anchor] call (_m3 get "otherOff");
    private _r = [_top, _anchor] call (_m3 get "everyKey");
    ["[what, held, the reading]", _r] call skd_fnc_evidence;
    [count _r, "==", 11, "every action and key was tried"] call skd_fnc_expect;
    { [_x select 1, "==", true, format ["%1 works for the player who joined late", _x select 0]] call skd_fnc_expect } forEach _r;
}, [_top, _anchor, _p2, _m3]] call skd_fnc_step;
