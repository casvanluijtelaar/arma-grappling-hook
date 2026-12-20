// @check US-079-4 Standing tied on a ledge, the climber who steps off it is caught by the rope, hangs on it unhurt and can climb up
// @tags acceptance acceptance-m17 US-079 CLB-16 CLB-14 M17-012
// @setups sp-cba
// @timeout 180
//
// US-079 criterion 4's "when I step off the balcony, it catches me there, unhurt, and I hang on
// it and can climb up or down", read by spec/04, section 1, "A fall caught on foot", and
// docs/climbing.md, "On foot": a holder on foot off the ground who falls faster than 2 m/s or
// stays off the ground 0.25 s, the rope taut, is caught and hangs on the rope at that length,
// AT_END, unhurt. p1, with the gun in hand, stands tied on the ledge of US-079 (M00's 18 m face,
// the ledge 8 m up, lib "ledge") and walks south, off the ledge, by the game's own movement:
// it goes onto the rope (HOLDING or AT_END) before its feet are 3 m under the ledge, never comes
// within 0.3 m of the ground, comes to rest on the rope within 20 s and has taken no damage. It
// then climbs up 1 s (CLIMBING_UP) by the climb up key.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["a step off the ledge the rope catches", {
    params ["_g", "_a"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player setDamage 0; call ((call skd_lib_acceptance_m02) get "log"); true }] call skd_fnc_on;
    private _w = [180, { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] || { ((getPosASL player) select 2) < (_this select 0) - 3 } }, 10, [_g + 8]] call (_m17 get "walkUntil");
    private _at = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player] }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest on the rope", 20] call skd_fnc_tryWaitUntil;
    private _r = ["p1", {
        call ((call skd_lib_acceptance_m02) get "logStop");
        private _lowest = selectMin (acc_m02_log apply { ((_x select 2) select 2) - getTerrainHeightASL (_x select 2) });
        [player getVariable ["agh_climbState", "OFF"], damage player, getPosASL player, _lowest]
    }] call skd_fnc_on;
    ["the fall: [climb state, rope, feet] when caught or 3 m down; at rest [climb state, damage, feet, lowest feet over the ground]", [_at, _r]] call skd_fnc_evidence;
    [(_at select 0) in ["HOLDING", "AT_END"] && { (_at select 1) isEqualTo _a }, "==", true, "the rope catches p1 before it falls 3 m"] call skd_fnc_expect;
    [_r select 0, "in", ["HOLDING", "AT_END"], "p1 hangs on the rope"] call skd_fnc_expect;
    [_r select 3, ">", 0.3, "p1 never reaches the ground"] call skd_fnc_expect;
    [_r select 1, "==", 0, "p1 is unhurt"] call skd_fnc_expect;
    private _up = ["agh_climbUp", 1, ["CLIMBING_UP"]] call (_m17 get "climb");
    ["climbing up after the catch: [rate, states, stamina]", _up] call skd_fnc_evidence;
    ["CLIMBING_UP" in (_up select 1) || { ((_up select 0) select 3) > 0 }, "==", true, "p1 climbs up the rope after the catch"] call skd_fnc_expect;
}, [_g, _a]] call skd_fnc_step;
