// @check ROPE-03 A hook catches only where a top meets a drop: within the catch height of a face's end, within the catch depth of a lip, never on a step
// @tags acceptance acceptance-m01 ROPE-03 THR-02 US-025
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// ROPE-03 on a plain VR block sunk so its top is 3 m above the ground, with the default edge
// settings (spec/04-functional-requirements.md, section 1: catch height 1.0 m, catch depth
// 3.0 m, drop 1.5 m). From a face, a hook goes over the face's end up to the catch height above
// where it touched: a touch 0.5 m below the lip catches, one 1.7 m below misses. From a top, it is
// dragged back toward the thrower up to the catch depth: a touch 2.5 m behind the lip catches,
// one 4.5 m behind misses. A block whose top is 1 m above the ground has no drop of 1.5 m below
// its lip, a step: a touch on its top misses. The host part is US-025-1's (a vehicle, a person,
// a tree, a bush, a fence miss) and the reach part ROPE-02's.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); true }] call skd_fnc_on;
private _x0 = _acc get "X";
private _y0 = _acc get "Y";
private _g = getTerrainHeightASL [_x0, _y0];
private _rows = [];
private _ray = _acc get "surface";

["the face of a block 3 m high, 0.5 m and 1.7 m below its lip", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    private _o = ["Land_VR_Block_04_F", [_x0, _y0, _g - 6], 0] call skd_fnc_create;
    {
        _x params ["_below", "_want"];
        private _t = [[_x0, _y0 - 12, _g + 3 - _below], [_x0, _y0 + 12, _g + 3 - _below], _o] call _ray;
        _rows pushBack [format ["face %1 m below the lip", _below], _want, ["face", _o, _t, 180, 1] call (_acc get "throwOnce")];
    } forEach [[0.5, "catch"], [1.7, "miss"]];
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["the top of a block 3 m high, 2.5 m and 4.5 m behind its lip", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    private _o = ["Land_VR_Block_04_F", [_x0 + 30, _y0, _g - 6], 0] call skd_fnc_create;
    private _face = [[_x0 + 30, _y0 - 12, _g + 2.5], [_x0 + 30, _y0 + 12, _g + 2.5], _o] call _ray;
    {
        _x params ["_behind", "_want"];
        private _at = [_x0 + 30, (_face select 1) + _behind];
        private _t = [[_at select 0, _at select 1, _g + 6], [_at select 0, _at select 1, _g], _o] call _ray;
        _rows pushBack [format ["top %1 m behind the lip", _behind], _want, ["top", _o, _t vectorAdd [0, 0, -0.1], 180, 0.5] call (_acc get "throwOnce")];
    } forEach [[2.5, "catch"], [4.5, "miss"]];
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["the top of a step 1 m high", {
    params ["_acc", "_rows", "_x0", "_y0", "_g", "_ray"];
    private _o = ["Land_VR_Block_04_F", [_x0 - 30, _y0, _g - 8], 0] call skd_fnc_create;
    private _face = [[_x0 - 30, _y0 - 12, _g + 0.5], [_x0 - 30, _y0 + 12, _g + 0.5], _o] call _ray;
    private _t = [[_x0 - 30, (_face select 1) + 0.3, _g + 4], [_x0 - 30, (_face select 1) + 0.3, _g], _o] call _ray;
    _rows pushBack ["top of a 1 m step", "miss", ["step", _o, _t vectorAdd [0, 0, -0.1], 180, 0.5] call (_acc get "throwOnce")];
}, [_acc, _rows, _x0, _y0, _g, _ray]] call skd_fnc_step;

["each throw is decided as ROPE-03 says", {
    params ["_rows"];
    ["throws: [case, wanted, [target, contact, decision, missed hooks, ropes, touched]]", _rows] call skd_fnc_evidence;
    [_rows select { !((_x select 2) select 5) }, "==", [], "every throw touches the block it is aimed at (the check's aim)"] call skd_fnc_expect;
    [_rows select { (((_x select 2) select 2) select 2) isNotEqualTo (_x select 1) }, "==", [], "every throw catches or misses as ROPE-03 says"] call skd_fnc_expect;
}, [_rows]] call skd_fnc_step;
