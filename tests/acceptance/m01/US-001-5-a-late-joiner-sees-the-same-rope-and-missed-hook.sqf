// @check US-001-5 A player who joins later sees the rope that went up and the hook that missed where every other player has them
// @tags acceptance acceptance-m01 US-001 US-025 ROPE-01 FB-01
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 240
//
// US-001 and US-025 for a player who joins in progress (docs/thrown-hook.md: a missed hook lies
// "the same on every machine and for a player who joins later"; docs/placed-rope.md). p1 throws
// the short hook onto a container's lip, a catch, then the long hook at open ground, a miss, and
// the missed hook comes to rest. Then p2 joins. p2 draws the rope hanging from the lip as
// ROPE-01 says ("hangs"), within 1 m of the server's rope (agh_fnc_ropePose), reads the same
// rope count, and has the missed hook, with the long hook in it, within 0.3 m of where the
// server has it.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
private _r = ["agh_hook_short"] call (_acc get "catchAt");
_r params ["_anchor", "_shot", "_lip", "_obj", "_dec"];
[_dec select 2, "==", "catch", "the short hook catches on the container's lip"] call skd_fnc_expect;

["the long hook misses on open ground and comes to rest", {
    private _acc = call skd_lib_acceptance_m01;
    private _x0 = (_acc get "X") - 25;
    private _y0 = _acc get "Y";
    ["p1", [_x0, _y0, getTerrainHeightASL [_x0, _y0]], 0] call skd_fnc_place;
    ["p1", { [["agh_hook_long"]] call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    ["p1", "agh_hook_long"] call (_acc get "throw");
    private _dec = [_seen] call (_acc get "decided");
    [_dec select [1, 2], "==", ["agh_hook_long", "miss"], "the long hook misses"] call skd_fnc_expect;
    ["server", { private _h = allMissionObjects "agh_hook_holder"; count _h == 1 && { vectorMagnitude velocity (_h select 0) < 0.01 } }, "the missed hook comes to rest", 15] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2 joins and sees the rope as every other player does", {
    params ["_anchor", "_lip"];
    ["p2"] call skd_fnc_join;
    ["p2", { (_this select 0) getVariable ["agh_length", -1] }, "==", 15, "p2 has the rope's state", 30, [_anchor]] call skd_fnc_expectOn;
    ["p2", { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "hangs") }, "==", [], "p2 draws the rope hanging from the lip as ROPE-01 says", 15, [_anchor, _lip]] call skd_fnc_expectOn;
    private _pose = ["server", { [_this select 0, []] call agh_fnc_ropePose }, [_anchor]] call skd_fnc_on;
    private _apart = ["p2", { [_this select 0, _this select 1] call ((call skd_lib_acceptance_m01) get "apart") }, [_anchor, _pose]] call skd_fnc_on;
    ["p2: points drawn, points posed, farthest apart m", _apart] call skd_fnc_evidence;
    [_apart select 2, "<", 1, "p2 draws the rope within 1 m of the server's rope"] call skd_fnc_expect;
    private _count = ["server", { agh_ropeCount }] call skd_fnc_on;
    ["p2", { agh_ropeCount }, "==", _count, "p2 reads the server's rope count", 10] call skd_fnc_expectOn;
}, [_anchor, _lip]] call skd_fnc_step;

["p2 sees the missed hook where the server has it", {
    private _h = ["server", { allMissionObjects "agh_hook_holder" select 0 }] call skd_fnc_on;
    private _at = ["server", { getPosASL (_this select 0) }, [_h]] call skd_fnc_on;
    ["p2", { (getPosASL (_this select 0)) distance (_this select 1) }, "<", 0.3, "p2 has the missed hook where the server has it", 10, [_h, _at]] call skd_fnc_expectOn;
    ["p2", { magazineCargo (_this select 0) }, "==", ["agh_hook_long"], "p2's missed hook holds the long hook", 10, [_h]] call skd_fnc_expectOn;
}] call skd_fnc_step;
