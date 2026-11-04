// Mission m01-reach, the thrower's machine, with the reach settings at 25 m and 10 m (cba_settings.sqf).
// Checks: THR-01 (case tuned): the throw's speed follows the settings and the hook flies with no air friction;
// ROPE-02 (case far): a hook whose touched point is further from where it left the hand than its rope is a miss, and
// within its rope it catches with a rope of its version's length. Written from THR-01, THR-02, ROPE-02,
// PR-04 step 1.2 (spec/), spec/07-tech-stack.md, section 6, and docs/thrown-hook.md.
private _u = player;
_u allowDamage false;
acc_ropeUps = [];
["agh_ropeUp", { acc_ropeUps pushBack (_this select 0) }] call CBA_fnc_addEventHandler;
_u addEventHandler ["Fired", acc_fnc_firedEH];
private _throwMags = [];
{ _throwMags append getArray (configFile >> "CfgWeapons" >> "Throw" >> _x >> "magazines") } forEach (getArray (configFile >> "CfgWeapons" >> "Throw" >> "muzzles"));
{ if !(_x in ["agh_hook_short", "agh_hook_long"]) then { _u removeMagazines _x } } forEach (_throwMags arrayIntersect _throwMags);
_u addBackpack "B_Carryall_khk";
clearAllItemsFromBackpack _u;
for "_i" from 1 to 3 do { _u addItemToBackpack "agh_hook_short" };
_u addItemToBackpack "agh_hook_long";
[{ !isNil "acc_targets" }, 60] call acc_fnc_poll;
private _tgt = { private _c = _this; acc_targets select (acc_targets findIf { (_x#0) == _c }) };

// ---------------------------------------------------------------- THR-01
private _g = ("ground" call _tgt) select 3;
private _P0 = [_g#0, _g#1, getTerrainHeightASL _g];
private _R0 = [_u, _P0, 0, "agh_hook_short"] call acc_fnc_throw;
acc_model = [_R0 get "rows", _R0 get "feet", 0] call acc_fnc_fit;
if (acc_model isEqualTo []) then {
    diag_log text "AGH_INFO|calibration|the first throw did not fly; once more";
    _R0 = [_u, _P0, 0, "agh_hook_short"] call acc_fnc_throw;
    acc_model = [_R0 get "rows", _R0 get "feet", 0] call acc_fnc_fit;
};
if (acc_model isEqualTo []) exitWith {
    diag_log text "AGH_CHECK|acc-flow|FAIL|no throw flew: the game threw nothing in two calibration throws";
    if (isMultiplayer) then { acc_p1done = true; publicVariable "acc_p1done" } else { [false] call compile preprocessFileLineNumbers "agh_done.sqf" };
};
// The hook's velocity as it left the hand, from its flight: the speed across the ground, which no air friction
// changes, and the climb it had at the hand's height, v_z^2 = v_z(t)^2 + 2 g (z(t) - z_hand). Taken from the third
// frame of flight, after every fired handler has run.
private _fl = (_R0 get "rows") select { (_x#0) < (((_R0 get "contact") param [0, 1e9]) - 0.001) };
private _k = _fl param [2, [0, [0, 0, 0], [0, 0, 0]]];
private _zh = ((_R0 get "fired") param [1, [0, 0, 0]]) select 2;
private _vhk = vectorMagnitude [(_k#2)#0, (_k#2)#1, 0];
private _vzh = sqrt (((((_k#2)#2) ^ 2) + 2 * acc_g * (((_k#1)#2) - _zh)) max 0);
private _vf = ((vectorNormalized [(_k#2)#0, (_k#2)#1, 0]) vectorMultiply _vhk) vectorAdd [0, 0, _vzh];
private _el = (_vf#2) atan2 (vectorMagnitude [_vf#0, _vf#1, 0]);
private _H = agh_throwReachHorizontal; private _V = agh_throwReachVertical;
// THR-01: up to 45 degrees v^2 = g H; straight up v^2 = 2 g V; between, v^2 runs from one to the other with sin^2.
private _expect = if (_el <= 45) then { sqrt (acc_g * _H) } else { sqrt (acc_g * _H + (2 * acc_g * _V - acc_g * _H) * (((sin _el) ^ 2) - 0.5) / 0.5) };
// The samples in flight, but the first two and the last two frames.
private _rows = _fl select [2, ((count _fl) - 4) max 0];
private _vh = _rows apply { vectorMagnitude [(_x#2)#0, (_x#2)#1, 0] };
private _vhSpread = if (_vh isEqualTo []) then { 1e9 } else { (selectMax _vh) - (selectMin _vh) };
private _r1 = _rows param [2, [0, [0, 0, 0], [0, 0, 0]]]; private _r2 = _rows param [count _rows - 3, _r1];
private _acc = if ((_r2#0) > (_r1#0)) then { (((_r1#2)#2) - ((_r2#2)#2)) / ((_r2#0) - (_r1#0)) } else { 0 };
// The landing on flat ground, from where it left the hand, against the arc with no air friction.
private _c0 = (_R0 get "contact") param [1, [0, 0, 0]];
private _f0 = (_R0 get "fired") param [1, [0, 0, 0]];
private _dz = (_f0#2) - (_c0#2);
private _vz = _vf#2; private _vxy = vectorMagnitude [_vf#0, _vf#1, 0];
private _tFall = (_vz + sqrt (_vz * _vz + 2 * acc_g * _dz)) / acc_g;
private _range = _f0 distance2D _c0;
["THR-01", _H == 25 && { _V == 10 } && { abs ((vectorMagnitude _vf) - _expect) <= 0.01 * _expect } && { _vhSpread <= 0.005 * (_vh#0) } && { abs (_acc - acc_g) <= 0.03 * acc_g } && { abs (_range - _vxy * _tFall) <= 0.3 },
    format ["tuned reachH=%1 reachV=%2 elevation=%3 speed=%4 expected=%5 groundSpeedSpread=%6 fallAcceleration=%7 range=%8 rangeNoFriction=%9 frames=%10",
        _H, _V, _el toFixed 2, (vectorMagnitude _vf) toFixed 3, _expect toFixed 3, _vhSpread toFixed 4, _acc toFixed 3, _range toFixed 2, (_vxy * _tFall) toFixed 2, count _rows]] call acc_fnc_log;

// ---------------------------------------------------------------- ROPE-02
if (["ROPE-02"] call acc_fnc_want) then {
    private _o = ("container20" call _tgt) select 2;
    private _lips = [_o, 3, [0]] call acc_fnc_lips;
    private _l = (_lips select { (_x#6) == 2 }) param [0, _lips param [0, []]];
    if (_l isEqualTo []) exitWith { ["ROPE-02", false, "far no lip found on the container"] call acc_fnc_log };
    _l params ["_lip", "_out", "_top", "_lk", "_depth"];
    private _in = _out vectorMultiply -1;
    private _psi = [_in] call acc_fnc_az;
    private _tn = [_out#1, -(_out#0), 0];
    {
        _x params ["_item", "_s", "_expect", "_mode"];
        // Each throw aims 1 m further along the lip, clear of a missed hook lying on the top.
        private _l0 = _lip vectorAdd (_tn vectorMultiply (_forEachIndex - 1));
        private _T = if (_mode == "top") then {
            private _p = _l0 vectorAdd (_in vectorMultiply 0.6);
            ([_p vectorAdd [0, 0, 0.6], _p vectorAdd [0, 0, -0.6]] call acc_fnc_ray) param [0, _p]
        } else {
            private _p = _l0 vectorAdd [0, 0, -0.4];
            (([_p vectorAdd (_out vectorMultiply 1.5), _p vectorAdd (_out vectorMultiply -1.5)] call acc_fnc_ray) param [0, _p]) vectorAdd (_out vectorMultiply 0.01)
        };
        private _sol = if (_mode == "top") then { [_T, _psi, "fixed", _s] call acc_fnc_solve } else { [_T, _psi, "face"] call acc_fnc_solve };
        private _R = [_u, _sol#0, _sol#1, _item] call acc_fnc_throw;
        private _c = _R get "contact";
        private _f = (_R get "fired") param [1, [0, 0, 0]];
        private _dist = if (_c isEqualTo []) then { -1 } else { _f distance (_c#1) };
        private _len = if (_item == "agh_hook_long") then { agh_ropeLengthLong } else { agh_ropeLengthShort };
        private _a = _R get "anchor";
        private _onT = [_R, _T] call acc_fnc_onTarget;
        private _ok = switch (_expect) do {
            case "miss": { (_R get "result") == "miss" && { ((_R get "dec") param [4, ""]) == "outOfReach" } && { (_R get "ups") == 0 } && { _dist > _len } };
            default { (_R get "result") == "catch" && { !isNull _a } && { (_a getVariable ["agh_length", -1]) == _len } && { _dist <= _len } };
        };
        ["ROPE-02", _ok && _onT, format ["far item=%1 expect=%2 result=%3 reason=%4 originToContact=%5 ropeLength=%6 anchorLength=%7 onTarget=%8 aimOff=%9 throwS=%10",
            _item, _expect, _R get "result", (_R get "dec") param [4, "-"], _dist toFixed 2, _len, if (isNull _a) then { "none" } else { _a getVariable ["agh_length", -1] }, _onT,
            if (_c isEqualTo []) then { -1 } else { ((_c#1) distance _T) toFixed 2 }, _s]] call acc_fnc_log;
    } forEach [["agh_hook_long", 20, "catch", "top"], ["agh_hook_short", 20, "miss", "top"], ["agh_hook_short", 0, "catch", "face"]];
};
if (acc_clockStopped) then { diag_log text "AGH_CHECK|acc-clock|FAIL|the game's clock stood still during a throw: the run is rerun with the stream connected" };
if (isMultiplayer) then { acc_p1done = true; publicVariable "acc_p1done" } else { [true] call compile preprocessFileLineNumbers "agh_done.sqf" };
