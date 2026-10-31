// Runs on the client that leaves cleanly: closes the mission display, as Abort does.
diag_log format ["AGHT_DC leave clientOwner=%1 time=%2", clientOwner, diag_tickTime];
(findDisplay 46) closeDisplay 0;
