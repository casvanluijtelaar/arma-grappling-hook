// @check US-036-1 Two get-on requests for a free rope sent in one frame give it to exactly one; the other is refused with taken and never moved onto the rope
// @tags acceptance acceptance-m03 US-036 ROPE-04 AUTH-04 AUTH-06 AUTH-09 MP-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-036 criteria 1 and 2 where one machine sends both requests in one frame, so they reach the
// server together: p1 and a soldier local to p1's machine stand at the free rope's foot, both in
// reach, 1.4 m either side of the rope's line so the one who hangs on it does not shove the
// other, and p1's machine calls agh_fnc_getOn for each in the same frame, as two players' choices
// would. Twice, p1's request first and then the soldier's first. Each time: the server has
// exactly one of them as the holder and p1's machine hears agh_holderChanged once (6.6 raises it
// on every machine with a player, which a dedicated server is not); the other gets
// agh_refused [unit, "taken"] on p1's machine, the hint "Someone is on this rope."; and every
// frame from the requests until 3 s later the other is attached to nothing, has agh_onRope null on
// the server and on p1's machine and climb state OFF, and stays within 0.3 m of where it stood.
// The two players on two machines are US-036-2, waiting on DEF-07.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
([] call (_m3 get "other")) params ["_who", "_ai"];
private _p1 = ["p1"] call skd_fnc_player;
["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
[{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], "p1"] call skd_fnc_cleanup;
["p1", "agh_holderChanged"] call skd_fnc_record;

{
    private _first = _x;
    [format ["two requests in one frame, %1's first", _first], {
        params ["_first", "_anchor", "_ai", "_p1", "_m3"];
        ["p1", { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, "p1 stands still", 15] call skd_fnc_waitUntil;
        private _b = [101.4, 123.6];
        private _f = [98.6, 123.6];
        ["p1", [_b select 0, _b select 1, getTerrainHeightASL _b], 0] call skd_fnc_place;
        ["p1", { params ["_u", "_f"]; _u setVelocity [0, 0, 0]; _u setPosASL [_f select 0, _f select 1, getTerrainHeightASL _f]; true }, [_ai, _f]] call skd_fnc_on;
        ["p1", { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, "p1 is in reach of the rope", 10] call skd_fnc_waitUntil;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_anchor]] call skd_fnc_waitUntil;
        private _seen0 = count (["p1", "agh_holderChanged"] call skd_fnc_events);
        // The server tracks both units' agh_onRope each frame too, as it writes it.
        ["server", { [[_this select 0, _this select 1]] call ((call skd_lib_acceptance_m03) get "track") }, [_p1, _ai]] call skd_fnc_on;
        private _frame = ["p1", {
            params ["_anchor", "_ai", "_first"];
            call ((call skd_lib_acceptance_m02) get "listen");
            [[player, _ai]] call ((call skd_lib_acceptance_m03) get "track");
            private _order = [[player, _ai], [_ai, player]] select (_first isEqualTo "soldier");
            { [_x, _anchor] call agh_fnc_getOn } forEach _order;
            diag_frameNo
        }, [_anchor, _ai, _first]] call skd_fnc_on;
        ["server", { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has a holder", 10, [_anchor]] call skd_fnc_waitUntil;
        ["p1", { count acc_m02_refused > 0 }, "p1's machine raises agh_refused", 10] call skd_fnc_tryWaitUntil;
        [3] call (_m3 get "pass");
        private _holder = ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on;
        private _heard = ["p1", { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on;
        private _onP1 = ["p1", { call ((call skd_lib_acceptance_m03) get "trackStop") }] call skd_fnc_on;
        private _onSrv = ["server", { call ((call skd_lib_acceptance_m03) get "trackStop") }] call skd_fnc_on;
        private _changes = ((["p1", "agh_holderChanged"] call skd_fnc_events) select [_seen0, 100]) apply { (_x get "args") select 1 };
        private _won = [_p1, _ai] find _holder;
        private _lost = 1 - _won;
        [format ["%1 first: sent in p1's frame; the holder; agh_refused on p1; agh_holderChanged's units on the server; per unit [frames, ever attached, ever agh_onRope, climb states, farthest moved] on p1 and on the server", _first], [_frame, _holder, _heard, _changes, _onP1, _onSrv]] call skd_fnc_evidence;
        [_won >= 0, "==", true, "the server has exactly one of the two as the holder"] call skd_fnc_expect;
        if (_won < 0) exitWith {};
        private _loser = [_p1, _ai] select _lost;
        [_changes, "==", [_holder], "agh_holderChanged is raised once, for the one who got on"] call skd_fnc_expect;
        [_heard, "==", [[_loser, "taken"]], "the other is refused with taken: the hint Someone is on this rope."] call skd_fnc_expect;
        ((_onP1 select _lost) select [1, 3]) params ["_att", "_on", "_states"];
        [[_att, _on, _states], "==", [false, false, ["OFF"]], "on p1's machine the refused one is never attached, never has agh_onRope and stays OFF"] call skd_fnc_expect;
        [(_onP1 select _lost) select 4, "<", 0.3, "the refused one is never moved from where it stood"] call skd_fnc_expect;
        [(_onSrv select _lost) select 2, "==", false, "the server never has agh_onRope on the refused one"] call skd_fnc_expect;
        // The one who got on lets go, so the next round starts at a free rope.
        ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_holder]] call skd_fnc_on;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the holder lets go", 10, [_anchor]] call skd_fnc_waitUntil;
    }, [_first, _anchor, _ai, _p1, _m3]] call skd_fnc_step;
} forEach ["p1", "soldier"];
