// @check US-050 A rope whose anchor a mission script deletes drops its climber as a let go, goes from every machine with its actions and its count, stays down, and leaves its hook at the anchor's foot for anyone to take
// @tags acceptance acceptance-m03 US-050 ROPE-07
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-050 criteria 1 to 3 and ROPE-07 for a rope the game deletes: p1 holds the rope 3 m up, at
// rest, and a script on the server deletes the anchor (docs/multiplayer.md, "A broken rope").
// What is held is the helper "broken" of tests/_lib/acceptance_m03.sqf: p1 falls as on a let go,
// off and falling within 0.5 s of its machine losing the rope and within 3 s of the delete, and
// lands; the count is one lower and p1 on no rope everywhere within 3 s; agh_ropeDown with
// "broken" reaches every player once; the rope's drawn segments and its actions are gone; 5 s
// later it is still down; one missed hook holding the long placed hook lies on the ground within
// 2 m across of the anchor, out from the lip over the drop, with the hook in its inventory cargo;
// taking it up by hand is the user's in G7 (tests/acceptance/docs/m03-suite.md). Deleted from a client and
// destroyed are ROPE-07-deleted-from-a-client-or-destroyed.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
[] call (_m3 get "getOnFoot");
["held at", [3] call ((call skd_lib_acceptance_m00) get "climbTo")] call skd_fnc_evidence;
["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;

["a script on the server deletes the anchor", {
    params ["_anchor", "_m3"];
    private _broke = [_anchor, "server"] call (_m3 get "broken");
    [_broke, "==", true, "deleting the anchor breaks the rope"] call skd_fnc_expect;
}, [_anchor, _m3]] call skd_fnc_step;
