// Proposed "room to climb over" check (CLB-08): a crouched body must fit on the top.
// Free space: 1.0 m high, 0.8 m deep from the lip, 0.6 m wide (three rays across).
// Returns [room, reason].
params ["_lip", "_dir", ["_lod1", "GEOM"], ["_lod2", "VIEW"]];
private _side = [_dir select 1, -(_dir select 0), 0];
private _blocked = "";
{
    private _o = _lip vectorAdd (_side vectorMultiply _x);
    // Vertical clearance just past the lip.
    private _v0 = _o vectorAdd (_dir vectorMultiply 0.3) vectorAdd [0, 0, 0.05];
    if ((lineIntersectsSurfaces [_v0, _v0 vectorAdd [0, 0, 1.0], objNull, objNull, true, 1, _lod1, _lod2]) isNotEqualTo []) exitWith { _blocked = "overhead"; };
    // Horizontal depth at knee and chest height of a crouched body.
    {
        private _h0 = _o vectorAdd [0, 0, _x];
        if ((lineIntersectsSurfaces [_h0, _h0 vectorAdd (_dir vectorMultiply 0.8), objNull, objNull, true, 1, _lod1, _lod2]) isNotEqualTo []) exitWith { _blocked = format ["depth at %1 m", _x]; };
    } forEach [0.3, 0.8];
    if (_blocked != "") exitWith {};
} forEach [-0.3, 0, 0.3];
[_blocked == "", ["room", _blocked] select (_blocked != "")]
