// @check US-027 Place hook with no lip in reach, or at a step lower than the drop setting, puts no rope up, refuses with "no edge here" and leaves the hook
// @tags acceptance acceptance-m02 US-027 PLC-01 FB-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// US-027 criteria 1 and 2, PLC-01. p1 carries the short placed hook and chooses "Place hook
// (15 m)" from the scroll menu where no lip is within the placing reach of its feet: on open
// ground; on the 18 m face's top 5 m back from the lip; and at the edge of a block whose top is
// 1.0 m above the ground, a step shorter than the drop setting (agh_edgeDrop, 1.5 m), facing
// over it. Each time no rope goes up on the server, p1's machine raises agh_refused [p1,
// "noEdge"], the reason whose hint is "No edge a hook can catch here." (FB-03; the text on the
// screen is the user's in G7), and the hook stays in p1's inventory.

private _m0 = call skd_lib_acceptance_m00;
call (_m0 get "cleanup");
private _top = call (_m0 get "scene");
private _g = getTerrainHeightASL [130, 110];
["Land_VR_Block_04_F", [130, 115, _g + 1 - 9], 0] call ((call skd_lib_acceptance_m02) get "make");

["p1", { call ((call skd_lib_acceptance_m00) get "kit"); player removeItems "agh_placed_long"; player addItem "agh_placed_short"; call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;

{
    _x params ["_label", "_pos", "_dir"];
    [format ["place hook %1", _label], {
        params ["_label", "_pos", "_dir"];
        private _unit = ["p1"] call skd_fnc_player;
        private _n = ["p1", { count acc_m02_refused }] call skd_fnc_on;
        ["p1", _pos, _dir] call skd_fnc_place;
        ["p1", _unit, "Place hook (15 m)", 10] call skd_fnc_useAction;
        ["p1", { count acc_m02_refused > (_this select 0) }, format ["p1's machine raises agh_refused (%1)", _label], 5, [_n]] call skd_fnc_waitUntil;
        private _r = ["p1", { [(acc_m02_refused select (count acc_m02_refused - 1)) select 1, "agh_placed_short" in items player, getPosASL player] }] call skd_fnc_on;
        [format ["%1: the refusal, the hook still carried, where p1 stood", _label], _r] call skd_fnc_evidence;
        [((_r select 0) select 1), "==", "noEdge", format ["%1 is refused with noEdge", _label]] call skd_fnc_expect;
        [((_r select 0) select 0), "==", _unit, "the refusal names p1"] call skd_fnc_expect;
        [_r select 1, "==", true, "p1 keeps the hook"] call skd_fnc_expect;
        ["server", { count (allMissionObjects "agh_anchor") }, "==", 0, "no rope goes up", 2] call skd_fnc_expectOn;
    }, [_label, _pos, _dir]] call skd_fnc_step;
} forEach [
    ["on open ground", [120, 100, getTerrainHeightASL [120, 100]], 180],
    ["on the top 5 m back from the lip", [100, 129.75, _top], 180],
    ["at a 1 m step", [130, 110.35, _g + 1], 180]
];
