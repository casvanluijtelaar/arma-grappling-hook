// @check GUN-02 The grapple gun's description says its rope hangs from the edge, and ties nobody to it
// @tags backend backend-m06 backend-gun GUN-02 GUN-07
// @setups sp-cba
// @timeout 30

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-02: the rope a shot puts up is held by nobody, the shooter included. The text the inventory and the Arsenal show
// for the gun, as the game loaded it, says where the rope hangs and what the motor does, and speaks of no tie.

["the gun's description", {
    private _text = ["p1", { getText (configFile >> "CfgWeapons" >> "agh_gun" >> "descriptionShort") }] call skd_fnc_on;
    ["the description", _text] call skd_fnc_evidence;
    [(_text find "hangs from the edge") > -1, "==", true, "it says its rope hangs from the edge"] call skd_fnc_expect;
    [(_text find "motor") > -1, "==", true, "it says what the motor does"] call skd_fnc_expect;
    [_text regexMatch ".*\b(tie|ties|tied)\b.*/i", "==", false, "it speaks of no tie to the rope"] call skd_fnc_expect;
}] call skd_fnc_step;
