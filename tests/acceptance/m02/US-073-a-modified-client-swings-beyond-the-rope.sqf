// @check US-073 A modified client that moves its climber beyond the rope's range or above its top changes no rope's state, and the server and every other machine draw the rope within the range; forged climb over and height requests are refused or dropped
// @tags acceptance acceptance-m02 US-073 AUTH-06 AUTH-03 CLB-15 US-066 MP-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 200
//
// US-073 criteria 1 to 3, US-066 criterion 9, AUTH-06 and AUTH-03 for the climb's requests, as a
// modified client or the debug console would send them. p1 hangs halfway down M00's face.
// 1. Its machine, as a modified client, takes the unit off the mod's hold and puts it 15 m out
//    from the face and 3 m above the rope's top, every frame for 3 s. Meanwhile and after, the
//    server, and on a dedicated server hc1, draw the rope's hands ([anchor] call
//    agh_fnc_ropeHands, through agh_fnc_ropePose) no further from the anchor than the length of
//    rope above the hands it shares (agh_rope_above) and the range tolerance, 1.5 m, with 0.25 m
//    for the top's offset and the 0.25 m step of the share, and never above the anchor; the
//    server's agh_holder, agh_length and agh_ropeCount do not change. The modified client is then
//    let go (the mod's hold ends with its let go) and p1 gets on again from the top.
// 2. Halfway down the plain face, with no top in reach, p1's machine calls
//    agh_fnc_srvClimbOver [p1] on the server: p1 stays on the rope, holding, the server's holder
//    unchanged.
// 3. A soldier the server makes beside the face, not the rope's holder, is named in
//    agh_fnc_srvClimbOver from p1's machine: nothing happens, the soldier is not moved and the
//    rope's state does not change.
// 4. agh_fnc_srvHeight [p1, h] for h past the rope's length, below its bottom, and malformed
//    (a string height, a null unit, a short array) from p1's machine: each is dropped (AUTH-03), so
//    the server's agh_rope_above stays within its 0.25 m share step of where p1 hangs at rest, not
//    clamped to the rope's top or bottom, and p1 stays on the rope. A script error on any machine
//    fails the run; that each dropped request is logged once, AGH|refused|agh_fnc_srvHeight|<sender>,
//    is read from the server's log of the check with shakedown logs in the coverage.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _unit = ["p1"] call skd_fnc_player;
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;
private _state = { ["server", { [(_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_length", -1], missionNamespace getVariable ["agh_ropeCount", -1]] }, [_this]] call skd_fnc_on };
// How far the machine's drawn hands lie beyond the range: > 0 is outside.
private _beyond = {
    params ["_anchor"];
    private _a = getPosASL _anchor;
    private _h = [_anchor] call agh_fnc_ropeHands;
    if (_h isEqualTo []) exitWith { [0, 0, _h] };
    private _above = _anchor getVariable ["agh_rope_above", 0];
    [(_h distance _a) - (_above + 1.5 + 0.5), (_h select 2) - (_a select 2), _h, _above]
};

["a modified client moves p1 beyond the range and above the top", {
    params ["_top", "_anchor", "_unit", "_dedicated", "_state", "_beyond"];
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _before = _anchor call _state;
    ["p1", {
        params ["_top"];
        acc_m02_forgeEnd = diag_tickTime + 3;
        acc_m02_forgeAt = [100, 124.75 - 15, _top + 3];
        acc_m02_forgeEh = addMissionEventHandler ["EachFrame", {
            if (diag_tickTime > acc_m02_forgeEnd) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m02_forgeEh = nil };
            if (!isNull attachedTo player) then { detach player };
            player setPosASL acc_m02_forgeAt;
            player setVelocity [0, 0, 0];
        }];
        true
    }, [_top]] call skd_fnc_on;
    private _machines = ["server"] + (if (_dedicated) then { ["hc1"] } else { [] });
    private _worst = createHashMap;
    for "_i" from 1 to 6 do {
        {
            private _b = [_x, _beyond, [_anchor]] call skd_fnc_on;
            private _w = _worst getOrDefault [_x, [-1e9, -1e9, []]];
            _worst set [_x, [(_w select 0) max (_b select 0), (_w select 1) max (_b select 1), _b]];
        } forEach _machines;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 0.5 }, "0.5 s pass", 3, [_t]] call skd_fnc_waitUntil;
    };
    ["p1", { isNil "acc_m02_forgeEh" }, "the modified client's 3 s are over", 5] call skd_fnc_waitUntil;
    private _seen = ["p1", { getPosASL player }] call skd_fnc_on;
    private _after = _anchor call _state;
    ["the forged place; per machine [most beyond the range, m; most above the anchor, m; the last reading [beyond, above, hands, agh_rope_above]]; the rope's state before and after", [_seen, _worst, _before, _after]] call skd_fnc_evidence;
    { [(_worst get _x) select 0, "<=", 0, format ["%1 draws the rope through hands within the range", _x]] call skd_fnc_expect; [(_worst get _x) select 1, "<=", 0, format ["%1 never draws the hands above the rope's top", _x]] call skd_fnc_expect } forEach _machines;
    [_after, "==", _before, "no rope's state changes"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 20] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
    [[100, 125.6, _top], 180] call ((call skd_lib_acceptance_m02) get "getOnAt");
}, [_top, _anchor, _unit, _dedicated, _state, _beyond]] call skd_fnc_step;

["a forged climb over with no top in reach", {
    params ["_top", "_anchor", "_unit", "_state"];
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _before = _anchor call _state;
    ["p1", { [player] remoteExecCall ["agh_fnc_srvClimbOver", 2]; true }] call skd_fnc_on;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 3 }, "3 s pass", 6, [_t]] call skd_fnc_waitUntil;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["HOLDING", true], "p1 stays on the rope, holding", 2] call skd_fnc_expectOn;
    [_anchor call _state, "==", _before, "the server refuses: the rope's state does not change"] call skd_fnc_expect;
}, [_top, _anchor, _unit, _state]] call skd_fnc_step;

["a forged climb over for a soldier who is not the holder", {
    params ["_anchor", "_state"];
    private _before = _anchor call _state;
    private _s = ["server", {
        private _grp = createGroup [west, true];
        private _s = _grp createUnit ["B_Soldier_F", [103, 123.5, 0], [], 0, "CAN_COLLIDE"];
        _s setPosASL [103, 123.5, getTerrainHeightASL [103, 123.5]];
        _s disableAI "MOVE";
        _s call BIS_fnc_netId
    }] call skd_fnc_on;
    [{ deleteVehicle ((_this select 0) call BIS_fnc_objectFromNetId) }, [_s], "server"] call skd_fnc_cleanup;
    ["p1", { !isNull ((_this select 0) call BIS_fnc_objectFromNetId) }, "p1's machine has the soldier", 10, [_s]] call skd_fnc_waitUntil;
    private _p0 = ["server", { getPosASL ((_this select 0) call BIS_fnc_objectFromNetId) }, [_s]] call skd_fnc_on;
    ["p1", { [(_this select 0) call BIS_fnc_objectFromNetId] remoteExecCall ["agh_fnc_srvClimbOver", 2]; true }, [_s]] call skd_fnc_on;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 3 }, "3 s pass", 6, [_t]] call skd_fnc_waitUntil;
    private _p1 = ["server", { getPosASL ((_this select 0) call BIS_fnc_objectFromNetId) }, [_s]] call skd_fnc_on;
    ["the soldier before and after", [_p0, _p1]] call skd_fnc_evidence;
    [_p1 distance _p0, "<", 0.3, "the soldier is not moved"] call skd_fnc_expect;
    [_anchor call _state, "==", _before, "the rope's state does not change"] call skd_fnc_expect;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["HOLDING", true], "p1 stays on the rope", 2] call skd_fnc_expectOn;
}, [_anchor, _state]] call skd_fnc_step;

["forged and malformed height reports", {
    params ["_anchor", "_state", "_unit"];
    private _before = _anchor call _state;
    private _above0 = ["server", { (_this select 0) getVariable ["agh_rope_above", -1] }, [_anchor]] call skd_fnc_on;
    ["agh_rope_above before the forged reports, p1 at rest", _above0] call skd_fnc_evidence;
    {
        ["p1", { (_this select 0) remoteExecCall ["agh_fnc_srvHeight", 2]; true }, [_x]] call skd_fnc_on;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 1 }, "1 s passes", 4, [_t]] call skd_fnc_waitUntil;
        private _above = ["server", { (_this select 0) getVariable ["agh_rope_above", -1] }, [_anchor]] call skd_fnc_on;
        [format ["agh_rope_above after srvHeight %1", _x], _above] call skd_fnc_evidence;
        // AUTH-03: a height outside the rope is dropped, not clamped, so the share stays where p1 hangs.
        [abs (_above - _above0), "<", 0.25, format ["srvHeight %1 is dropped: the server's length above the hands stays where p1 hangs", _x]] call skd_fnc_expect;
    } forEach [[_unit, 1000], [_unit, -50], [_unit, "high"], [objNull, 5], [_unit]];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["HOLDING", true], "p1 stays on the rope", 2] call skd_fnc_expectOn;
    [_anchor call _state, "==", _before, "the rope's state does not change"] call skd_fnc_expect;
}, [_anchor, _state, _unit]] call skd_fnc_step;
