// @check US-025-3 Of 30 hooks thrown at flat roofs, tower platforms, the front of balconies and behind their parapets, wall tops, containers and rock edges, onto the top and at the face below it, at most 2 do not catch, and at most 1 of a kind of edge
// @tags acceptance acceptance-m01 US-025 ROPE-03 M01-004 M01-005 M01-006 M01-007 M17-005 M06-017
// @setups sp-cba
// @timeout 900
//
// US-025 criterion 3, sampled over the targets of ROPE-03; the backend holds the full set. The
// check finds each lip itself (M01's "lips") and throws the short hook from 6 m, straight on and from 45
// degrees: onto the top 0.3 m behind the lip ("top"), onto the face 0.3 m below it ("face"), and
// onto the front of a balcony's floor under its parapet ("front", M06-017). Behind the parapet, 0.93 m high,
// a hook comes down onto the floor in two ways (M01-005): flat, from a stand level with the floor ("flat"),
// and steeply, lobbed over it from below ("lob"). A throw that touches more than 0.6 m from its aim, or not
// on the floor behind the parapet where it was to, is the check's miss, not the hook's, and is not judged.
// Each kind of edge is judged on its own as well, so that a kind that misses cannot hide in the 2 misses of
// the whole. Every throw is decided (M01-006).

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
["p1", { player allowDamage false; true }] call skd_fnc_on;
acc_m14_rows = [];
private _wide = [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7];

{
    [format ["throws at %1", _x select 0], {
        params ["_class", "_wide", "_edgeKind", "_ways"];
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
                if (_lip isEqualTo []) then { acc_m14_rows pushBack [_class, _dir, _a, _kind, false, "no lip found", [], [], _edgeKind] } else {
                    _lip params ["_edge", "_top", "_face"];
                    private _d = [sin _dir, cos _dir, 0];
                    private _in = _kind in ["flat", "lob"];
                    // A flat hook touches some 0.15 m past its aim, so both touch about 0.3 m behind the parapet.
                    private _aim = switch (_kind) do {
                        case "top": { _top vectorAdd [0, 0, -0.1] };
                        case "face": { _face };
                        case "flat";
                        case "lob": { private _p = _edge vectorAdd (_d vectorMultiply ([0.3, 0.15] select (_kind isEqualTo "flat"))); [_p select 0, _p select 1, _top select 2] };
                        default { [_edge select 0, _edge select 1, (_top select 2) - 0.075] };
                    };
                    private _block = (["p1", _aim, _dir + 180 + _a, 6, switch (_kind) do { case "face": { 1 }; case "flat": { 0 }; default { 1.5 } }] call (_m1 get "stand")) select 1;
                    (["agh_hook_short", _aim + ([[], [true]] select (_kind isEqualTo "lob"))] call (_m14 get "thrown")) params ["_shot", "_dec"];
                    private _at = (_shot select 1) select 2;
                    private _there = (_at distance _aim) < 0.6 && { !_in || { ((_at vectorDiff _edge) vectorDotProduct _d) > 0.1 && { abs ((_at select 2) - (_top select 2)) < 0.1 } } };
                    acc_m14_rows pushBack [_class, _dir, _a, _kind, _there, _dec select 2, _at, _aim, [_edgeKind, "behind a parapet"] select _in];
                    if (!isNull _block) then { deleteVehicle _block };
                    call (_m14 get "clean");
                };
            } forEach _throws;
        } forEach _ways;
        deleteVehicle _obj;
        ["server", { isNull (_this select 0) }, "the target is gone before the next is built", 5, [_obj]] call skd_fnc_waitUntil;
    }, [_x select 0, _wide, _x select 1, _x select 2]] call skd_fnc_step;
} forEach [
    ["Land_i_Shop_01_V1_F", "flat roof", [[90, "topEachWay", [[0, "top"], [45, "face"]]]]],
    ["Land_Cargo_HQ_V1_F", "flat roof", [[0, "topEachWay", [[0, "top"], [-45, "top"], [0, "face"]]]]],
    ["Land_Cargo_Patrol_V1_F", "tower platform", [[90, "topEachWay", [[0, "top"]]], [0, "topEachWay", [[45, "top"], [-45, "top"]]]]],
    ["Land_Cargo_Tower_V1_F", "tower platform", [[0, "topEachWay", [[0, "top"], [-45, "face"]]]]],
    ["Land_i_House_Big_02_V1_F", "front of a balcony", [[0, "", [[0, "front"], [0, "lob"], [45, "flat"]]], [180, "", [[0, "front"], [45, "front"], [0, "flat"], [-45, "lob"]]]]],
    ["Land_i_House_Big_01_V1_F", "front of a balcony", [[90, "", [[0, "top"]]]]],
    ["Land_CncWall4_F", "wall top", [[0, "", [[0, "face"], [45, "face"]]]]],
    ["Land_Mil_WallBig_4m_F", "wall top", [[0, "", [[0, "top"], [-45, "face"]]]]],
    ["Land_Cargo20_military_green_F", "container", [[0, "", [[0, "top"], [45, "face"]]]]],
    ["Land_Cargo40_military_green_F", "container", [[270, "", [[0, "face"]]]]],
    ["Land_StoneSharp_wall", "rock", [[-1, "realLip", [[0, "top"], [0, "face"]]]]],
    ["Land_BluntRock_wallH", "rock", [[-1, "realLip", [[0, "top"], [45, "face"]]]]],
    ["Land_SharpRock_monolith", "rock", [[-1, "realLip", [[0, "top"]]]]]
];

["the hooks catch", {
    ["the throws: [target, toward, approach, at, touched where aimed, decision, touched, aimed at, kind of edge]", acc_m14_rows] call skd_fnc_evidence;
    private _judged = acc_m14_rows select { _x select 4 };
    [count acc_m14_rows, "==", 30, "30 hooks are thrown"] call skd_fnc_expect;
    [count _judged, ">=", 26, "the throws touch where they are aimed (the check's aim)"] call skd_fnc_expect;
    [acc_m14_rows select { (_x select 5) isEqualTo "undecided" }, "==", [], "the server decides every hook"] call skd_fnc_expect;
    private _missed = _judged select { (_x select 5) isNotEqualTo "catch" };
    ["those that did not catch", _missed] call skd_fnc_evidence;
    [count _missed, "<=", 2, format ["at most 2 of the %1 hooks do not catch", count _judged]] call skd_fnc_expect;
    {
        private _kind = _x;
        private _of = _judged select { (_x select 8) isEqualTo _kind };
        [count _of, ">=", 3, format ["%1: enough throws touch where they are aimed to judge it", _kind]] call skd_fnc_expect;
        [{ (_x select 5) isNotEqualTo "catch" } count _of, "<=", 1, format ["%1: at most 1 of the %2 hooks does not catch", _kind, count _of]] call skd_fnc_expect;
    } forEach ["flat roof", "tower platform", "front of a balcony", "behind a parapet", "wall top", "container", "rock"];
}] call skd_fnc_step;
