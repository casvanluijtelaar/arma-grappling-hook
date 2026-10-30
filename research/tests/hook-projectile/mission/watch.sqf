// Logs one AGHT_ test shot from fire to rest. Called from a FiredMan handler on any machine.
params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile"];
if ((_ammo select [0, 5]) != "AGHT_") exitWith {};

private _origin = getPosASL _projectile;
_projectile setVariable ["AGHT_t0", diag_tickTime];
_projectile setVariable ["AGHT_origin", _origin];

diag_log format ["%1 FIRED shooterLocal=%2 camDist=%3 ammo=%4 sim=%5 mag=%6 muzzle=%7 origin=%8 speed=%9 parents=%10",
    AGHT_tag, local _unit, round ((positionCameraToWorld [0,0,0]) distance _unit), _ammo,
    getText (configFile >> "CfgAmmo" >> _ammo >> "simulation"), _magazine, _muzzle, _origin,
    vectorMagnitude velocity _projectile, getShotParents _projectile];

_projectile addEventHandler ["HitPart", {
    params ["_p", "_hitEntity", "_owner", "_pos", "_vel", "_normal", "_components", "_radius", "_surface"];
    diag_log format ["%1 HITPART t=%2 entity=%3 type=%4 pos=%5 normal=%6 surface=%7 speed=%8 range=%9",
        AGHT_tag, diag_tickTime - (_p getVariable ["AGHT_t0", 0]), _hitEntity, typeOf _hitEntity, _pos, _normal,
        _surface, vectorMagnitude _vel, _pos vectorDistance (_p getVariable ["AGHT_origin", _pos])];
}];
_projectile addEventHandler ["Deflected", {
    params ["_p", "_pos", "_vel", "_hitObject"];
    diag_log format ["%1 DEFLECTED t=%2 object=%3 type=%4 pos=%5 speedAfter=%6",
        AGHT_tag, diag_tickTime - (_p getVariable ["AGHT_t0", 0]), _hitObject, typeOf _hitObject, _pos, vectorMagnitude _vel];
}];
_projectile addEventHandler ["Explode", {
    params ["_p", "_pos", "_vel"];
    diag_log format ["%1 EXPLODE t=%2 pos=%3", AGHT_tag, diag_tickTime - (_p getVariable ["AGHT_t0", 0]), _pos];
}];
_projectile addEventHandler ["HitExplosion", {
    params ["_p", "_hitEntity"];
    diag_log format ["%1 HITEXPLOSION entity=%2", AGHT_tag, _hitEntity];
}];
_projectile addEventHandler ["Deleted", {
    params ["_p"];
    diag_log format ["%1 DELETED t=%2 pos=%3", AGHT_tag, diag_tickTime - (_p getVariable ["AGHT_t0", 0]), getPosASL _p];
}];

// Track to rest: a bouncing grenade may never raise HitPart, so record where it stops and what is under it.
[_projectile] spawn {
    params ["_p"];
    private _last = getPosASL _p;
    private _t0 = diag_tickTime;
    while { !isNull _p && { diag_tickTime - _t0 < 25 } } do {
        _last = getPosASL _p;
        if (diag_tickTime - _t0 > 0.5 && { vectorMagnitude velocity _p < 0.05 }) exitWith {
            private _hits = lineIntersectsSurfaces [_last vectorAdd [0,0,0.3], _last vectorAdd [0,0,-1], _p, objNull, true, 1, "GEOM", "FIRE"];
            diag_log format ["%1 REST t=%2 pos=%3 under=%4", AGHT_tag, diag_tickTime - _t0, _last,
                _hits apply { [_x select 0, _x select 1, typeOf (_x select 2)] }];
        };
        sleep 0.02;
    };
    if (isNull _p) then { diag_log format ["%1 GONE lastPos=%2", AGHT_tag, _last]; };
};
