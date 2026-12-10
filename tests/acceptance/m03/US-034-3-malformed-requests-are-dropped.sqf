// @check US-034-3 Rope requests with wrong or missing arguments, or naming no rope, are dropped without a script error, change nothing and show no hint
// @tags acceptance acceptance-m03 US-034 AUTH-03 AUTH-01 FB-03
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// US-034 criterion 3 and AUTH-03's checks of types, counts and that the named rope exists, as a
// modified client sends them from p1's machine with remoteExecCall [..., 2]. p1 holds the rope at
// its foot. p1's machine sends the malformed requests below to agh_fnc_srvGetOn,
// agh_fnc_srvRetrieve, agh_fnc_srvLeave, agh_fnc_srvHeight and agh_fnc_srvClimbOver. A script
// error on any machine fails the check (spec/07-tech-stack.md, 6.7). 3 s later the rope's state on
// the server is unchanged, p1 still holds it, and p1's machine raised no agh_refused: a request the
// request checks drop gets no hint (FB-03). That each is logged once on the server,
// AGH|refused|<function>|<sender>, is read from the run's server log for the coverage
// (tests/acceptance/docs/m03-suite.md, "Logs"); the check lists what it sent as evidence.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;
[] call (_m3 get "getOnFoot");

["malformed requests from p1's machine are dropped and change nothing", {
    params ["_anchor", "_m3"];
    private _before = [_anchor] call (_m3 get "srvState");
    ["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
    private _sent = ["p1", {
        params ["_a"];
        private _nan = sqrt -1;
        private _bad = [
            ["agh_fnc_srvGetOn", []],
            ["agh_fnc_srvGetOn", [player]],
            ["agh_fnc_srvGetOn", [player, "anchor"]],
            ["agh_fnc_srvGetOn", [player, objNull]],
            ["agh_fnc_srvGetOn", [player, player]],
            ["agh_fnc_srvGetOn", ["p1", _a]],
            ["agh_fnc_srvGetOn", [_a, _a]],
            ["agh_fnc_srvGetOn", [player, _a, 1]],
            ["agh_fnc_srvGetOn", "junk"],
            ["agh_fnc_srvRetrieve", [player]],
            ["agh_fnc_srvRetrieve", [player, 5]],
            ["agh_fnc_srvRetrieve", [player, objNull]],
            ["agh_fnc_srvRetrieve", [player, player]],
            ["agh_fnc_srvLeave", [player]],
            ["agh_fnc_srvLeave", [player, 3]],
            ["agh_fnc_srvLeave", [player, "fly"]],
            ["agh_fnc_srvLeave", [objNull, "letGo"]],
            ["agh_fnc_srvHeight", [player]],
            ["agh_fnc_srvHeight", [player, "high"]],
            ["agh_fnc_srvHeight", [player, _nan]],
            ["agh_fnc_srvHeight", [objNull, 5]],
            ["agh_fnc_srvClimbOver", []],
            ["agh_fnc_srvClimbOver", ["p1"]]
        ];
        { (_x select 1) remoteExecCall [_x select 0, 2] } forEach _bad;
        _bad apply { [_x select 0, str (_x select 1)] }
    }, [_anchor]] call skd_fnc_on;
    [3] call (_m3 get "pass");
    private _after = [_anchor] call (_m3 get "srvState");
    private _heard = ["p1", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on;
    private _p1 = ["p1", { [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }] call skd_fnc_on;
    ["the requests sent [function, arguments]; the server's rope before and after; agh_refused on p1; p1's climb state and agh_onRope", [_sent, _before, _after, _heard, _p1]] call skd_fnc_evidence;
    [_after, "==", _before, "the rope's state on the server is unchanged"] call skd_fnc_expect;
    [_p1 select 0, "in", ["HOLDING", "AT_END"], "p1 still holds the rope"] call skd_fnc_expect;
    [_p1 select 1, "==", true, "p1 still has agh_onRope"] call skd_fnc_expect;
    [_heard, "==", [], "no hint: p1's machine raises no agh_refused for a dropped request"] call skd_fnc_expect;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "p1 lets go", 10, [_anchor]] call skd_fnc_waitUntil;
}, [_anchor, _m3]] call skd_fnc_step;
