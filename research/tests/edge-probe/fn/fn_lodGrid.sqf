// For one object: horizontal rays on its four sides at 0.25 m steps, per LOD with no fallback.
// Returns [[lod, hits, rays], ...].
params ["_obj"];
private _bb = 2 boundingBoxReal _obj;     // ClipGeometry
_bb params ["_min", "_max"];
private _results = [];
{
    private _lod = _x;
    private _hits = 0; private _rays = 0;
    {
        _x params ["_mx", "_my", "_dx", "_dy"];
        for "_z" from 0.5 max (_min select 2) to (_max select 2) step 0.25 do {
            private _p = _obj modelToWorldWorld [_mx, _my, _z];
            private _d = (_obj vectorModelToWorld [_dx, _dy, 0]) vectorMultiply 3;
            _rays = _rays + 1;
            if ((lineIntersectsSurfaces [_p, _p vectorAdd _d, objNull, objNull, true, 1, _lod, "NONE"]) isNotEqualTo []) then { _hits = _hits + 1; };
        };
    } forEach [
        [0, (_min select 1) - 1, 0, 1], [0, (_max select 1) + 1, 0, -1],
        [(_min select 0) - 1, 0, 1, 0], [(_max select 0) + 1, 0, -1, 0]
    ];
    _results pushBack [_lod, _hits, _rays];
} forEach ["GEOM", "VIEW", "FIRE", "ROADWAY", "PHYSX"];
_results
