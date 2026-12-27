// @check CLB-10 A climber a mission puts into a vehicle, or moves more than 5 m in one frame, is off the rope, stays where they were put, and leaves the rope free and every other rope as it was; a move of less is taken back; a holder who dies leaves the rope free
// @tags acceptance acceptance-m06 CLB-10 MP-02 US-073 M06-007
// @setups sp-cba dedicated-hc-cba
// @timeout 240
//
// CLB-10 ("being taken off it by the mission, an admin or another mod, which puts them into a
// vehicle or moves them more than 5 m away in one frame: they stay where they were put, and nothing
// pulls them back to the rope"), MP-02 ("Every way a player comes off a rope frees it on the
// server"), PR-09 step 5, US-073 criterion 1 for the other rope, and docs/multiplayer.md, "Every way
// off a rope": "A move of 5 m or less in one frame is taken back by the hold". Two long ropes hang on
// M00's face, at x 99 and 101. The other (acceptance_m03, a soldier local to p1's machine) is the
// server's holder of the east one from p1's first hold on. p1 hangs on the west one, 3 m up, and in turn:
// 1. is put into a quad bike that stands 3 m from the rope's foot, nearer than 5 m, so the vehicle
//    alone takes it off: off the rope at once, in the vehicle in every frame of the 3 s after;
// 2. on the rope again, is moved 15 m out onto the ground in one frame: off the rope at once, within
//    0.3 m of where it was put in every frame of the 3 s after;
// 3. on the rope again, is moved 12 m up in one frame, onto the top: the same;
// 4. on the rope again, is moved 3 m along the face in one frame: it stays on the rope and hangs
//    where it hung within 2 s, still the holder.
// After 1 to 3 the server has the west rope free within 1 s, up and as long as before, and the east
// rope and its holder as they were. 5. The other dies: the server has the east rope free within 1 s.
// The other ways off have checks of their own: let go (m00/PR-07 and its neighbours), climb over
// (m02/US-007-2), step off (m02/US-071), solid ground (m17/US-080), unconsciousness (m02/CLB-05),
// respawn (m00/CTL-02-3) and leaving the game (m03/PLAT-09, m04/US-029-1).

private _m6 = call skd_lib_acceptance_m06;
private _m3 = call skd_lib_acceptance_m03;
call (_m6 get "cleanup");
[{
    if (!isNil "acc_m06_putEh") then { removeMissionEventHandler ["EachFrame", acc_m06_putEh]; acc_m06_putEh = nil };
    if (vehicle player isNotEqualTo player) then { moveOut player };
}, [], "p1"] call skd_fnc_cleanup;
private _top = call ((call skd_lib_acceptance_m00) get "scene");
([_top, [99, 101]] call (_m6 get "ropes")) params ["_a", "_b"];
if (((getPosASL _a) select 0) > ((getPosASL _b) select 0)) then { private _c = _a; _a = _b; _b = _c };
([] call (_m3 get "other")) params ["_who", "_unit"];
private _p1 = ["p1"] call skd_fnc_player;
private _g = getTerrainHeightASL [99, 118];
private _quad = ["B_Quadbike_01_F", [99, 121, _g]] call ((call skd_lib_acceptance_m02) get "make");

// (body) p1 on the west rope, 3 m up and at rest.
private _hang = {
    params ["_a", "_g"];
    [_a, 99] call ((call skd_lib_acceptance_m06) get "getOn");
    [_g + 3] call ((call skd_lib_acceptance_m02) get "holdAt");
};
// (body) p1 is put elsewhere by _code (p1's machine, with _args) and watched for 3 s. _code returns
// where it was put, ASL. Holds what CLB-10 and MP-02 say.
private _put = {
    params ["_what", "_code", "_args", "_inVehicle", "_a", "_b"];
    private _before = [[_a] call ((call skd_lib_acceptance_m03) get "srvState"), [_b] call ((call skd_lib_acceptance_m03) get "srvState")];
    private _from = ["p1", { getPosASL player }] call skd_fnc_on;
    // Read in each frame after the one p1 is put in: [tick, off the rope, m from the place, in a vehicle].
    ["p1", {
        params ["_code", "_args"];
        acc_m06_put = [];
        acc_m06_putAt = _args call compile _code;
        acc_m06_putT = diag_tickTime;
        if (!isNil "acc_m06_putEh") then { removeMissionEventHandler ["EachFrame", acc_m06_putEh] };
        acc_m06_putEh = addMissionEventHandler ["EachFrame", {
            if (count acc_m06_put < 3000) then { acc_m06_put pushBack [diag_tickTime - acc_m06_putT, (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF", (getPosASL player) distance acc_m06_putAt, vehicle player isNotEqualTo player] };
        }];
        true
    }, [toString _code, _args]] call skd_fnc_on;
    private _free = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server has the rope free", 1, [_a]] call skd_fnc_tryWaitUntil;
    ["p1", { diag_tickTime > acc_m06_putT + 3 }, "3 s pass where p1 was put", 10] call skd_fnc_waitUntil;
    private _r = ["p1", {
        removeMissionEventHandler ["EachFrame", acc_m06_putEh]; acc_m06_putEh = nil;
        private _i = acc_m06_put findIf { _x select 1 };
        private _off = if (_i < 0) then { [] } else { acc_m06_put select [_i, count acc_m06_put] };
        [count acc_m06_put, if (_i < 0) then { -1 } else { (acc_m06_put select _i) select 0 }, { !(_x select 1) } count _off, selectMax (acc_m06_put apply { _x select 2 }), { !(_x select 3) } count acc_m06_put, acc_m06_putAt, getPosASL player]
    }] call skd_fnc_on;
    private _after = [[_a] call ((call skd_lib_acceptance_m03) get "srvState"), [_b] call ((call skd_lib_acceptance_m03) get "srvState")];
    [format ["%1: p1 from; [frames, off after s, frames on again, farthest from the place m, frames in no vehicle, the place, last]; free within 1 s; the ropes [west, east] before, after", _what], [_from, _r, _free, _before, _after]] call skd_fnc_evidence;
    [(_r select 1) >= 0 && { (_r select 1) <= 0.5 }, "==", true, format ["p1 is off the rope at once, %1", _what]] call skd_fnc_expect;
    [_r select 2, "==", 0, format ["p1 is on no rope again, %1", _what]] call skd_fnc_expect;
    if (_inVehicle) then {
        [_r select 4, "==", 0, "p1 stays in the vehicle in every frame"] call skd_fnc_expect;
    } else {
        [_r select 3, "<=", 0.3, format ["p1 stays where it was put, %1", _what]] call skd_fnc_expect;
    };
    [_free, "==", true, format ["the server has the rope free within 1 s, %1", _what]] call skd_fnc_expect;
    private _west = +(_before select 0);
    _west set [1, objNull];
    [_after select 0, "==", _west, format ["the rope is up as it was, and free, %1", _what]] call skd_fnc_expect;
    [_after select 1, "==", _before select 1, format ["the other rope and its holder are as they were, %1", _what]] call skd_fnc_expect;
};

["put into a vehicle", {
    params ["_a", "_b", "_g", "_quad", "_hang", "_put", "_who", "_unit"];
    [_a, _g] call _hang;
    // A player's machine holds one climber, its player (US-048-3): the other, local to p1's
    // machine, asks once p1 is on, so its hold is the server's alone.
    [_who, { params ["_u", "_b"]; _u setPosASL [101, 123.5, getTerrainHeightASL [101, 123.5]]; [_u, _b] remoteExecCall ["agh_fnc_srvGetOn", 2]; true }, [_unit, _b]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the server has the other as the east rope's holder", 10, [_b, _unit]] call skd_fnc_waitUntil;
    ["put into a vehicle", { params ["_v"]; player moveInDriver _v; getPosASL _v }, [_quad], true, _a, _b] call _put;
    ["p1", { moveOut player; vehicle player isEqualTo player }, "p1 gets out of the vehicle", 10] call skd_fnc_waitUntil;
    ["server", { deleteVehicle (_this select 0); true }, [_quad]] call skd_fnc_on;
}, [_a, _b, _g, _quad, _hang, _put, _who, _unit]] call skd_fnc_step;

["moved 15 m out", {
    params ["_a", "_b", "_g", "_hang", "_put"];
    [_a, _g] call _hang;
    ["moved 15 m out", { params ["_p"]; player setVelocity [0, 0, 0]; player setPosASL _p; _p }, [[99, 109, getTerrainHeightASL [99, 109]]], false, _a, _b] call _put;
}, [_a, _b, _g, _hang, _put]] call skd_fnc_step;

["moved onto the top", {
    params ["_a", "_b", "_g", "_top", "_hang", "_put"];
    [_a, _g] call _hang;
    ["moved onto the top", { params ["_p"]; player setVelocity [0, 0, 0]; player setPosASL _p; _p }, [[99, 128, _top]], false, _a, _b] call _put;
}, [_a, _b, _g, _top, _hang, _put]] call skd_fnc_step;

["moved 3 m along the face", {
    params ["_a", "_g", "_p1", "_hang"];
    [_a, _g] call _hang;
    private _was = ["p1", { getPosASL player }] call skd_fnc_on;
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); player setPosASL ((getPosASL player) vectorAdd [-3, 0, 0]); diag_tickTime }] call skd_fnc_on;
    private _back = ["p1", { ((getPosASL player) distance (_this select 0)) < 0.3 }, "p1 hangs where it hung", 2, [_was]] call skd_fnc_tryWaitUntil;
    [3] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { _this call ((call skd_lib_acceptance_m06) get "ridden") }, [_t0]] call skd_fnc_on;
    private _h = ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, [_a]] call skd_fnc_on;
    ["moved 3 m: [frames, frames off the rope, ...]; back within 2 s; the holder", [_r, _back, _h]] call skd_fnc_evidence;
    [_r select 1, "==", 0, "p1, moved 3 m, is on the rope in every frame"] call skd_fnc_expect;
    [_back, "==", true, "the hold takes the move back within 2 s"] call skd_fnc_expect;
    [_h, "==", _p1, "p1 is still the rope's holder"] call skd_fnc_expect;
}, [_a, _g, _p1, _hang]] call skd_fnc_step;

["a holder who dies leaves the rope free", {
    params ["_b", "_who", "_unit"];
    [_who, { (_this select 0) setDamage 1; true }, [_unit]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the server has the rope of the holder who died free within 1 s", 1, [_b]] call skd_fnc_expectOn;
}, [_b, _who, _unit]] call skd_fnc_step;
