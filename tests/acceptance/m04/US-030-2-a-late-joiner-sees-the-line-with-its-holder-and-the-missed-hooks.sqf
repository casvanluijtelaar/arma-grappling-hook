// @check US-030-2 A player who joins while a grapple line is out sees it with its holder as the server has it, and the missed hooks where they lie, and the line goes for them when it reels in
// @tags acceptance acceptance-m04 US-030 PLAT-08 MP-01 ROPE-05
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 240
//
// US-030 criterion 2 and PLAT-08: "every missed hook on the ground; every grapple gun line out,
// with its holder". p1 throws the short hook at open ground, a miss that leaves a missed hook,
// and gets on the gun's line and rides up 2.5 s. p2 joins (skd_fnc_join). Before it acts, p2 has
// the line anchor with the server's state (holder and shooter p1, length, bottom, item, source,
// facing), reads p1's agh_onRope as the line, and draws the line within 1 m of the server's pose
// from the hook to p1's hands, from within 0.6 m of the line anchor to within 0.6 m of p1's hands
// as p2 draws them, with no point at the map origin (MP-01). The missed hook lies within 0.1 m
// of where the server has it. Then p1 lets go: the line reels in and goes on p2 too, which draws
// nothing of it at the face.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;
["p1", { player allowDamage false; true }] call skd_fnc_on;

["p1 leaves a missed hook on open ground", {
    private _acc = call skd_lib_acceptance_m01;
    private _g = getTerrainHeightASL [130, 110];
    private _row = ["open ground", objNull, [130, 110, _g], 180, 2, 8] call (_acc get "throwOnce");
    [(_row select 2) select 2, "==", "miss", "the hook thrown at open ground misses (the check's staging)"] call skd_fnc_expect;
}] call skd_fnc_step;

private _holder = objNull;
["p1 rides the gun's line and p2 joins", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ["p1", { _this call ((call skd_lib_acceptance_m04) get "kit") }, [_unit]] call skd_fnc_on;
    ([_top, _fy] call (_m4 get "onLine")) params ["_line"];
    ["agh_climbUp", 2.5] call (_m4 get "ride");
    ["p2"] call skd_fnc_join;
    private _p2 = ["p2"] call skd_fnc_player;
    ["p2", { !isNull (_this select 0) && { ((_this select 0) getVariable ["agh_ropeDrawn", []]) isNotEqualTo [] } }, "p2 draws the line", 30, [_line]] call skd_fnc_waitUntil;
    private _srv = ["server", { (_this call ((call skd_lib_acceptance_m04) get "lineState")) select [0, 8] }, [_line]] call skd_fnc_on;
    ["p2", { (_this call ((call skd_lib_acceptance_m04) get "lineState")) select [0, 8] }, "==", _srv, "p2 reads the line's state as the server has it, p1 its holder", 5, [_line]] call skd_fnc_expectOn;
    ["p2", { (_this select 0) getVariable ["agh_onRope", objNull] }, "==", _line, "p2 has p1 on the line", 5, [_unit]] call skd_fnc_expectOn;
    private _pose = ["server", { [_this select 0, [_this select 0] call agh_fnc_ropeHands] call agh_fnc_ropePose }, [_line]] call skd_fnc_on;
    private _d = ["p2", { _this call ((call skd_lib_acceptance_m04) get "drawn") }, [_line, _pose, _unit]] call skd_fnc_on;
    ["p2 draws the line: [points, apart from the server's m, first point to the anchor m, last point to p1's hands m, a point at the origin]", _d] call skd_fnc_evidence;
    [_d select 1, "<=", 1, "p2 draws the line within 1 m of the server's"] call skd_fnc_expect;
    [_d select 2, "<=", 0.6, "p2's line starts at the hook"] call skd_fnc_expect;
    [_d select 3, "<=", 0.6, "p2's line ends at p1's hands"] call skd_fnc_expect;
    [_d select 4, "==", false, "no point of it is at the map origin"] call skd_fnc_expect;
    private _hs = ["server", { (allMissionObjects "agh_hook_holder") apply { [netId _x, getPosASL _x] } }] call skd_fnc_on;
    [count _hs, "==", 1, "one missed hook lies on the ground (the check's staging)"] call skd_fnc_expect;
    ["p2", { private _o = objectFromNetId (_this select 0); !isNull _o && { ((getPosASL _o) distance (_this select 1)) < 0.1 } }, "p2 has the missed hook where the server has it", 10, (_hs select 0)] call skd_fnc_waitUntil;
}, [_top, _fy, _unit]] call skd_fnc_step;

["the line reels in and goes for p2 too", {
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["server", { count (allMissionObjects "agh_line_anchor") == 0 }, "the line reels in", 15] call skd_fnc_waitUntil;
    ["p2", {
        [count (allMissionObjects "agh_line_anchor"), count ((allSimpleObjects []) select { (_x distance2D [100, 124.75]) < 20 && { "rope" in toLower ((getModelInfo _x) select 1) } })]
    }, "==", [0, 0], "p2 has no line and draws none at the face", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;
