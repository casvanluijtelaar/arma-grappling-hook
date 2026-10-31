// Runs on the server, asked by AGHT_fnc_report.
params ["_things"];
{ diag_log format ["AGHT_DC server owner %1 null=%2 owner=%3", _x, isNull _x, owner _x]; } forEach _things;
AGHT_dcReports = AGHT_dcReports + 1;
