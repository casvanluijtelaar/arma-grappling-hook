// SPDX-License-Identifier: GPL-2.0-or-later
// A soldier pushes off the wall and swings back onto it. The film walks the wall both ways first.
// @picture gallery/3-push-off.jpg
// @film 12
params ["_phase"];
private _lip = [3070.81, 6095.67, 19.17];
private _dir = 90;
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [8, 135] call (md get "light");
        [] call (md get "kit");
        [_lip, _dir, 4] call (md get "hang");
    };
    case "picture": {
        [[_lip, _dir, 4.2, -4.2, -5.6] call (md get "at"), [_lip, _dir, 0.9, 0, -2.6] call (md get "at"), 0.85] call (md get "cam");
        uiSleep 3;
        [player] call agh_fnc_pushOff;
        private _t = time;
        waitUntil { time - _t > 0.55 };
        ["push-off", 0] call (md get "picture");
    };
    case "film": {
        [[_lip, _dir, 4.2, -4.2, -5.6] call (md get "at"), [_lip, _dir, 0.9, 0, -2.8] call (md get "at"), 0.9] call (md get "cam");
        {
            [player, _x select 0] call agh_fnc_setSideInput;
            uiSleep (_x select 1);
        } forEach [["left", 1.6], ["right", 2.4], ["left", 1], ["none", 1]];
        [player] call agh_fnc_pushOff;
        uiSleep 3;
        [player] call agh_fnc_pushOff;
    };
};
