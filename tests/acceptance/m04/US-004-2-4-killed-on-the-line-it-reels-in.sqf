// @check US-004-2-4 Killed on the line, the rider falls off, the line reels in over its length out and nothing of it stays
// @tags acceptance acceptance-m04 US-004 GUN-03 CLB-05
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-004 criterion 2, dying. p1 rides the line up 2.5 s and dies (setDamage 1 on its machine,
// as M00's CTL-02-3 does). The server frees the line; within 0.5 s the gun on the body is REELING,
// and it is LOADED after the line out, from the line anchor to the hands the server had just
// before, over the reel-in speed, within 0.5 s, timed on the server's clock (docs/grapple-gun.md:
// when the hook is back the line goes and the gun is LOADED). Nothing of the line stays, on the server or p1. Singleplayer is
// not named: it has no respawn, and a player who dies there ends the mission; the promise is the
// same machine by machine (spec/07-tech-stack.md, 6.7). p1 respawns in a new unit, off any line.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;
private _first = ["p1", { netId player }] call skd_fnc_on;

["p1 dies on the line and the line reels in", {
    params ["_line", "_unit", "_first"];
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_climbUp", 2.5] call (_m4 get "ride");
    private _out = ["server", { (getPosASL (_this select 0)) distance ([_this select 0] call agh_fnc_ropeHands) }, [_line]] call skd_fnc_on;
    private _speed = ["server", { agh_reelSpeed }] call skd_fnc_on;
    ["server", {
        params ["_a", "_u"];
        acc_m04_freed = -1; acc_m04_gone = -1; acc_m04_states = [];
        acc_m04_deathEh = addMissionEventHandler ["EachFrame", {
            _thisArgs params ["_a", "_u"];
            private _s = _u getVariable ["agh_gunState", ""];
            if (acc_m04_states isEqualTo [] || { (acc_m04_states select (count acc_m04_states - 1)) select 1 != _s }) then { acc_m04_states pushBack [diag_tickTime, _s] };
            if (acc_m04_freed < 0 && { isNull _a || { isNull (_a getVariable ["agh_holder", objNull]) } }) then { acc_m04_freed = diag_tickTime };
            if (acc_m04_gone < 0 && { isNull _a }) then { acc_m04_gone = diag_tickTime; removeMissionEventHandler ["EachFrame", _thisEventHandler] };
        }, [_a, _u]];
        true
    }, [_line, _unit]] call skd_fnc_on;
    [{ if (!isNil "acc_m04_deathEh") then { removeMissionEventHandler ["EachFrame", acc_m04_deathEh]; acc_m04_deathEh = nil } }, [], "server"] call skd_fnc_cleanup;
    ["p1", { player setDamage 1; true }] call skd_fnc_on;
    ["server", { acc_m04_gone >= 0 }, "the line goes", (_out / _speed) + 10] call skd_fnc_waitUntil;
    private _t = ["server", { [acc_m04_freed, acc_m04_gone, acc_m04_states] }] call skd_fnc_on;
    private _expect = _out / _speed;
    ["on the server's clock [line free, line gone, the body's gun states]; the line out m; expected s", [_t, _out, _expect]] call skd_fnc_evidence;
    private _states = _t select 2;
    private _r = _states findIf { (_x select 1) isEqualTo "REELING" };
    private _l = _states findIf { (_x select 1) isEqualTo "LOADED" };
    [_r >= 0 && { _l > _r }, "==", true, "the gun on the body reels its line in: REELING, then LOADED"] call skd_fnc_expect;
    [abs ((((_states select _l) select 0) - ((_states select _r) select 0)) - _expect), "<=", 0.5, format ["the reel lasts the line out over the reel-in speed, %1 s, within 0.5 s", _expect]] call skd_fnc_expect;
    [((_states select _r) select 0) - (_t select 0), "<=", 0.5, "the reel starts within 0.5 s of the server freeing the line"] call skd_fnc_expect;
    [0, 0, "after the death:"] call (_m4 get "nothingLeft");
    ["p1", { alive player && { netId player != (_this select 0) } }, "p1 is alive again in a new unit", 30, [_first]] call skd_fnc_waitUntil;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["OFF", true], "the respawned p1 is on no line", 5] call skd_fnc_expectOn;
    ["server", { private _b = objectFromNetId (_this select 0); if (!isNull _b) then { deleteVehicle _b }; true }, [_first]] call skd_fnc_on;
}, [_line, _unit, _first]] call skd_fnc_step;
