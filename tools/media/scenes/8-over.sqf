// SPDX-License-Identifier: GPL-2.0-or-later
// A soldier climbs over the lip onto the roof.
// @picture gallery/6-over.jpg
// @film 8
params ["_phase"];
private _lip = [3070.81, 6095.67, 19.17];
private _dir = 90;
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [8, 135] call (md get "light");
        [] call (md get "kit");
        [_lip, _dir, 3] call (md get "hang");
        [[_lip, _dir, 2.6, 2.8, 0.2] call (md get "at"), [_lip, _dir, 0, 0, -1] call (md get "at"), 0.95] call (md get "cam");
    };
    case "picture": {
        [0.2, 1] call (md get "to");
        uiSleep 2;
        [[_lip, _dir, 1.8, 2.4, 0.9] call (md get "at"), [_lip, _dir, -0.2, 0, -0.1] call (md get "at"), 0.85] call (md get "cam");
        uiSleep 3;
        [player] call agh_fnc_climbOver;
        private _t = time;
        waitUntil { time - _t > 1.7 };
        ["over", 0] call (md get "picture");
    };
    case "film": {
        [[_lip, _dir, 2.6, 2.8, 0.5] call (md get "at"), [_lip, _dir, 0, 0, 0] call (md get "at"), 0.95, 5] call (md get "cam");
        [0.2] call (md get "to");
        uiSleep 0.5;
        [player] call agh_fnc_climbOver;
    };
};
