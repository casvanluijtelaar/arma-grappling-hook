// @check GUN-01 Fired with either gun hook, the grapple gun plays a pistol's shot and never a throw, and the hook leaves in the frame of the trigger or the next
// @tags acceptance acceptance-m17 GUN-01 GUN-08 ITM-04 US-003
// @setups sp-cba
// @timeout 180
//
// GUN-01 ("a pistol's and never a throw's, and the hook leaves in the frame of the trigger or
// the next"), GUN-08's "never a throw", and US-003 criterion 1 ("it leaves at once with the
// pistol's shot and no throw"). p1 stands on open ground at [100, 90], facing south, with the gun
// in hand. For the short gun hook and then the long one: p1 loads it with the game's reload and
// pulls the trigger (the engine's forceWeaponFire, tests/acceptance/docs/m17-suite.md); each pull
// keeps its frame number (diag_frameNo) as the frame of the trigger, and a pull the game passes
// over is pulled again after 1.5 s, at most five times.
// - The hook leaves (p1's Fired event of agh_ammo_hook, from agh_gun with the gun hook loaded) in
//   the frame of the pull it follows or the next: at most one frame after it.
// - In no frame from the pull to 1.5 s after does p1's gesture (gestureState) or animation state
//   name a throw ("throw" in it): the game's hand grenade throw over the pistol is
//   gesturethrowgrenadepistol (spec/07-tech-stack.md, C9).
// Whether the shot looks and sounds like a pistol's is the user's in G7.

private _m17 = call skd_lib_acceptance_m17;
[["agh_gunhook_short", "agh_gunhook_long"]] call (_m17 get "begin");
[{
    if (!isNil "acc_m17_g01Eh") then { removeMissionEventHandler ["EachFrame", acc_m17_g01Eh]; acc_m17_g01Eh = nil };
    if (!isNil "acc_m17_g01Fired") then { player removeEventHandler ["Fired", acc_m17_g01Fired]; acc_m17_g01Fired = nil };
}, [], "p1"] call skd_fnc_cleanup;
private _here = [100, 90, getTerrainHeightASL [100, 90]];

private _shoot = {
    params ["_mag", "_here"];
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { params ["_mag"]; acc_m17_kept = (magazines player) select { _x in ["agh_gunhook_short", "agh_gunhook_long"] && { _x isNotEqualTo _mag } }; { player removeMagazine _x } forEach acc_m17_kept; true }, [_mag]] call skd_fnc_on;
    [_here, 180] call (_m17 get "standAt");
    private _in = call (_m17 get "load");
    [_in, "==", [_mag], format ["the gun holds %1", _mag]] call skd_fnc_expect;
    ["p1", { { player addMagazine _x } forEach acc_m17_kept; true }] call skd_fnc_on;
    // The log: each frame [frame, tick, gesture, animation state]; the Fired event's frame.
    ["p1", {
        acc_m17_g01 = createHashMap;
        acc_m17_g01 set ["rows", []];
        acc_m17_g01 set ["pulls", []];
        if (!isNil "acc_m17_g01Eh") then { removeMissionEventHandler ["EachFrame", acc_m17_g01Eh] };
        acc_m17_g01Eh = addMissionEventHandler ["EachFrame", {
            private _rows = acc_m17_g01 get "rows";
            _rows pushBack [diag_frameNo, diag_tickTime, gestureState player, animationState player];
            if (count _rows > 3000) then { removeMissionEventHandler ["EachFrame", _thisEventHandler]; acc_m17_g01Eh = nil };
        }];
        if (!isNil "acc_m17_g01Fired") then { player removeEventHandler ["Fired", acc_m17_g01Fired] };
        acc_m17_g01Fired = player addEventHandler ["Fired", {
            params ["", "_weapon", "", "", "_ammo", "_mag"];
            if !(_ammo isEqualTo "agh_ammo_hook") exitWith {};
            player removeEventHandler ["Fired", _thisEventHandler];
            acc_m17_g01Fired = nil;
            acc_m17_g01 set ["fired", [diag_frameNo, diag_tickTime, _weapon, _mag]];
        }];
        true
    }] call skd_fnc_on;
    private _fired = false;
    for "_n" from 1 to 5 do {
        if (!_fired) then {
            ["p1", { (acc_m17_g01 get "pulls") pushBack [diag_frameNo, diag_tickTime]; player forceWeaponFire ["agh_gun", "agh_single"]; true }] call skd_fnc_on;
            _fired = ["p1", { !isNil { acc_m17_g01 get "fired" } }, "the gun fires", 1.5] call skd_fnc_tryWaitUntil;
        };
    };
    [_fired, "==", true, format ["p1 fires the gun with %1", _mag]] call skd_fnc_expect;
    private _t = ["p1", { private _p = acc_m17_g01 get "pulls"; (_p select (count _p - 1)) select 1 }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 1.5 }, "1.5 s pass after the pull", 5, [_t]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        if (!isNil "acc_m17_g01Eh") then { removeMissionEventHandler ["EachFrame", acc_m17_g01Eh]; acc_m17_g01Eh = nil };
        private _fire = acc_m17_g01 get "fired";
        private _pulls = acc_m17_g01 get "pulls";
        // The pull the shot follows: the last one at or before its frame.
        private _pull = [];
        { if ((_x select 0) <= (_fire select 0)) then { _pull = _x } } forEach _pulls;
        private _rows = (acc_m17_g01 get "rows") select { (_x select 1) >= (_pull select 1) && { (_x select 1) <= (_pull select 1) + 1.5 } };
        private _throws = _rows select { ("throw" in toLower (_x select 2)) || { "throw" in toLower (_x select 3) } };
        private _seen = _rows apply { toLower (_x select 2) };
        [_pull, _fire, _pulls, count _rows, _throws select [0, 5], _seen arrayIntersect _seen, (_rows apply { toLower (_x select 3) }) arrayIntersect (_rows apply { toLower (_x select 3) })]
    }] call skd_fnc_on;
    [format ["%1: [the pull it follows [frame, tick], the shot [frame, tick, weapon, magazine], every pull, frames read, frames with a throw (first 5), gestures seen, animation states seen]", _mag], _r] call skd_fnc_evidence;
    _r params ["_pull", "_fire", "", "_frames", "_throws"];
    [(_fire select [2, 2]), "==", ["agh_gun", _mag], format ["the hook leaves the gun, the %1 it held", _mag]] call skd_fnc_expect;
    [(_fire select 0) - (_pull select 0), "<=", 1, format ["the %1 leaves in the frame of the trigger or the next (frames after the pull)", _mag]] call skd_fnc_expect;
    [_frames, ">", 10, format ["the frames from the pull to 1.5 s after are read (%1)", _mag]] call skd_fnc_expect;
    [_throws, "==", [], format ["no frame from the pull to 1.5 s after plays a throw (%1)", _mag]] call skd_fnc_expect;
};

["the short gun hook", _shoot, ["agh_gunhook_short", _here]] call skd_fnc_step;
["the long gun hook", _shoot, ["agh_gunhook_long", _here]] call skd_fnc_step;
