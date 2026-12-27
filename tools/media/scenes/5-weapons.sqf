// SPDX-License-Identifier: GPL-2.0-or-later
// A soldier on the rope aims their rifle out along the wall. The film turns there and fires.
// @picture gallery/4-weapons.jpg
// @film 7
params ["_phase"];
private _lip = [2877.34, 6097.56, 10.17];
private _dir = 100;
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [8.5, 130] call (md get "light");
        [] call (md get "kit");
        [_lip, _dir, 2.2] call (md get "hang");
        [[_lip, _dir, 1.9, 3.2, -2.3] call (md get "at"), [_lip, _dir, 0.6, 0, -2.2] call (md get "at"), 0.75] call (md get "cam");
    };
    case "picture": {
        [1, -100] call (md get "turn");
        uiSleep 1;
        [[_lip, _dir, 1.9, 3.2, -2.3] call (md get "at"), [_lip, _dir, 0.6, 0, -2.2] call (md get "at"), 0.75] call (md get "cam");
        ["weapons"] call (md get "picture");
    };
    case "film": {
        uiSleep 1;
        [1.4, -80] call (md get "turn");
        uiSleep 0.8;
        for "_i" from 1 to 6 do {
            player forceWeaponFire [currentMuzzle player, "Single"];
            uiSleep ([0.25, 0.9] select (_i == 3));
        };
    };
};
