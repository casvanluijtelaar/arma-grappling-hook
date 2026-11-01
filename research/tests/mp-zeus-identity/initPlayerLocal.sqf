// Client side of mp-zeus-identity. The Zeus player listens for curator events here and sends its own
// request; the other player sends its own request and one naming the Zeus unit (forged).
params ["_player", "_didJIP"];
[] spawn {
    waitUntil { sleep 0.25; !isNil "AGHT_zeusUnit" };
    if (player isEqualTo AGHT_zeusUnit) then {
        waitUntil { sleep 0.25; !isNull getAssignedCuratorLogic player };
        private _logic = getAssignedCuratorLogic player;
        diag_log format ["AGHT_ZEUS client is Zeus logic=%1 localHere=%2", _logic, local _logic];
        _logic addEventHandler ["CuratorObjectPlaced", {
            params ["_curator", "_entity"];
            diag_log format ["AGHT_ZEUS placed on client clientOwner=%1 curator=%2 entity=%3 localEntity=%4",
                clientOwner, _curator, _entity, local _entity];
        }];
        // With the eden-edge-warning test addon loaded, its refusal runs where the curator logic is local.
        if (!isNil "AGHT_fnc_curatorPlaced") then {
            _logic addEventHandler ["CuratorObjectPlaced", { _this call AGHT_fnc_curatorPlaced; }];
        };
        [player, "place"] remoteExecCall ["AGHT_fnc_zeusRequest", 2];
    } else {
        diag_log format ["AGHT_ZEUS client not Zeus logic=%1", getAssignedCuratorLogic player];
        [player, "place"] remoteExecCall ["AGHT_fnc_zeusRequest", 2];
        [AGHT_zeusUnit, "place"] remoteExecCall ["AGHT_fnc_zeusRequest", 2];
    };
};
