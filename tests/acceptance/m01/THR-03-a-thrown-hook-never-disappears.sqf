// @check THR-03 Every thrown hook is decided, and is then a rope or a missed hook: it never disappears
// @tags acceptance acceptance-m01 US-025 THR-02 THR-03 M01-006
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 540
//
// THR-02 and THR-03 together: a thrown hook catches or falls as a missed hook, and "never ...
// disappears by itself"; docs/thrown-hook.md, "The server's decision": either way the server
// raises agh_decided. p1 throws the short hook 30 times with the game's throw, one throw at a
// time: 24 at a VR block's face 2 m up, which misses, and every fifth throw onto the top of
// Land_Cargo20_military_green_F behind the lip the check finds itself, a target US-025-3 holds
// to a catch. This check holds only that each throw is decided and leaves what its decision
// says, not which way it is decided: a catch has a rope up, a miss a missed hook holding the
// short hook. Every throw is made before the check judges, so a failure lists each throw that
// the server left undecided or that left nothing.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;

private _x0 = _acc get "X";
private _y0 = _acc get "Y";
private _g = getTerrainHeightASL [_x0, _y0];
private _wall = ["Land_VR_Block_04_F", [_x0, _y0, _g], 0] call skd_fnc_create;
private _face = [[_x0, _y0 - 12, _g + 2], [_x0, _y0 + 12, _g + 2], _wall] call (_acc get "surface");
private _box = ["Land_Cargo20_military_green_F", [_x0 + 25, _y0, _g], 0] call skd_fnc_create;
private _lips = [_box, 0, 0, _g + 0.3, _g + 6] call (_acc get "lips");
[count _lips, ">", 0, "the check finds a lip of the container to aim at"] call skd_fnc_expect;
private _top = (((_lips select 0) select 1)) vectorAdd [0, 0, -0.1];

private _rows = [];
for "_i" from 0 to 29 do {
    private _onBox = (_i mod 5) == 4;
    private _target = [_face, _top] select _onBox;
    // The wall is thrown at from 6 m south and up to 30 degrees either way; the container from
    // 6 m out across its lip, the way catchRound throws onto a top.
    (if (_onBox) then {
        ["p1", _target, 180, 6, 1.5] call (_acc get "stand")
    } else {
        ["p1", _target, 180 + ((_i mod 3) - 1) * 30, 6, 2] call (_acc get "stand")
    }) params ["", "_block"];
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _heard = ["server", { count (["agh_decided"] call ((call skd_lib_acceptance_m01) get "heard")) }] call skd_fnc_on;
    private _shot = ["p1", "agh_hook_short", _target] call (_acc get "throw");
    private _got = ["server", { params ["_n"]; count (["agh_decided"] call ((call skd_lib_acceptance_m01) get "heard")) > _n }, "the server decides the throw", 8, [_heard]] call skd_fnc_tryWaitUntil;
    private _dec = if (_got) then { [_seen] call (_acc get "decided") } else { [objNull, "agh_hook_short", "no decision", ""] };
    // What the decision leaves, waited for with a ceiling: the rope of a catch, the missed hook of
    // a miss; with no decision, whatever the server has after the same wait.
    private _left = switch (_dec select 2) do {
        case "catch": {
            ["server", { count (allMissionObjects "agh_anchor") > 0 }, "the server has the rope up", 3] call skd_fnc_tryWaitUntil
        };
        case "miss": {
            ["server", { { (magazineCargo _x) isEqualTo ["agh_hook_short"] } count (allMissionObjects "agh_hook_holder") > 0 }, "the server has the missed hook with the short hook", 3] call skd_fnc_tryWaitUntil
        };
        default {
            ["server", { count (allMissionObjects "agh_anchor") + count (allMissionObjects "agh_hook_holder") > 0 }, "the server has a rope or a missed hook", 3] call skd_fnc_tryWaitUntil;
            false
        };
    };
    private _has = ["server", { [count (allMissionObjects "agh_anchor"), count (allMissionObjects "agh_hook_holder")] }] call skd_fnc_on;
    if (!isNull _block) then { deleteVehicle _block };
    _rows pushBack [_i, ["wall face", "container top"] select _onBox, (_shot select 1) select [1, 3], _dec select [2, 2], _left, _has];
    if ((_has select 0) > 0) then { call (_acc get "takeDown") };
    ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
};
deleteVehicle _wall;
deleteVehicle _box;
["each throw: [n, target, contact [kind, position, normal], decision [result, reason], what it left, [ropes, missed hooks]]", _rows] call skd_fnc_evidence;

["every thrown hook is decided and leaves a rope or a missed hook", {
    params ["_rows"];
    [count _rows, "==", 30, "the check made its 30 throws"] call skd_fnc_expect;
    [_rows select { ((_x select 3) select 0) isEqualTo "no decision" }, "==", [], "the server decides every throw within 8 s (docs/thrown-hook.md, 'Either way the server raises agh_decided')"] call skd_fnc_expect;
    [_rows select { !(_x select 4) }, "==", [], "every thrown hook is a rope or a missed hook after its decision (THR-02, THR-03)"] call skd_fnc_expect;
}, [_rows]] call skd_fnc_step;
