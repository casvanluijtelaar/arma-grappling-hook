// SPDX-License-Identifier: GPL-2.0-or-later
// The grapple gun fires its hook at the wall below the roof, and the hook catches on the lip.
// @film 8
params ["_phase"];
private _lip = [3070.81, 6095.67, 19.17];
private _dir = 90;
private _stand = [_lip, _dir, 5.5, 0, 0] call (md get "at");
private _target = [_lip, _dir, -0.1, 0, -0.45] call (md get "at");
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [8, 135] call (md get "light");
        [] call (md get "kit");
        _stand set [2, getTerrainHeightASL _stand];
        [_stand, _dir + 180] call (md get "stand");
        ["agh_gunhook_long"] call (md get "arm");
        [_stand vectorAdd ([[0, 0, 0], _dir, 1.7, 1.4, 1.8] call (md get "at")), [_lip, _dir, 3, 0, -3.4] call (md get "at"), 0.85] call (md get "cam");
    };
    case "film": {
        uiSleep 1.5;
        ["gun", _target] call (md get "launch");
        uiSleep 1.5;
        [[_lip, _dir, 4.6, 1.6, -5] call (md get "at"), [_lip, _dir, 0.3, 0, -2.4] call (md get "at"), 0.85, 3.5] call (md get "cam");
    };
};
