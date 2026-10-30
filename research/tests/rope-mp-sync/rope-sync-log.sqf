// AGHT engine test: rope-mp-sync, logger. Runs on every machine for 120 s.
// A client that joins later runs it from its own debug console (Local Exec):
//   [] execVM "rope-sync-log.sqf";

private _who = if (isServer) then { "server" } else { name player };

for "_i" from 1 to 60 do {
    private _r = missionNamespace getVariable ["AGHT_syncRope", objNull];
    private _a = missionNamespace getVariable ["AGHT_syncAnchor", objNull];
    private _segs = if (isNull _r) then { [] } else { ropeSegments _r };
    private _ropesOnAnchor = if (isNull _a) then { [] } else { ropes _a };
    diag_log format ["AGHT_SYNC %1 serverTime=%2 ropeNull=%3 local=%4 ropesOnAnchor=%5 segs=%6 length=%7 ends=%8 seg0=%9 segLast=%10",
        _who,
        serverTime,
        isNull _r,
        if (isNull _r) then { "-" } else { local _r },
        count _ropesOnAnchor,
        count _segs,
        if (isNull _r) then { -1 } else { ropeLength _r },
        if (isNull _r) then { [] } else { ropeEndPosition _r },
        if (count _segs > 0) then { getPosASL (_segs select 0) } else { [] },
        if (count _segs > 0) then { getPosASL (_segs select (count _segs - 1)) } else { [] }
    ];
    sleep 2;
};
diag_log format ["AGHT_SYNC %1 logger done", _who];
