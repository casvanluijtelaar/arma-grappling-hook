// Mission m01-throws, the thrower's machine. Throws hooks with the game's throw at the targets of ROPE-03 and judges
// what each throw left. Checks: THR-01 (case default), US-001-1, US-001-2, US-001-3, US-001-4, US-025-1, US-025-2,
// US-025-3, US-025-3-spk03, FB-01, FB-02, ROPE-02; a case is a target (acceptance/README.md, "Cases").
// Written from US-001, US-025, THR-01, THR-02, ROPE-01 to ROPE-03, FB-01, FB-02 (spec/), spec/07-tech-stack.md,
// section 6, and docs/thrown-hook.md. The settings are the defaults.
private _u = player;
_u allowDamage false;
acc_ropeUps = [];
["agh_ropeUp", { acc_ropeUps pushBack (_this select 0) }] call CBA_fnc_addEventHandler;
_u addEventHandler ["Fired", acc_fnc_firedEH];
// The hooks are the only throwables, so the game's throwable selection has them.
private _throwMags = [];
{ _throwMags append getArray (configFile >> "CfgWeapons" >> "Throw" >> _x >> "magazines") } forEach (getArray (configFile >> "CfgWeapons" >> "Throw" >> "muzzles"));
{ if !(_x in ["agh_hook_short", "agh_hook_long"]) then { _u removeMagazines _x } } forEach (_throwMags arrayIntersect _throwMags);
_u addBackpack "B_Carryall_khk";
clearAllItemsFromBackpack _u;
for "_i" from 1 to 5 do { _u addItemToBackpack "agh_hook_short" };
_u addItemToBackpack "agh_hook_long";

[{ !isNil "acc_targets" }, 60] call acc_fnc_poll;
if (isMultiplayer) then { [{ !isNil "acc_ready_p2" }, 240] call acc_fnc_poll };
private _machines = if (isMultiplayer) then { ["p1", "p2"] } else { ["sp"] };
private _tgt = { private _c = _this; acc_targets select (acc_targets findIf { (_x#0) == _c }) };
private _anchors = [];
private _sum = createHashMap;          // case -> [judged, right]
private _taken = 0;
private _n = 0;
private _lenOf = { if (_this == "agh_hook_long") then { agh_ropeLengthLong } else { agh_ropeLengthShort } };

// ---------------------------------------------------------------- judging one throw
// [case, kind, R, T, lip, out, item] call _judge
private _judge = {
    params ["_case", "_kind", "_R", "_T", ["_lip", []], ["_out", [0, 0, 0]], "_item"];
    private _res = _R get "result";
    private _c = _R get "contact";
    private _onT = [_R, _T] call acc_fnc_onTarget;
    private _cObj = _c param [2, objNull];
    private _tObj = (_case call _tgt) select 2;
    if (_kind == "miss" && { !_onT } && { !isNull _tObj } && { _cObj isEqualTo _tObj }) then { _onT = true };
    if (_case == "ground") then { _onT = _c isNotEqualTo [] && { isNull _cObj } };
    // A throw that let more than one hook go cannot be told from the next; it is not judged.
    if ((_R get "firedN") != 1) then { _onT = false };
    private _base = format ["%1 #%2 item=%3 result=%4 reason=%5 onTarget=%6 aimOff=%7 contact=%8 hit=%9 stood=%10 tries=%11 hooks=%12",
        _case, _n, _item, _res, (_R get "dec") param [4, "-"], _onT, if (_c isEqualTo []) then { -1 } else { ((_c#1) distance _T) toFixed 2 },
        if (_c isEqualTo []) then { "none" } else { (_c#1) call acc_fnc_v2 }, if (isNull _cObj) then { "terrain" } else { typeOf _cObj }, _R get "stood", _R get "tries", _R get "firedN"];
    private _ups = _R get "ups";
    private _cnt = [_R get "countBefore", _R get "countAfter"];
    private _snd = _R get "sounds";
    private _a = _R get "anchor";
    // US-001-4: the hook left the inventory; a catch counts one rope more, a miss none.
    private _countOk = if (_res == "catch") then { (_cnt#1) == (_cnt#0) + 1 && { _ups == 1 } } else { (_cnt#1) == (_cnt#0) && { _ups == 0 } };
    ["US-001-4", (_R get "magsLeft") && _countOk && { _res in ["catch", "miss"] }, format ["%1 hookLeftInventory=%2 ropeCount=%3 ropeUps=%4", _base, _R get "magsLeft", _cnt, _ups]] call acc_fnc_log;
    // FB-02: one sound, the catch's at the anchor or the miss's at the touched point.
    private _sOk = count _snd == 1 && { if (_res == "catch") then { ((_snd#0)#1) == "agh_snd_catch" && { !isNull _a } && { (((_snd#0)#2) distance (getPosASL _a)) <= 1 } } else { ((_snd#0)#1) == "agh_snd_miss" && { _c isNotEqualTo [] } && { (((_snd#0)#2) distance (_c#1)) <= 0.5 } } };
    ["FB-02", _sOk, format ["%1 sounds=%2 anchor=%3", _base, _snd apply { [_x#1, (_x#2) call acc_fnc_v2] }, if (isNull _a) then { "none" } else { (getPosASL _a) call acc_fnc_v2 }]] call acc_fnc_log;
    if (_res == "catch") then {
        _anchors pushBack _a;
        (_R get "feet") params ["_fx", "_fy", "_fz"];
        private _h = [_a, _lip, _out, _R get "feet"] call acc_fnc_hangs;
        if (_lip isEqualTo []) then { _h = [_a, getPosASL _a, ((_a getVariable ["agh_facing", 0]) call acc_fnc_dirV), _R get "feet"] call acc_fnc_hangs };
        private _dt = (_R get "drawnAt") - (_c param [0, 1e9]);
        private _fb1 = (_h#0) && { (_R get "drawnAt") >= 0 } && { _dt <= 1.0 };
        ["FB-01", _fb1, format ["%1 catch drawnSecondsAfterContact=%2 %3", _base, _dt toFixed 3, _h#2]] call acc_fnc_log;
        if (_case in ["shop", "hq"] && { _onT }) then {
            ["US-001-1", _fb1 && { _onT }, format ["%1 drawnSecondsAfterContact=%2 %3", _base, _dt toFixed 3, _h#2]] call acc_fnc_log;
        };
        // US-001-2: the coil on the thrower's side, and the rope not attached to the thrower: nothing attached, no
        // engine rope, and the drawn rope and its holder unchanged when the thrower walks 10 m off.
        private _pts0 = _a getVariable ["agh_ropeDrawn", []];
        private _away = (getPosASL _u) vectorAdd ((((getDir _u) + 180) call acc_fnc_dirV) vectorMultiply 10);
        _u setPosASL [_away#0, _away#1, (getTerrainHeightASL _away) max ((getPosASL _u)#2)];
        [{ ((getPosASL _u) distance2D _away) < 0.5 }, 2] call acc_fnc_poll;
        private _frame = diag_frameNo; [{ diag_frameNo > _frame + 3 }, 2] call acc_fnc_poll;
        private _pts1 = _a getVariable ["agh_ropeDrawn", []];
        private _moved = if (count _pts0 == count _pts1) then { private _m = 0; { _m = _m max (_x distance (_pts1#_forEachIndex)) } forEach _pts0; _m } else { 1e9 };
        private _att = (attachedObjects _u) + (ropes _u);
        private _free = _att isEqualTo [] && { isNull attachedTo _a } && { (_a getVariable ["agh_holder", "unset"]) isEqualTo objNull } && { _moved < 0.01 };
        ["US-001-2", (_h#1) && _free, format ["%1 coil=%2 attachedToThrower=%3 anchorAttachedTo=%4 holder=%5 drawnMovedWhenThrowerLeft=%6 %7", _base, _h#1, _att, attachedTo _a, _a getVariable ["agh_holder", "unset"], _moved, _h#2]] call acc_fnc_log;
        if (isMultiplayer && { ["US-001-2"] call acc_fnc_want }) then { [format ["%1#%2", _case, _n], [_a], _machines] call acc_fnc_cmpAll };
        // US-001-3: one catch sound, at the anchor, heard to about 50 m.
        private _dist = (getArray (configFile >> "CfgSounds" >> "agh_snd_catch" >> "sound")) param [3, 0];
        ["US-001-3", _sOk && { _dist >= 40 && _dist <= 60 }, format ["%1 sounds=%2 configDistance=%3", _base, _snd apply { [_x#1, (_x#2) call acc_fnc_v2] }, _dist]] call acc_fnc_log;
        // ROPE-02: the rope has the length of its item's version.
        ["ROPE-02", (_a getVariable ["agh_length", -1]) == (_item call _lenOf) && { (_a getVariable ["agh_item", ""]) == _item } && { (_a getVariable ["agh_source", ""]) == "thrown" },
            format ["%1 length=%2 setting=%3 agh_item=%4 source=%5", _base, _a getVariable ["agh_length", -1], _item call _lenOf, _a getVariable ["agh_item", ""], _a getVariable ["agh_source", ""]]] call acc_fnc_log;
    };
    if (_res == "miss") then {
        // US-025-2, FB-01: a missed hook with the item falls from where it touched and lies on what is below.
        private _hd = _R getOrDefault ["holder", objNull];
        private _cargo = if (isNull _hd) then { [] } else { magazineCargo _hd };
        private _z0 = if (isNull _hd) then { 0 } else { (getPosASL _hd)#2 };
        // A hook that falls 16 m off a rock and rolls on took more than 8 s to lie still: the ceiling is 20 s.
        private _still = 0; private _end = diag_tickTime + 20; private _f = diag_frameNo; private _minZ = _z0;
        if (!isNull _hd) then {
            waitUntil {
                if (diag_frameNo != _f) then { _f = diag_frameNo; _minZ = _minZ min ((getPosASL _hd)#2); if (vectorMagnitude velocity _hd < 0.05) then { _still = _still + 1 } else { _still = 0 } };
                _still >= 20 || { isNull _hd } || { diag_tickTime > _end }
            };
        };
        private _pE = if (isNull _hd) then { [0, 0, 0] } else { getPosASL _hd };
        private _below = [_pE vectorAdd [0, 0, 0.3], _pE vectorAdd [0, 0, -2], _hd] call acc_fnc_ray;
        private _rest = !isNull _hd && { _still >= 20 } && { _below isNotEqualTo [] } && { ((_pE#2) - ((_below#0)#2)) <= 0.5 };
        private _cp = _c param [1, _pE];
        private _under = [_cp vectorAdd [0, 0, 0.05], _cp vectorAdd [0, 0, -30], _hd] call acc_fnc_ray;
        private _hTouch = if (_under isEqualTo []) then { 0 } else { (_cp#2) - ((_under#0)#2) };
        private _fell = _hTouch < 0.5 || { (_pE#2) < (_cp#2) - 0.3 };
        private _near = !isNull _hd && { ((getPosASL _hd) distance _cp) <= 1.5 || { _z0 > 0 } };
        private _fbm = !isNull _hd && { _cargo isEqualTo [_item] } && _rest && _fell;
        private _d = format ["%1 holder=%2 cargo=%3 touchedAboveBelow=%4 restZ=%5 lowestZ=%6 restsOn=%7 restAbove=%8 stillFrames=%9", _base, typeOf _hd, _cargo, _hTouch toFixed 2, (_pE#2) toFixed 2, _minZ toFixed 2,
            if (_below isEqualTo []) then { "nothing" } else { if (isNull ((_below)#2)) then { "terrain" } else { typeOf ((_below)#2) } }, if (_below isEqualTo []) then { -1 } else { ((_pE#2) - ((_below#0)#2)) toFixed 2 }, _still];
        ["FB-01", _fbm, "miss " + _d] call acc_fnc_log;
        // Take it back with the game's "Take", standing 0.8 m from it on what it lies on, where that is the ground.
        private _tk = "notTried";
        if (_fbm && { isNull (_below#2) } && { ["US-025-2"] call acc_fnc_want }) then {
            private _stand = _pE vectorAdd ((((getDir _u) + 180) call acc_fnc_dirV) vectorMultiply 0.8);
            private _sr = [_stand vectorAdd [0, 0, 1.5], _stand vectorAdd [0, 0, -3], _hd] call acc_fnc_ray;
            private _sz = if (_sr isEqualTo []) then { getTerrainHeightASL _stand } else { (_sr#0)#2 };
            [[_stand#0, _stand#1, getTerrainHeightASL _stand], getDir _u] call acc_fnc_platform;
            _u setPosASL [_stand#0, _stand#1, _sz];
            _u call acc_fnc_settle;
            private _m0 = { _x == _item } count magazines _u;
            _u action ["TakeMagazine", _hd, _item];
            private _ok = [{ ({ _x == _item } count magazines _u) == _m0 + 1 && { isNull _hd || { magazineCargo _hd isEqualTo [] } } }, 6] call acc_fnc_poll;
            _tk = str _ok;
            if (_ok) then { _taken = _taken + 1 };
        };
        ["US-025-2", _fbm && { _tk != "false" }, format ["%1 taken=%2", _d, _tk]] call acc_fnc_log;
    };
    // The decision this throw is held to.
    private _id = switch (_kind) do { case "catch": { "US-025-3" }; case "spk03": { "US-025-3-spk03" }; default { "US-025-1" } };
    private _right = if (_kind == "miss") then { _res == "miss" && { _ups == 0 } } else { _res == "catch" };
    // A throw at a miss target must miss wherever it lands (US-025-1: "given I throw a hook at ..., then it misses");
    // a throw at a catch target is judged where it landed on the point aimed at.
    if (_onT || { _kind == "miss" }) then {
        [_id, _right, _base] call acc_fnc_log;
        private _s = _sum getOrDefault [_case, [0, 0]];
        _sum set [_case, [(_s#0) + 1, (_s#1) + ([0, 1] select _right)]];
    } else {
        diag_log text format ["AGH_INFO|%1|not judged, the hook's first contact was not the point aimed at|%2", _id, _base];
    };
};

// [case, kind, T, psi, mode, item, lip, out] call _throwAt
private _throwAt = {
    params ["_case", "_kind", "_T", "_psi", "_mode", "_item", ["_lip", []], ["_out", [0, 0, 0]]];
    _n = _n + 1;
    private _sol = [_T, _psi, _mode] call acc_fnc_solve;
    private _R = [_u, _sol#0, _sol#1, _item] call acc_fnc_throw;
    // The game now and then throws nothing for eight asks in a row; that throw is made again once.
    if !(_R get "thrown") then {
        diag_log text format ["AGH_INFO|throw|%1 #%2: the game threw nothing; once more", _case, _n];
        _R = [_u, _sol#0, _sol#1, _item] call acc_fnc_throw;
    };
    [_case, _kind, _R, _T, _lip, _out, _item] call _judge;
    _R
};
private _want = { params ["_case", "_kind"];
    [[["US-025-3", "US-001-2", "US-001-3", "US-001-4", "FB-01", "FB-02", "ROPE-02"], ["US-025-3-spk03", "US-001-1", "US-001-2", "US-001-3", "US-001-4", "FB-01", "FB-02", "ROPE-02"],
      ["US-025-1", "US-025-2", "US-001-4", "FB-01", "FB-02"]] select (["catch", "spk03", "miss"] find _kind), _case] call acc_fnc_wantCase };

// ---------------------------------------------------------------- THR-01, and the calibration throw on open ground
private _ct = currentThrowable _u;
private _mz = getArray (configFile >> "CfgWeapons" >> "Throw" >> "muzzles");
["THR-01", (_ct param [0, ""]) in ["agh_hook_short", "agh_hook_long"] && { "agh_muzzle_hook_short" in _mz } && { "agh_muzzle_hook_long" in _mz },
    format ["default selection currentThrowable=%1 throwMuzzles=%2", _ct, _mz select { "agh" in _x }]] call acc_fnc_log;
// FB-02: the catch and the miss are two different sounds.
private _sc = getArray (configFile >> "CfgSounds" >> "agh_snd_catch" >> "sound"); private _sm = getArray (configFile >> "CfgSounds" >> "agh_snd_miss" >> "sound");
["FB-02", _sc isNotEqualTo [] && { _sm isNotEqualTo [] } && { (_sc#0) != (_sm#0) }, format ["two sounds catch=%1 miss=%2", _sc, _sm]] call acc_fnc_log;
private _g = ("ground" call _tgt) select 3;
private _P0 = [_g#0, (_g#1) - 12, getTerrainHeightASL [_g#0, (_g#1) - 12]];
diag_log text format ["AGH_INFO|calibration|site=%1 feet=%2 targets=%3", _g, _P0, acc_targets apply { [_x#0, _x#3] }];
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
private _expect = if (_el <= 45) then { sqrt (acc_g * agh_throwReachHorizontal) } else { sqrt (acc_g * agh_throwReachHorizontal + ((2 * acc_g * agh_throwReachVertical) - acc_g * agh_throwReachHorizontal) * (((sin _el) ^ 2) - 0.5) / 0.5) };
// No air friction: the speed across the ground stays the same and the fall is gravity's alone.
// The samples in flight, but the first two and the last two frames.
private _rows = _fl select [2, ((count _fl) - 4) max 0];
private _vh = _rows apply { vectorMagnitude [(_x#2)#0, (_x#2)#1, 0] };
private _vhSpread = (selectMax _vh) - (selectMin _vh);
private _r1 = _rows param [2, [0, [0, 0, 0], [0, 0, 0]]]; private _r2 = _rows param [count _rows - 3, _r1];
private _acc = if ((_r2#0) > (_r1#0)) then { (((_r1#2)#2) - ((_r2#2)#2)) / ((_r2#0) - (_r1#0)) } else { 0 };
["THR-01", abs ((vectorMagnitude _vf) - _expect) <= 0.01 * _expect && { _vhSpread <= 0.005 * (_vh#0) } && { abs (_acc - acc_g) <= 0.03 * acc_g },
    format ["default reachH=%1 reachV=%2 elevation=%3 speed=%4 expected=%5 groundSpeedSpread=%6 fallAcceleration=%7 frames=%8 model=%9",
        agh_throwReachHorizontal, agh_throwReachVertical, _el toFixed 2, (vectorMagnitude _vf) toFixed 3, _expect toFixed 3, _vhSpread toFixed 4, _acc toFixed 3, count _rows, acc_model]] call acc_fnc_log;
if (["ground", "miss"] call _want) then { _n = _n + 1; ["ground", "miss", _R0, (_R0 get "contact") param [1, [0, 0, 0]], [], [0, 0, 0], "agh_hook_short"] call _judge };

// ---------------------------------------------------------------- catch targets
// [case, sides, columns, plan]: plan is per side a list of [which lip ("high" or "low"), mode, azimuth offset].
private _catch = [
    ["container20", [0, 1, 2], 3, [[["high", "top", 0], ["high", "top", 45], ["high", "face", 0]], [["high", "top", 0]], [["high", "top", -45], ["high", "face", 0]]]],
    ["container40", [0, 1, 2], 3, [[["high", "top", 0], ["high", "top", -45], ["high", "face", 0]], [["high", "face", 0]], [["high", "top", 45], ["high", "face", 0]]]],
    ["cncwall", [0, 2], 3, [[["high", "top", 0], ["high", "top", 45], ["high", "face", 0]], [["high", "top", -45], ["high", "face", 0]]]],
    ["milwall", [0, 2], 3, [[["high", "top", 0], ["high", "top", -45], ["high", "face", 0]], [["high", "top", 45], ["high", "face", 0]]]],
    ["house02", [0, 1, 2], 5, [[["high", "top", 0], ["low", "face", 0]], [["high", "top", 0], ["low", "face", 0]], [["high", "face", 0], ["low", "top", 0]]]],
    ["shop", [1, 3], 3, [[["high", "top", 0], ["high", "face", 0]], [["high", "top", 45], ["high", "face", 0]]]],
    ["hq", [0, 1], 3, [[["high", "top", 0], ["high", "face", 0]], [["high", "top", -45], ["high", "face", 0]]]],
    ["patrol", [0, 1], 3, [[["high", "top", 0], ["high", "face", 0]], [["high", "top", 0], ["low", "face", 0]]]],
    ["cargotower", [0], 3, [[["high", "top", 0], ["low", "face", 0]]]],
    ["rockwall", [0, 1, 2, 3], 5, [[["high", "top", 0]], [["high", "face", 0]], [["high", "top", 0]], [["high", "face", 0]]]],
    ["monolith", [0, 1, 2, 3], 5, [[["high", "top", 0]], [["high", "face", 0]], [["high", "top", 0]], [["high", "face", 0]]]]
];
{
    _x params ["_case", "_sides", "_cols", "_plan"];
    (_case call _tgt) params ["", "_kind", "_o"];
    if !([_case, _kind] call _want) then { continue };
    private _lips = [_o, _cols, _sides] call acc_fnc_lips;
    diag_log text format ["AGH_INFO|lips|%1|%2", _case, _lips apply { [(_x#0) call acc_fnc_v2, _x#3, _x#4, _x#5, _x#6] }];
    {
        private _side = _x;
        private _sl = _lips select { (_x#5) == _side };
        // The lip of the middle-most column with lips: its highest, and its lowest more than 1 m below that.
        private _mid = (_cols + 1) / 2;
        private _colsHere = (_sl apply { _x#6 }) arrayIntersect (_sl apply { _x#6 });
        _colsHere = [_colsHere, [], { abs (_x - _mid) }, "ASCEND"] call BIS_fnc_sortBy;
        private _cl = if (_colsHere isEqualTo []) then { [] } else { _sl select { (_x#6) == (_colsHere#0) } };
        _cl = [_cl, [], { (_x#0)#2 }, "DESCEND"] call BIS_fnc_sortBy;
        private _high = _cl param [0, []];
        private _low = if (count _cl > 1 && { (((_cl#0)#0)#2) - (((_cl select -1)#0)#2) > 1 }) then { _cl select -1 } else { [] };
        {
            _x params ["_which", "_mode", "_off"];
            private _l = [_high, _low] select (_which == "low");
            if (_l isEqualTo []) then {
                diag_log text format ["AGH_INFO|lips|%1|no %2 lip on side %3", _case, _which, _side];
                continue;
            };
            _l params ["_lip", "_out", "_top", "_lk", "_depth"];
            private _in = _out vectorMultiply -1;
            private _T = [];
            if (_mode == "top") then {
                private _d = if (_lk == "top") then { (0.6 min (_depth * 0.5)) max 0.1 } else { 0.03 };
                private _p = _lip vectorAdd (_in vectorMultiply _d);
                private _r = [_p vectorAdd [0, 0, 0.6], _p vectorAdd [0, 0, -0.6]] call acc_fnc_ray;
                if (_r isNotEqualTo []) then { _T = _r#0 };
            } else {
                private _p = _lip vectorAdd [0, 0, -0.4];
                private _r = [_p vectorAdd (_out vectorMultiply 1.5), _p vectorAdd (_out vectorMultiply -1.5)] call acc_fnc_ray;
                if (_r isNotEqualTo [] && { ((_r#1) vectorDotProduct _out) > 0.3 }) then { _T = (_r#0) vectorAdd (_out vectorMultiply 0.01) };
            };
            if (_T isEqualTo []) then { diag_log text format ["AGH_INFO|lips|%1|no %2 point at lip %3", _case, _mode, _lip]; continue };
            // Short and long hooks by turns: the game throws a hook of the other muzzle at once, where one of the same muzzle
            // waits about 3 s.
            private _item = ["agh_hook_short", "agh_hook_long"] select ((_n mod 2) == 1);
            [_case, _kind, _T, (([_in] call acc_fnc_az) + _off + 360) mod 360, _mode, _item, _lip, _out] call _throwAt;
        } forEach (_plan select _forEachIndex);
    } forEach _sides;
} forEach _catch;

// ---------------------------------------------------------------- miss targets
// [case, how, height]: "front" aims a level arrival at what a ray from the front meets at that height; "slope" aims at
// a point of the object whose surface is steeper than a top (normal z under 0.75) from the downhill side.
private _misses = [["face", "front", 1.0], ["slope", "slope", 0], ["pitched", "slope", 0], ["mrap", "front", 1.2], ["truck", "front", 1.4],
    ["person", "front", 1.3], ["ficus", "front", 1.0], ["pine", "front", 1.0], ["bushficus", "front", 0.5], ["nerium", "front", 0.5],
    ["wiredfence", "front", 1.0], ["wirefence", "front", 1.0]];
{
    _x params ["_case", "_how", "_h"];
    (_case call _tgt) params ["", "_kind", "_o", "_site"];
    if !([_case, _kind] call _want) then { continue };
    private _T = []; private _psi = 0; private _mode = "face";
    if (_how == "front") then {
        private _fw = vectorNormalized ((_o vectorModelToWorld [0, 1, 0]) vectorMultiply 1);
        _fw set [2, 0]; _fw = vectorNormalized _fw;
        private _c = getPosASL _o;
        // The nearest height to the one asked, then sideways along the object, where a ray from the front meets it.
        private _rt = [_fw#1, -(_fw#0), 0];
        {
            private _side = _x;
            {
                private _z = (getTerrainHeightASL _c) + _h + _x;
                private _p = ([_c#0, _c#1, _z]) vectorAdd (_rt vectorMultiply _side);
                private _r = [_p vectorAdd (_fw vectorMultiply 8), _p vectorAdd (_fw vectorMultiply -8)] call acc_fnc_ray;
                if (_r isNotEqualTo [] && { !isNull (_r#2) }) exitWith { _T = (_r#0) vectorAdd (_fw vectorMultiply 0.01) };
            } forEach [0, 0.1, -0.1, 0.2, -0.2, 0.3, -0.3, 0.4, 0.5, 0.6, 0.8, 1.0];
            if (_T isNotEqualTo []) exitWith {};
        } forEach [0, 0.25, -0.25, 0.5, -0.5, 0.75, -0.75, 1, -1, 1.5, -1.5, 2, -2];
        _psi = ([_fw vectorMultiply -1] call acc_fnc_az);
    } else {
        private _c = getPosASL _o;
        // Across the object's footprint, its steepest point that is not a face: steeper than a top (ROPE-03 part 1: normal
        // z under the top-normal setting, 0.8) where it has one.
        (boundingBoxReal _o) params ["_mn", "_mx"];
        private _best = 0.97;
        for "_i" from 0 to 80 do {
            private _m = [(_mn#0) + ((_mx#0) - (_mn#0)) * (0.1 + 0.8 * ((_i mod 9) / 8)), (_mn#1) + ((_mx#1) - (_mn#1)) * (0.1 + 0.8 * (floor (_i / 9) / 8)), 0];
            private _p = _o modelToWorldWorld _m;
            private _r = [[_p#0, _p#1, (_c#2) + 30], [_p#0, _p#1, (_c#2) - 5]] call acc_fnc_ray;
            if (_r isNotEqualTo [] && { !isNull (_r#2) } && { ((_r#1)#2) > 0.3 } && { ((_r#1)#2) < _best }) then {
                _best = (_r#1)#2;
                _T = _r#0;
                private _hn = [(_r#1)#0, (_r#1)#1, 0];
                _psi = [_hn vectorMultiply -1] call acc_fnc_az;
            };
        };
        diag_log text format ["AGH_INFO|slope|%1 steepest point normal z=%2 at %3", _case, _best, _T];
        _mode = "top";
    };
    // A bush has no surface a ray meets: the throw aims through its middle, 0.5 m up.
    if (_T isEqualTo [] && { _case in ["bushficus", "nerium"] }) then {
        private _fw = vectorNormalized ((_o vectorModelToWorld [0, 1, 0]) vectorMultiply 1); _fw set [2, 0]; _fw = vectorNormalized _fw;
        _T = (getPosASL _o) vectorAdd [0, 0, 0.5]; _psi = [_fw vectorMultiply -1] call acc_fnc_az; _mode = "face";
        diag_log text format ["AGH_INFO|aim|%1 no surface a ray meets; aimed through its middle", _case];
    };
    if (_T isEqualTo []) then {
        ["US-025-1", false, format ["%1 no point found to aim at", _case]] call acc_fnc_log;
        continue;
    };
    [_case, _kind, _T, _psi, _mode, ["agh_hook_short", "agh_hook_long"] select ((_n mod 2) == 1)] call _throwAt;
} forEach _misses;

// ---------------------------------------------------------------- summaries and the end
{
    _x params ["_case", "_kind"];
    if !([_case, _kind] call _want) then { continue };
    private _id = switch (_kind) do { case "catch": { "US-025-3" }; case "spk03": { "US-025-3-spk03" }; default { "US-025-1" } };
    private _s = _sum getOrDefault [_case, [0, 0]];
    [_id, (_s#0) > 0 && { (_s#0) == (_s#1) }, format ["%1 summary landingsOnTarget=%2 decidedRight=%3", _case, _s#0, _s#1]] call acc_fnc_log;
} forEach acc_targets;
if (["US-025-2"] call acc_fnc_want) then { ["US-025-2", _taken > 0, format ["summary missedHooksTakenBack=%1", _taken]] call acc_fnc_log };
if (isMultiplayer && { ["US-001-2"] call acc_fnc_want } && { _anchors isNotEqualTo [] }) then {
    // The late joiner, in since the first rope went up, has every rope where the others have it.
    private _in = [{ !isNil "acc_ready_p3" }, 180] call acc_fnc_poll;
    if (_in) then { ["final", _anchors, ["p1", "p2", "p3"]] call acc_fnc_cmpAll } else { ["US-001-2", false, "samePlace final: the late joiner p3 never came in"] call acc_fnc_log };
};
if (acc_clockStopped) then { diag_log text "AGH_CHECK|acc-clock|FAIL|the game's clock stood still during a throw: the run is rerun with the stream connected" };
diag_log text format ["AGH_INFO|throws|%1", _n];
if (isMultiplayer) then { acc_p1done = true; publicVariable "acc_p1done" } else { [true] call compile preprocessFileLineNumbers "agh_done.sqf" };
