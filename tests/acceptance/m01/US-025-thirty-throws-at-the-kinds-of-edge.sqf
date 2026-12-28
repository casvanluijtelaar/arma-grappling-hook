// @check US-025-3 Of 30 hooks thrown at flat roofs, tower platforms, balconies, wall tops, containers and rock edges, onto the top and at the face below it, at most 2 do not catch
// @tags acceptance acceptance-m01 US-025 ROPE-03 M01-004 M01-005 M01-006 M01-007 M17-005 M06-017
// @setups sp-cba
// @timeout 900
//
// US-025 criterion 3, sampled over the targets of ROPE-03; the backend holds the full set. The
// check finds each lip itself (M01's "lips") and throws the short hook from 6 m, straight on and from 45
// degrees: onto the top 0.3 m behind the lip ("top"), onto the face 0.3 m below it ("face"), and
// onto the front of a balcony's floor under its parapet ("front", M06-017). A throw that touches more than
// 0.6 m from its aim is the check's miss, not the hook's, and is not judged. Every throw is decided (M01-006).

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
["p1", { player allowDamage false; true }] call skd_fnc_on;
acc_m14_rows = [];
private _wide = [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7];

{
    [format ["throws at %1", _x select 0], {
        params ["_class", "_wide", "_ways"];
        private _m1 = call skd_lib_acceptance_m01;
        private _m14 = call skd_lib_acceptance_m14;
        private _g = getTerrainHeightASL [130, 130];
        private _obj = [_class, [130, 130, _g]] call ((call skd_lib_acceptance_m02) get "make");
        private _high = _g + 2 * ((((boundingBoxReal _obj) select 1) select 2) max 1) + 1;
        {
            _x params ["_dir", "_keep", "_throws"];
            // The lowest lip of the first column that has one the approaches can meet, on the first side for a rock (-1).
            private _lip = [];
            { if (_lip isEqualTo []) then { _dir = _x; {
                if (_lip isEqualTo []) then {
                    private _found = ([_obj, _dir, _x, _g + 0.3, _high] call (_m1 get "lips")) select {
                        (_x select 1) isNotEqualTo [] && { (_x select 2) isNotEqualTo [] } && { _keep isEqualTo "" || { [_obj, _x, _dir] call (_m1 get _keep) } }
                    };
                    if (_found isNotEqualTo []) then { _lip = _found select 0 };
                };
            } forEach _wide } } forEach ([[_dir], [0, 90, 180, 270]] select (_dir < 0));
            {
                _x params ["_a", "_kind"];
                if (_lip isEqualTo []) then { acc_m14_rows pushBack [_class, _dir, _a, _kind, false, "no lip found", [], []] } else {
                    _lip params ["_edge", "_top", "_face"];
                    private _aim = switch (_kind) do {
                        case "top": { _top vectorAdd [0, 0, -0.1] };
                        case "face": { _face };
                        default { [_edge select 0, _edge select 1, (_top select 2) - 0.075] };
                    };
                    private _block = (["p1", _aim, _dir + 180 + _a, 6, [1.5, 1] select (_kind isEqualTo "face")] call (_m1 get "stand")) select 1;
                    (["agh_hook_short", _aim] call (_m14 get "thrown")) params ["_shot", "_dec"];
                    private _at = (_shot select 1) select 2;
                    acc_m14_rows pushBack [_class, _dir, _a, _kind, (_at distance _aim) < 0.6, _dec select 2, _at, _aim];
                    if (!isNull _block) then { deleteVehicle _block };
                    call (_m14 get "clean");
                };
            } forEach _throws;
        } forEach _ways;
        deleteVehicle _obj;
        ["server", { isNull (_this select 0) }, "the target is gone before the next is built", 5, [_obj]] call skd_fnc_waitUntil;
    }, [_x select 0, _wide, _x select 1]] call skd_fnc_step;
} forEach [
    ["Land_i_Shop_01_V1_F", [[90, "topEachWay", [[0, "top"], [45, "face"]]]]],
    ["Land_Cargo_HQ_V1_F", [[0, "topEachWay", [[0, "top"], [-45, "top"], [0, "face"]]]]],
    ["Land_Cargo_Patrol_V1_F", [[90, "topEachWay", [[0, "top"]]], [0, "topEachWay", [[45, "top"], [-45, "top"]]]]],
    ["Land_Cargo_Tower_V1_F", [[0, "topEachWay", [[0, "top"], [-45, "face"], [45, "top"]]]]],
    ["Land_i_House_Big_02_V1_F", [[0, "", [[0, "top"], [45, "top"], [0, "front"]]], [180, "", [[0, "top"], [0, "front"], [45, "front"]]]]],
    ["Land_i_House_Big_01_V1_F", [[90, "", [[0, "top"]]]]],
    ["Land_CncWall4_F", [[0, "", [[0, "face"], [45, "face"]]]]],
    ["Land_Mil_WallBig_4m_F", [[0, "", [[0, "top"], [-45, "face"]]]]],
    ["Land_Cargo20_military_green_F", [[0, "", [[0, "top"], [45, "face"]]]]],
    ["Land_Cargo40_military_green_F", [[270, "", [[0, "face"]]]]],
    ["Land_StoneSharp_wall", [[-1, "realLip", [[0, "top"], [0, "face"]]]]],
    ["Land_BluntRock_wallH", [[-1, "realLip", [[0, "top"], [45, "face"]]]]],
    ["Land_SharpRock_monolith", [[-1, "realLip", [[0, "top"]]]]]
];

["the hooks catch", {
    ["the throws: [target, toward, approach, at, touched where aimed, decision, touched, aimed at]", acc_m14_rows] call skd_fnc_evidence;
    private _judged = acc_m14_rows select { _x select 4 };
    [count acc_m14_rows, "==", 30, "30 hooks are thrown"] call skd_fnc_expect;
    [count _judged, ">=", 26, "the throws touch where they are aimed (the check's aim)"] call skd_fnc_expect;
    [acc_m14_rows select { (_x select 5) isEqualTo "undecided" }, "==", [], "the server decides every hook"] call skd_fnc_expect;
    private _missed = _judged select { (_x select 5) isNotEqualTo "catch" };
    ["those that did not catch", _missed] call skd_fnc_evidence;
    [count _missed, "<=", 2, format ["at most 2 of the %1 hooks do not catch", count _judged]] call skd_fnc_expect;
}] call skd_fnc_step;
