// @check US-001 A hook thrown at a roof's edge catches, clings once and leaves a taut rope down the face within a second, and in every frame of a throw and a shot p1 sees one hook with one rope behind it
// @tags acceptance acceptance-m01 US-001 US-076 ROPE-11 THR-01 THR-03 FB-01 FB-02 ROPE-08 M17-001 M06-015 M06-005 M01-006
// @setups sp-cba
// @timeout 240
//
// US-001 criteria 1 to 4 and US-076 criteria 1, 2, 3 and 6. Three hooks fly: a throw onto a roof's edge, a shot onto
// it, and a throw at open ground past the short rope's length. Each is read in every frame p1's
// machine draws (M17's "oneWatch" and "catchWatch"): one hook shows, never two or none, within 0.3 m of where its
// rope is drawn to start; it flies in to within 0.5 m of where it touched before the hook on the lip shows; and the loose rope
// and the laid one are never both there, nor both gone, for more than 0.1 s. On open ground the hook lies still where
// it touches and its rope is laid at once (THR-03, FB-01): the fallen hook by itself shows for some frames before the
// laid rope's hook, or for none where the rope is up before the hook in flight has come in. Both keep the promise.

private _m14 = call skd_lib_acceptance_m14;
[["agh_gunhook_short"], ["agh_gun"]] call (_m14 get "begin");
{ ["server", _x] call skd_fnc_record } forEach ["agh_soundPlayed", "agh_ropeLaid"];
private _g = getTerrainHeightASL [100, 118];
private _box = [100, 130, _g] call (_m14 get "block");

{
    [_x select 0, {
        params ["_what", "_item", "_aim", "_stand", "_decision", "_kinds"];
        private _m14 = call skd_lib_acceptance_m14;
        private _m17 = call skd_lib_acceptance_m17;
        private _block = objNull;
        if (_stand isEqualTo []) then { _block = (["p1", _aim, 180, 6, 1.5] call ((call skd_lib_acceptance_m01) get "stand")) select 1 } else { [_stand] call (_m17 get "standAt") };
        if (_item isEqualTo "agh_gunhook_short") then { call (_m17 get "load") };
        private _count = ["server", { missionNamespace getVariable ["agh_ropeCount", 0] }] call skd_fnc_on;
        private _clings = count (["server", "agh_soundPlayed"] call skd_fnc_events);
        private _laid = count (["server", "agh_ropeLaid"] call skd_fnc_events);
        private _seen = count (["server", "agh_decided"] call skd_fnc_events);
        private _before = call (_m14 get "ropes");
        ["p1", { [12] call ((call skd_lib_acceptance_m17) get "oneWatch"); [_this select 0, 14] call ((call skd_lib_acceptance_m17) get "catchWatch") }, [_aim]] call skd_fnc_on;
        private _shot = if (_item isEqualTo "agh_gunhook_short") then { [_aim] call (_m17 get "fire") } else { ([_item, _aim] call (_m14 get "thrown")) select 0 };
        private _dec = [_seen, 25] call ((call skd_lib_acceptance_m01) get "decided");
        private _a = [_before] call (_m14 get "newRope");
        if (!isNull _block) then { deleteVehicle _block };
        [_dec select 2, "==", _decision, format ["%1: the server decides %2", _what, _decision]] call skd_fnc_expect;

        // The rope, the sound, the count and the inventory.
        private _r = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
        private _touch = (_shot select 1) select 2;
        private _sounds = ((["server", "agh_soundPlayed"] call skd_fnc_events) select [_clings, 100]) apply { _x get "args" };
        ["the sounds; the shot", [_sounds, _shot]] call skd_fnc_evidence;
        [_sounds apply { toLower (_x select 0) }, "==", ["agh_snd_cling"], format ["%1: the hook clings once, and makes no other sound of the mod's", _what]] call skd_fnc_expect;
        [((_sounds select 0) select 1) distance _touch, "<", 1.5, format ["%1: it clings where it hits", _what]] call skd_fnc_expect;
        private _took = (((["server", "agh_ropeLaid"] call skd_fnc_events) select _laid) get "args") select 1;
        [_took, "<=", 1, format ["%1: the rope is up within a second", _what]] call skd_fnc_expect;
        ["server", { missionNamespace getVariable ["agh_ropeCount", 0] }, "==", _count + 1, format ["%1: the server's rope count is one higher", _what], 5] call skd_fnc_expectOn;
        ["p1", { (_this select 0) in (magazines player + [handgunMagazine player param [0, ""]]) }, "==", false, format ["%1: the hook has left the inventory", _what], 5, [_item]] call skd_fnc_expectOn;
        if (_decision isEqualTo "catch") then {
            [count (_r select 2), "==", 1, format ["%1: the rope hangs down the face in one part", _what]] call skd_fnc_expect;
            private _p = (_r select 2) select 0;
            [((_p select 0) select 2) - ((_p select 1) select 2), ">", 8.4, format ["%1: from the lip to the ground", _what]] call skd_fnc_expect;
            private _end = (_r select 1) select (count (_r select 1) - 1);
            [_end select 1, "<", 124.8, format ["%1: its spare length lies on the thrower's side", _what]] call skd_fnc_expect;
        } else {
            private _far = _touch distance2D ((_shot select 0) select 1);
            [_far, ">", 16, format ["%1: the 15 m rope does not shorten the throw", _what]] call skd_fnc_expect;
        };
        ["p1", { player getVariable ["agh_onRope", objNull] }, "==", objNull, format ["%1: p1 is tied to nothing", _what], 2] call skd_fnc_expectOn;

        // What p1 saw.
        ["p1", { isNil "acc_m17_oneEh" && { isNil "acc_m17_catchEh" } }, "the frames of the hook are over", 25] call skd_fnc_waitUntil;
        private _one = createHashMapFromArray (["p1", { call ((call skd_lib_acceptance_m17) get "oneRead") }] call skd_fnc_on);
        private _two = createHashMapFromArray (["p1", { call ((call skd_lib_acceptance_m17) get "catchRead") }] call skd_fnc_on);
        ["one hook a frame", ["p1", { call ((call skd_lib_acceptance_m17) get "oneRead") }] call skd_fnc_on] call skd_fnc_evidence;
        ["one rope a frame", ["p1", { call ((call skd_lib_acceptance_m17) get "catchRead") }] call skd_fnc_on] call skd_fnc_evidence;
        [_one get "not1", "==", [], format ["%1: every frame shows one hook", _what]] call skd_fnc_expect;
        [(_one get "kinds") in _kinds, "==", true, format ["%1: the hook is seen in flight, and then as it stays: %2, one of %3", _what, _one get "kinds", _kinds]] call skd_fnc_expect;
        [_one get "early", "==", 0, format ["%1: nothing but the hook in flight shows before the touch", _what]] call skd_fnc_expect;
        [_one get "apart", "<=", 0.3, format ["%1: the hook in flight is joined to its rope in every frame", _what]] call skd_fnc_expect;
        [_one get "short", "<=", 0.5, format ["%1: the hook flies in to where it touched", _what]] call skd_fnc_expect;
        [_two get "bothFor", "<=", 0.1, format ["%1: never two ropes for more than 0.1 s", _what]] call skd_fnc_expect;
        [_two get "neitherFor", "<=", 0.1, format ["%1: never no rope for more than 0.1 s", _what]] call skd_fnc_expect;
        call (_m14 get "clean");
    }, _x] call skd_fnc_step;
} forEach [
    ["a throw at a roof's edge", "agh_hook_short", [100, 125.05, _g + 8.9], [], "catch", [["fly", "lip"]]],
    ["a shot at a roof's edge", "agh_gunhook_short", [100, 124.75, _g + 8.7], [100, 114, _g], "catch", [["fly", "lip"]]],
    ["a throw at open ground", "agh_hook_short", [100, 81, _g], [100, 100, _g], "rest", [["fly", "missed", "lip"], ["fly", "lip"]]]
];

["the loose rope's end holds nothing", {
    private _r = ["server", {
        private _e = createVehicle ["agh_loose_end", [140, 140, 0], [], 0, "CAN_COLLIDE"];
        private _o = [maxLoad _e, ["30Rnd_65x39_caseless_mag", "arifle_MX_F", "FirstAidKit", "B_AssaultPack_khk"] apply { _e canAdd _x }];
        deleteVehicle _e;
        _o
    }] call skd_fnc_on;
    [_r, "==", [0, [false, false, false, false]], "the hidden end of the loose rope takes no magazine, weapon, item or backpack"] call skd_fnc_expect;
}] call skd_fnc_step;
