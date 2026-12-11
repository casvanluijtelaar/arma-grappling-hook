// @check US-049-1-2 While I am on my grapple gun's line nobody else is offered Get on or Retrieve for it, and a get on or retrieve request for it is refused while I stay as I am
// @tags acceptance acceptance-m04 US-049 GUN-05
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-049 criteria 1 and 2 and GUN-05. p1 gets on its line and rides up 1.5 s. The other (p2 where
// it is in the game, else a soldier local to p1's machine, M03's "other") stands at the line's
// bottom, where p1 fired from.
// 1. Where the other is p2, p2 is offered neither "Get on rope" nor "Retrieve rope" within 5 s
//    (docs/grapple-gun.md: no machine lists a line for the rope actions).
// 2. The other's machine asks the server itself, agh_fnc_srvGetOn [other, line], as a modified
//    client may: it raises agh_refused [other, "taken"] (docs/grapple-gun.md) within 3 s, and
//    agh_fnc_srvRetrieve [other, line]; the server keeps p1 the line's holder, the line up with
//    its state as it was, the gun ON_LINE, the other on no rope, and p1 on the line where it was,
//    within 0.1 m.
// 3. On a dedicated server with a headless client, the headless client asks for a soldier of its
//    own: no answer, nothing changes (its "AGH|refused|agh_fnc_srvGetOn" log line is read after
//    the run).

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line", "", "", "_feet"];
private _unit = ["p1"] call skd_fnc_player;
["agh_climbUp", 1.5] call (_m4 get "ride");
([] call ((call skd_lib_acceptance_m03) get "other")) params ["_who", "_other"];
private _at = _feet vectorAdd [0.6, 0, 0];
if (_who isEqualTo "p2") then {
    [_who, [_at select 0, _at select 1, getTerrainHeightASL _at], 0] call skd_fnc_place;
} else {
    ["p1", { params ["_u", "_at"]; _u setVelocity [0, 0, 0]; _u setPosASL [_at select 0, _at select 1, getTerrainHeightASL _at]; true }, [_other, _at]] call skd_fnc_on;
};
[_who, { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], _who] call skd_fnc_cleanup;

// (body) What holds: [the server's line state, the gun's state, the other's rope, p1's climb
// state and feet as its machine has them].
private _held = {
    params ["_line", "_unit", "_other"];
    [
        ["server", { (_this call ((call skd_lib_acceptance_m04) get "lineState")) select [0, 8] }, [_line]] call skd_fnc_on,
        ["server", { (_this select 0) getVariable ["agh_gunState", ""] }, [_unit]] call skd_fnc_on,
        ["server", { (_this select 0) getVariable ["agh_onRope", objNull] }, [_other]] call skd_fnc_on,
        ["p1", { [player getVariable ["agh_climbState", "OFF"], getPosASL player] }] call skd_fnc_on
    ]
};

if (_who isEqualTo "p2") then {
    ["no other player is offered the rope actions for the line", {
        params ["_line"];
        private _seen = [];
        {
            private _o = ["p2", { [_this select 0] call ((call skd_lib_acceptance_m00) get "offered") }, format ["p2 is offered %1", _x], 5, [_x]] call skd_fnc_tryWaitUntil;
            _seen pushBack [_x, _o];
        } forEach ["Get on rope", "Retrieve rope"];
        ["[action, offered to p2]", _seen] call skd_fnc_evidence;
        [_seen apply { _x select 1 }, "==", [false, false], "p2 is offered neither Get on rope nor Retrieve rope at p1's line"] call skd_fnc_expect;
    }, [_line]] call skd_fnc_step;
};

["a get on and a retrieve for the line are refused and p1 stays as it is", {
    params ["_line", "_unit", "_who", "_other", "_held"];
    private _before = [_line, _unit, _other] call _held;
    [_who, { params ["_u", "_l"]; [_u, _l] remoteExecCall ["agh_fnc_srvGetOn", 2]; true }, [_other, _line]] call skd_fnc_on;
    private _taken = [_who, { (acc_m02_refused findIf { ((_x select 1) select 1) isEqualTo "taken" && { ((_x select 1) select 0) isEqualTo (_this select 0) } }) >= 0 }, "the other's machine hears taken", 3, [_other]] call skd_fnc_tryWaitUntil;
    [_who, { params ["_u", "_l"]; [_u, _l] remoteExecCall ["agh_fnc_srvRetrieve", 2]; true }, [_other, _line]] call skd_fnc_on;
    [3, "server"] call ((call skd_lib_acceptance_m04) get "pass");
    private _after = [_line, _unit, _other] call _held;
    private _refused = [_who, { acc_m02_refused }] call skd_fnc_on;
    ["[line state, gun, the other's rope, p1 [climb state, feet]] before and after; refusals on the other's machine", [_before, _after, _refused]] call skd_fnc_evidence;
    [_taken, "==", true, "the server refuses the get on with taken"] call skd_fnc_expect;
    [_after select [0, 3], "==", _before select [0, 3], "the line, its holder p1 and the gun stay as they were; the other is on no rope"] call skd_fnc_expect;
    [isNull (_after select 2), "==", true, "the other is on no rope"] call skd_fnc_expect;
    [((_after select 3) select 0), "==", ((_before select 3) select 0), "p1's climb state is as it was"] call skd_fnc_expect;
    [((_after select 3) select 1) distance ((_before select 3) select 1), "<", 0.1, "p1 is not moved"] call skd_fnc_expect;
}, [_line, _unit, _who, _other, _held]] call skd_fnc_step;

if ("hc1" in (call skd_fnc_machines)) then {
    ["a headless client's get on for its own soldier is dropped", {
        params ["_line", "_unit", "_other", "_held", "_at"];
        private _before = [_line, _unit, _other] call _held;
        private _s = ["hc1", {
            params ["_l", "_at"];
            private _g = createGroup [west, true];
            private _s = _g createUnit ["B_Soldier_F", [_at select 0, (_at select 1) - 0.6, 0], [], 0, "CAN_COLLIDE"];
            _s disableAI "MOVE"; _s disableAI "PATH";
            acc_m04_hcSoldier = _s;
            [_s, _l] remoteExecCall ["agh_fnc_srvGetOn", 2];
            netId _s
        }, [_line, _at]] call skd_fnc_on;
        [{ if (!isNil "acc_m04_hcSoldier") then { deleteVehicle acc_m04_hcSoldier; acc_m04_hcSoldier = nil } }, [], "hc1"] call skd_fnc_cleanup;
        [3, "server"] call ((call skd_lib_acceptance_m04) get "pass");
        private _after = [_line, _unit, _other] call _held;
        private _srvOn = ["server", { private _s = objectFromNetId (_this select 0); if (isNull _s) then { "unknown" } else { _s getVariable ["agh_onRope", objNull] } }, [_s]] call skd_fnc_on;
        ["before and after; the headless client's soldier's rope on the server", [_before, _after, _srvOn]] call skd_fnc_evidence;
        [_after select [0, 3], "==", _before select [0, 3], "the line, its holder p1 and the gun stay as they were"] call skd_fnc_expect;
        [_srvOn isEqualTo "unknown" || { isNull _srvOn }, "==", true, "the headless client's soldier is on no rope"] call skd_fnc_expect;
        [((_after select 3) select 1) distance ((_before select 3) select 1), "<", 0.1, "p1 is not moved"] call skd_fnc_expect;
    }, [_line, _unit, _other, _held, _at]] call skd_fnc_step;
};
