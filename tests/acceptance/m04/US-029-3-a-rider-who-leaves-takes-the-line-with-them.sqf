// @check US-029-3 A player who leaves the mission while on their grapple gun's line takes the line with them at once, and nothing of it stays on the edge
// @tags acceptance acceptance-m04 US-029 MP-02 PLAT-09 GUN-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-029 criterion 3, PLAT-09's "any grapple gun line of theirs, gone" and docs/grapple-gun.md,
// "Getting off": a shooter who leaves the game takes their line with them at once, and no reel is
// left (MP-02). p1 rides the line up 2.5 s and leaves the mission (skd_fnc_leave, which the server
// sees as a disconnect). The server has the line free within 2 s of the frame it no longer lists
// p1 among its players, with no reel on p1's gun, and the line anchor gone within 4 s, the 2 s more
// a rope's anchor stays for its event to go out (docs/placed-rope.md); nothing of the line stays: no line anchor, rope or missed hook. Every
// player left in the game (p2 where it is) has no line and draws none at the face. p1 joins again,
// as a joining player like any other: it has no line, draws none, and its new unit is on no line.
// The crash half of the criterion's "leaves or crashes" is DEF-05's fallback, the user's in G7.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _gone = ["p1"] call skd_fnc_player;

["p1 leaves on the line and the line goes with it", {
    params ["_line", "_gone"];
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_climbUp", 2.5] call (_m4 get "ride");
    ["server", {
        params ["_a", "_u"];
        acc_m04_left = -1; acc_m04_lineGone = -1; acc_m04_lineFree = -1; acc_m04_reels = [];
        acc_m04_leftEh = addMissionEventHandler ["EachFrame", {
            _thisArgs params ["_a", "_u"];
            if (acc_m04_left < 0 && { !(_u in allPlayers) }) then { acc_m04_left = diag_tickTime };
            if (acc_m04_lineFree < 0 && { isNull _a || { isNull (_a getVariable ["agh_holder", objNull]) } }) then { acc_m04_lineFree = diag_tickTime };
            if (!isNull _u && { (_u getVariable ["agh_gunState", ""]) isEqualTo "REELING" }) then { acc_m04_reels pushBackUnique "REELING" };
            if (acc_m04_lineGone < 0 && { isNull _a }) then { acc_m04_lineGone = diag_tickTime };
            if (acc_m04_left >= 0 && { acc_m04_lineGone >= 0 }) then { removeMissionEventHandler ["EachFrame", _thisEventHandler] };
        }, [_a, _u]];
        true
    }, [_line, _gone]] call skd_fnc_on;
    [{ if (!isNil "acc_m04_leftEh") then { removeMissionEventHandler ["EachFrame", acc_m04_leftEh]; acc_m04_leftEh = nil } }, [], "server"] call skd_fnc_cleanup;
    ["p1"] call skd_fnc_leave;
    private _both = ["server", { acc_m04_left >= 0 && { acc_m04_lineGone >= 0 } }, "the server has p1 gone and the line gone", 30] call skd_fnc_tryWaitUntil;
    private _t = ["server", { [acc_m04_left, acc_m04_lineGone, acc_m04_lineFree, acc_m04_reels] }] call skd_fnc_on;
    ["on the server's clock [p1 gone from the players, the line anchor gone, the line free, a reel seen on p1's unit]", _t] call skd_fnc_evidence;
    [_both, "==", true, "the server has p1 gone and its line gone"] call skd_fnc_expect;
    [(_t select 2) - (_t select 0), "<=", 2, "the line is free within 2 s of p1 leaving"] call skd_fnc_expect;
    [(_t select 1) - (_t select 0), "<=", 4, "the line anchor goes within 4 s of p1 leaving: the line free, and the 2 s a rope's anchor waits for its event to go out (docs/placed-rope.md)"] call skd_fnc_expect;
    [_t select 3, "==", [], "no reel is left: p1's gun is never REELING"] call skd_fnc_expect;
    [1, "server"] call (_m4 get "pass");
    [0, 0, "after p1 left:", ["server"] + ((call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" && { _x isNotEqualTo "p1" } })] call (_m4 get "nothingLeft");
}, [_line, _gone]] call skd_fnc_step;

["p1 joins again and finds no line", {
    ["p1"] call skd_fnc_join;
    private _m4 = call skd_lib_acceptance_m04;
    [0, 0, "after p1 joined again:"] call (_m4 get "nothingLeft");
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "p1's new unit is on no line", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;
