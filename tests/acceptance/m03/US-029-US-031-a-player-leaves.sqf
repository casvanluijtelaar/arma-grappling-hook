// @check US-029 US-031 A player who leaves the game on the rope they put up frees it at once, the rope stays as it was, and another player gets on it and retrieves it
// @tags acceptance acceptance-m03 US-029 US-031 US-011 PLAT-09 MP-03
// @setups dedicated-two-cba
// @timeout 240
//
// PLAT-09 "any rope they held, free" with MP-02's "as soon as the server learns of it", for a
// player who leaves (the crash is DEF-05's fallback, a G7 hand over). p1 holds the rope it put up
// 3 m up and leaves the mission (skd_fnc_leave). The server has the rope free within 2 s of the
// frame it no longer lists p1 among its players (docs/multiplayer.md, "Disconnect": at once),
// and the rest of its state unchanged (length, bottom, item, source, facing, count); the unit, if
// it stays behind, is on no rope. Then p2 gets on the rope from the menu, lets go
// and retrieves it from the menu (US-031 criterion 2).

private _m0 = call skd_lib_acceptance_m00;
private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _who = ["p1", "p2"] select ("p2" in (call skd_fnc_machines));
private _gone = ["p1"] call skd_fnc_player;
[] call (_m3 get "getOnFoot");
["held at", [3] call (_m0 get "climbTo")] call skd_fnc_evidence;
private _before = [_anchor] call (_m3 get "srvState");

["p1 leaves while on the rope, and the server frees it", {
    params ["_anchor", "_before", "_gone", "_m3"];
    ["server", {
        params ["_a", "_u"];
        acc_m03_left = -1; acc_m03_freed = -1;
        acc_m03_leftEh = addMissionEventHandler ["EachFrame", {
            _thisArgs params ["_a", "_u"];
            if (acc_m03_left < 0 && { !(_u in allPlayers) }) then { acc_m03_left = diag_tickTime };
            if (acc_m03_freed < 0 && { isNull (_a getVariable ["agh_holder", objNull]) }) then { acc_m03_freed = diag_tickTime };
            if (acc_m03_left >= 0 && { acc_m03_freed >= 0 }) then { removeMissionEventHandler ["EachFrame", _thisEventHandler] };
        }, [_a, _u]];
        true
    }, [_anchor, _gone]] call skd_fnc_on;
    ["p1"] call skd_fnc_leave;
    private _both = ["server", { acc_m03_left >= 0 && { acc_m03_freed >= 0 } }, "the server has p1 gone and the rope free", 30] call skd_fnc_tryWaitUntil;
    private _t = ["server", { [acc_m03_left, acc_m03_freed] }] call skd_fnc_on;
    [1, "server"] call (_m3 get "pass");
    private _after = [_anchor] call (_m3 get "srvState");
    private _unit = ["server", { params ["_u"]; if (isNull _u) then { "gone" } else { [_u getVariable ["agh_onRope", objNull], isNull attachedTo _u] } }, [_gone]] call skd_fnc_on;
    ["on the server's clock [p1 gone from the players, the rope free]; the rope before and after; the unit left behind [agh_onRope, attached to nothing]", [_t, _before, _after, _unit]] call skd_fnc_evidence;
    [_both, "==", true, "the server has p1 gone and the rope free"] call skd_fnc_expect;
    [(_t select 1) - (_t select 0), "<=", 2, "the server frees the rope within 2 s of p1 leaving"] call skd_fnc_expect;
    [_after select 1, "==", objNull, "the rope is free"] call skd_fnc_expect;
    [_after select [2, 6], "==", _before select [2, 6], "the rest of the rope's state is unchanged and the rope is up"] call skd_fnc_expect;
    [_after select 0, "==", true, "the rope is up"] call skd_fnc_expect;
    if (_unit isNotEqualTo "gone") then { [[isNull (_unit select 0), _unit select 1], "==", [true, true], "the unit left behind is on no rope"] call skd_fnc_expect };
}, [_anchor, _before, _gone, _m3]] call skd_fnc_step;

["a player gets on the freed rope", {
    params ["_who", "_anchor", "_m3"];
    if (_who isEqualTo "p1") then { ["p1"] call skd_fnc_join };
    [_who, { !(((_this select 0) getVariable ["agh_ropeDrawn", []]) isEqualTo []) }, format ["%1 draws the rope", _who], 30, [_anchor]] call skd_fnc_waitUntil;
    private _unit = [_who] call skd_fnc_player;
    [_who, [104, 119, getTerrainHeightASL [104, 119]], 0] call skd_fnc_place;
    // The unit p1 left behind may still stand at the foot: the player takes the rope beside it.
    [_who, (call skd_lib_acceptance_m03) get "BESIDE"] call (_m3 get "getOnFoot");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, format ["the server has %1 as the holder", _who], 5, [_anchor]] call skd_fnc_expectOn;
    [_who, "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, format ["%1 lets go", _who], 5, [_anchor]] call skd_fnc_expectOn;
    [_who, { call ((call skd_lib_acceptance_m00) get "landed") }, format ["%1 lands", _who], 15] call skd_fnc_waitUntil;
    [_who, _unit, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], format ["%1 takes the rope down", _who], 10] call skd_fnc_expectOn;
    if (_who isEqualTo "p2") then { ["p1"] call skd_fnc_join };
}, [_who, _anchor, _m3]] call skd_fnc_step;
