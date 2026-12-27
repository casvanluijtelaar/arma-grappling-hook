// @check US-073 A modified client that holds its climber beyond the rope's range or above its top changes no rope's state, and the server and every other machine draw the rope within the range; one that moves it more than 5 m in a frame takes it off the rope, which is free; forged climb over and height requests are refused or dropped
// @tags acceptance acceptance-m02 US-073 AUTH-06 AUTH-03 CLB-10 CLB-15 MP-02 US-066 MP-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-073 criteria 1 to 3, US-066 criterion 9, AUTH-06 and AUTH-03 for the climb's requests, as a
// modified client or the debug console would send them. p1 hangs on the long rope of M00's face.
// 1. Its machine, as a modified client, puts the unit in every frame for 3 s at a place 4.5 m from
//    where it hangs, within the 5 m a move in one frame may be before it takes a climber off the
//    rope (CLB-10): from 8 m of rope above its hip, 3 m out and 3.3 m down, 1.9 m beyond the
//    range; then from 3 m of rope above its hip, 4.5 m up, 1.5 m above the rope's top. In every
//    frame of it the server, and on a dedicated server hc1, draw the rope's hip ([anchor] call
//    agh_fnc_ropeHands, through agh_fnc_ropePose) no further from the rope's top, 0.71 m out
//    over the drop from the anchor (docs/climbing.md, "The swing"), than the length of rope above
//    the hip it shares (agh_rope_above) and the range tolerance, 1.5 m, with 0.25 m for the step of
//    the share, and never above it; the
//    server's agh_holder, agh_length and agh_ropeCount do not change, and p1 stays on the rope.
//    That p1's machine had its unit at the forged place, in 30 frames or more, is held too.
//    Then it moves the unit 15 m out in one frame: p1 is off the rope, which is free, up and as
//    long as before. That no other rope changes is held with a second rope by
//    m06/CLB-10-MP-02-put-elsewhere-a-climber-stays-there-and-the-rope-is-free. p1 gets on again
//    from the top.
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
[{ if (!isNil "acc_m02_forgeEh") then { removeMissionEventHandler ["EachFrame", acc_m02_forgeEh]; acc_m02_forgeEh = nil } }, [], "p1"] call skd_fnc_cleanup;
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;
private _state = { ["server", { [(_this select 0) getVariable ["agh_holder", objNull], (_this select 0) getVariable ["agh_length", -1], missionNamespace getVariable ["agh_ropeCount", -1]] }, [_this]] call skd_fnc_on };
// (body) p1, hanging at rest, is put _by from where it hangs in every frame for 3 s, and each
// machine that draws the rope reads it in every frame, after p1's machine has put its unit there.
private _forge = {
    params ["_what", "_by", "_anchor", "_machines", "_state"];
    private _before = _anchor call _state;
    ["p1", {
        acc_m02_forgeEnd = diag_tickTime + 3;
        acc_m02_forgeAt = (getPosASL player) vectorAdd (_this select 0);
        acc_m02_forged = 0;
        acc_m02_forgeEh = addMissionEventHandler ["EachFrame", {
            if (diag_tickTime > acc_m02_forgeEnd) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m02_forgeEh = nil };
            player setPosASL acc_m02_forgeAt;
            player setVelocity [0, 0, 0];
            if (((getPosASL player) distance acc_m02_forgeAt) < 0.1) then { acc_m02_forged = acc_m02_forged + 1 };
        }];
        true
    }, [_by]] call skd_fnc_on;
    {
        [_x, {
            params ["_anchor"];
            acc_m02_drawn = [_anchor, 0, -1e9, -1e9, []];
            if (!isNil "acc_m02_drawnEh") then { removeMissionEventHandler ["EachFrame", acc_m02_drawnEh] };
            acc_m02_drawnEh = addMissionEventHandler ["EachFrame", {
                acc_m02_drawn params ["_anchor", "_n", "_far", "_up", "_row"];
                private _a = (getPosASL _anchor) vectorAdd [0, -0.71, 0];
                private _h = [_anchor] call agh_fnc_ropeHands;
                if (_h isNotEqualTo []) then {
                    private _above = _anchor getVariable ["agh_rope_above", 0];
                    private _d = (_h distance _a) - (_above + 1.5 + 0.25);
                    if (_d > _far) then { _row = [_h, _above] };
                    acc_m02_drawn = [_anchor, _n + 1, _far max _d, _up max ((_h select 2) - (_a select 2)), _row];
                };
            }];
            true
        }, [_anchor]] call skd_fnc_on;
    } forEach _machines;
    ["p1", { isNil "acc_m02_forgeEh" }, "the modified client's 3 s are over", 10] call skd_fnc_waitUntil;
    private _read = _machines apply { [_x, { removeMissionEventHandler ["EachFrame", acc_m02_drawnEh]; acc_m02_drawnEh = nil; acc_m02_drawn select [1, 4] }] call skd_fnc_on };
    private _p = ["p1", { [acc_m02_forged, acc_m02_forgeAt, player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }] call skd_fnc_on;
    private _after = _anchor call _state;
    [format ["%1: [frames forged, the forged place, climb state, on a rope]; per machine of %2 [frames, most beyond the range m, most above the rope's top m, the farthest [hip, agh_rope_above]]; the rope's state before and after", _what, _machines], [_p, _read, _before, _after]] call skd_fnc_evidence;
    [_p select 0, ">=", 30, format ["p1's machine has its unit at the forged place, %1", _what]] call skd_fnc_expect;
    {
        (_read select _forEachIndex) params ["_n", "_far", "_up"];
        [_n, ">", 0, format ["%1 draws the rope, %2", _x, _what]] call skd_fnc_expect;
        [_far, "<=", 0, format ["%1 draws the rope through a hip within the range in every frame, %2", _x, _what]] call skd_fnc_expect;
        [_up, "<=", 0, format ["%1 never draws the hip above the rope's top, %2", _x, _what]] call skd_fnc_expect;
    } forEach _machines;
    [_after, "==", _before, format ["no rope's state changes, %1", _what]] call skd_fnc_expect;
    [_p select [2, 2], "==", ["HOLDING", true], format ["p1 stays on the rope, %1", _what]] call skd_fnc_expect;
};

["a modified client holds p1 beyond the range and above the top", {
    params ["_top", "_anchor", "_dedicated", "_state", "_forge"];
    private _machines = ["server"] + (if (_dedicated) then { ["hc1"] } else { [] });
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["beyond the range", [0, -3, -3.3], _anchor, _machines, _state] call _forge;
    [_top - 4] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["above the top", [0, 0, 4.5], _anchor, _machines, _state] call _forge;
}, [_top, _anchor, _dedicated, _state, _forge]] call skd_fnc_step;

["a modified client moves p1 more than 5 m in one frame", {
    params ["_top", "_anchor", "_state"];
    [_top - 9] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _before = _anchor call _state;
    ["p1", { player setVelocity [0, 0, 0]; player setPosASL [100, 109, getTerrainHeightASL [100, 109]]; true }] call skd_fnc_on;
    private _off = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 is off the rope", 1] call skd_fnc_tryWaitUntil;
    private _free = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 1, [_anchor]] call skd_fnc_tryWaitUntil;
    private _after = _anchor call _state;
    ["[p1 off, the rope free]; the rope's state before and after", [[_off, _free], _before, _after]] call skd_fnc_evidence;
    [_off, "==", true, "the move of 15 m takes p1 off the rope"] call skd_fnc_expect;
    [_free, "==", true, "the rope is free"] call skd_fnc_expect;
    [_after select [1, 2], "==", _before select [1, 2], "the rope's length and the count of ropes do not change"] call skd_fnc_expect;
    [[100, 125.6, _top], 180] call ((call skd_lib_acceptance_m02) get "getOnAt");
}, [_top, _anchor, _state]] call skd_fnc_step;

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
        [abs (_above - _above0), "<", 0.25, format ["srvHeight %1 is dropped: the server's length above the hip stays where p1 hangs", _x]] call skd_fnc_expect;
    } forEach [[_unit, 1000], [_unit, -50], [_unit, "high"], [objNull, 5], [_unit]];
    ["p1", { [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["HOLDING", true], "p1 stays on the rope", 2] call skd_fnc_expectOn;
    [_anchor call _state, "==", _before, "the rope's state does not change"] call skd_fnc_expect;
}, [_anchor, _state, _unit]] call skd_fnc_step;
