// @check MP-02 Where the server never heard that p1 left its rope, it keeps p1 as the holder until p1 next asks to get on any rope, and then frees it whatever becomes of the request; no request frees a rope another player is on, and one sent twice changes nothing
// @tags acceptance acceptance-m06 MP-02 US-048 US-054 MP-05 AUTH-02 CLB-10 M06-007
// @setups sp-cba dedicated-hc-cba
// @timeout 240
//
// MP-02 ("Where the server never heard that a player left a rope, such as where it blocks that one
// call (MP-05), it frees that rope the next time that player asks to get on any rope, whatever
// becomes of the request ...; until then it keeps them as its holder ... A request frees only the
// rope of the player it is for and comes from (AUTH-02), never one another player is on"), PR-06
// step 3, and docs/multiplayer.md, "Every way off a rope", for a second request sent before the
// first was answered. Two long ropes hang on M00's face 2 m apart, west at x 99, east at x 101. The
// other is acceptance_m03's "other": a soldier local to p1's machine, whose hold is the server's
// alone, asked for with the server function of section 6.5 (as US-048-3). A leave is lost by
// blocking agh_fnc_srvLeave on the server (acceptance_m06, "block") while p1 lets go.
// 1. The leave lost, 2 s later the server has p1 as the west rope's holder, and the other, who asks
//    for that rope, is refused: "taken". p1 asks for the same rope: it is on it, and its holder.
// 2. Lost again: p1 asks for the east rope: it is on it, and the west one is free.
// 3. Lost again: p1 asks for the west rope from out of reach and is refused: the east one is free.
// 4. The other on the east rope, p1's leave of the west one lost: p1 asks for the east one and is
//    refused, "taken": the west one is free, and the other holds the east one as before.
// 5. p1 asks for the west rope twice in one frame: it is on it in every frame of the 3 s after, and
//    its holder. The other, on the east rope, asks for the west one: "taken", and p1 stays on it, in
//    every frame of 2 s, and its holder.
// Every call but agh_fnc_srvLeave runs all through.

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;
private _top = call ((call skd_lib_acceptance_m00) get "scene");
([_top, [99, 101]] call (_m6 get "ropes")) params ["_a", "_b"];
if (((getPosASL _a) select 0) > ((getPosASL _b) select 0)) then { private _c = _a; _a = _b; _b = _c };
([] call (_m3 get "other")) params ["_who", "_unit"];
private _p1 = ["p1"] call skd_fnc_player;
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;

// (body) The holders of the west and the east rope on the server.
private _holders = {
    params ["_a", "_b"];
    ["server", { _this apply { _x getVariable ["agh_holder", objNull] } }, [_a, _b]] call skd_fnc_on
};
// (body) p1, on a rope, lets go, and the server never hears it.
private _lost = {
    ["server", { [["agh_fnc_srvLeave"]] call ((call skd_lib_acceptance_m06) get "block") }, "==", true, "the server does not run agh_fnc_srvLeave", 2] call skd_fnc_expectOn;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { call ((call skd_lib_acceptance_m00) get "landed") } }, "p1 is off the rope and lands", 15] call skd_fnc_waitUntil;
    ["server", { (acc_m06_blocked get "agh_fnc_srvLeave") > 0 }, "the server never runs p1's leave", 5] call skd_fnc_waitUntil;
    [2] call ((call skd_lib_acceptance_m03) get "pass");
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
};
// (body) p1, standing at _at, asks for _rope and hears "agh_refused"; returns the reasons.
private _refused = {
    params ["_rope", "_at"];
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal"); acc_m02_refused = []; true }] call skd_fnc_on;
    ["p1", [_at select 0, _at select 1, getTerrainHeightASL _at], 0] call skd_fnc_place;
    ["p1", { [player, _this select 0] call agh_fnc_getOn; true }, [_rope]] call skd_fnc_on;
    ["p1", { acc_m02_refused isNotEqualTo [] }, "p1 hears a refusal", 5] call skd_fnc_tryWaitUntil;
    ["p1", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on
};

[_a, 99] call (_m6 get "getOn");
["the leave lost, the server keeps p1 until p1 asks, for the same rope", {
    params ["_a", "_b", "_who", "_unit", "_p1", "_holders", "_lost"];
    call _lost;
    private _h0 = [_a, _b] call _holders;
    [_who, { params ["_u", "_a"]; _u setPosASL [99, 123.5, getTerrainHeightASL [99, 123.5]]; [_u, _a] remoteExecCall ["agh_fnc_srvGetOn", 2]; true }, [_unit, _a]] call skd_fnc_on;
    [2] call ((call skd_lib_acceptance_m03) get "pass");
    private _h1 = [_a, _b] call _holders;
    [_a, 99] call ((call skd_lib_acceptance_m06) get "getOn");
    private _h2 = [_a, _b] call _holders;
    ["the holders [west, east] 2 s after the lost leave; after the other asked; with p1 on again", [_h0, _h1, _h2]] call skd_fnc_evidence;
    [_h0, "==", [_p1, objNull], "the server keeps p1 as the holder of the rope it never heard p1 leave"] call skd_fnc_expect;
    [_h1, "==", [_p1, objNull], "the other's request does not free it"] call skd_fnc_expect;
    [_h2, "==", [_p1, objNull], "p1 gets on the same rope again and is its holder"] call skd_fnc_expect;
}, [_a, _b, _who, _unit, _p1, _holders, _lost]] call skd_fnc_step;

["lost again, p1 asks for another rope", {
    params ["_a", "_b", "_p1", "_holders", "_lost"];
    call _lost;
    [_b, 101] call ((call skd_lib_acceptance_m06) get "getOn");
    [[_a, _b] call _holders, "==", [objNull, _p1], "p1 is on the east rope and the west one is free"] call skd_fnc_expect;
}, [_a, _b, _p1, _holders, _lost]] call skd_fnc_step;

["lost again, p1 asks for a rope out of reach", {
    params ["_a", "_b", "_holders", "_lost", "_refused"];
    call _lost;
    private _why = [_a, [99, 105]] call _refused;
    private _h = [_a, _b] call _holders;
    ["the refusal; the holders [west, east]", [_why, _h]] call skd_fnc_evidence;
    ["outOfReach" in str _why, "==", true, "p1 is refused, out of reach"] call skd_fnc_expect;
    [_h, "==", [objNull, objNull], "the rope p1 left is free all the same"] call skd_fnc_expect;
}, [_a, _b, _holders, _lost, _refused]] call skd_fnc_step;

["lost again, p1 asks for a rope another holds", {
    params ["_a", "_b", "_who", "_unit", "_holders", "_lost", "_refused"];
    [_a, 99] call ((call skd_lib_acceptance_m06) get "getOn");
    [_who, { params ["_u", "_b"]; _u setPosASL [101, 123.5, getTerrainHeightASL [101, 123.5]]; [_u, _b] remoteExecCall ["agh_fnc_srvGetOn", 2]; true }, [_unit, _b]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the server has the other as the east rope's holder", 10, [_b, _unit]] call skd_fnc_waitUntil;
    call _lost;
    private _why = [_b, [102, 123.4]] call _refused;
    private _h = [_a, _b] call _holders;
    ["the refusal; the holders [west, east]", [_why, _h]] call skd_fnc_evidence;
    ["taken" in str _why, "==", true, "p1 is refused, the rope is taken"] call skd_fnc_expect;
    [_h, "==", [objNull, _unit], "the rope p1 left is free and the other keeps the rope they are on"] call skd_fnc_expect;
}, [_a, _b, _who, _unit, _holders, _lost, _refused]] call skd_fnc_step;

["a request sent twice, and another player's request, leave p1 on", {
    params ["_a", "_b", "_who", "_unit", "_p1", "_holders"];
    ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
    ["p1", [99, 123.5, getTerrainHeightASL [99, 123.5]], 0] call skd_fnc_place;
    ["p1", { [player, _this select 0] call agh_fnc_getOn; [player, _this select 0] call agh_fnc_getOn; true }, [_a]] call skd_fnc_on;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p1, who asked twice in one frame, holds the rope", 10] call skd_fnc_expectOn;
    private _ride = {
        params ["_secs"];
        private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
        [_secs] call ((call skd_lib_acceptance_m03) get "pass");
        ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on
    };
    private _r1 = [3] call _ride;
    private _h1 = [_a, _b] call _holders;
    [_who, { _this remoteExecCall ["agh_fnc_srvGetOn", 2]; true }, [_unit, _a]] call skd_fnc_on;
    private _r2 = [2] call _ride;
    private _h2 = [_a, _b] call _holders;
    ["after p1's two requests: [frames, frames off the rope, ...], the holders [west, east]; after the other's", [_r1, _h1, _r2, _h2]] call skd_fnc_evidence;
    [_r1 select 1, "==", 0, "p1 stays on in every frame after asking twice"] call skd_fnc_expect;
    [_h1 select 0, "==", _p1, "the server has p1 as the holder after both requests"] call skd_fnc_expect;
    [_r2 select 1, "==", 0, "p1 stays on in every frame after the other asks for its rope"] call skd_fnc_expect;
    [_h2 select 0, "==", _p1, "the server has p1 as the holder after the other's request"] call skd_fnc_expect;
}, [_a, _b, _who, _unit, _p1, _holders]] call skd_fnc_step;
