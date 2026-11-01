// Server side of mp-zeus-identity. Once both players are in, the server makes the player named p1
// Zeus with a curator module it creates, publishes that unit as AGHT_zeusUnit, logs the curators,
// and ends the run when the three requests have arrived.
AGHT_zeusRequests = 0;

AGHT_zeus_logCurators = {
    params ["_label"];
    {
        diag_log format ["AGHT_ZEUS curators %1 logic=%2 localOnServer=%3 ownerLogic=%4 unit=%5 ownerUnit=%6",
            _label, _x, local _x, owner _x, getAssignedCuratorUnit _x, owner getAssignedCuratorUnit _x];
    } forEach allCurators;
    { diag_log format ["AGHT_ZEUS player %1 player=%2 logic=%3", _label, _x, getAssignedCuratorLogic _x]; } forEach allPlayers;
};

[] spawn {
    private _byName = { params ["_n"]; (allPlayers select { name _x == _n }) param [0, objNull] };
    private _t = diag_tickTime;
    waitUntil { sleep 0.25; (!isNull (["p1"] call _byName) && { !isNull (["p2"] call _byName) }) || { diag_tickTime - _t > 120 } };

    private _zeus = ["p1"] call _byName;
    private _curator = (createGroup sideLogic) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
    _zeus assignCurator _curator;
    // Added on the server; logs whether a placement reaches it.
    _curator addEventHandler ["CuratorObjectPlaced", {
        params ["_curator", "_entity"];
        diag_log format ["AGHT_ZEUS placed on server=%1 curator=%2 entity=%3 ownerEntity=%4",
            isServer, _curator, _entity, owner _entity];
    }];
    // With the eden-edge-warning test addon loaded, Zeus may place its rope helper (see that test's README).
    if (isClass (configFile >> "CfgPatches" >> "aght_eden")) then { _curator addCuratorAddons ["aght_eden"]; };
    AGHT_zeusUnit = _zeus;
    publicVariable "AGHT_zeusUnit";
    diag_log format ["AGHT_ZEUS assigned unit=%1 curator=%2", _zeus, _curator];

    _t = diag_tickTime;
    waitUntil { sleep 0.25; !isNull getAssignedCuratorLogic _zeus || { diag_tickTime - _t > 30 } };
    diag_log format ["AGHT_ZEUS server sees assignment after %1 s", diag_tickTime - _t];
    ["after-assign"] call AGHT_zeus_logCurators;

    _t = diag_tickTime;
    waitUntil { sleep 0.25; AGHT_zeusRequests >= 3 || { diag_tickTime - _t > 90 } };
    ["end"] call AGHT_zeus_logCurators;
    [AGHT_zeusRequests >= 3] call compile preprocessFileLineNumbers "aght_done.sqf";
};
