// Client side of mp-zeus-identity: also listen for curator events here.
params ["_player", "_didJIP"];
[] spawn {
    waitUntil { sleep 1; !isNull getAssignedCuratorLogic player || time > 30 };
    private _logic = getAssignedCuratorLogic player;
    if (isNull _logic) exitWith { diag_log "AGHT_ZEUS client not Zeus"; };
    diag_log format ["AGHT_ZEUS client is Zeus logic=%1 localHere=%2", _logic, local _logic];
    _logic addEventHandler ["CuratorObjectPlaced", {
        params ["_curator", "_entity"];
        diag_log format ["AGHT_ZEUS placed on client clientOwner=%1 curator=%2 entity=%3 localEntity=%4",
            clientOwner, _curator, _entity, local _entity];
    }];
};
