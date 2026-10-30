// Server side of mp-zeus-identity.
[] spawn {
    for "_i" from 1 to 6 do {
        {
            diag_log format ["AGHT_ZEUS curators logic=%1 localOnServer=%2 ownerLogic=%3 unit=%4 ownerUnit=%5",
                _x, local _x, owner _x, getAssignedCuratorUnit _x, owner getAssignedCuratorUnit _x];
        } forEach allCurators;
        { diag_log format ["AGHT_ZEUS player=%1 logic=%2", _x, getAssignedCuratorLogic _x]; } forEach allPlayers;
        sleep 5;
    };
};

// Added on every machine where the curator logic might be local; logs where it fires.
{
    _x addEventHandler ["CuratorObjectPlaced", {
        params ["_curator", "_entity"];
        diag_log format ["AGHT_ZEUS placed on server=%1 curator=%2 entity=%3 ownerEntity=%4",
            isServer, _curator, _entity, owner _entity];
    }];
} forEach allCurators;
