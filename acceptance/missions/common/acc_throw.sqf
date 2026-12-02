// Shared by the M01 missions: the server's record of decisions and sounds, the thrower's model of its own throw, the
// lip finder (an oracle independent of the mod's edge finder) and one throw with what it left. Written from the
// contract: spec/07-tech-stack.md, section 6 (6.1 classes, 6.4 state, 6.6 events agh_decided, agh_soundPlayed,
// agh_ropeUp), docs/thrown-hook.md. Compiled after acc_lib.sqf.

// ---------------------------------------------------------------- the server's record
// Every agh_decided and agh_soundPlayed the server raises, with the server's time, sent to every machine.
// Registered once on the server, though singleplayer compiles this file on the server and on the player's side.
if (isServer && { isNil "acc_srvRecorded" }) then {
    acc_srvRecorded = true;
    acc_decs = []; acc_snds = [];
    publicVariable "acc_decs"; publicVariable "acc_snds";
    ["agh_decided", {
        params ["_unit", "_item", "_result", "_reason"];
        acc_decs pushBack [serverTime, _unit, _item, _result, _reason, missionNamespace getVariable ["agh_ropeCount", 0]];
        publicVariable "acc_decs";
    }] call CBA_fnc_addEventHandler;
    ["agh_soundPlayed", {
        params ["_cls", "_pos"];
        acc_snds pushBack [serverTime, _cls, _pos];
        publicVariable "acc_snds";
    }] call CBA_fnc_addEventHandler;
};

acc_g = 9.81;
acc_clockStopped = false;

// ---------------------------------------------------------------- rays
// [from, to, ignore] call acc_fnc_ray: the first surface on the geometry LOD, with the view LOD as fallback, as
// ROPE-03 has the server decide: [posASL, normal, object] or [].
acc_fnc_ray = {
    params ["_a", "_b", ["_ig", objNull]];
    private _h = lineIntersectsSurfaces [_a, _b, _ig, objNull, true, 1, "GEOM", "VIEW"];
    if (_h isEqualTo []) then { [] } else { (_h select 0) params ["_p", "_n", "_o"]; [_p, _n, _o] }
};
acc_fnc_rot = { params ["_v", "_deg"]; [(_v#0) * cos _deg + (_v#1) * sin _deg, -(_v#0) * sin _deg + (_v#1) * cos _deg, _v#2] };
acc_fnc_az = { params ["_v"]; ((_v#0) atan2 (_v#1) + 360) mod 360 };
acc_fnc_dirV = { [sin _this, cos _this, 0] };

// ---------------------------------------------------------------- the lip finder
// [object, columns per side, sides] call acc_fnc_lips: the lips on the given sides of the object (0 front, 1 right,
// 2 back, 3 left of its model), found from outside with horizontal rays every 0.05 m up columns across each side.
// A lip is where a face that faces out ends upward and the ray 0.05 m higher passes over it, with a level top
// (normal z >= 0.8) behind it at the lip's height and at least 0.15 m deep, or a level floor up to 1.0 m lower within
// 0.6 m behind it (a railing, parapet or sill); nothing within 1.6 m below the lip 1 m out; and nothing in front of
// it 0.12 m above, out to 1 m. That is ROPE-03, parts 1 and 2, read from the spec, not from the mod.
// Each lip: [lipASL (on the face's top edge), out (unit, horizontal), topASL (the top or floor behind), kind ("top"
// or "floor"), depth behind, side, column].
acc_fnc_lips = {
    params ["_o", ["_cols", 3], ["_sides", [0, 1, 2, 3]], ["_step", 0.05]];
    (boundingBoxReal _o) params ["_mn", "_mx"];
    private _c = getPosASL _o;
    private _out = [];
    {
        private _side = _x;
        // The side's outward direction and its half-length, in the model's frame.
        private _nM = [[0, 1, 0], [1, 0, 0], [0, -1, 0], [-1, 0, 0]] select _side;
        private _tM = [[1, 0, 0], [0, -1, 0], [-1, 0, 0], [0, 1, 0]] select _side;
        private _half = if (_side in [0, 2]) then { (_mx#0 - _mn#0) / 2 } else { (_mx#1 - _mn#1) / 2 };
        private _reach = [(_mx#1 - _mn#1) / 2, (_mx#0 - _mn#0) / 2] select (_side in [1, 3]);
        private _n = (_o vectorModelToWorld _nM); _n set [2, 0]; _n = vectorNormalized _n;
        private _t = (_o vectorModelToWorld _tM); _t set [2, 0]; _t = vectorNormalized _t;
        private _ctrM = [(_mn#0 + _mx#0) / 2, (_mn#1 + _mx#1) / 2, 0];
        private _ctr = _o modelToWorldWorld _ctrM;
        for "_k" from 1 to _cols do {
            private _u = (-1 + 2 * _k / (_cols + 1)) * _half * 0.9;
            private _base = _ctr vectorAdd (_t vectorMultiply _u);
            private _from0 = _base vectorAdd (_n vectorMultiply (_reach + 3));
            private _zLo = ((_o modelToWorldWorld [0, 0, _mn#2])#2) + 0.1; private _zHi = ((_o modelToWorldWorld [0, 0, _mx#2])#2) + 0.3;
            private _prev = [];
            for "_z" from _zLo to _zHi step _step do {
                private _a = [_from0#0, _from0#1, _z];
                private _b = _a vectorAdd (_n vectorMultiply -(2 * _reach + 3));
                private _h = [_a, _b] call acc_fnc_ray;
                private _faceOut = _h isNotEqualTo [] && { ((_h#1) vectorDotProduct _n) > 0.4 } && { abs ((_h#1)#2) < 0.6 };
                if (_prev isNotEqualTo [] && { _h isEqualTo [] || { ((_h#0) distance2D _a) > ((_prev#0) distance2D _a) + 0.5 } }) then {
                    // The face below ended: a candidate lip at the previous height.
                    private _lip = _prev#0;
                    private _in = _n vectorMultiply -1;
                    private _probe = {
                        params ["_d"];
                        private _p = _lip vectorAdd (_in vectorMultiply _d);
                        [_p vectorAdd [0, 0, 1.0], _p vectorAdd [0, 0, -1.2]] call acc_fnc_ray
                    };
                    private _t1 = [0.05] call _probe; private _t2 = [0.15] call _probe;
                    private _kind = "";
                    private _top = [];
                    private _lvl = { params ["_r", "_lo", "_hi"]; _r isNotEqualTo [] && { ((_r#1)#2) >= 0.8 } && { ((_r#0)#2) >= (_lip#2) + _lo } && { ((_r#0)#2) <= (_lip#2) + _hi } };
                    if ([_t1, -0.15, 0.15] call _lvl && { [_t2, -0.15, 0.15] call _lvl }) then { _kind = "top"; _top = _t2#0 } else {
                        for "_d" from 0.1 to 0.6 step 0.05 do {
                            private _f1 = [_d] call _probe; private _f2 = [_d + 0.15] call _probe;
                            if ([_f1, -1.0, -0.02] call _lvl && { [_f2, -1.0, -0.02] call _lvl } && { abs (((_f1#0)#2) - ((_f2#0)#2)) < 0.05 }) exitWith { _kind = "floor"; _top = _f2#0 };
                        };
                    };
                    // How deep the top runs back from the lip (to 3 m).
                    private _depth = 0;
                    if (_kind == "top") then {
                        for "_d" from 0.1 to 3 step 0.1 do {
                            private _r = [_d] call _probe;
                            if !([_r, -0.15, 0.15] call _lvl) exitWith {};
                            _depth = _d;
                        };
                    };
                    private _dropP = _lip vectorAdd (_n vectorMultiply 1.0);
                    private _drop = ([_dropP vectorAdd [0, 0, -0.02], _dropP vectorAdd [0, 0, -1.6]] call acc_fnc_ray) isEqualTo [];
                    private _openA = _lip vectorAdd [0, 0, 0.12];
                    private _open = ([_openA vectorAdd (_n vectorMultiply 0.02), _openA vectorAdd (_n vectorMultiply 1.0)] call acc_fnc_ray) isEqualTo [];
                    if (_kind != "" && { _drop } && { _open }) then { _out pushBack [_lip, _n, _top, _kind, _depth, _side, _k] };
                };
                _prev = if (_faceOut) then { _h } else { [] };
            };
        };
    } forEach _sides;
    _out
};

// ---------------------------------------------------------------- the throw model
// The thrower's own throw, measured from a calibration throw on open ground: in the frame of the thrower's feet and
// heading, the hook flies along s (forward) at height z(s) = a + b s - c s^2, offset l to the right, and its heading
// is d degrees off the thrower's. acc_model = [a, b, c, l, d, vH].
acc_model = [];
// [rows, feetASL, dir] call acc_fnc_fit: the model from a throw's samples, [time, posASL, velocity].
acc_fnc_fit = {
    params ["_rows", "_p0", "_dir"];
    if (count _rows < 4) exitWith { [] };
    private _r = _rows select 2;
    private _v = _r#2;
    private _vH = vectorMagnitude [_v#0, _v#1, 0];
    private _f = _dir call acc_fnc_dirV;
    private _rt = [_f#1, -(_f#0), 0];
    private _rel = (_r#1) vectorDiff _p0;
    private _s = _rel vectorDotProduct _f;
    private _l = _rel vectorDotProduct _rt;
    private _c = acc_g / (2 * _vH * _vH);
    private _b = (_v#2) / _vH + 2 * _c * _s;
    private _a = (_rel#2) - _b * _s + _c * _s * _s;
    private _d = ((([_v] call acc_fnc_az) - _dir) + 540) mod 360 - 180;
    [_a, _b, _c, _l, _d, _vH]
};
// [targetASL, arrival azimuth, mode] call acc_fnc_solve: where the thrower's feet stand and which way they face so
// the hook reaches the target travelling at that azimuth: [feetASL, dir, s]. Mode "top" arrives descending at about
// 25 degrees, "face" at the top of the arc, "far" descending from s = 17 m (beyond 15 m of the origin). The feet stand
// on the terrain where the arc allows it, else on a platform (acc_fnc_platform).
acc_fnc_solve = {
    params ["_T", "_psi", ["_mode", "top"], ["_sFix", -1]];
    acc_model params ["_a", "_b", "_c", "_l", "_d"];
    private _s = switch (_mode) do {
        case "top": { (_b + tan 25) / (2 * _c) };
        case "face": { (_b / (2 * _c)) max 2.5 };
        case "far": { 17 };
        default { _sFix };
    };
    if (_sFix > 0) then { _s = _sFix };
    private _z = _a + _b * _s - _c * _s * _s;
    private _feetZ = (_T#2) - _z;
    private _f = _psi call acc_fnc_dirV;
    private _rt = [_f#1, -(_f#0), 0];
    private _P = (_T vectorDiff (_f vectorMultiply _s)) vectorDiff (_rt vectorMultiply _l);
    private _gz = getTerrainHeightASL _P;
    if (_feetZ < _gz + 0.3) then {
        // Stand on the terrain: the s where the arc's descending side passes the target's height.
        private _dz = (_T#2) - _gz;
        private _disc = _b * _b + 4 * _c * (_a - _dz);
        if (_disc >= 0) then {
            _s = (_b + sqrt _disc) / (2 * _c);
            _P = (_T vectorDiff (_f vectorMultiply _s)) vectorDiff (_rt vectorMultiply _l);
        };
        _feetZ = getTerrainHeightASL _P;
    };
    _P set [2, _feetZ];
    [_P, (_psi - _d + 360) mod 360, _s]
};
// [feetASL, dir] call acc_fnc_platform: a floating platform whose top is at the feet (a 20 ft container), or none where the feet are on the terrain.
acc_platform = objNull;
acc_fnc_platform = {
    params ["_P", "_dir"];
    if (isNull acc_platform) then {
        acc_platform = createVehicle ["Land_Cargo20_military_green_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
        acc_platform enableSimulation false;
    };
    if ((_P#2) < (getTerrainHeightASL _P) + 0.05) exitWith { acc_platform setPosASL [100, 100, -50]; objNull };
    // Centred under the feet; its top is found with a ray and the platform moved so the top is at the feet.
    acc_platform setDir _dir;
    acc_platform setPosASL [_P#0, _P#1, (_P#2) - 1.3];
    private _h = [_P vectorAdd [0, 0, 3], _P vectorAdd [0, 0, -3], player] call acc_fnc_ray;
    if (_h isNotEqualTo []) then { acc_platform setPosASL [_P#0, _P#1, (_P#2) - 1.3 + ((_P#2) - ((_h#0)#2))] };
    acc_platform setDir _dir;
    acc_platform
};

// ---------------------------------------------------------------- one throw
acc_proj = objNull; acc_firedN = 0;
acc_lastThrow = createHashMap;
acc_contact = [];
acc_fnc_firedEH = {
    params ["_u", "_w", "_m", "_mo", "_am", "_mg", "_pr"];
    if (_am != "agh_ammo_hook") exitWith {};
    acc_proj = _pr;
    acc_fired = [time, getPosASL _pr, velocity _pr, _mg];
    acc_firedN = acc_firedN + 1;
    // A malicious-intent check sends its forged report in the frame the hook leaves the hand.
    if (!isNil "acc_onFired") then { private _f = acc_onFired; acc_onFired = nil; [_pr] call _f };
    _pr addEventHandler ["HitPart", {
        if (acc_contact isEqualTo []) then { acc_contact = [time, _this select 3, _this select 1, _this select 5, "HitPart", serverTime] };
    }];
    _pr addEventHandler ["Deflected", {
        if (acc_contact isEqualTo []) then { acc_contact = [time, _this select 1, _this select 3, [0, 0, 1], "Deflected", serverTime] };
    }];
};

// [unit, feetASL, dir, item] call acc_fnc_throw: stands the unit there, throws the item with the game's throw
// (forceWeaponFire, spec/07-tech-stack.md, section 6.5), follows the hook, and waits for the server's decision and
// what it left. Returns a hashmap.
acc_fnc_throw = {
    params ["_u", "_P", "_dir", ["_item", "agh_hook_short"]];
    private _muzzle = ["agh_muzzle_hook_short", "agh_muzzle_hook_long"] select (_item == "agh_hook_long");
    private _R = createHashMap;
    [_P, _dir] call acc_fnc_platform;
    private _stood = false;
    for "_try" from 1 to 3 do {
        _u setVelocity [0, 0, 0];
        _u setPosASL (_P vectorAdd [0, 0, 0.05]);
        _u setDir _dir;
        _u call acc_fnc_settle;
        _stood = ((getPosASL _u) distance _P) < 0.3;
        if (_stood) exitWith {};
    };
    _u setDir _dir;
    private _srv = _u call acc_fnc_serverHasMe;
    _R set ["stood", _stood && _srv];
    _R set ["feet", getPosASL _u];
    // Two of the item, and no other hook, so the throw leaves one and the backpack never fills with hooks taken back.
    _u removeMagazines "agh_hook_short"; _u removeMagazines "agh_hook_long";
    _u addItemToBackpack _item; _u addItemToBackpack _item;
    private _mags0 = { _x == _item } count magazines _u;
    private _nDec0 = count acc_decs;
    private _nSnd0 = count acc_snds;
    private _nUp0 = count acc_ropeUps;
    private _count0 = missionNamespace getVariable ["agh_ropeCount", 0];
    private _holders0 = allMissionObjects "agh_hook_holder";
    acc_proj = objNull; acc_contact = []; acc_fired = []; acc_firedN = 0;
    acc_drawnAt = -1;
    acc_nUp0 = _nUp0;
    private _eh = addMissionEventHandler ["EachFrame", {
        if (acc_drawnAt < 0 && { count acc_ropeUps > acc_nUp0 } && { count ((acc_ropeUps select -1) getVariable ["agh_ropeDrawn", []]) > 1 }) then { acc_drawnAt = time };
    }];
    private _tf = time;
    private _tk = diag_tickTime;
    // Right after a mission starts, and for some seconds after a throw of the same muzzle, the game throws nothing, and
    // a throw asked for then can still come later, as a second hook. So the first throw waits for the game's clock to
    // pass 8 s, a throw waits until 5 s after the last of its muzzle, and it is asked again only after 1 s, up to 8 times.
    [{ time > 8 }, 30] call acc_fnc_poll;
    private _last = acc_lastThrow getOrDefault [_muzzle, -1e9];
    [{ time > _last + 5 }, 8] call acc_fnc_poll;
    private _tries = 0;
    private _thrown = false;
    while { !_thrown && { _tries < 8 } } do {
        _tries = _tries + 1;
        _u selectWeapon _muzzle;
        _u forceWeaponFire [_muzzle, _muzzle];
        _thrown = [{ !isNull acc_proj }, 1] call acc_fnc_poll;
    };
    acc_lastThrow set [_muzzle, time];
    _R set ["tries", _tries];
    _R set ["firedN", acc_firedN];
    _R set ["throwDelay", time - _tf];
    private _rows = [];
    if (_thrown) then {
        private _pr = acc_proj;
        private _end = diag_tickTime + 8;
        waitUntil { if (!isNull _pr) then { _rows pushBack [time, getPosASL _pr, velocity _pr] }; isNull _pr || { diag_tickTime > _end } };
    };
    _R set ["thrown", _thrown];
    _R set ["rows", _rows];
    _R set ["fired", acc_fired];
    _R set ["magsLeft", ({ _x == _item } count magazines _u) == _mags0 - 1];
    _R set ["contact", acc_contact];
    private _decided = [{ (acc_decs select [_nDec0]) findIf { (_x#1) isEqualTo _u } >= 0 }, 6] call acc_fnc_poll;
    private _dec = if (_decided) then { (acc_decs select [_nDec0]) select ((acc_decs select [_nDec0]) findIf { (_x#1) isEqualTo _u }) } else { [] };
    _R set ["dec", _dec];
    private _res = _dec param [3, "none"];
    _R set ["result", _res];
    if (_res == "catch") then {
        [{ acc_drawnAt >= 0 }, 3] call acc_fnc_poll;
        private _a = if (count acc_ropeUps > _nUp0) then { acc_ropeUps select -1 } else { objNull };
        _R set ["anchor", _a];
        _R set ["drawnAt", acc_drawnAt];
        [{ (missionNamespace getVariable ["agh_ropeCount", 0]) > _count0 }, 3] call acc_fnc_poll;
    } else {
        _R set ["anchor", objNull];
        if (_res == "miss") then {
            private _cp = acc_contact param [1, (_rows param [count _rows - 1, [0, [0, 0, 0]]]) select 1];
            [{ (allMissionObjects "agh_hook_holder") findIf { !(_x in _holders0) } >= 0 }, 3] call acc_fnc_poll;
            private _new = (allMissionObjects "agh_hook_holder") select { !(_x in _holders0) };
            _R set ["holder", _new param [0, objNull]];
            _R set ["holders", count _new];
        };
    };
    removeMissionEventHandler ["EachFrame", _eh];
    // The game's clock stands still while the machine's display is disconnected (acceptance/README.md): such a run is rerun.
    if ((diag_tickTime - _tk) > 4 && { (time - _tf) < 0.5 }) then { acc_clockStopped = true; diag_log text format ["AGH_INFO|clock|stood still: %1 s real, %2 s game", diag_tickTime - _tk, time - _tf] };
    // Sounds of this decision: those raised after the throw (they come with the decision, the same frame on the server).
    [{ count acc_snds > _nSnd0 }, 2] call acc_fnc_poll;
    _R set ["sounds", acc_snds select [_nSnd0]];
    _R set ["countBefore", _count0];
    _R set ["countAfter", missionNamespace getVariable ["agh_ropeCount", 0]];
    _R set ["ups", count acc_ropeUps - _nUp0];
    _R
};

// [contact, target] call acc_fnc_onTarget: the hook's first contact lies within 0.5 m of the point aimed at.
acc_fnc_onTarget = { params ["_R", "_T"]; private _c = _R get "contact"; _c isNotEqualTo [] && { ((_c#1) distance _T) <= 0.5 } };
acc_fnc_f2 = { _this toFixed 2 };
acc_fnc_v2 = { _this apply { _x toFixed 2 } };

// ---------------------------------------------------------------- the rope a catch left
// [anchor, lip, out, feetASL] call acc_fnc_hangs: ROPE-01 and FB-01 for this machine's drawn rope (agh_ropeDrawn,
// spec/07-tech-stack.md, section 6.4): the anchor on the lip (within 0.6 m of the lip's line across the ground, and at most the catch height, 1.0 m, above or below it, as a railing or parapet up to that height is the lip a hook takes, ROPE-03 part 1),
// facing out over the drop (agh_facing within 75 degrees of the face's outward direction: a throw from 45 degrees to one side faces its rope toward that side), the drawn top
// within 1 m of the anchor, every point more than 0.5 m above the ground within 1 m across of the line straight down
// from the top, the lowest point on the ground, none near the map origin, and the coil (the points on the ground) on
// the thrower's side of the line. Returns [hangsOk, coilOk, detail].
acc_fnc_hangs = {
    params ["_a", "_lip", "_n", "_feet"];
    private _pts = _a getVariable ["agh_ropeDrawn", []];
    private _ap = getPosASL _a;
    private _t = [_n#1, -(_n#0), 0];
    private _rel = _ap vectorDiff _lip;
    private _offLine = abs (_rel vectorDotProduct _n);
    private _dz = abs (_rel#2);
    private _fa = _a getVariable ["agh_facing", -1];
    private _faOff = abs (((_fa - ([_n] call acc_fnc_az)) + 540) mod 360 - 180);
    private _top = _pts param [0, [0, 0, 0]];
    private _across = 0; private _low = 1e9; private _coil = [];
    {
        private _gz = getTerrainHeightASL _x;
        if ((_x#2) > _gz + 0.5) then { _across = _across max (_x distance2D _top) } else { _coil pushBack _x };
        _low = _low min ((_x#2) - _gz);
    } forEach _pts;
    private _origin = { ((_x#0) ^ 2 + (_x#1) ^ 2) < 10000 } count _pts;
    // Where the rope ends and what is there: ROPE-01 has it run down to the ground, through what sticks out below the lip.
    private _bot = _a getVariable ["agh_bottomASL", [0, 0, 0]];
    // The first surface under the bottom that is not the drawn rope itself.
    private _hits = lineIntersectsSurfaces [_bot vectorAdd [0, 0, 0.3], _bot vectorAdd [0, 0, -0.5], objNull, objNull, true, 6, "GEOM", "VIEW"];
    private _hi = _hits findIf { isNull (_x#2) || { !("rope.p3d" in ((getModelInfo (_x#2)) select 0)) } };
    private _botOn = if (_hi < 0) then { "nothing" } else { private _o = (_hits#_hi)#2; if (isNull _o) then { "terrain" } else { (typeOf _o) + "|" + ((getModelInfo _o) select 0) } };
    private _botAbove = (_bot#2) - (getTerrainHeightASL _bot);
    private _hang = count _pts > 1 && { _offLine <= 0.6 } && { _dz <= 1.05 } && { _faOff <= 75 } && { (_top distance _ap) <= 1 } && { _across <= 1 } && { abs _low <= 0.3 } && { _origin == 0 };
    private _side = 0;
    if (_coil isNotEqualTo []) then {
        private _cc = [0, 0, 0]; { _cc = _cc vectorAdd _x } forEach _coil; _cc = _cc vectorMultiply (1 / count _coil);
        private _b = [_top#0, _top#1, 0]; private _toMe = [(_feet#0) - (_b#0), (_feet#1) - (_b#1), 0];
        _side = ([(_cc#0) - (_b#0), (_cc#1) - (_b#1), 0] vectorDotProduct (vectorNormalized _toMe));
    };
    private _coilOk = _coil isNotEqualTo [] && { _side > 0 };
    [_hang, _coilOk, format ["points=%1 anchorOffLip=%2 anchorDz=%3 facingOff=%4 topToAnchor=%5 worstAcross=%6 lowestAboveGround=%7 atOrigin=%8 coilPoints=%9 coilTowardThrower=%10 bottomAboveTerrain=%11 bottomOn=%12",
        count _pts, _offLine toFixed 2, _dz toFixed 2, _faOff toFixed 1, (_top distance _ap) toFixed 2, _across toFixed 2, _low toFixed 2, _origin, count _coil, _side toFixed 2, _botAbove toFixed 2, _botOn]]
};

// ---------------------------------------------------------------- the same rope on every machine (US-001-2)
// The thrower asks (acc_cmpQ [label, anchors]); the server answers with its rope for each anchor (acc_cmpA, its pose
// through [anchor] call agh_fnc_ropeHands, spec/07-tech-stack.md, section 6.5); every machine with a player compares its own agh_ropeDrawn
// (within 1 m both ways, up to 3 s to agree), logs US-001-2 and acknowledges (acc_cmpAck_<machine>).
if (isServer && { isNil "acc_cmpRegistered" }) then {
    acc_cmpRegistered = true;
    "acc_cmpQ" addPublicVariableEventHandler {
        (_this select 1) params ["_label", "_as"];
        acc_cmpA = [_label, _as apply { [_x, [_x, [_x] call agh_fnc_ropeHands] call agh_fnc_ropePose] }];
        publicVariable "acc_cmpA";
    };
};
acc_fnc_cmp = {
    params ["_label", "_pairs"];
    private _worst = 0; private _bad = []; private _t0 = diag_tickTime;
    {
        _x params ["_a", "_srv"];
        private _ok = false; private _d = "";
        private _end = diag_tickTime + 3;
        while { true } do {
            private _pts = if (isNull _a) then { [] } else { _a getVariable ["agh_ropeDrawn", []] };
            private _o1 = if (count _pts > 1 && { count _srv > 1 }) then { [_pts, _srv] call acc_fnc_ropeOff } else { 1e9 };
            private _o2 = if (count _pts > 1 && { count _srv > 1 }) then { [_srv, _pts] call acc_fnc_ropeOff } else { 1e9 };
            _ok = _o1 <= 1 && { _o2 <= 1 };
            _d = format ["%1/%2", _o1 toFixed 3, _o2 toFixed 3];
            if (_ok || { diag_tickTime > _end }) exitWith {};
            uiSleep 0.1;
        };
        if (!_ok) then { _bad pushBack [_forEachIndex, _d] };
    } forEach _pairs;
    ["US-001-2", _bad isEqualTo [], format ["samePlace %1 ropes=%2 notAlike=%3 seconds=%4", _label, count _pairs, _bad, (diag_tickTime - _t0) toFixed 2]] call acc_fnc_log;
    missionNamespace setVariable ["acc_cmpAck_" + acc_machine, _label];
    if (isMultiplayer) then { publicVariable ("acc_cmpAck_" + acc_machine) };
};
if (hasInterface && { isNil "acc_cmpARegistered" }) then {
    acc_cmpARegistered = true;
    "acc_cmpA" addPublicVariableEventHandler { (_this select 1) spawn acc_fnc_cmp };
};
// [label, anchors, machines] call acc_fnc_cmpAll, on the thrower's machine: polls until each machine has compared (6 s + 1 s a rope).
acc_fnc_cmpAll = {
    params ["_label", "_as", "_machines"];
    if (isMultiplayer) then { acc_cmpQ = [_label, _as]; publicVariableServer "acc_cmpQ" } else {
        [_label, _as apply { [_x, [_x, [_x] call agh_fnc_ropeHands] call agh_fnc_ropePose] }] spawn acc_fnc_cmp;
    };
    [{ (_machines findIf { (missionNamespace getVariable ["acc_cmpAck_" + _x, ""]) != _label }) < 0 }, 6 + count _as] call acc_fnc_poll
};
