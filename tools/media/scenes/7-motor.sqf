// SPDX-License-Identifier: GPL-2.0-or-later
// A soldier goes up a rope with the grapple gun in hand, whose motor pulls them (GUN-07).
// @picture gallery/5-motor.jpg
// @film 8
params ["_phase"];
private _lip = [3070.81, 6095.67, 19.17];
private _dir = 90;
switch (_phase) do {
    case "stage": {
        [] call (md get "clear");
        [8, 135] call (md get "light");
        [] call (md get "kit");
        ["agh_gunhook_long"] call (md get "arm");
        [_lip, _dir, 5.4] call (md get "hang");
    };
    case "picture": {
        [[_lip, _dir, 3.0, -2.6, -4.6] call (md get "at"), [_lip, _dir, 0.4, 0, -3.0] call (md get "at"), 0.8] call (md get "cam");
        uiSleep 3;
        [player, "up"] call agh_fnc_setClimbInput;
        waitUntil { isNil "agh_climb_hold" || { (agh_climb_hold get "len") < 3.2 } };
        ["motor", 0] call (md get "picture");
        [player, "none"] call agh_fnc_setClimbInput;
    };
    case "film": {
        [[_lip, _dir, 3.0, -2.6, -6] call (md get "at"), [_lip, _dir, 0.4, 0, -5] call (md get "at"), 0.85] call (md get "cam");
        uiSleep 0.5;
        [player, "up"] call agh_fnc_setClimbInput;
        [[_lip, _dir, 3.0, -2.4, -2.6] call (md get "at"), [_lip, _dir, 0.4, 0, -1.4] call (md get "at"), 0.85, 4.5] call (md get "cam");
        uiSleep 6;
        [player, "none"] call agh_fnc_setClimbInput;
    };
};
