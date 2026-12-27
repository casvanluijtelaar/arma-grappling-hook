// SPDX-License-Identifier: GPL-2.0-or-later
// The main picture: a soldier on the rope, on the wall of a house in Agia Marina. The film climbs.
// @picture main.jpg
// @film 8
params ["_phase"];
private _lip = [3070.81, 6095.67, 19.17];
private _dir = 90;
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [8, 135] call (md get "light");
        [] call (md get "kit");
        [_lip, _dir, 5.4] call (md get "hang");
        [[_lip, _dir, 3.6, 2.8, -5.8] call (md get "at"), [_lip, _dir, 0.4, 0, -4.2] call (md get "at"), 0.95] call (md get "cam");
    };
    case "picture": {
        [2.6, 2] call (md get "to");
        uiSleep 2;
        [[_lip, _dir, 2.9, 2.2, -3.5] call (md get "at"), [_lip, _dir, 0.4, -0.2, -2.1] call (md get "at"), 0.8] call (md get "cam");
        ["climb"] call (md get "picture");
    };
    case "film": {
        [player, "up"] call agh_fnc_setClimbInput;
        [[_lip, _dir, 3.0, 2.4, -2.6] call (md get "at"), [_lip, _dir, 0.4, -0.1, -1.2] call (md get "at"), 0.9, 7] call (md get "cam");
        uiSleep 7;
        [player, "none"] call agh_fnc_setClimbInput;
    };
};
