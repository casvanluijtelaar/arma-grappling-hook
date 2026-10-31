// postInit function: marks where postInit falls relative to the JIP statements.
diag_log format ["AGHT_JIP postInit didJIP=%1 time=%2 frame=%3 cba=%4",
    didJIP, time, diag_frameNo, !isNil "CBA_fnc_addEventHandler"];

// A client that joined in progress tells the server once both JIP ropes and the connect push have
// arrived, or after 30 s.
if (didJIP && { hasInterface }) then {
    [] spawn {
        private _t = diag_tickTime;
        waitUntil { sleep 0.25; (missionNamespace getVariable ["AGHT_jipRopes", 0]) >= 2 && { !isNil "AGHT_jipPushed" } || { diag_tickTime - _t > 30 } };
        diag_log format ["AGHT_JIP client done ropes=%1 pushed=%2 seconds=%3",
            missionNamespace getVariable ["AGHT_jipRopes", 0], !isNil "AGHT_jipPushed", diag_tickTime - _t];
        [name player] remoteExecCall ["AGHT_fnc_jipDone", 2];
    };
};
