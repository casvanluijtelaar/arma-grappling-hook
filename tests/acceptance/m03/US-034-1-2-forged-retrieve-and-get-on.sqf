// @check US-034-1-2 A modified client's retrieve of a held rope, get on to an occupied rope, and requests that name another player's unit are refused, and every player keeps seeing the rope as the server holds it
// @tags acceptance acceptance-m03 US-034 MP-04 RET-02 ROPE-04 AUTH-01 AUTH-02 AUTH-09
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 180
//
// US-034 criteria 1, 2 and 4, as a modified client or the debug console sends them: p1's machine
// remote-executes the server functions of spec/07-tech-stack.md, section 6.5, itself
// (remoteExecCall [..., 2]), past the actions and their conditions.
// 1. The other holds the rope. From p1's machine, in reach: agh_fnc_srvRetrieve [p1, anchor] and
//    agh_fnc_srvGetOn [p1, anchor]. 3 s later the rope is up, its state unchanged on the server,
//    the other still on it on its own machine, p1 off any rope.
// 2. With p2 in the game (dedicated-two-*), p2 holds the rope and p1's machine sends requests that
//    name p2's unit: agh_fnc_srvLeave [p2, "letGo"], agh_fnc_srvRetrieve [p2, anchor],
//    agh_fnc_srvClimbOver [p2]. p2 stays on, the rope's state unchanged. Then, the rope free,
//    agh_fnc_srvGetOn [p2, anchor]: p2 is not put on the rope.
// 3. On a dedicated server, the rope free, a soldier the server makes stands in reach, and p1's
//    machine sends agh_fnc_srvGetOn and agh_fnc_srvRetrieve naming it, which would succeed were
//    the soldier p1's: the rope stays up and free. (In singleplayer the server's soldier is the
//    player's machine's own, and AUTH-02 makes no check.)
// After each, every player reads the holder the server has and draws the rope within 1 m of the
// server's rope (criterion 4, MP-01). A script error on any machine fails the check.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
([] call (_m3 get "other")) params ["_who", "_other"];
private _p1 = ["p1"] call skd_fnc_player;
private _players = call (_m3 get "players");
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;

// The rope as every player sees it against the server's: each player's holder is the server's,
// and each draws it within 1 m of the server's rope.
private _alike = {
    params ["_anchor", "_players", "_what"];
    private _srv = ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on;
    private _seen = [_anchor, _players] call ((call skd_lib_acceptance_m03) get "seenAlike");
    [format ["%1: the server's holder; per player [machine, drawn apart from the server's rope m, holder it reads]", _what], [_srv, _seen]] call skd_fnc_evidence;
    {
        _x params ["_m", "_apart", "_holder"];
        [_holder, "==", _srv, format ["%1 reads the holder the server has", _m]] call skd_fnc_expect;
        [_apart, "<", 1, format ["%1 draws the rope within 1 m of the server's", _m]] call skd_fnc_expect;
    } forEach _seen;
};

["a modified client retrieves and gets on the rope the other holds", {
    params ["_anchor", "_who", "_other", "_p1", "_players", "_alike", "_m3"];
    [_who, _other, _anchor] call (_m3 get "otherOn");
    private _b = _m3 get "BESIDE";
    ["p1", [_b select 0, _b select 1, getTerrainHeightASL _b], 0] call skd_fnc_place;
    ["p1", { ["Retrieve rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "p1 is in reach of the rope", 10] call skd_fnc_waitUntil;
    private _before = [_anchor] call (_m3 get "srvState");
    ["p1", {
        params ["_a"];
        [player, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, _a] remoteExecCall ["agh_fnc_srvGetOn", 2];
        true
    }, [_anchor]] call skd_fnc_on;
    [3] call (_m3 get "pass");
    private _after = [_anchor] call (_m3 get "srvState");
    ["the server's rope before and after", [_before, _after]] call skd_fnc_evidence;
    [_after, "==", _before, "the server refuses both: the rope stays, its state unchanged"] call skd_fnc_expect;
    [_who, { (_this select 0) getVariable ["agh_climbState", "OFF"] }, "!=", "OFF", "the other is still on the rope", 2, [_other]] call skd_fnc_expectOn;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull attachedTo player] }, "==", ["OFF", true], "p1 is not on the rope", 2] call skd_fnc_expectOn;
    [_anchor, _players, "after the forged retrieve and get on"] call _alike;
}, [_anchor, _who, _other, _p1, _players, _alike, _m3]] call skd_fnc_step;

if (_who isEqualTo "p2") then {
    ["a modified client sends requests that name p2's unit", {
        params ["_anchor", "_other", "_players", "_alike", "_m3"];
        private _before = [_anchor] call (_m3 get "srvState");
        ["p1", {
            params ["_a", "_u"];
            [_u, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2];
            [_u, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2];
            [_u] remoteExecCall ["agh_fnc_srvClimbOver", 2];
            true
        }, [_anchor, _other]] call skd_fnc_on;
        [3] call (_m3 get "pass");
        private _after = [_anchor] call (_m3 get "srvState");
        ["the server's rope before and after", [_before, _after]] call skd_fnc_evidence;
        [_after, "==", _before, "the server refuses requests for p2's unit: the rope's state unchanged"] call skd_fnc_expect;
        ["p2", { player getVariable ["agh_climbState", "OFF"] }, "!=", "OFF", "p2 is still on the rope", 2] call skd_fnc_expectOn;
        [_anchor, _players, "after the requests for p2's unit"] call _alike;
        ["p2", _other, _anchor] call (_m3 get "otherOff");
        ["p1", { [_this select 1, _this select 0] remoteExecCall ["agh_fnc_srvGetOn", 2]; true }, [_anchor, _other]] call skd_fnc_on;
        [3] call (_m3 get "pass");
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "p2 is not put on the rope by p1's request", 2, [_anchor]] call skd_fnc_expectOn;
        ["p2", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p2's machine has p2 off the rope", 2] call skd_fnc_expectOn;
    }, [_anchor, _other, _players, _alike, _m3]] call skd_fnc_step;
} else {
    [_who, _other, _anchor] call (_m3 get "otherOff");
};

if (_dedicated) then {
    ["a modified client sends requests that name a unit of the server", {
        params ["_anchor", "_players", "_alike", "_m3"];
        private _s = ["server", {
            private _g = createGroup [west, true];
            private _s = _g createUnit ["B_Soldier_F", [100.6, 123.6, 0], [], 0, "CAN_COLLIDE"];
            _s disableAI "MOVE";
            _s setPosASL [100.6, 123.6, getTerrainHeightASL [100.6, 123.6]];
            _s
        }] call skd_fnc_on;
        [{ deleteVehicle (_this select 0) }, [_s], "server"] call skd_fnc_cleanup;
        // By net id: a unit made a moment ago that has not reached p1's machine would arrive there
        // as a null object for good.
        ["p1", { !isNull objectFromNetId (_this select 0) }, "p1's machine has the server's soldier", 10, [netId _s]] call skd_fnc_waitUntil;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_anchor]] call skd_fnc_waitUntil;
        private _before = [_anchor] call (_m3 get "srvState");
        ["p1", {
            params ["_a", "_s"];
            [_s, _a] remoteExecCall ["agh_fnc_srvGetOn", 2];
            [_s, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2];
            true
        }, [_anchor, _s]] call skd_fnc_on;
        [3] call (_m3 get "pass");
        private _after = [_anchor] call (_m3 get "srvState");
        private _sOn = ["server", { (_this select 0) getVariable ["agh_onRope", objNull] }, [_s]] call skd_fnc_on;
        ["the server's rope before and after; the soldier's agh_onRope", [_before, _after, _sOn]] call skd_fnc_evidence;
        [_after, "==", _before, "the rope stays up and free: requests for the server's soldier are refused"] call skd_fnc_expect;
        [isNull _sOn, "==", true, "the server's soldier is on no rope"] call skd_fnc_expect;
        [_anchor, _players, "after the requests for the server's soldier"] call _alike;
    }, [_anchor, _players, _alike, _m3]] call skd_fnc_step;
};
