// @check ITM-04 The gun hooks, short and long, are magazines of one of the grapple gun alone, with names and pictures of their own apart from the thrown hooks, the weights and rope versions of ITM-02, shown in the Arsenal, and never throwables
// @tags acceptance acceptance-m17 ITM-04 ITM-01 ITM-02 ITM-03 US-015 US-028 US-038
// @setups sp-cba
// @timeout 120
//
// ITM-04 with ITM-01 to ITM-03 for the gun hooks, US-015 criterion 1, US-028 criterion 3 ("my
// throwables never list a gun hook") and US-038 criterion 1, read from the contract's names
// (spec/07-tech-stack.md, sections 2 and 6.1; docs/grapple-gun.md, "The gun's classes"):
// 1. agh_gunhook_short and agh_gunhook_long are in CfgMagazines, public (scope 2, so the Arsenal
//    lists them among the gun's magazines), of one round of agh_ammo_hook, agh_version "short" and
//    "long", mass 35 and 66 (section 2, "Weights"), display names "Grapple gun hook (15 m)" and
//    "Grapple gun hook (30 m)", unlike the thrown hooks' names; each picture the mod's own, one
//    the game finds, and unlike either thrown hook's picture; where one lies in the world it shows
//    the thrown hook's model (ITM-04: "on the ground a gun hook looks like the thrown hook").
// 2. Of no muzzle of the game's Throw: no muzzle of CfgWeapons >> Throw lists a gun hook, by its
//    magazines, its magazine wells or the game's compatibleMagazines. ACE's throwable selection
//    takes its throwables from Throw's muzzles, so this holds it too
//    (tests/acceptance/docs/m17-suite.md, "The gun hooks").
// 3. Of the grapple gun alone: no public weapon of CfgWeapons but agh_gun has a gun hook among its
//    compatible magazines, and no magazine well of CfgMagazineWells names one.
// 4. On p1, the gun loaded with the short gun hook by the game's reload and the long one carried,
//    no thrown hook: the game's throwable (currentThrowable) is none, and no gun hook shows as
//    loaded anywhere but in agh_gun (magazinesAmmoFull). With a short thrown hook carried too, the
//    throwable is the thrown hook, never a gun hook.

private _m17 = call skd_lib_acceptance_m17;
[[]] call (_m17 get "begin");

["the gun hooks' classes", {
    private _r = ["p1", {
        private _own = {
            params ["_path", "_ext"];
            private _p = toLower _path;
            if ((_p select [0, 1]) isEqualTo "\") then { _p = _p select [1] };
            if !((_p select [count _p - 4]) isEqualTo _ext) then { _p = _p + _ext };
            [_p, (_p select [0, 13]) isEqualTo "z\agh\addons\", fileExists _p]
        };
        // A path as the game finds it: lower case, no leading backslash, with its extension.
        private _norm = { params ["_path", "_ext"]; ([_path, _ext] call _own) select 0 };
        private _thrown = ["agh_hook_short", "agh_hook_long"] apply { private _c = configFile >> "CfgMagazines" >> _x; [getText (_c >> "displayName"), [getText (_c >> "picture"), ".paa"] call _norm, [getText (_c >> "model"), ".p3d"] call _norm] };
        [_thrown, ["agh_gunhook_short", "agh_gunhook_long"] apply {
            private _c = configFile >> "CfgMagazines" >> _x;
            [_x, isClass _c, getNumber (_c >> "scope"), getNumber (_c >> "count"), getText (_c >> "ammo"), getText (_c >> "agh_version"), getNumber (_c >> "mass"), getText (_c >> "displayName"), [getText (_c >> "picture"), ".paa"] call _norm, [getText (_c >> "picture"), ".paa"] call _own, [getText (_c >> "model"), ".p3d"] call _norm]
        }]
    }] call skd_fnc_on;
    ["the thrown hooks [name, picture, model]; the gun hooks [class, in the config, scope, count, ammo, agh_version, mass, name, picture, [picture, the mod's own, found], model]", _r] call skd_fnc_evidence;
    _r params ["_thrown", "_gun"];
    {
        _x params ["_class", "_is", "_scope", "_count", "_ammo", "_version", "_mass", "_name", "_pic", "_picOwn", "_model"];
        private _want = [["short", 35, "Grapple gun hook (15 m)"], ["long", 66, "Grapple gun hook (30 m)"]] select _forEachIndex;
        [_is, "==", true, format ["%1 is in CfgMagazines", _class]] call skd_fnc_expect;
        [_scope, "==", 2, format ["%1 is public, shown in the Arsenal", _class]] call skd_fnc_expect;
        [[_count, _ammo], "==", [1, "agh_ammo_hook"], format ["%1 is a magazine of one agh_ammo_hook", _class]] call skd_fnc_expect;
        [_version, "==", _want select 0, format ["%1 is the %2 version", _class, _want select 0]] call skd_fnc_expect;
        [_mass, "==", _want select 1, format ["%1 weighs mass %2", _class, _want select 1]] call skd_fnc_expect;
        [_name, "==", _want select 2, format ["%1's name says it is the gun's and its version", _class]] call skd_fnc_expect;
        [_name in (_thrown apply { _x select 0 }), "==", false, format ["%1's name is not a thrown hook's", _class]] call skd_fnc_expect;
        [[_picOwn select 1, _picOwn select 2], "==", [true, true], format ["%1's picture %2 is the mod's own and the game finds it", _class, _picOwn select 0]] call skd_fnc_expect;
        [_pic in (_thrown apply { _x select 1 }), "==", false, format ["%1's picture is not a thrown hook's", _class]] call skd_fnc_expect;
        [_model, "==", (_thrown select 0) select 2, format ["%1 lies in the world as the thrown hook's model", _class]] call skd_fnc_expect;
    } forEach _gun;
    [((_gun select 0) select 8) isEqualTo ((_gun select 1) select 8), "==", false, "the short and the long gun hook have pictures of their own"] call skd_fnc_expect;
}] call skd_fnc_step;

["no muzzle of Throw throws a gun hook", {
    private _r = ["p1", {
        private _gun = ["agh_gunhook_short", "agh_gunhook_long"];
        private _w = configFile >> "CfgWeapons" >> "Throw";
        private _out = [];
        {
            private _m = _w >> _x;
            private _mags = (getArray (_m >> "magazines")) + (compatibleMagazines ["Throw", _x]);
            private _wells = getArray (_m >> "magazineWell");
            {
                private _well = configFile >> "CfgMagazineWells" >> _x;
                { _mags append (getArray _x) } forEach (configProperties [_well, "isArray _x", true]);
            } forEach _wells;
            private _hit = (_mags apply { toLower _x }) select { _x in _gun };
            if (_hit isNotEqualTo []) then { _out pushBack [_x, _hit] };
        } forEach (getArray (_w >> "muzzles"));
        [count getArray (_w >> "muzzles"), _out]
    }] call skd_fnc_on;
    ["Throw: [muzzles read, muzzles that list a gun hook [muzzle, gun hooks]]", _r] call skd_fnc_evidence;
    [_r select 0, ">", 0, "Throw's muzzles are read"] call skd_fnc_expect;
    [_r select 1, "==", [], "no muzzle of Throw lists a gun hook"] call skd_fnc_expect;
}] call skd_fnc_step;

["the gun hooks are the grapple gun's alone", {
    private _r = ["p1", {
        private _gun = ["agh_gunhook_short", "agh_gunhook_long"];
        private _weapons = ("getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgWeapons")) apply { configName _x };
        private _out = [];
        {
            private _hit = ((compatibleMagazines _x) apply { toLower _x }) select { _x in _gun };
            if (_hit isNotEqualTo [] && { (toLower _x) isNotEqualTo "agh_gun" }) then { _out pushBack [_x, _hit] };
        } forEach _weapons;
        private _wells = [];
        {
            private _well = configName _x;
            {
                private _hit = ((getArray _x) apply { toLower _x }) select { _x in _gun };
                if (_hit isNotEqualTo []) then { _wells pushBack [_well, configName _x, _hit] };
            } forEach (configProperties [_x, "isArray _x", true]);
        } forEach ("true" configClasses (configFile >> "CfgMagazineWells"));
        [count _weapons, _out, _wells]
    }] call skd_fnc_on;
    ["[public weapons read, other weapons that take a gun hook [weapon, gun hooks], magazine wells that name one [well, entry, gun hooks]]", _r] call skd_fnc_evidence;
    [_r select 0, ">", 100, "the public weapons are read"] call skd_fnc_expect;
    [_r select 1, "==", [], "no weapon but agh_gun takes a gun hook"] call skd_fnc_expect;
    [_r select 2, "==", [], "no magazine well names a gun hook"] call skd_fnc_expect;
}] call skd_fnc_step;

["a gun hook carried or loaded is never a throwable", {
    private _m17 = call skd_lib_acceptance_m17;
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    private _in = call (_m17 get "load");
    [_in, "==", ["agh_gunhook_short"], "the game's reload loads the short gun hook"] call skd_fnc_expect;
    ["p1", { player addMagazine "agh_gunhook_long"; true }] call skd_fnc_on;
    // The throwable selection takes a magazine added in a frame a frame later (M01's "throw").
    private _f = ["p1", { diag_frameNo }] call skd_fnc_on;
    ["p1", { diag_frameNo > (_this select 0) + 2 }, "two frames pass", 5, [_f]] call skd_fnc_waitUntil;
    private _r = ["p1", { [currentThrowable player, magazinesAmmoFull player, handgunMagazine player] }] call skd_fnc_on;
    ["gun hooks alone: [currentThrowable, magazinesAmmoFull, the gun's magazine]", _r] call skd_fnc_evidence;
    [_r select 0, "==", [], "with gun hooks alone p1 has no throwable"] call skd_fnc_expect;
    private _loose = (_r select 1) select { ((_x select 0) in ["agh_gunhook_short", "agh_gunhook_long"]) && { _x select 2 } && { (_x select 4) isNotEqualTo "agh_gun" } };
    [_loose, "==", [], "no gun hook shows as loaded anywhere but in the gun"] call skd_fnc_expect;
    ["p1", { player addMagazine "agh_hook_short"; true }] call skd_fnc_on;
    _f = ["p1", { diag_frameNo }] call skd_fnc_on;
    ["p1", { diag_frameNo > (_this select 0) + 2 }, "two frames pass", 5, [_f]] call skd_fnc_waitUntil;
    private _t = ["p1", { currentThrowable player }] call skd_fnc_on;
    ["with a thrown hook too: currentThrowable", _t] call skd_fnc_evidence;
    [_t param [0, ""], "==", "agh_hook_short", "with a thrown hook carried too, the throwable is the thrown hook"] call skd_fnc_expect;
}] call skd_fnc_step;
