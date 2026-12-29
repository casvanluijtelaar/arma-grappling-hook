// @check US-036 Two players who ask for a free rope at the same server time: exactly one gets on, the other is refused with taken and never moved onto the rope
// @tags acceptance acceptance-m03 US-036 ROPE-04 AUTH-04 AUTH-06 AUTH-09 MP-04
// @setups dedicated-two-cba
// @timeout 180
//
// US-036 criteria 1 and 2 with two players on two machines. p1 and p2 stand at the free rope's foot, both in reach. Each machine arms an
// EachFrame handler that chooses get on (agh_fnc_getOn, as the action does) in the first frame
// its serverTime reaches the same moment, 2 s ahead, so both requests leave within a frame of
// each other. Three rounds. Each round: exactly one is the server's holder and p1's machine hears
// agh_holderChanged once (6.6 raises it on every machine with a player); the other's machine raises agh_refused [unit, "taken"], the hint
// "Someone is on this rope."; and on the other's own machine, every frame from the arming until
// 3 s after, the other is attached to nothing, has agh_onRope null and climb state OFF, and stays
// within 0.3 m of where it stood. The two stand either side of the rope: the one who gets on would shove with
// their body whoever stood under it. The winner lets go before the next round.

private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
private _units = [["p1"] call skd_fnc_player, ["p2"] call skd_fnc_player];
private _who = ["p1", "p2"];
{ [_x, { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on; [{ call ((call skd_lib_acceptance_m02) get "unlisten") }, [], _x] call skd_fnc_cleanup } forEach _who;
["p1", "agh_holderChanged"] call skd_fnc_record;

for "_round" from 1 to 3 do {
    [format ["round %1: p1 and p2 ask at the same server time", _round], {
        params ["_anchor", "_units", "_who", "_m3"];
        private _spots = [[101.2, 123.4], [98.8, 123.4]];
        {
            [_x, { call ((call skd_lib_acceptance_m00) get "heal") }] call skd_fnc_on;
            [_x, { call ((call skd_lib_acceptance_m00) get "standing") && { vectorMagnitude velocity player < 0.05 } }, format ["%1 stands still", _x], 15] call skd_fnc_waitUntil;
            private _s = _spots select _forEachIndex;
            [_x, [_s select 0, _s select 1, getTerrainHeightASL _s], 0] call skd_fnc_place;
            [_x, { ["Get on rope"] call ((call skd_lib_acceptance_m00) get "offered") }, format ["%1 is in reach of the rope", _x], 10] call skd_fnc_waitUntil;
        } forEach _who;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_anchor]] call skd_fnc_waitUntil;
        private _seen0 = count (["p1", "agh_holderChanged"] call skd_fnc_events);
        private _at = (["server", { serverTime }] call skd_fnc_on) + 2;
        {
            [_x, {
                params ["_anchor", "_at"];
                call ((call skd_lib_acceptance_m02) get "listen");
                [[player]] call ((call skd_lib_acceptance_m03) get "track");
                acc_m03_askAt = -1;
                acc_m03_askEh = addMissionEventHandler ["EachFrame", {
                    _thisArgs params ["_anchor", "_at"];
                    if (serverTime >= _at) then {
                        [player, _anchor] call agh_fnc_getOn;
                        acc_m03_askAt = [serverTime, diag_frameNo];
                        removeMissionEventHandler ["EachFrame", _thisEventHandler];
                    };
                }, [_anchor, _at]];
                true
            }, [_anchor, _at]] call skd_fnc_on;
        } forEach _who;
        { [_x, { acc_m03_askAt isNotEqualTo -1 }, format ["%1 has asked", _x], 15] call skd_fnc_waitUntil } forEach _who;
        ["server", { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has a holder", 10, [_anchor]] call skd_fnc_waitUntil;
        [4] call (_m3 get "pass");
        private _asked = _who apply { [_x, { acc_m03_askAt }] call skd_fnc_on };
        private _holder = ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, [_anchor]] call skd_fnc_on;
        private _heard = _who apply { [_x, { acc_m02_refused apply { _x select 1 } }] call skd_fnc_on };
        private _tracks = _who apply { ([_x, { call ((call skd_lib_acceptance_m03) get "trackStop") }] call skd_fnc_on) select 0 };
        private _changes = ((["p1", "agh_holderChanged"] call skd_fnc_events) select [_seen0, 100]) apply { (_x get "args") select 1 };
        ["[serverTime, frame] each asked at; the holder; agh_refused on p1 and p2; agh_holderChanged's units; each own track [frames, ever attached, ever agh_onRope, climb states, farthest moved]", [_asked, _holder, _heard, _changes, _tracks]] call skd_fnc_evidence;
        private _won = _units find _holder;
        [_won >= 0, "==", true, "the server has exactly one of the two as the holder"] call skd_fnc_expect;
        if (_won < 0) exitWith {};
        private _lost = 1 - _won;
        [_changes, "==", [_holder], "agh_holderChanged is raised once, for the one who got on"] call skd_fnc_expect;
        [_heard select _lost, "==", [[_units select _lost, "taken"]], format ["%1 is refused with taken: the hint Someone is on this rope.", _who select _lost]] call skd_fnc_expect;
        ((_tracks select _lost) select [1, 3]) params ["_att", "_on", "_states"];
        [[_att, _on, _states], "==", [false, false, ["OFF"]], format ["%1 is never attached, never has agh_onRope and stays OFF", _who select _lost]] call skd_fnc_expect;
        [(_tracks select _lost) select 4, "<", 0.3, format ["%1 is never moved from where it stood", _who select _lost]] call skd_fnc_expect;
        [_who select _won, { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the holder lets go", 10, [_anchor]] call skd_fnc_waitUntil;
    }, [_anchor, _units, _who, _m3]] call skd_fnc_step;
};
