// Finds a lip within 1 m of _pos along _dir (the helper's facing, pointing out over the drop).
// Downward probes from 1 m behind to 1 m in front of _pos; the last hit before the first
// miss is the lip. Then checks a drop of at least 1.5 m beyond it.
// Returns [] or [lipASL, host].
params ["_pos", "_dir", ["_ignore", objNull]];
_dir = vectorNormalized [_dir select 0, _dir select 1, 0];
private _last = [];
private _lip = [];
for "_s" from -1 to 1 step 0.1 do {
    private _p = _pos vectorAdd (_dir vectorMultiply _s) vectorAdd [0, 0, 1];
    private _ix = lineIntersectsSurfaces [_p, _p vectorAdd [0, 0, -2], _ignore, objNull, true, 1, "GEOM", "VIEW"];
    if (_ix isEqualTo []) then {
        if (_last isNotEqualTo []) exitWith { _lip = _last; };
    } else {
        // Only a surface that faces up counts as the top.
        if ((((_ix select 0) select 1) select 2) >= 0.8) then { _last = _ix select 0; } else { _last = []; };
    };
    if (_lip isNotEqualTo []) exitWith {};
};
if (_lip isEqualTo []) exitWith { [] };
_lip params ["_lipPos", "_n", "_obj", "_parent"];
private _beyond = _lipPos vectorAdd (_dir vectorMultiply 0.3) vectorAdd [0, 0, -0.1];
if ((lineIntersectsSurfaces [_beyond, _beyond vectorAdd [0, 0, -1.5], _ignore, objNull, true, 1, "GEOM", "VIEW"]) isNotEqualTo []) exitWith { [] };
[_lipPos, [_parent, _obj] select (isNull _parent)]
