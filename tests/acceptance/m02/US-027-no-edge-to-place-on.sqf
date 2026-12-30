// @check US-027 Where there is no edge in reach, or only a step lower than the edge drop, Place hook puts no rope up, tells p1 so and leaves it the hook
// @tags acceptance acceptance-m02 US-027 PLC-01 FB-03
// @setups sp-cba
// @timeout 60
//
// US-027 criteria 1 and 2: on open ground, on a roof 5 m back from its edge, and at a step 1 m high.

private _m14 = call skd_lib_acceptance_m14;
[["agh_hook_short"]] call (_m14 get "begin");
private _g = getTerrainHeightASL [130, 110];
[130, 130, _g] call (_m14 get "block");
[130, 115, _g - 8] call (_m14 get "block");
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;

{
    [format ["place a hook %1", _x select 0], {
        params ["_what", "_pos"];
        private _unit = ["p1"] call skd_fnc_player;
        ["p1", { acc_m02_refused = []; true }] call skd_fnc_on;
        ["p1", _pos, 180] call skd_fnc_place;
        ["p1", _unit, "Place hook (15 m)", 10] call skd_fnc_useAction;
        ["p1", { acc_m02_refused apply { _x select 1 } }, "==", [[_unit, "noEdge"]], format ["p1 is told there is no edge %1", _what], 5] call skd_fnc_expectOn;
        ["p1", { "agh_hook_short" in magazines player }, "==", true, "p1 keeps the hook", 2] call skd_fnc_expectOn;
        ["server", { allMissionObjects "agh_anchor" }, "==", [], "no rope goes up", 2] call skd_fnc_expectOn;
    }, _x] call skd_fnc_step;
} forEach [
    ["on open ground", [120, 100, getTerrainHeightASL [120, 100]]],
    ["on a roof 5 m back from its edge", [130, 129.75, _g + 9]],
    ["at a step 1 m high", [130, 110.35, _g + 1]]
];
