// @check US-028-4 On the line the rider cannot drop the gun; a gun dropped off the line while its hook is out reels in, and whoever takes it up can fire it once the hook is back
// @tags acceptance acceptance-m04 US-028 GUN-03 ITM-04
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-028 criterion 4 and GUN-03. On the line p1 opens its inventory, the way a player drops or
// hands over a weapon (the engine's "Gear" action): no inventory display (602) opens within 2 s,
// the gun stays in p1's handgun slot and p1 on the line (docs/grapple-gun.md, "One hook": the
// inventory does not open on the line). Off the line, p1 fires past the range and, while the hook
// is out, drops the gun into a weapon holder at its feet with the engine's "DropWeapon" action.
// The other (p2, or a soldier local to p1's machine, M03's "other") takes it up with "TakeWeapon":
// the server has the other's gun REELING until the hook is back and then LOADED, the other's
// machine one round in it, and the other fires it: its hook leaves the muzzle.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
private _unit = ["p1"] call skd_fnc_player;

["on the line the inventory does not open and the gun stays", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ([_top, _fy] call (_m4 get "onLine")) params ["_line"];
    ["p1", { player action ["Gear", player]; true }] call skd_fnc_on;
    private _opened = ["p1", { !isNull (findDisplay 602) }, "the inventory opens", 2] call skd_fnc_tryWaitUntil;
    ["p1", { if (!isNull (findDisplay 602)) then { (findDisplay 602) closeDisplay 2 }; true }] call skd_fnc_on;
    private _after = ["p1", { [handgunWeapon player, player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull]] }] call skd_fnc_on;
    ["the inventory opened on the line; [handgun, climb state, on]", [_opened, _after]] call skd_fnc_evidence;
    [_opened, "==", false, "on the line the inventory does not open, so the gun cannot be dropped or handed over"] call skd_fnc_expect;
    [_after, "==", ["agh_gun", "HOLDING", _line], "the gun stays in p1's hands and p1 on the line"] call skd_fnc_expect;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 rides down off the line", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", _unit] call (_m4 get "loaded");
}, [_top, _fy, _unit]] call skd_fnc_step;

["a gun dropped with its hook out reels in for whoever takes it up, who can fire it", {
    params ["_top", "_fy", "_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    ([] call ((call skd_lib_acceptance_m03) get "other")) params ["_who", "_other"];
    [_who, { params ["_u"]; removeAllWeapons _u; true }, [_other]] call skd_fnc_on;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_other]] call skd_fnc_on;
    // The engine passes over a drop asked for while the unit's last action plays out, as a
    // player's second click does, and deletes an empty weapon holder, so a drop asked into a
    // holder made a moment before can find it gone. The drop is asked while the hook is out, once
    // the last put-down has played out, into a holder made in the same frame where the last one is
    // gone; where the hook is back first, p1 fires again, up to three shots. Each ask is noted:
    // [tick, gun state, animation, a new holder made].
    [{ { if (!isNull _x) then { deleteVehicle _x } } forEach (missionNamespace getVariable ["acc_m04_holders", []]) }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { acc_m04_holders = []; acc_m04_wh = objNull; true }] call skd_fnc_on;
    private _dropped = false;
    private _tries = [];
    for "_i" from 1 to 3 do {
        if (_dropped) exitWith {};
        if (_i > 1) then { ["p1", _unit] call (_m4 get "loaded") };
        [_top, _fy] call (_m4 get "skyShot");
        ["p1", { (player getVariable ["agh_gunState", ""]) in ["HOOK_OUT", "REELING"] }, "p1 reads the hook out", 5] call skd_fnc_waitUntil;
        ["p1", { acc_m04_dropAt = 0; acc_m04_drops = []; true }] call skd_fnc_on;
        ["p1", {
            private _done = !isNull acc_m04_wh && { "agh_gun" in weaponCargo acc_m04_wh } && { !("agh_gun" in weapons player) };
            private _gs = player getVariable ["agh_gunState", ""];
            if (!_done && { _gs in ["HOOK_OUT", "REELING"] } && { diag_tickTime > acc_m04_dropAt + 1 } && { !("putdown" in toLower animationState player) }) then {
                private _new = isNull acc_m04_wh;
                if (_new) then {
                    private _p = player modelToWorld [0, 1, 0];
                    acc_m04_wh = createVehicle ["GroundWeaponHolder", [_p select 0, _p select 1, 0], [], 0, "CAN_COLLIDE"];
                    acc_m04_holders pushBack acc_m04_wh;
                };
                acc_m04_dropAt = diag_tickTime;
                acc_m04_drops pushBack [diag_tickTime, _gs, animationState player, _new];
                player action ["DropWeapon", acc_m04_wh, "agh_gun"];
            };
            _done || { _gs isEqualTo "LOADED" && { acc_m04_dropAt > 0 } }
        }, "p1 drops the gun into the holder, or the hook is back first", 15] call skd_fnc_tryWaitUntil;
        _dropped = ["p1", { !isNull acc_m04_wh && { "agh_gun" in weaponCargo acc_m04_wh } && { !("agh_gun" in weapons player) } }] call skd_fnc_on;
        _tries pushBack (["p1", { acc_m04_drops }] call skd_fnc_on);
    };
    private _wh = ["p1", { netId acc_m04_wh }] call skd_fnc_on;
    [{ { private _o = objectFromNetId _x; if (!isNull _o) then { deleteVehicle _o } } forEach _this }, [_wh], "server"] call skd_fnc_cleanup;
    ["the drops asked, by shot: [tick, gun state, animation, a new holder made]", _tries] call skd_fnc_evidence;
    ["p1 after the drop: [weapons, the holder's weapons, gun state, animation]", ["p1", { [weapons player, weaponCargo acc_m04_wh, player getVariable ["agh_gunState", ""], animationState player] }] call skd_fnc_on] call skd_fnc_evidence;
    [_dropped, "==", true, "p1 drops the gun into the holder while its hook is out, within three shots (the check's staging)"] call skd_fnc_expect;
    private _at = ["p1", { getPosASL objectFromNetId (_this select 0) }, [_wh]] call skd_fnc_on;
    if (_who isEqualTo "p1") then {
        ["p1", { params ["_u", "_at"]; _u setVelocity [0, 0, 0]; _u setPosASL (_at vectorAdd [0.8, 0, 0]); true }, [_other, _at]] call skd_fnc_on;
    } else {
        [_who, (_at vectorAdd [0.8, 0, 0]), 0] call skd_fnc_place;
    };
    [_who, { params ["_u", "_id"]; _u action ["TakeWeapon", objectFromNetId _id, "agh_gun"]; true }, [_other, _wh]] call skd_fnc_on;
    [_who, { "agh_gun" in weapons (_this select 0) }, "the other takes the gun up", 15, [_other]] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, "the server has the other's gun LOADED once the hook is back", 15, [_other]] call skd_fnc_waitUntil;
    private _gs = ["server", { (call ((call skd_lib_acceptance_m04) get "gsStop")) select 0 }] call skd_fnc_on;
    ["the other's gun states on the server from before it took the gun up", _gs] call skd_fnc_evidence;
    private _states = (_gs apply { _x select 1 }) select { _x isNotEqualTo "" };
    [_states select [0, 2], "==", ["REELING", "LOADED"], "the gun the other takes up with its hook out is REELING, then LOADED"] call skd_fnc_expect;
    [_who, _other] call (_m4 get "loaded");
    private _shot = [_who, _other, (["server", { getPosASL (_this select 0) }, [_other]] call skd_fnc_on) vectorAdd [0, -25, 46.5]] call (_m4 get "fire");
    ["the other's shot", _shot] call skd_fnc_evidence;
    [((_shot select 0) select 3), "==", "agh_gun_hook", "the other fires the gun"] call skd_fnc_expect;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, "the other's hook comes back", 20, [_other]] call skd_fnc_waitUntil;
}, [_top, _fy, _unit]] call skd_fnc_step;
