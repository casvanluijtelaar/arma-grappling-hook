// @check US-025-6 A hook that touches the front of a balcony's floor, less than the catch height under the parapet's top, catches
// @tags acceptance acceptance-m01 US-025 ROPE-03 M06-017
// @setups sp-cba dedicated-hc-cba
// @timeout 600
//
// US-025 criterion 3 and ROPE-03: a hook's touched point has an edge "from a face it touched, over
// the face's end up to the catch height above", and "where the lip is the top of a railing,
// parapet or sill no higher than the catch height, the floor behind it that the hook lies on" is
// its top. Land_i_House_Big_02_V1_F has a balcony on its south and its north side: the parapet's
// top 0.93 m above the floor, and below the parapet the front of the floor itself. US-025-6 throws
// onto the floor behind the parapet; this check throws at the front of the floor, 0.055 m to
// 0.095 m under its top a centimetre apart, aimed at the lip and 0.03 m and 0.06 m in from it,
// straight on and 45 degrees either way, from 6 m, p1 standing: 90 throws. A throw is judged when
// it touched that front, a level face, with the parapet's top above it by no more than the catch
// height; at least 95 in 100 of them catch (ROPE-03's bar).

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["p1", { call ((call skd_lib_acceptance_m01) get "kit"); player allowDamage false; true }] call skd_fnc_on;
private _g = getTerrainHeightASL [130, 130];
private _obj = ["Land_i_House_Big_02_V1_F", [130, 130, _g], 0] call skd_fnc_create;
private _rows = [];

{
    [format ["the balcony a hook thrown toward %1 degrees meets", _x], {
        params ["_dir", "_obj", "_g", "_rows"];
        private _acc = call skd_lib_acceptance_m01;
        private _found = ([_obj, _dir, 0, _g + 0.3, _g + 6] call (_acc get "lips")) select { (_x select 1) isNotEqualTo [] };
        [_found isNotEqualTo [], "==", true, "the check finds the balcony's parapet"] call skd_fnc_expect;
        (_found select 0) params ["_lip", "_floor"];
        {
            private _in = _x;
            {
                private _under = _x;
                private _aim = _lip vectorAdd ([sin _dir, cos _dir, 0] vectorMultiply _in);
                _aim set [2, (_floor select 2) - _under];
                {
                    private _a = _x;
                    (["p1", _aim, _dir + 180 + _a, 6, 1.5] call (_acc get "stand")) params ["", "_block"];
                    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
                    private _shot = ["p1", "agh_hook_short", _aim] call (_acc get "throw");
                    private _dec = [_seen] call (_acc get "decided");
                    if (!isNull _block) then { deleteVehicle _block };
                    (_shot select 1) params ["", "_kind", "_at", "_normal", "", "_vel"];
                    private _up = (_lip select 2) - (_at select 2);
                    _rows pushBack [_dir, _a, _at, _normal, _up, _dec select 2, _dec select 3, abs (_normal select 2) < 0.1 && { _up <= (missionNamespace getVariable ["agh_edgeCatchHeight", 1]) } && { (_at distance _aim) < 0.6 }];
                    if ((_dec select 2) isEqualTo "catch") then { call (_acc get "takeDown") } else {
                        ["server", { { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder"); true }] call skd_fnc_on;
                    };
                } forEach [0, 45, -45];
            } forEach [0.055, 0.065, 0.075, 0.085, 0.095];
        } forEach [0, 0.03, 0.06];
    }, [_x, _obj, _g, _rows]] call skd_fnc_step;
} forEach [0, 180];
deleteVehicle _obj;

["the throws: [toward, approach, touched, normal, parapet's top above it m, decision, reason, judged]", _rows] call skd_fnc_evidence;
private _judged = _rows select { _x select 7 };
[count _judged, ">=", 20, "the throws touch the front of the balcony's floor (the check's aim)"] call skd_fnc_expect;
private _caught = { (_x select 5) isEqualTo "catch" } count _judged;
["judged throws that did not catch", _judged select { (_x select 5) isNotEqualTo "catch" }] call skd_fnc_evidence;
[_caught * 100 >= (count _judged) * 95, "==", true, format ["of the hooks that touch the front of a balcony's floor, its parapet's top within the catch height above, at least 95 in 100 catch (US-025 criterion 3, ROPE-03): %1 of %2", _caught, count _judged]] call skd_fnc_expect;
