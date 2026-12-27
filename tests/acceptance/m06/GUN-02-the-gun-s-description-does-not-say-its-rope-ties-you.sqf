// @check GUN-02 The grapple gun's own description does not say that it ties the shooter to its rope
// @tags acceptance acceptance-m06 GUN-02 US-063 M06-006
// @setups sp-cba
// @timeout 30
//
// GUN-02: on a catch the gun's rope is "held by nobody, the shooter included, who walks to it and
// gets on as on any rope". The text the inventory and the Arsenal show for agh_gun, its
// descriptionShort, is there and has no word of a tie: "tie", "ties", "tied" or "tether".

private _t = ["p1", { getText (configFile >> "CfgWeapons" >> "agh_gun" >> "descriptionShort") }] call skd_fnc_on;
["the gun's description", _t] call skd_fnc_evidence;
[_t isNotEqualTo "", "==", true, "the gun has a description"] call skd_fnc_expect;
private _words = (toLower _t) splitString " ,.;:!?()";
[_words arrayIntersect ["tie", "ties", "tied", "tether", "tethers"], "==", [], "the gun's description does not say it ties you to its rope"] call skd_fnc_expect;
