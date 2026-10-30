// Runs on the server before the second client joins.
deleteVehicle (AGHT_ropes select 2);
(AGHT_ropes select 0) setVariable ["AGHT_length", 30, true];
diag_log "AGHT_JIP server mutated: rope 3 deleted, rope 1 length 30";
