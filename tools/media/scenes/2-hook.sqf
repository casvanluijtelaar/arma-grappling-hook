// SPDX-License-Identifier: GPL-2.0-or-later
// The hook on the lip and its rope down the wall.
// @picture gallery/2-hook.jpg
// @film 6
params ["_phase"];
private _lip = [2963.38, 5912.57, 10.54];
private _dir = 200;
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [17, 115] call (md get "light");
        [_lip, _dir, 15] call (md get "rope");
        [[_lip, _dir, 1.6, 1.6, 0.8] call (md get "at"), [_lip, _dir, 0.05, 0, -0.1] call (md get "at"), 0.7] call (md get "cam");
    };
    case "picture": {
        [[_lip, _dir, 1.1, 1.0, 0.35] call (md get "at"), [_lip, _dir, 0.05, 0, -0.1] call (md get "at"), 0.7] call (md get "cam");
        ["hook"] call (md get "picture");
    };
    case "film": {
        [[_lip, _dir, 1.0, 0.7, 0.1] call (md get "at"), [_lip, _dir, 0.05, 0, -0.25] call (md get "at"), 0.7, 6] call (md get "cam");
    };
};
