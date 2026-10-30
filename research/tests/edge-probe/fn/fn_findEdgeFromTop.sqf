// Proposed edge finder for a player standing on the top (placed hook, PLC-01).
// Walks downward probes outwards from the player's feet until the surface ends, then checks
// the drop beyond and the face below the lip.
// Returns [found, reason, lipASL, hostObj].
params ["_unit", ["_lod1", "GEOM"], ["_lod2", "VIEW"]];
private _pos = getPosASL _unit;
private _dir = vectorDir _unit; _dir set [2, 0]; _dir = vectorNormalized _dir;

private _last = [];
private _endFound = false;
for "_s" from 0.2 to 1.5 step 0.1 do {
    private _p = _pos vectorAdd (_dir vectorMultiply _s) vectorAdd [0, 0, 0.5];
    private _ix = lineIntersectsSurfaces [_p, _p vectorAdd [0, 0, -1.0], _unit, objNull, true, 1, _lod1, _lod2];
    if (_ix isEqualTo []) exitWith { _endFound = true; };
    _last = _ix select 0;
};
if (!_endFound || { _last isEqualTo [] }) exitWith { [false, "no end of surface within 1.5 m", [], objNull] };

_last params ["_topPos", "_topN", "_obj", "_parent"];
private _host = [_parent, _obj] select (isNull _parent);
private _filter = [_host] call AGHT_fnc_isEdgeHost;
if !(_filter select 0) exitWith { [false, "host: " + (_filter select 1), [], _host] };

// Drop beyond the lip: nothing within 1.5 m below.
private _beyond = _topPos vectorAdd (_dir vectorMultiply 0.3) vectorAdd [0, 0, -0.1];
if ((lineIntersectsSurfaces [_beyond, _beyond vectorAdd [0, 0, -1.5], _unit, objNull, true, 1, _lod1, _lod2]) isNotEqualTo []) exitWith {
    [false, "drop under 1.5 m", [], _host]
};
// Face below the lip: a ray from outside back towards the building, 0.5 m below the top.
private _out = _topPos vectorAdd (_dir vectorMultiply 0.8) vectorAdd [0, 0, -0.5];
private _face = lineIntersectsSurfaces [_out, _out vectorAdd (_dir vectorMultiply -1.2), _unit, objNull, true, 1, _lod1, _lod2];
private _faceOk = _face isNotEqualTo [] && { abs (((_face select 0) select 1) select 2) < 0.5 };

[true, ["edge, open below (overhang or balcony)", "edge"] select _faceOk, _topPos, _host]
