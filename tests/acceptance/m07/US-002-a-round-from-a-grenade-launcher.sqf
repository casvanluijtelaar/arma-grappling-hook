// @check US-002 A 40mm grapple round loads into and fires from every launcher of the game that takes its grenades one at a time, as soon as it is loaded, with no throw and where p1 looks; it flies about 50 m at 45°, catches on an edge beyond a throw with a rope of 100 m that reaches back to p1, comes back as the round, and fired again over open ground lies with its rope laid from it
// @tags acceptance acceptance-m07 US-002 GL-01 GL-02 ROPE-11
// @setups sp-cba dedicated-hc-cba
// @timeout 240
//
// US-002 criteria 1 to 4. One weapon is fired for each launcher muzzle the game's public weapons have; the others with
// that muzzle take the round by the game's own compatible magazines. Those shots are left as the game and the mod make
// them; the two last are aimed by the check, as no script can raise p1's aim, at the speed the mod gave. In every drawn frame of the two last shots p1 sees
// one hook, joined to its rope (M17's "oneWatch").

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
private _g = getTerrainHeightASL [100, 118];
[100, 130, _g] call (_m14 get "block");

private _found = ["p1", {
    private _by = createHashMap;
    private _lack = [];
    {
        private _w = configName _x;
        {
            private _took = (compatibleMagazines [_w, _x]) apply { toLower _x };
            if ("1rnd_he_grenade_shell" in _took) then {
                if !((toLower _x) in _by) then { _by set [toLower _x, [_w, _x]] };
                if !("agh_40mm" in _took) then { _lack pushBack [_w, _x] };
            };
        } forEach ((getArray (_x >> "muzzles")) - ["this"]);
    } forEach ("getNumber (_x >> 'scope') == 2 && { getNumber (_x >> 'type') in [1, 2, 4] }" configClasses (configFile >> "CfgWeapons"));
    [values _by, _lack]
}] call skd_fnc_on;
_found params ["_launchers", "_lack"];
["[a weapon and its launcher muzzle, one for each muzzle], launchers that do not take the round", _found] call skd_fnc_evidence;
[count _launchers, ">=", 3, "the game's launchers are found"] call skd_fnc_expect;
[_lack, "==", [], "each launcher that takes the game's single grenade takes the grapple round"] call skd_fnc_expect;

{
    [format ["fired from the %1 as soon as it is loaded", _x select 1], {
        params ["_weapon", "_muzzle"];
        private _m07 = call skd_lib_acceptance_m07;
        private _m14 = call skd_lib_acceptance_m14;
        [[100, 92, getTerrainHeightASL [100, 92]], 180] call ((call skd_lib_acceptance_m17) get "standAt");
        [_weapon, _muzzle, ["agh_40mm"]] call (_m07 get "kit");
        private _before = call (_m14 get "ropes");
        private _r = [_muzzle] call (_m07 get "snap");
        [_r, "agh_40mm", format ["from the %1", _muzzle]] call (_m07 get "firedNotThrown");
        [abs ((_r select 3) - 22.1), "<", 0.5, "it leaves at 22.1 m/s"] call skd_fnc_expect;
        [_before] call (_m14 get "newRope");
        call (_m14 get "clean");
        // The weapon key passes over a launcher whose magazine the game counts a throwable.
        [_weapon, _muzzle, ["agh_40mm"]] call (_m07 get "kit");
        [_muzzle] call (_m07 get "load");
        ["p1", { ["agh_40mm" in ((flatten throwables player) apply { if (_x isEqualType "") then { toLower _x } else { _x } }), currentThrowable player] }, "==", [false, []], "loaded, it is none of p1's throwables", 1] call skd_fnc_expectOn;
    }, _x] call skd_fnc_step;
} forEach _launchers;

private _from = [100, 92, getTerrainHeightASL [100, 92]];
(_launchers select 0) params ["_weapon", "_muzzle"];
{
    [_x select 0, {
        params ["_what", "_aim", "_dir", "_decided", "_first", "_weapon", "_muzzle", "_from"];
        private _m07 = call skd_lib_acceptance_m07;
        private _m14 = call skd_lib_acceptance_m14;
        [_from, _dir] call ((call skd_lib_acceptance_m17) get "standAt");
        if (_first) then { [_weapon, _muzzle, ["agh_40mm"]] call (_m07 get "kit") };
        [_muzzle] call (_m07 get "load");
        private _before = call (_m14 get "ropes");
        private _seen = count (["server", "agh_decided"] call skd_fnc_events);
        ["p1", { [6] call ((call skd_lib_acceptance_m17) get "oneWatch") }] call skd_fnc_on;
        private _shot = [_muzzle, _aim] call (_m07 get "fire");
        private _a = [_before] call (_m14 get "newRope");
        [([_seen] call ((call skd_lib_acceptance_m01) get "decided")) select [1, 2], "==", ["agh_40mm", _decided], format ["%1: the server decides", _what]] call skd_fnc_expect;
        ["server", { ["agh_length", "agh_source", "agh_item"] apply { (_this select 0) getVariable [_x, ""] } }, "==", [100, "40mm", "agh_40mm"], "it leaves a rope of 100 m, the 40mm round's", 3, [_a]] call skd_fnc_expectOn;
        private _one = ["p1", { call ((call skd_lib_acceptance_m17) get "oneRead") }] call skd_fnc_on;
        ["one hook a frame", _one] call skd_fnc_evidence;
        _one = createHashMapFromArray _one;
        [_one get "rows", ">", 20, "the frames are read"] call skd_fnc_expect;
        [_one get "not1", "==", [], format ["%1: every frame shows one hook", _what]] call skd_fnc_expect;
        [_one get "apart", "<=", 0.3, format ["%1: the hook in flight is joined to its rope", _what]] call skd_fnc_expect;
        if (_decided isEqualTo "rest") then {
            private _hook = ["server", { ((_this select 0) getVariable "agh_corners") select 0 }, [_a]] call skd_fnc_on;
            [_hook distance2D _from, ">", 40, "it lies where the shot took it"] call skd_fnc_expect;
            private _far = ((_shot select 1) param [2, [0, 0, 0]]) distance2D ((_shot select 0) select 1);
            [abs (_far - 50), "<", 4, "at 45° it carries about 50 m over flat ground"] call skd_fnc_expect;
        };
        // From where p1 fired: the rope reaches back there.
        [0.6] call ((call skd_lib_acceptance_m03) get "pass");
        [_a, "agh_40mm"] call (_m07 get "back");
    }, _x + [_weapon, _muzzle, _from]] call skd_fnc_step;
} forEach [
    ["at an edge beyond a throw", [100, 125.05, _g + 8.9], 0, "catch", true],
    ["loaded again, over open ground", 45, 180, "rest", false]
];
