// @check AUTH-02 Requests from a headless client are dropped, even for a unit local to it that the rules would grant, and the headless client neither draws a rope nor carries an action
// @tags acceptance acceptance-m03 AUTH-02 AUTH-01 AUTH-09 PLAT-01 US-034
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// AUTH-02: "A request from a headless client ... is refused", and PLAT-01, the headless client runs
// no player code. hc1 makes a soldier local to itself and sends the server requests for it that
// the rules would grant to a player's unit: agh_fnc_srvGetOn at the free rope's foot, in reach;
// agh_fnc_srvRetrieve of the free rope in reach; agh_fnc_srvPlace with the short placed hook it
// carries, standing on the top facing out over the drop. 3 s later the rope is up and free with
// its state unchanged, no second rope is up, the soldier is on no rope and still carries its
// hook. Then p1 holds the rope and hc1 sends agh_fnc_srvLeave [p1, "letGo"] and
// agh_fnc_srvRetrieve [p1, anchor]: p1 stays on, the rope stays. Throughout, hc1 has no
// agh_ropeDrawn for the rope and no action of the mod (docs/placed-rope.md: a headless client
// draws nothing). That each request is logged once is read from the server's log (coverage).

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _p1 = ["p1"] call skd_fnc_player;

["hc1's requests for its own soldier are dropped", {
    params ["_anchor", "_top", "_m3"];
    private _s = ["hc1", {
        params ["_top"];
        private _g = createGroup [west, true];
        private _s = _g createUnit ["B_Soldier_F", [100.6, 123.6, 0], [], 0, "CAN_COLLIDE"];
        _s disableAI "MOVE";
        _s disableAI "PATH";
        _s setPosASL [100.6, 123.6, getTerrainHeightASL [100.6, 123.6]];
        { _s removeMagazines _x } forEach ["30Rnd_65x39_caseless_mag", "HandGrenade", "SmokeShell", "SmokeShellGreen"];
        _s addItem "agh_placed_short";
        acc_m03_hcUnit = _s;
        // A unit made a moment ago may not have reached the server yet, where it would arrive as
        // a null object for good; its net id resolves once it has.
        netId _s
    }, [_top]] call skd_fnc_on;
    ["hc1", { "agh_placed_short" in items acc_m03_hcUnit }, "==", true, "hc1's soldier carries the short placed hook", 5] call skd_fnc_expectOn;
    [{ if (!isNil "acc_m03_hcUnit") then { deleteVehicle acc_m03_hcUnit } }, [], "hc1"] call skd_fnc_cleanup;
    ["server", { !isNull objectFromNetId (_this select 0) }, "the server has hc1's soldier", 10, [_s]] call skd_fnc_waitUntil;
    private _n = ["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on;
    private _before = [_anchor] call (_m3 get "srvState");
    ["hc1", { params ["_a"]; [acc_m03_hcUnit, _a] remoteExecCall ["agh_fnc_srvGetOn", 2]; [acc_m03_hcUnit, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2]; true }, [_anchor]] call skd_fnc_on;
    [3] call (_m3 get "pass");
    private _mid = [_anchor] call (_m3 get "srvState");
    ["hc1", {
        params ["_top"];
        acc_m03_hcUnit setDir 180;
        acc_m03_hcUnit setPosASL [101.5, 125.6, _top];
        [acc_m03_hcUnit, "agh_placed_short"] remoteExecCall ["agh_fnc_srvPlace", 2];
        true
    }, [_top]] call skd_fnc_on;
    [3] call (_m3 get "pass");
    private _after = [_anchor] call (_m3 get "srvState");
    private _ropes = ["server", { count (allMissionObjects "agh_anchor") }] call skd_fnc_on;
    private _sNow = ["hc1", { [acc_m03_hcUnit getVariable ["agh_onRope", objNull], "agh_placed_short" in items acc_m03_hcUnit] }] call skd_fnc_on;
    ["the rope before, after get on and retrieve, after place; ropes before and after; the soldier [agh_onRope, carries its hook]", [_before, _mid, _after, _n, _ropes, _sNow]] call skd_fnc_evidence;
    [_mid, "==", _before, "hc1's get on and retrieve change nothing: the rope is up and free"] call skd_fnc_expect;
    [_after, "==", _before, "hc1's place changes nothing on the rope"] call skd_fnc_expect;
    [_ropes, "==", _n, "hc1's place puts no rope up"] call skd_fnc_expect;
    [[isNull (_sNow select 0), _sNow select 1], "==", [true, true], "hc1's soldier is on no rope and keeps its hook"] call skd_fnc_expect;
}, [_anchor, _top, _m3]] call skd_fnc_step;

["hc1's requests for p1's unit on the rope are dropped", {
    params ["_anchor", "_p1", "_m3"];
    [] call (_m3 get "getOnFoot");
    private _before = [_anchor] call (_m3 get "srvState");
    ["hc1", { params ["_a", "_u"]; [_u, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2]; [_u, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2]; true }, [_anchor, _p1]] call skd_fnc_on;
    [3] call (_m3 get "pass");
    private _after = [_anchor] call (_m3 get "srvState");
    ["the server's rope before and after", [_before, _after]] call skd_fnc_evidence;
    [_after, "==", _before, "the rope stays with p1 on it"] call skd_fnc_expect;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "in", ["HOLDING", "AT_END"], "p1 still holds the rope", 2] call skd_fnc_expectOn;
}, [_anchor, _p1, _m3]] call skd_fnc_step;

["hc1 draws no rope and carries no action of the mod", {
    params ["_anchor"];
    private _hc = ["hc1", {
        params ["_a"];
        private _titles = ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"];
        private _have = if (isNull player) then { [] } else { (actionIDs player) apply { (player actionParams _x) select 0 } };
        [_a getVariable ["agh_ropeDrawn", []], _titles select { _x in _have }, hasInterface]
    }, [_anchor]] call skd_fnc_on;
    ["hc1: [agh_ropeDrawn, the mod's actions on its player entity, hasInterface]", _hc] call skd_fnc_evidence;
    [_hc select 0, "==", [], "hc1 draws no rope"] call skd_fnc_expect;
    [_hc select 1, "==", [], "hc1 carries no action of the mod"] call skd_fnc_expect;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "p1 lets go", 10, [_anchor]] call skd_fnc_waitUntil;
}, [_anchor]] call skd_fnc_step;
