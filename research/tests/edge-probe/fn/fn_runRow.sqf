// Spawns each class in a row and runs the LOD grid, the edge finder per LOD pair, the
// room check and a timing. Logs AGHT_EDGE lines and draws markers.
params ["_classes"];
AGHT_markers = [];
{
    _x params ["_class", "_kind", "_expect"];
    if !(isClass (configFile >> "CfgVehicles" >> _class)) then {
        diag_log format ["AGHT_EDGE SKIP %1 (class missing)", _class];
        continue;
    };
    private _pos = [_forEachIndex * 40, 0, 0];
    private _obj = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
    _obj setDir 0;
    sleep 3;

    private _grid = [_obj] call AGHT_fnc_lodGrid;
    private _bb = 2 boundingBoxReal _obj;
    // Approach from the object's -Y side, 1.5 m out, facing +Y.
    private _origin = _obj modelToWorldWorld [0, ((_bb select 0) select 1) - 1.5, 0];
    _origin set [2, getTerrainHeightASL _origin];
    private _dir = vectorNormalized (_obj vectorModelToWorld [0, 1, 0]);
    private _maxH = (((_bb select 1) select 2) + 2) min 40;

    private _pairs = [["GEOM", "VIEW"], ["VIEW", "GEOM"], ["ROADWAY", "GEOM"]] apply {
        _x params ["_l1", "_l2"];
        private _r = [_origin, _dir, _maxH, _l1, _l2] call AGHT_fnc_findEdge;
        private _room = if (_r select 0) then { [_r select 2, _dir, _l1, _l2] call AGHT_fnc_roomToClimb } else { [] };
        if (_r select 0) then {
            private _s = createSimpleObject ["Sign_Sphere25cm_F", _r select 2, true];
            AGHT_markers pushBack _s;
        };
        [_l1 + "/" + _l2, _r select 0, _r select 1, _r select 2, _room]
    };
    private _cost = diag_codePerformance [{ _this call AGHT_fnc_findEdge }, [_origin, _dir, _maxH, "GEOM", "VIEW"], 1000];

    diag_log format ["AGHT_EDGE ROW class=%1 kind=%2 expect=%3 host=%4 grid=%5 pairs=%6 costMs=%7",
        _class, _kind, _expect, [_obj] call AGHT_fnc_isEdgeHost, _grid, _pairs, _cost select 0];
} forEach _classes;
