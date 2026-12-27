// SPDX-License-Identifier: GPL-2.0-or-later
// A soldier throws a hook at the roof of a house: the hook in flight with its rope behind it. The film goes on to the
// catch and the rope that hangs.
// @picture gallery/1-throw.jpg
// @film 8
params ["_phase"];
private _lip = [2963.38, 5912.57, 10.54];
private _dir = 200;
private _stand = [_lip, _dir, 9, 0, 0] call (md get "at");
private _target = [_lip, _dir, -0.6, 0, 0.3] call (md get "at");
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [15, 130] call (md get "light");
        [["agh_hook_long"]] call (md get "kit");
        _stand set [2, getTerrainHeightASL _stand];
        [_stand, _dir + 180] call (md get "stand");
        [[_lip, _dir, 11.6, -1.3, -5.4] call (md get "at"), [_lip, _dir, 4, 0, -2.6] call (md get "at"), 0.9] call (md get "cam");
    };
    case "picture": {
        [[_lip, _dir, 11.2, -1.2, -5.5] call (md get "at"), [_lip, _dir, 4, -0.1, -2.4] call (md get "at"), 0.85] call (md get "cam");
        uiSleep 3;
        private _hook = ["throw", _target, 52] call (md get "launch");
        ["throw", _hook, 3.4] call (md get "flight");
    };
    case "film": {
        uiSleep 0.6;
        ["throw", _target, 55] call (md get "launch");
        uiSleep 2.2;
        [[_lip, _dir, 2.6, -1.5, -1.9] call (md get "at"), [_lip, _dir, 0.1, 0, -0.6] call (md get "at"), 0.8, 4.5] call (md get "cam");
    };
};
