// Variant D: installed by the server through remoteExecCall (JIP flagged).
if (!hasInterface) exitWith {};
[] spawn {
    waitUntil { !isNull player && { !isNil "rope1" } };
    diag_log format ["AGHT_ACT installD jip=%1", isRemoteExecutedJIP];
    rope1 addAction ["D: remote-executed install", { hint "D" }, nil, 1.5, true, true, "", "_this distance _target < 4"];
};
