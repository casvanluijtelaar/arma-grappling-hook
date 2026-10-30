// Proposed edge finder, approached from below (a hook thrown or fired at a face).
// _origin: PositionASL in front of the face at the thrower's side; _dir: horizontal unit vector
// towards the face. Scans up the face, finds the top, checks the lip has depth and a drop
// below it, and filters the host object.
// Returns [found, reason, lipASL, topNormal, hostObj].
params ["_origin", "_dir", ["_maxH", 25], ["_lod1", "GEOM"], ["_lod2", "VIEW"], ["_ignore", objNull], ["_reach", 4]];

private _step = 0.25;
private _lastHit = [];
private _misses = 0;
private _hitAbove = false;

for "_h" from 0.5 to _maxH step _step do {
    private _beg = _origin vectorAdd [0, 0, _h];
    private _ix = lineIntersectsSurfaces [_beg, _beg vectorAdd (_dir vectorMultiply _reach), _ignore, objNull, true, 1, _lod1, _lod2];
    if (_ix isEqualTo []) then {
        if (_lastHit isNotEqualTo []) then { _misses = _misses + 1; };
    } else {
        private _n = (_ix select 0) select 1;
        // A face is near vertical: |nz| < 0.5 (more than 60 deg from horizontal).
        if (abs (_n select 2) < 0.5) then { _lastHit = _ix select 0; _misses = 0; };
    };
    if (_misses >= 2) exitWith {};
};

if (_lastHit isEqualTo []) exitWith { [false, "no face", [], [], objNull] };
if (_misses < 2) exitWith { [false, "no top within range", [], [], _lastHit select 2] };

_lastHit params ["_facePos", "_faceN", "_faceObj", "_faceParent"];
private _host = [_faceParent, _faceObj] select (isNull _faceParent);
private _filter = [_host] call AGHT_fnc_isEdgeHost;
if !(_filter select 0) exitWith { [false, "host: " + (_filter select 1), [], [], _host] };

// Top surface: two downward probes just past the face, at 0.10 m and 0.25 m depth.
private _tops = [0.10, 0.25] apply {
    private _p = _facePos vectorAdd (_dir vectorMultiply _x) vectorAdd [0, 0, 1.0];
    lineIntersectsSurfaces [_p, _p vectorAdd [0, 0, -1.6], _ignore, objNull, true, 1, _lod1, _lod2]
};
if ((_tops select 0) isEqualTo [] || (_tops select 1) isEqualTo []) exitWith { [false, "no top surface (thin or open top)", [], [], _host] };
private _t0 = (_tops select 0) select 0;
private _t1 = (_tops select 1) select 0;
// Top faces up: nz >= 0.8 (within ~37 deg of level), and both probes agree within 0.15 m.
if (((_t0 select 1) select 2) < 0.8 || ((_t1 select 1) select 2) < 0.8) exitWith { [false, "top too steep", [], [], _host] };
if (abs (((_t0 select 0) select 2) - ((_t1 select 0) select 2)) > 0.15) exitWith { [false, "top not flat over lip depth", [], [], _host] };

private _lip = [(_facePos select 0), (_facePos select 1), (_t0 select 0) select 2];

// Drop: below the lip on the thrower's side, the next surface is at least 1.5 m down.
private _dropBeg = _lip vectorAdd (_dir vectorMultiply -0.3) vectorAdd [0, 0, -0.1];
private _dropIx = lineIntersectsSurfaces [_dropBeg, _dropBeg vectorAdd [0, 0, -1.5], _ignore, objNull, true, 1, _lod1, _lod2];
if (_dropIx isNotEqualTo []) exitWith { [false, "drop under 1.5 m", [], [], _host] };

[true, "edge", _lip, _t0 select 1, _host]
