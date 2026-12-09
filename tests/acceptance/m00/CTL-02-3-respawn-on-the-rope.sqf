// @check CTL-02-3 A player who dies on a rope respawns off it, the rope freed, with the actions offered as before
// @tags acceptance acceptance-m00 CTL-02 US-009 M00-006
// @setups dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 210
//
// CTL-02-2 holds a respawn off any rope; this holds the one a player meets on a rope. p1 holds
// the rope 3 m up and dies. The server frees the rope (docs/placed-rope.md: a dead holder counts
// as free; spec/03-processes.md, PR-14 step 3), and every machine with a player reads it free.
// The respawned unit is off any rope: climb state OFF and agh_onRope null on p1 and on the
// server, "Let go of the rope" not offered; it carries the five actions, and at the rope's foot
// "Get on rope" and "Retrieve rope" are offered and work: it gets on, lets go from the menu and
// takes the rope down. As CTL-02-2, the check reads what it holds and asserts last, and has p1
// leave first only where the respawned unit is not as promised, so such a unit does not spill
// into the checks that follow.

private _acc = call skd_lib_acceptance_m00;
private _players = (call skd_fnc_machines) select { (_x select [0, 1]) isEqualTo "p" };
private _titles = ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"];

call (_acc get "cleanup");
private _top = call (_acc get "scene");
private _anchor = [_top] call (_acc get "putUp");
call (_acc get "getOnBelow");
["held at", [3] call (_acc get "climbTo")] call skd_fnc_evidence;
private _first = ["p1", { netId player }] call skd_fnc_on;

["p1", { player setDamage 1; true }] call skd_fnc_on;
private _freed = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope p1 died on", 5, [_anchor]] call skd_fnc_tryWaitUntil;
private _back = ["p1", { alive player && { netId player != (_this select 0) } }, "p1 is alive again in a new unit", 30, [_first]] call skd_fnc_tryWaitUntil;
private _unit = ["p1"] call skd_fnc_player;
private _seenFree = _players apply {
    [_x, { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, format ["%1 reads the rope free", _x], 5, [_anchor]] call skd_fnc_tryWaitUntil
};
private _offP1 = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { isNull (player getVariable ["agh_onRope", objNull]) } }, "p1's machine has the new unit off any rope", 5] call skd_fnc_tryWaitUntil;
private _offSrv = ["server", { isNull ((_this select 0) getVariable ["agh_onRope", objNull]) }, "the server has the new unit on no rope", 5, [_unit]] call skd_fnc_tryWaitUntil;
private _state = ["p1", { [player getVariable ["agh_climbState", "(none)"], player getVariable ["agh_onRope", "(none)"]] }] call skd_fnc_on;
["the new unit's agh_climbState and agh_onRope on p1", _state] call skd_fnc_evidence;
private _carried = ["p1", { private _have = (actionIDs player) apply { (player actionParams _x) select 0 }; (_this select 0) select { !(_x in _have) } isEqualTo [] }, "the respawned unit carries the five actions", 10, [_titles]] call skd_fnc_tryWaitUntil;
private _noLetGo = ["p1", { !(["Let go of the rope"] call ((call skd_lib_acceptance_m00) get "offered")) }, "Let go of the rope is not offered to the respawned p1", 5] call skd_fnc_tryWaitUntil;

// p1's body lies where it fell, at the rope's foot, and a unit put on it is pushed off the point:
// the body goes before the new unit walks up to the rope.
["server", { private _body = objectFromNetId (_this select 0); if (!isNull _body) then { deleteVehicle _body }; true }, [_first]] call skd_fnc_on;
["server", { isNull objectFromNetId (_this select 0) }, "p1's body is gone from the rope's foot", 5, [_first]] call skd_fnc_waitUntil;
["p1", [100, 123.5, getTerrainHeightASL [100, 123.5]], 0] call skd_fnc_place;
private _getOnOffered = ["p1", { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Get on rope is offered at the rope's foot", 10] call skd_fnc_tryWaitUntil;
private _retrieveOffered = ["p1", { ["Retrieve rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Retrieve rope is offered at the rope's foot", 10] call skd_fnc_tryWaitUntil;
private _gotOn = false;
private _letGo = false;
private _down = false;
if (_getOnOffered) then {
    ["p1", _unit, "Get on rope", 10] call skd_fnc_useAction;
    _gotOn = ["p1", { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] }, "the respawned p1 holds the rope", 10] call skd_fnc_tryWaitUntil;
};
if (_gotOn) then {
    private _menu = ["p1", { ["Let go of the rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Let go of the rope is offered on the rope", 5] call skd_fnc_tryWaitUntil;
    if (_menu) then {
        ["p1", _unit, "Let go of the rope", 5] call skd_fnc_useAction;
        _letGo = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { call ((call skd_lib_acceptance_m00) get "landed") } }, "the respawned p1 lets go and lands", 15] call skd_fnc_tryWaitUntil;
    };
};
if (_letGo || { !_gotOn && _retrieveOffered }) then {
    ["p1", [100, 123.5, getTerrainHeightASL [100, 123.5]], 0] call skd_fnc_place;
    if (["p1", { ["Retrieve rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Retrieve rope is offered again", 10] call skd_fnc_tryWaitUntil) then {
        ["p1", _unit, "Retrieve rope", 10] call skd_fnc_useAction;
        _down = ["server", { count (allMissionObjects "agh_anchor") == 0 }, "the respawned p1 took the rope down", 10] call skd_fnc_tryWaitUntil;
    };
};

private _held = [_freed, _back, _offP1, _offSrv, _carried, _noLetGo, _getOnOffered, _retrieveOffered, _gotOn, _letGo, _down];
_held append _seenFree;
if ((_held findIf { !_x }) >= 0) then { ["p1"] call skd_fnc_leave };

[_freed, "==", true, "the server freed the rope p1 died on"] call skd_fnc_expect;
[_back, "==", true, "p1 is alive again in a new unit"] call skd_fnc_expect;
{ [_seenFree select _forEachIndex, "==", true, format ["%1 reads the rope free", _x]] call skd_fnc_expect } forEach _players;
[_offP1, "==", true, "p1's machine has the new unit at climb state OFF and agh_onRope null"] call skd_fnc_expect;
[_offSrv, "==", true, "the server has the new unit's agh_onRope null"] call skd_fnc_expect;
[_carried, "==", true, "the respawned unit carries the five actions"] call skd_fnc_expect;
[_noLetGo, "==", true, "Let go of the rope is not offered to the respawned p1 off the rope"] call skd_fnc_expect;
[_getOnOffered, "==", true, "Get on rope is offered to the respawned p1 at the rope it died on"] call skd_fnc_expect;
[_retrieveOffered, "==", true, "Retrieve rope is offered to the respawned p1 at the rope it died on"] call skd_fnc_expect;
[_gotOn, "==", true, "the respawned p1 gets on the rope from the menu"] call skd_fnc_expect;
[_letGo, "==", true, "the respawned p1 lets go from the menu and lands"] call skd_fnc_expect;
[_down, "==", true, "the respawned p1 takes the rope down from the menu"] call skd_fnc_expect;
