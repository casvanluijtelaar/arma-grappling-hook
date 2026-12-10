// @check US-031 A rope stays, unchanged, when the player who put it up leaves the mission, and a player gets on it and retrieves it after
// @tags acceptance acceptance-m03 US-031 US-011 MP-03 PLAT-09
// @setups dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-031 criteria 1 (leaving; the crash is DEF-05's fallback, the G7 hand over
// backend/g7/US-029-crash-while-holding) and 2, US-011 criterion 2's second half, MP-03 and
// PLAT-09 "every rope they put up, unchanged". p1 puts the long rope up and leaves the mission
// (skd_fnc_leave, which the server sees as a disconnect). For 10 s after the server has p1 gone
// the rope is up with the state it had (holder, length, bottom, item, source, facing, count).
// The player who uses it after: p2 where p2 is in the game; else p1, who joins again, as a
// joining player like any other (docs/multiplayer.md, "Join in progress"), draws the rope within
// 1 m of the server's (DEF-07's late joiner is US-046-3). That player gets on from the menu at the
// foot, lets go with the key, and retrieves the rope from the menu, carrying the long hook.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _before = [_anchor] call (_m3 get "srvState");
private _who = ["p1", "p2"] select ("p2" in (call skd_fnc_machines));
private _gone = ["p1"] call skd_fnc_player;

["p1 leaves and the rope stays", {
    params ["_anchor", "_before", "_gone", "_m3"];
    ["p1"] call skd_fnc_leave;
    ["server", { !((_this select 0) in allPlayers) || { !isPlayer (_this select 0) } || { isNull (_this select 0) } }, "the server has p1 gone", 30, [_gone]] call skd_fnc_waitUntil;
    private _states = [];
    for "_i" from 1 to 5 do {
        _states pushBack ([_anchor] call (_m3 get "srvState"));
        [2, "server"] call (_m3 get "pass");
    };
    ["the server's rope before and every 2 s for 10 s after p1 left", [_before, _states]] call skd_fnc_evidence;
    { [_x, "==", _before, "the rope stays up, unchanged, after its placer leaves"] call skd_fnc_expect } forEach _states;
}, [_anchor, _before, _gone, _m3]] call skd_fnc_step;

["a player gets on the rope and retrieves it", {
    params ["_who", "_anchor", "_m3"];
    if (_who isEqualTo "p1") then { ["p1"] call skd_fnc_join };
    [_who, { !(((_this select 0) getVariable ["agh_ropeDrawn", []]) isEqualTo []) }, format ["%1 draws the rope", _who], 30, [_anchor]] call skd_fnc_waitUntil;
    private _seen = [_anchor, [_who]] call (_m3 get "seenAlike");
    ["[machine, drawn apart from the server's rope m, holder]", _seen] call skd_fnc_evidence;
    [(_seen select 0) select 1, "<", 1, format ["%1 draws the rope within 1 m of the server's", _who]] call skd_fnc_expect;
    private _unit = [_who] call skd_fnc_player;
    [_who] call (_m3 get "getOnFoot");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _unit, format ["the server has %1 as the holder", _who], 5, [_anchor]] call skd_fnc_expectOn;
    [_who, "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, format ["%1 lets go", _who], 5, [_anchor]] call skd_fnc_expectOn;
    [_who, { player removeItems "agh_placed_long"; call ((call skd_lib_acceptance_m00) get "kit"); player removeItems "agh_placed_long"; true }] call skd_fnc_on;
    [_who, _unit, "Retrieve rope", 10] call skd_fnc_useAction;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "the rope is down", 10] call skd_fnc_expectOn;
    [_who, { "agh_placed_long" in items player }, "==", true, format ["%1 carries the long hook", _who], 10] call skd_fnc_expectOn;
    // p1 comes back, so the cleanups on p1 run on a player in the game.
    if (_who isEqualTo "p2") then { ["p1"] call skd_fnc_join };
}, [_who, _anchor, _m3]] call skd_fnc_step;
