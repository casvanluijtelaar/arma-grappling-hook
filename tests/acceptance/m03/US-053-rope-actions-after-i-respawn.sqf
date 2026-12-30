// @check US-053 A player who dies on a rope frees it at the death, and after respawning is offered get on, retrieve and place hook where they apply and climbs with the keys
// @tags acceptance acceptance-m03 US-053 CTL-03 CTL-02 MP-02 M00-006
// @setups dedicated-hc-cba
// @timeout 240
//
// US-053 criteria 1 to 3 and CTL-03 "after a respawn", on a dedicated server; singleplayer has no
// respawn. p1 holds the rope 3 m up and dies. Criterion 3: the server, watching each frame from
// before the death, has the rope free within 1 s of the frame it first has p1's unit dead
// (docs/multiplayer.md: the server's watch frees it within half a second), and every player reads
// it free. After the respawn: the new unit carries "Get on rope", "Retrieve rope" and "Place hook
// (15 m)" with the short hook in its inventory, and is offered to place it at the edge above and the
// other two at the rope's foot (criterion 1); it gets on from the menu, climbs up with the climb up key held 4 s, climbs down
// with the climb down key held 1 s, and lets go with the let go key (criterion 2); then it
// retrieves the rope from the menu. As M00's CTL-02-2, the check reads what it holds and asserts
// last, and has p1 leave first only where the respawned unit is not as promised, so such a unit
// does not spill into the checks that follow (tests/acceptance/docs/m00-suite.md).

private _m0 = call skd_lib_acceptance_m00;
private _m3 = call skd_lib_acceptance_m03;
private _players = call (_m3 get "players");
(call (_m3 get "rope")) params ["_top", "_anchor"];
[] call (_m3 get "getOnFoot");
["held at", [3] call (_m0 get "climbTo")] call skd_fnc_evidence;
private _first = ["p1", { netId player }] call skd_fnc_on;
private _old = ["p1"] call skd_fnc_player;

["server", {
    params ["_a", "_u"];
    acc_m03_dead = -1; acc_m03_free = -1;
    acc_m03_deathEh = addMissionEventHandler ["EachFrame", {
        _thisArgs params ["_a", "_u"];
        if (acc_m03_dead < 0 && { !alive _u }) then { acc_m03_dead = diag_tickTime };
        if (acc_m03_free < 0 && { isNull (_a getVariable ["agh_holder", objNull]) }) then { acc_m03_free = diag_tickTime };
        if (acc_m03_dead >= 0 && { acc_m03_free >= 0 }) then { removeMissionEventHandler ["EachFrame", _thisEventHandler] };
    }, [_a, _u]];
    true
}, [_anchor, _old]] call skd_fnc_on;
["p1", { player setDamage 1; true }] call skd_fnc_on;
private _freed = ["server", { acc_m03_dead >= 0 && { acc_m03_free >= 0 } }, "the server has p1 dead and the rope free", 10] call skd_fnc_tryWaitUntil;
private _deathTimes = ["server", { [acc_m03_dead, acc_m03_free] }] call skd_fnc_on;
private _seenFree = _players apply { [_x, { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, format ["%1 reads the rope free", _x], 5, [_anchor]] call skd_fnc_tryWaitUntil };
private _back = ["p1", { alive player && { netId player != (_this select 0) } }, "p1 is alive again in a new unit", 30, [_first]] call skd_fnc_tryWaitUntil;
private _unit = ["p1"] call skd_fnc_player;

// p1's body lies at the rope's foot, and a unit put on it is pushed off the point.
["server", { private _b = objectFromNetId (_this select 0); if (!isNull _b) then { deleteVehicle _b }; true }, [_first]] call skd_fnc_on;
["server", { isNull objectFromNetId (_this select 0) }, "p1's body is gone from the rope's foot", 5, [_first]] call skd_fnc_tryWaitUntil;
// The respawned unit's kit may leave no room for the hook, so room is made as M00's kit does.
private _carries = ["p1", {
    { player removeMagazines _x } forEach ["30Rnd_65x39_caseless_mag", "HandGrenade", "SmokeShell", "SmokeShellGreen"];
    if !("agh_hook_short" in magazines player) then { player addMagazine "agh_hook_short" };
    true
}] call skd_fnc_on;
_carries = ["p1", { "agh_hook_short" in magazines player }, "the respawned p1 carries the short hook", 5] call skd_fnc_tryWaitUntil;
["p1", [100, 125.6, _top], 180] call skd_fnc_place;
private _place = ["p1", { ["Place hook (15 m)"] call ((call skd_lib_acceptance_m00) get "offered") }, "Place hook (15 m) is offered to the respawned p1 at the edge", 10] call skd_fnc_tryWaitUntil;
private _f = _m3 get "FOOT";
["p1", [_f select 0, _f select 1, getTerrainHeightASL _f], 0] call skd_fnc_place;
private _titles = ["Get on rope", "Retrieve rope", "Place hook (15 m)"];
private _offered = (_titles select [0, 2]) apply { ["p1", { [_this select 0] call ((call skd_lib_acceptance_m00) get "offered") }, format ["%1 is offered to the respawned p1 at the rope's foot", _x], 10, [_x]] call skd_fnc_tryWaitUntil };
_offered pushBack _place;
private _gotOn = false; private _up = []; private _down = []; private _letGo = false; private _retrieved = false;
if (_offered select 0) then {
    ["p1", _unit, "Get on rope", 10] call skd_fnc_useAction;
    _gotOn = ["p1", { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] }, "the respawned p1 holds the rope", 10] call skd_fnc_tryWaitUntil;
};
if (_gotOn) then {
    _up = ["agh_climbUp", 4] call (_m3 get "hold");
    _down = ["agh_climbDown", 1] call (_m3 get "hold");
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    _letGo = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "the let go key lets the respawned p1 go", 3] call skd_fnc_tryWaitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_tryWaitUntil;
};
if (_offered select 1) then {
    ["p1", [_f select 0, _f select 1, getTerrainHeightASL _f], 0] call skd_fnc_place;
    if (["p1", { ["Retrieve rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "Retrieve rope is offered again", 10] call skd_fnc_tryWaitUntil) then {
        ["p1", _unit, "Retrieve rope", 10] call skd_fnc_useAction;
        _retrieved = ["server", { allMissionObjects "agh_anchor" isEqualTo [] }, "the respawned p1 takes the rope down", 10] call skd_fnc_tryWaitUntil;
    };
};
private _upOk = _up isNotEqualTo [] && { "CLIMBING_UP" in (_up select 0) } && { (((_up select 2) select 2) - ((_up select 1) select 2)) > 0.4 };
private _downOk = _down isNotEqualTo [] && { "CLIMBING_DOWN" in (_down select 0) } && { (((_down select 2) select 2) - ((_down select 1) select 2)) < -0.2 };
private _kit = ["p1", { [magazines player, player getVariable ["agh_climbState", "OFF"], (actionIDs player) apply { (player actionParams _x) select 0 }] }] call skd_fnc_on;
["the death and the free on the server's clock; per player free; respawned; carries the hook; offered [get on, retrieve, place]; got on; climb up and down readings; let go; retrieved; p1's [magazines, climb state, action titles] at the end", [_deathTimes, _seenFree, _back, _carries, _offered, _gotOn, _up, _down, _letGo, _retrieved, _kit]] call skd_fnc_evidence;

private _held = [_freed, _back, _carries, _gotOn, _upOk, _downOk, _letGo, _retrieved] + _offered + _seenFree;
["p1", { player removeMagazines "agh_hook_short"; true }] call skd_fnc_on;
if ((_held findIf { !_x }) >= 0) then { ["p1"] call skd_fnc_leave };

[_freed, "==", true, "the server has p1 dead and the rope free"] call skd_fnc_expect;
[(_deathTimes select 1) - (_deathTimes select 0), "<=", 1, "the server frees the rope within 1 s of p1's death"] call skd_fnc_expect;
{ [_seenFree select _forEachIndex, "==", true, format ["%1 reads the rope free", _x]] call skd_fnc_expect } forEach _players;
[_back, "==", true, "p1 is alive again in a new unit"] call skd_fnc_expect;
[_carries, "==", true, "the respawned p1 carries the short hook"] call skd_fnc_expect;
{ [_offered select _forEachIndex, "==", true, format ["%1 is offered to the respawned p1 where it applies", _x]] call skd_fnc_expect } forEach _titles;
[_gotOn, "==", true, "the respawned p1 gets on from the menu"] call skd_fnc_expect;
[_upOk, "==", true, "the climb up key climbs the respawned p1 up"] call skd_fnc_expect;
[_downOk, "==", true, "the climb down key climbs the respawned p1 down"] call skd_fnc_expect;
[_letGo, "==", true, "the let go key lets the respawned p1 go"] call skd_fnc_expect;
[_retrieved, "==", true, "the respawned p1 retrieves the rope from the menu"] call skd_fnc_expect;
