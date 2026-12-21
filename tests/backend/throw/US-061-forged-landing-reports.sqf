// @check US-061 A landing report counts only for a throw the server saw, once: forged, repeated and wrong-item reports leave neither a rope nor a missed hook
// @tags backend backend-m01 backend-throw US-061 AUTH-03 PR-01 PR-04
// @setups sp-cba dedicated-hc-cba
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-061 and AUTH-03 (docs/thrown-hook.md, "The server's decision"), as M01's test mission m01-forged-landing
// sent them. The malicious client is p1's own machine, which calls agh_fnc_srvLanding with remoteExecCall as
// a modified client would. Two containers stand stacked north of p1, their top an edge. After each case the
// server's time runs 4 s on, past the 2 s a report waits for its throw, and the check counts what the server
// made of it: agh_decided, missed hooks and ropes.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call (bk_rope get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _s = call (bk_throw get "stack");
private _ground = _s get "ground";
private _topZ = _s get "topZ";
private _southY = _s get "southY";
// p1 faces south-west, away from the stack, so a throw as thrown lands on open ground.
[[1000, 1030, _ground], 225] call (bk_throw get "stand");
private _hand = [1000, 1030, _ground + 1.5];

// [code on p1, args] call _onP1: sends the report or throws on p1, in the body of outcome.
private _send = {
    ["p1", { (_this select 0) remoteExecCall ["agh_fnc_srvLanding", 2]; true }, [_this]] call skd_fnc_on
};
private _throw = {
    params ["_mag", ["_forgery", []]];
    private _t = createHashMapFromArray (["p1", { _this call (call skd_lib_backend_throw get "throw") }, [_p1, _mag, [], 45, _forgery], 30] call skd_fnc_on);
    [_t get "thrown", "==", true, "p1 throws"] call skd_fnc_expect;
    _t
};
// [name, outcome, decisions, holders' items, anchors]: what the server must have made of it.
private _judge = {
    params ["_name", "_o", "_wantDec", "_wantItems", "_wantAnchors"];
    _o params ["", "_dec", "_anchors", "_holders"];
    [_dec, "==", _wantDec, format ["%1: the server's decisions", _name]] call skd_fnc_expect;
    [_holders apply { magazineCargo _x }, "==", _wantItems, format ["%1: the missed hooks and their items", _name]] call skd_fnc_expect;
    [count _anchors, "==", _wantAnchors, format ["%1: the ropes put up", _name]] call skd_fnc_expect;
};

["reports for a throw that never was, a miss on open ground and a catch on the stack's top, leave nothing (US-061 criterion 4)", {
    private _o = [_send, [_p1, "agh_hook_short", _hand, [1000, 1022, _ground], [0, 0, 1], objNull, [0, 0, -5]]] call (bk_throw get "outcome");
    ["no throw, a miss", _o, [], [], 0] call _judge;
    _o = [_send, [_p1, "agh_hook_short", _hand, [998, _southY + 0.15, _topZ], [0, 0, 1], objNull, [0, 4, -4]]] call (bk_throw get "outcome");
    ["no throw, a catch", _o, [], [], 0] call _judge;
}] call skd_fnc_step;

private _report = ["a real throw onto open ground is decided once, and its own report sent again twice leaves nothing", {
    private _o = [_throw, ["agh_hook_short"]] call (bk_throw get "outcome");
    private _report = (_o select 0) get "report";
    [count _report, "==", 7, "the hook's own report is read"] call skd_fnc_expect;
    // The throw goes where p1 aims, which a check before this one can leave raised: on open ground it is noEdge
    // within the short rope's 15 m of the throw's origin and outOfReach beyond, in PR-04's order.
    private _d = (_report select 3) distance (_report select 2);
    private _why = ["noEdge", "outOfReach"] select (_d > agh_ropeLengthShort);
    ["a real throw: the touch's distance from its origin, and the reason it gives", [_d, _why]] call skd_fnc_evidence;
    ["a real throw", _o, [[_p1, "agh_hook_short", "miss", _why]], [["agh_hook_short"]], 0] call _judge;
    _o = [{ _this call _send; _this call _send }, _report] call (bk_throw get "outcome");
    ["the report repeated", _o, [], [], 0] call _judge;
    _report
}] call skd_fnc_step;

["a forged report for a real throw, beyond the rope's reach, answers it as a miss with outOfReach (US-061 criterion 1)", {
    private _o = [_throw, ["agh_hook_short", ["agh_hook_short", _hand vectorAdd [0, -25, -1.5]]]] call (bk_throw get "outcome");
    ["beyond reach", _o, [[_p1, "agh_hook_short", "miss", "outOfReach"]], [["agh_hook_short"]], 0] call _judge;
}] call skd_fnc_step;

["a forged report for a real throw with its origin 6 m off answers it as a miss with outOfReach (US-061 criterion 2)", {
    private _o = [_throw, ["agh_hook_short", ["agh_hook_short", [998, _southY + 0.15, _topZ], [6, 0, 0]]]] call (bk_throw get "outcome");
    ["origin 6 m off", _o, [[_p1, "agh_hook_short", "miss", "outOfReach"]], [["agh_hook_short"]], 0] call _judge;
}] call skd_fnc_step;

["a forged report for a real throw on a face with no edge answers it as a miss with noEdge (US-061 criterion 3)", {
    private _o = [_throw, ["agh_hook_short", ["agh_hook_short", [999, _southY, _ground + 2]]]] call (bk_throw get "outcome");
    ["no edge", _o, [[_p1, "agh_hook_short", "miss", "noEdge"]], [["agh_hook_short"]], 0] call _judge;
}] call skd_fnc_step;

["a forged report naming the long hook for a throw of the short one counts for nothing; the short hook's own report is decided", {
    private _o = [_throw, ["agh_hook_short", ["agh_hook_long", _hand vectorAdd [0, -8, -1.5]]]] call (bk_throw get "outcome");
    // The short hook's own report is decided as the real throw's above: noEdge within the short rope of its origin,
    // outOfReach beyond, as far as the launch speed carries it (THR-01).
    private _own = ((_o select 0) get "report") param [3, []];
    private _d = if (_own isEqualTo []) then { 0 } else { _own distance (((_o select 0) get "report") select 2) };
    private _why = ["noEdge", "outOfReach"] select (_d > agh_ropeLengthShort);
    ["wrong item: the short hook's touch from its origin, and the reason it gives", [_d, _why]] call skd_fnc_evidence;
    ["wrong item", _o, [[_p1, "agh_hook_short", "miss", _why]], [["agh_hook_short"]], 0] call _judge;
}] call skd_fnc_step;
