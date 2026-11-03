// A machine with a player that watches the climber: what it sees of the rope's holder.
acc_hc = [];
["agh_holderChanged", { acc_hc pushBack [_this select 0, _this select 1, diag_tickTime] }] call CBA_fnc_addEventHandler;
missionNamespace setVariable ["acc_ready_" + profileName, true, true];
private _done = [{ !isNil "acc_p1done" }, 1500] call acc_fnc_poll;
if (!_done) exitWith {};
acc_p1done params ["_n", "_anchor", "_unit"];
// A mission whose filter needed no rope put none up: nothing to watch.
if (isNull _anchor) exitWith { missionNamespace setVariable ["acc_watch_" + profileName, true, true] };
private _offs = { private _a = _this; acc_hc select { (_x select 0) isEqualTo _a && { isNull (_x select 1) } } };
private _ok = [{ count (_anchor call _offs) >= _n }, 15] call acc_fnc_poll;
private _ons = count (acc_hc select { (_x select 0) isEqualTo _anchor && { !isNull (_x select 1) } });
private _nOff = count (_anchor call _offs);
private _holder = _anchor getVariable ["agh_holder", "unset"];
private _onRope = _unit getVariable ["agh_onRope", "unset"];
private _pass = _nOff == _n && { _ons == _n } && { _holder isEqualTo objNull } && { _onRope isEqualTo objNull };
private _detail = format ["letGos=%1 heldEvents=%2 freedEvents=%3 holder=%4 onRope=%5", _n, _ons, _nOff, _holder, _onRope];
["US-009-1-freed", _pass, _detail] call acc_fnc_log;
missionNamespace setVariable ["acc_watch_" + profileName, true, true];
