// Runs on the client that sent a claim.
params ["_granted"];
diag_log format ["AGHT_RACE REPLY granted=%1 owner=%2", _granted, clientOwner];
hintSilent (["Refused: someone is on the rope", "Granted"] select _granted);
