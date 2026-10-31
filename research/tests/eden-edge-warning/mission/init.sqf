// Run by research/tests/run-test.ps1 in singleplayer: the mission-start half of the test without Eden. Creating
// AGHT_RopeHelper in a running mission fires its init event handler, which runs AGHT_fnc_missionStart, as at
// mission start for an Eden-placed helper. It runs inside createVehicle, so each helper is created at its place
// with the default heading (north). One helper sits on the north roof edge of a flat-roofed building facing
// out, one in the middle of the roof, one on open ground. Eden snapping, the banner and Zeus are in-game checks.
[] spawn {
    waitUntil { time > 0 && { !isNull player } };
    diag_log format ["AGHT_EDEN mission version=%1 addon=%2", productVersion, isClass (configFile >> "CfgPatches" >> "aght_eden")];
    player setDir 0;
    private _house = createVehicle ["Land_Cargo_HQ_V1_F", player getRelPos [20, 0], [], 0, "CAN_COLLIDE"];
    _house setDir 0;
    sleep 2;
    (boundingBoxReal _house) params ["_min", "_max"];
    // The roof, found from above at a point 0.3 m inside the north face and at the middle.
    private _roofAt = {
        params ["_model"];
        private _p = AGLToASL (_house modelToWorld _model);
        private _hit = lineIntersectsSurfaces [_p vectorAdd [0, 0, 40], _p vectorAdd [0, 0, -40], objNull, objNull, true, 1, "GEOM", "FIRE"];
        if (_hit isEqualTo []) then { [] } else { (_hit # 0) # 0 }
    };
    private _edge = [[0, (_max # 1) - 0.3, 0]] call _roofAt;
    private _middle = [[0, 0, 0]] call _roofAt;
    private _ground = AGLToASL (player getRelPos [10, 270]);
    diag_log format ["AGHT_EDEN places edge=%1 middle=%2 ground=%3", _edge, _middle, _ground];
    AGHT_helpers = [];
    {
        _x params ["_label", "_pos", "_dir"];
        if !(_pos isEqualTo []) then {
            private _o = createVehicle ["AGHT_RopeHelper", ASLToAGL _pos, [], 0, "CAN_COLLIDE"];
            AGHT_helpers pushBack [_label, _o];
        };
    } forEach [["edge", _edge, 0], ["middle", _middle, 0], ["ground", _ground, 0]];
    sleep 5;
    { _x params ["_label", "_o"]; diag_log format ["AGHT_EDEN result %1 exists=%2", _label, !isNull _o]; } forEach AGHT_helpers;
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};
