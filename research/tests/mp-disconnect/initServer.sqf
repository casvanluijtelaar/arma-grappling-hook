// Server side of mp-disconnect.
rope1 = createVehicle ["Land_Can_V3_F", [20, 20, 0], [], 0, "CAN_COLLIDE"];
rope1 setVariable ["AGHT_holder", objNull, true];
publicVariable "rope1";

addMissionEventHandler ["HandleDisconnect", {
    params ["_unit", "_id", "_uid", "_name"];
    if ((rope1 getVariable ["AGHT_holder", objNull]) isEqualTo _unit) then {
        rope1 setVariable ["AGHT_holder", objNull, true];
    };
    diag_log format ["AGHT_DC HandleDisconnect unit=%1 uid=%2 time=%3 holderAfter=%4",
        _unit, _uid, diag_tickTime, rope1 getVariable ["AGHT_holder", objNull]];
    false // do not keep the unit as AI
}];

addMissionEventHandler ["PlayerDisconnected", {
    params ["_id", "_uid", "_name", "_jip", "_owner"];
    diag_log format ["AGHT_DC PlayerDisconnected owner=%1 uid=%2 time=%3", _owner, _uid, diag_tickTime];
}];

addMissionEventHandler ["OnUserDisconnected", {
    params ["_networkId"];
    diag_log format ["AGHT_DC OnUserDisconnected networkId=%1 time=%2", _networkId, diag_tickTime];
}];

addMissionEventHandler ["EntityDeleted", {
    params ["_entity"];
    if (typeOf _entity == "Land_Can_V3_F") then {
        diag_log format ["AGHT_DC EntityDeleted %1 time=%2", _entity, diag_tickTime];
    };
}];
