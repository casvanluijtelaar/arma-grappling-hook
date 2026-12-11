// @check US-029-1 A player who leaves the mission while on a rope frees it as soon as the server learns of it, and the next player gets on
// @tags acceptance acceptance-m04 US-029 MP-02 PLAT-09
// @setups dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-029 criterion 1 and MP-02 for a player who leaves (the crash, which reaches the server at its
// own timeout and is then the same disconnect, is DEF-05's fallback, the user's in G7). p1 holds
// the long rope it placed on M00's face 3 m up and leaves (skd_fnc_leave). The server has the
// rope free within 2 s of the frame it no longer lists p1 among its players, the rest of the
// rope's state as it was. The next player who asks, p2 where it is in the game and else p1 joining
// again, gets on from the menu at the foot and the server has it as the holder. Criterion 2, a
// disconnect the server missed, cannot be set up: Shakedown's leave is a disconnect the server
// sees, and a crash it cannot cause (spec/07-tech-stack.md, 6.7); the server's own watch of a
// holder who is gone (docs/multiplayer.md, "Disconnect") is the backend's to test.

private _m0 = call skd_lib_acceptance_m00;
private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _who = ["p1", "p2"] select ("p2" in (call skd_fnc_machines));
private _gone = ["p1"] call skd_fnc_player;
[] call (_m3 get "getOnFoot");
["held at", [3] call (_m0 get "climbTo")] call skd_fnc_evidence;
private _before = [_anchor] call (_m3 get "srvState");

["p1 leaves on the rope and the server frees it at once", {
    params ["_anchor", "_before", "_gone", "_m3"];
    ["server", {
        params ["_a", "_u"];
        acc_m04_left = -1; acc_m04_freed = -1;
        acc_m04_leftEh = addMissionEventHandler ["EachFrame", {
            _thisArgs params ["_a", "_u"];
            if (acc_m04_left < 0 && { !(_u in allPlayers) }) then { acc_m04_left = diag_tickTime };
            if (acc_m04_freed < 0 && { isNull (_a getVariable ["agh_holder", objNull]) }) then { acc_m04_freed = diag_tickTime };
            if (acc_m04_left >= 0 && { acc_m04_freed >= 0 }) then { removeMissionEventHandler ["EachFrame", _thisEventHandler] };
        }, [_a, _u]];
        true
    }, [_anchor, _gone]] call skd_fnc_on;
    [{ if (!isNil "acc_m04_leftEh") then { removeMissionEventHandler ["EachFrame", acc_m04_leftEh]; acc_m04_leftEh = nil } }, [], "server"] call skd_fnc_cleanup;
    ["p1"] call skd_fnc_leave;
    private _both = ["server", { acc_m04_left >= 0 && { acc_m04_freed >= 0 } }, "the server has p1 gone and the rope free", 30] call skd_fnc_tryWaitUntil;
    private _t = ["server", { [acc_m04_left, acc_m04_freed] }] call skd_fnc_on;
    private _after = [_anchor] call (_m3 get "srvState");
    ["on the server's clock [p1 gone, the rope free]; the rope before and after", [_t, _before, _after]] call skd_fnc_evidence;
    [_both, "==", true, "the server has p1 gone and the rope free"] call skd_fnc_expect;
    [(_t select 1) - (_t select 0), "<=", 2, "the rope is free within 2 s of p1 leaving"] call skd_fnc_expect;
    [_after select [2, 6], "==", _before select [2, 6], "the rest of the rope is as it was"] call skd_fnc_expect;
}, [_anchor, _before, _gone, _m3]] call skd_fnc_step;

["the next player gets on", {
    params ["_who", "_anchor", "_m3"];
    if (_who isEqualTo "p1") then { ["p1"] call skd_fnc_join };
    [_who, { !(((_this select 0) getVariable ["agh_ropeDrawn", []]) isEqualTo []) }, format ["%1 draws the rope", _who], 30, [_anchor]] call skd_fnc_waitUntil;
    private _unit = [_who] call skd_fnc_player;
    [_who, (call skd_lib_acceptance_m03) get "BESIDE"] call (_m3 get "getOnFoot");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, format ["the server has %1 as the holder", _who], 5, [_anchor]] call skd_fnc_expectOn;
    [_who, "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, format ["%1 lets go", _who], 5, [_anchor]] call skd_fnc_expectOn;
    if (_who isEqualTo "p2") then { ["p1"] call skd_fnc_join };
}, [_who, _anchor, _m3]] call skd_fnc_step;
