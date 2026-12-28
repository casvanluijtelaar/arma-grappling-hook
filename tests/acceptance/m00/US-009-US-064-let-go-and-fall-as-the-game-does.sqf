// @check US-009 Letting go, by the key and by the menu, drops p1 at once wherever it is on the rope; from 2 m it is unhurt, and from 3, 5 and 15 m it takes what the game's own fall from there deals
// @tags acceptance acceptance-m00 US-009 US-064 CLB-02 CTL-01 CTL-02
// @setups sp-cba sp-cba-ace
// @timeout 300
//
// US-009 criteria 1 to 3 and US-064 criteria 1 and 2. The engine's damage is read and not dealt, and compared
// with the game's own falls from the same point (tests/acceptance/docs/m00-suite.md, "Reading a fall's damage").

private _m0 = call skd_lib_acceptance_m00;
[] call ((call skd_lib_acceptance_m14) get "begin");
call (_m0 get "cleanup");
private _top = call (_m0 get "scene");
private _anchor = [_top] call (_m0 get "putUp");
["p1", { ["Let go of the rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", false, "off a rope, let go is not in the menu", 3] call skd_fnc_expectOn;

["climbing down from the top, let go by the menu drops p1 at once", {
    params ["_m0", "_top", "_anchor"];
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    [_top] call (_m0 get "getOnTop");
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 3 }, "p1 climbs down", 20, [_top]] call skd_fnc_waitUntil;
    ["menu", _anchor, ["p1"]] call (_m0 get "letGoAtOnce");
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
}, [_m0, _top, _anchor]] call skd_fnc_step;

{
    _x params ["_h", "_how"];
    [format ["let go %1 m up, by the %2", _h, _how], {
        params ["_m0", "_top", "_h", "_how"];
        if (_h > 9) then { [_top] call (_m0 get "getOnTop") } else { call (_m0 get "getOnBelow") };
        [_h] call (_m0 get "climbTo");
        ([_how] call (_m0 get "fallPair")) params ["_from", "_a", "_b"];
        ["let go from, the let go's hits, the game's fall's hits", [_from, _a, _b]] call skd_fnc_evidence;
        if (_h < 3) then {
            [_a, "==", [], "from 2 m p1 is unhurt"] call skd_fnc_expect;
        } else {
            [(_a findIf { (_x select 0) isEqualTo "hitlegs" }) >= 0, "==", true, format ["from %1 m p1's legs are hurt", _h]] call skd_fnc_expect;
            [[_a, _b] call (_m0 get "compareHits"), "==", [], format ["from %1 m the let go deals what the game's own fall deals", _h]] call skd_fnc_expect;
        };
    }, [_m0, _top, _h, _how]] call skd_fnc_step;
} forEach [[2, "key"], [3, "key"], [5, "menu"], [15, "key"]];
