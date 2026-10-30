// Eden: snap the helper to the edge, or warn.
params ["_o"];
private _r = [getPosASL _o, vectorDir _o, _o] call AGHT_fnc_snapEdge;
if (_r isEqualTo []) then {
    ["AGHT: no edge a hook can catch here. This rope will not appear in the mission.", 1, 4] call BIS_fnc_3DENNotification;
    diag_log format ["AGHT_EDEN warn %1 at %2", _o, getPosASL _o];
} else {
    // Snap through the Eden attribute so the saved position follows. Skip when already
    // there, because the attribute change fires AttributesChanged3DEN again.
    if ((getPosASL _o) distance (_r select 0) > 0.05) then {
        _o set3DENAttribute ["position", ASLToATL (_r select 0)];
    };
    diag_log format ["AGHT_EDEN snap %1 to %2 host=%3", _o, _r select 0, _r select 1];
};
