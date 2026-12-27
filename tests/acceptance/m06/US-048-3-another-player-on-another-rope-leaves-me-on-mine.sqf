// @check US-048-3 While p1 holds and climbs its rope, another player gets on and off the rope beside it, and that rope is retrieved, put up again and broken: p1 is on its own rope in every frame
// @tags acceptance acceptance-m06 US-048 CLB-10 MP-03
// @setups sp-cba dedicated-two-cba
// @timeout 150
//
// US-048 criterion 3 and CLB-10: "changes to any other rope leave them on". Two long ropes hang on
// M00's face 2 m apart, at x 99 and 101. p1 holds the west one, 3 m up. The other (acceptance_m03:
// p2 where there is one, else a second soldier local to p1's machine) gets on the east one from
// its foot, climbs, lets go and gets on again while p1 climbs up and down; it lets go, the other
// retrieves the east rope, p1's side puts one up there again by the server's own rope of a place,
// and the server deletes it, which breaks it (ROPE-07). p1's log over all of it: in no frame off
// the rope, and the server has p1 as the west rope's holder and the west rope unchanged.
// A player's machine holds one climber, its player, so in singleplayer the second soldier's hold is
// the server's alone: it asks with the server functions of section 6.5 itself, and its body
// stays at the foot. With p2 the other climbs on its own machine as a player does.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
([_top, [99, 101]] call (_m6 get "ropes")) params ["_a", "_b"];
if (((getPosASL _a) select 0) > ((getPosASL _b) select 0)) then { private _c = _a; _a = _b; _b = _c };
([] call (_m3 get "other")) params ["_who", "_unit"];
[_a, 99] call (_m6 get "getOn");
[3] call ((call skd_lib_acceptance_m00) get "climbTo");
private _before = [_a] call (_m3 get "srvState");
["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;

// (body) The other gets on the rope _b, or off it, as said above.
private _on = {
    params ["_who", "_unit", "_b"];
    if (_who isEqualTo "p2") exitWith { [_who, _unit, _b, [101, 123.5]] call ((call skd_lib_acceptance_m03) get "otherOn") };
    [_who, { params ["_u", "_b"]; _u setPosASL [101, 123.5, getTerrainHeightASL [101, 123.5]]; [_u, _b] remoteExecCall ["agh_fnc_srvGetOn", 2]; true }, [_unit, _b]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the server has the other as the rope's holder", 10, [_b, _unit]] call skd_fnc_waitUntil;
};
private _off = {
    params ["_who", "_unit", "_b"];
    if (_who isEqualTo "p2") exitWith { [_who, _unit, _b] call ((call skd_lib_acceptance_m03) get "otherOff") };
    [_who, { [_this select 0, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2]; true }, [_unit]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free after the other lets go", 10, [_b]] call skd_fnc_waitUntil;
};

["the other gets on and off the rope beside p1's", {
    params ["_who", "_unit", "_b", "_m3", "_on", "_off"];
    [_who, _unit, _b] call _on;
    ["p1", { [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    [2] call (_m3 get "pass");
    [_who, _unit, _b] call _off;
    ["p1", { [player, "down"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    [_who, _unit, _b] call _on;
    [1] call (_m3 get "pass");
    ["p1", { [player, "none"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    [_who, _unit, _b] call _off;
}, [_who, _unit, _b, _m3, _on, _off]] call skd_fnc_step;

["the rope beside p1's is retrieved, and another broken", {
    params ["_who", "_unit", "_a", "_b", "_m3", "_top"];
    [_who, { [_this select 0, _this select 1] call agh_fnc_retrieve; true }, [_unit, _b]] call skd_fnc_on;
    ["server", { isNull (_this select 0) }, "the other retrieves the rope beside p1's", 10, [_b]] call skd_fnc_waitUntil;
    [_who, {
        params ["_u", "_top"];
        { _u removeMagazines _x } forEach ["30Rnd_65x39_caseless_mag", "HandGrenade", "SmokeShell", "SmokeShellGreen"];
        if !("agh_placed_long" in items _u) then { _u addItem "agh_placed_long" };
        _u setDir 180;
        _u setVelocity [0, 0, 0];
        _u setPosASL [101, 125.6, _top];
        true
    }, [_unit, _top]] call skd_fnc_on;
    ["server", { params ["_u", "_top"]; ((getPosASL _u) distance [101, 125.6, _top]) < 0.5 && { "agh_placed_long" in items _u } }, "the server has the other on the top with a hook", 10, [_unit, _top]] call skd_fnc_waitUntil;
    [_who, { [_this select 0, "agh_placed_long"] call agh_fnc_placeHook; true }, [_unit]] call skd_fnc_on;
    ["server", { count (allMissionObjects "agh_anchor") }, "==", 2, "the other puts a rope up beside p1's again", 10] call skd_fnc_expectOn;
    ["server", { params ["_a"]; { if (_x isNotEqualTo _a) then { deleteVehicle _x } } forEach (allMissionObjects "agh_anchor"); true }, [_a]] call skd_fnc_on;
    [2] call (_m3 get "pass");
}, [_who, _unit, _a, _b, _m3, _top]] call skd_fnc_step;

private _r = ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
private _after = [_a] call (_m3 get "srvState");
["[frames, frames off the rope, states, feet at the start, lowest, highest, last, long frames]; p1's rope on the server before and after", [_r, _before, _after]] call skd_fnc_evidence;
[_r select 1, "==", 0, "p1 is on its own rope in every frame"] call skd_fnc_expect;
[_after select [0, 7], "==", _before select [0, 7], "p1's rope and its holder are as they were"] call skd_fnc_expect;
