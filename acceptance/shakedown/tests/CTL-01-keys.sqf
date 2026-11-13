// @check CTL-01 Climb up, climb down and let go are CBA keybinds under Grappling hooks
// @tags CTL-01 CTL-01-keys m00
// @setups sp-cba
// @timeout 30

// Ported from the M00 suite's CTL-01-keys (acceptance/README.md): a player can rebind each key in the addon controls,
// which list the keybinds CBA_fnc_getKeybind finds (spec/07-tech-stack.md, section 6.3).
private _keys = ["read the keybinds on p1", {
    ["p1", {
        ["agh_climbUp", "agh_climbDown", "agh_letGo"] apply {
            private _r = ["Grappling hooks", _x] call CBA_fnc_getKeybind;
            if (isNil "_r") then { [_x, 0, "none"] } else { [_x, count _r, _r param [2, "none"]] }
        }
    }] call skd_fnc_on
}] call skd_fnc_step;
["keybinds [action, fields, name]", _keys] call skd_fnc_evidence;

["each is a registered keybind", {
    { [_x select 1, ">", 6, format ["CBA_fnc_getKeybind finds %1 under Grappling hooks", _x select 0]] call skd_fnc_expect } forEach _keys;
}] call skd_fnc_step;
