// @check US-027 Where there is no edge in reach, or only a step lower than the edge drop, Place hook is not in the menu, whatever hooks p1 carries; chosen just as p1 leaves an edge it puts no rope up, tells p1 so and leaves it the hook
// @tags acceptance acceptance-m02 acceptance-m07 US-027 PLC-01 CTL-02 FB-03
// @setups sp-cba
// @timeout 60
//
// US-027 criteria 1 to 3: on open ground, on a roof 5 m back from its edge, and at a step 1 m high; then at the roof's
// edge. What the look for an edge costs (criterion 4, PERF-08) is the backend's to read.

private _m14 = call skd_lib_acceptance_m14;
[["agh_hook_short", "agh_hook_long"]] call (_m14 get "begin");
private _g = getTerrainHeightASL [130, 110];
[130, 130, _g] call (_m14 get "block");
[130, 115, _g - 8] call (_m14 get "block");
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ if (!isNil "acc_m07_seenEh") then { removeMissionEventHandler ["EachFrame", acc_m07_seenEh]; acc_m07_seenEh = nil } }, [], "p1"] call skd_fnc_cleanup;

{
    [format ["no choice to place a hook %1", _x select 0], {
        params ["_what", "_pos"];
        [_pos, 180] call ((call skd_lib_acceptance_m17) get "standAt");
        ["p1", {
            acc_m07_seen = [0, 0];
            acc_m07_seenEh = addMissionEventHandler ["EachFrame", {
                acc_m07_seen set [0, (acc_m07_seen select 0) + 1];
                if ((["Place hook (15 m)", "Place hook (30 m)"] findIf { [_x] call ((call skd_lib_acceptance_m00) get "offered") }) >= 0) then { acc_m07_seen set [1, (acc_m07_seen select 1) + 1] };
            }];
            true
        }] call skd_fnc_on;
        [2] call ((call skd_lib_acceptance_m03) get "pass");
        private _r = ["p1", { removeMissionEventHandler ["EachFrame", acc_m07_seenEh]; acc_m07_seenEh = nil; acc_m07_seen }] call skd_fnc_on;
        [_r select 0, ">", 20, "the frames were read"] call skd_fnc_expect;
        [_r select 1, "==", 0, format ["frames of 2 s that offer Place hook %1", _what]] call skd_fnc_expect;
    }, _x] call skd_fnc_step;
} forEach [
    ["on open ground", [120, 100, getTerrainHeightASL [120, 100]]],
    ["on a roof 5 m back from its edge", [130, 129.75, _g + 9]],
    ["at a step 1 m high", [130, 110.35, _g + 1]]
];

["chosen just as p1 leaves the edge", {
    params ["_g"];
    private _unit = ["p1"] call skd_fnc_player;
    [[130, 125.6, _g + 9], 180] call ((call skd_lib_acceptance_m17) get "standAt");
    ["p1", { ["Place hook (15 m)"] call ((call skd_lib_acceptance_m00) get "offered") }, "==", true, "at the roof's edge p1 is offered to place a hook", 3] call skd_fnc_expectOn;
    // In one frame, before the menu has followed.
    ["p1", {
        params ["_to"];
        acc_m02_refused = [];
        player setPosASL _to;
        private _i = (actionIDs player) findIf { ((player actionParams _x) select 0) isEqualTo "Place hook (15 m)" };
        player action ["User", player, (actionIDs player) select _i];
        true
    }, [[120, 100, getTerrainHeightASL [120, 100]]]] call skd_fnc_on;
    ["p1", { acc_m02_refused apply { _x select 1 } }, "==", [[_unit, "noEdge"]], "p1 is told there is no edge", 5] call skd_fnc_expectOn;
    [1] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { private _c = magazines player; _c sort true; _c }, "==", ["agh_hook_long", "agh_hook_short"], "p1 keeps both hooks", 2] call skd_fnc_expectOn;
    ["server", { allMissionObjects "agh_anchor" }, "==", [], "no rope goes up", 2] call skd_fnc_expectOn;
}, [_g]] call skd_fnc_step;
