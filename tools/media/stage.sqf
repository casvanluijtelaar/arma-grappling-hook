// SPDX-License-Identifier: GPL-2.0-or-later
// The helpers of the media scenes (docs/releasing.md, "The pictures and the video"), sent to p1 once by media.py. Defines
// md on p1: the light and the weather, the camera, the kit, the ropes and the moves the scenes share. `shakedown exec`
// takes code without comments: media.py leaves out the lines that are one, so a comment stands on a line of its own.
// The game writes a screenshot brighter than it shows its window, which the film is of, so a picture is taken darker.
md_dark = [1.2, 0.95] select ((_this param [0, ""]) isEqualTo "film");
md = createHashMapFromArray [
    // [] call clear: ends what the last scene left: the hold, the ropes and the hooks. It waits for a hook still in flight,
    // whose rope would go up after it.
    ["clear", {
        private _t = diag_tickTime;
        waitUntil { isNull (missionNamespace getVariable ["md_hook", objNull]) || { diag_tickTime - _t > 10 } };
        if (!isNil "md_hook") then { uiSleep 1; md_hook = nil };
        if (!isNil "agh_climb_hold") then { [agh_climb_hold get "unit", "removed"] call agh_fnc_holdEnd };
        { [_x, "retrieved"] call agh_fnc_ropeRemove } forEach (allMissionObjects "agh_anchor");
        { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder");
        agh_ropeCount = 0;
        player setDamage 0;
        player setStamina 60;
        player setVelocity [0, 0, 0];
        true
    }],
    // [hour, aperture, overcast] call light: a clear day at that hour and the camera's opening for it, the higher the
    // darker, the same each time.
    ["light", {
        params ["_hour", ["_aperture", 100], ["_overcast", 0.15]];
        setAperture (_aperture * md_dark);
        setDate [2035, 6, 21, floor _hour, round ((_hour mod 1) * 60)];
        0 setOvercast _overcast;
        0 setFog 0;
        0 setRain 0;
        forceWeatherChange;
        setTimeMultiplier 0.1;
        setViewDistance 5000;
        setObjectViewDistance [2500, 150];
        true
    }],
    // [items] call kit: a rifleman with a full pack of hooks and no grenade.
    ["kit", {
        params [["_items", []]];
        player allowDamage false;
        if (handgunWeapon player isEqualTo "agh_gun") then { player removeWeapon "agh_gun" };
        player selectWeapon primaryWeapon player;
        player switchMove "AmovPercMstpSrasWrflDnon";
        { player removeMagazines (_x select 0) } forEach (throwables player);
        if (backpack player isEqualTo "") then { player addBackpack "B_AssaultPack_rgr" };
        { player addItem _x } forEach _items;
        true
    }],
    // [posASL, dir] call stand: the player stands there, at rest, their weapon lowered or not.
    ["stand", {
        params ["_pos", "_dir"];
        player setDir _dir;
        player setPosASL _pos;
        player setVelocity [0, 0, 0];
        uiSleep 0.5;
        true
    }],
    // [lipASL, facing, length] call rope: a placed rope from that lip.
    ["rope", {
        params ["_lip", "_facing", ["_length", 15]];
        private _l = [objNull, "agh_placed_short", _lip, _facing, _length, "placed"] call agh_fnc_layFromLip;
        private _t = diag_tickTime;
        waitUntil { !isNil { _l get "anchor" } || { diag_tickTime - _t > 5 } };
        private _a = _l getOrDefault ["anchor", objNull];
        waitUntil { !isNil { _a getVariable "agh_ropeDrawn" } || { diag_tickTime - _t > 5 } };
        _a
    }],
    // [lipASL, facing, len, length] call hang: a rope from that lip and the player on it, at rest, with that length of
    // rope above the hip. Returns the anchor.
    ["hang", {
        params ["_lip", "_facing", "_len", ["_length", 15]];
        private _a = [_lip, _facing, _length] call (md get "rope");
        private _foot = _a getVariable "agh_bottomASL";
        [_foot vectorAdd [0.6 * sin _facing, 0.6 * cos _facing, 0], _facing + 180] call (md get "stand");
        [player, _a] call agh_fnc_getOn;
        private _t = diag_tickTime;
        waitUntil { !isNil "agh_climb_hold" || { diag_tickTime - _t > 5 } };
        if (isNil "agh_climb_hold") exitWith { throw "the player did not get on the rope" };
        [_len, 2] call (md get "to");
        _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { agh_climb_hold get "atRest" } || { diag_tickTime - _t > 15 } };
        _a
    }],
    // [lipASL, facing, out, side, up] call at: the point that far out from the wall below the lip, that far to the
    // right as seen from the wall, and that far up from the lip.
    ["at", {
        params ["_lip", "_facing", "_out", "_side", "_up"];
        _lip vectorAdd [_out * sin _facing + _side * cos _facing, _out * cos _facing - _side * sin _facing, _up]
    }],
    // [len, speed] call to: climbs to that length of rope above the hip and holds there.
    ["to", {
        params ["_len", ["_speed", -1]];
        private _was = [agh_speedUp, agh_speedDown];
        if (_speed > 0) then { agh_speedUp = _speed; agh_speedDown = _speed };
        _len = (_len max ((agh_climb_hold get "lenTop") + 0.001)) min ((agh_climb_hold get "lenMax") - 0.001);
        private _up = (agh_climb_hold get "len") > _len;
        [player, ["down", "up"] select _up] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { isNil "agh_climb_hold" || { [(agh_climb_hold get "len") >= _len, (agh_climb_hold get "len") <= _len] select _up } || { diag_tickTime - _t > 30 } };
        if (!isNil "agh_climb_hold") then { [player, "none"] call agh_fnc_setClimbInput };
        agh_speedUp = _was select 0;
        agh_speedDown = _was select 1;
        !isNil "agh_climb_hold"
    }],
    // [seconds, degrees] call turn: the player on the rope turns by that much, as with the mouse.
    ["turn", {
        params ["_seconds", "_by"];
        private _t = time;
        private _done = 0;
        waitUntil {
            private _now = _by * (((time - _t) / _seconds) min 1);
            player setDir (getDir player + _now - _done);
            _done = _now;
            _now isEqualTo _by || { isNil "agh_climb_hold" }
        };
        true
    }],
    // [item] call arm: the grapple gun in hand, a gun hook of that class loaded in it.
    ["arm", {
        params [["_mag", "agh_gunhook_long"]];
        if (handgunWeapon player isNotEqualTo "") then { player removeWeapon handgunWeapon player };
        player addMagazine _mag;
        player addWeapon "agh_gun";
        player selectWeapon "agh_gun";
        uiSleep 0.5;
        player switchMove "AmovPercMstpSrasWpstDnon";
        uiSleep 0.5;
        player setAmmo ["agh_gun", 1];
        true
    }],
    // [kind, targetASL, angle] call launch: throws the long hook ("throw") or fires the gun's ("gun") with the game's own
    // trigger. A script cannot aim, so a frame later the hook is put on its way to the target: a throw arriving at
    // angle degrees below level, a shot on the low arc at the gun's speed. Returns the hook.
    ["launch", {
        params ["_kind", "_target", ["_angle", 45]];
        md_hook = objNull;
        private _eh = player addEventHandler ["FiredMan", {
            private _p = _this select 6;
            if ((_p getVariable ["agh_throw", []]) isEqualTo [] && { !((_this select 4) in ["agh_ammo_hook", "agh_ammo_gunhook"]) }) exitWith {};
            md_hook = _p;
        }];
        private _muzzle = [["agh_gun", "agh_single"], ["agh_muzzle_hook_long", "agh_muzzle_hook_long"]] select (_kind isEqualTo "throw");
        private _t = diag_tickTime;
        waitUntil {
            player forceWeaponFire _muzzle;
            private _s = diag_tickTime;
            waitUntil { !isNull md_hook || { diag_tickTime - _s > 1.5 } };
            !isNull md_hook || { diag_tickTime - _t > 8 }
        };
        player removeEventHandler ["FiredMan", _eh];
        if (isNull md_hook) exitWith { throw "no hook left" };
        md_aim = [_kind, _target, _angle];
        isNil {
            md_aim params ["_kind", "_target", "_angle"];
            private _o = getPosASL md_hook;
            private _d = _target vectorDiff _o;
            private _h = vectorMagnitude [_d select 0, _d select 1, 0];
            private _time = if (_kind isEqualTo "throw") then { sqrt ((((_d select 2) + _h * tan _angle) / 4.905) max 0.02) } else { (vectorMagnitude _d) / agh_gunSpeed };
            md_hook setVelocity ((_d vectorMultiply (1 / _time)) vectorAdd [0, 0, 4.905 * _time]);
        };
        md_hook
    }],
    // [name, hook, metres] call flight: the picture of a hook in flight, in the frame it is that far from the player.
    ["flight", {
        params ["_name", "_hook", "_metres"];
        waitUntil { isNull _hook || { (_hook distance2D player) > _metres } };
        if (isNull _hook) exitWith { throw "the hook is down before its picture" };
        hintSilent "";
        screenshot format ["%1.png", _name];
        uiSleep 1;
        true
    }],
    // [fromASL, atASL, fov, seconds] call cam: the camera there at once, or on its way there for those seconds.
    ["cam", {
        params ["_from", "_at", ["_fov", 0.7], ["_seconds", 0]];
        if (isNil "md_cam" || { isNull md_cam }) then {
            md_cam = "camera" camCreate ASLToAGL _from;
            md_cam cameraEffect ["internal", "back"];
            showCinemaBorder false;
        };
        md_cam camSetPos ASLToAGL _from;
        md_cam camSetTarget ASLToAGL _at;
        md_cam camSetFov _fov;
        md_cam camCommit _seconds;
        true
    }],
    // [name, seconds] call picture: the frame as it is drawn, after the seconds the textures near the camera take.
    ["picture", {
        params ["_name", ["_seconds", 3]];
        waitUntil { camCommitted md_cam };
        uiSleep _seconds;
        hintSilent "";
        screenshot format ["%1.png", _name]
    }]
];
showChat false;
enableRadio false;
enableEnvironment [true, true];
showHUD [false, false, false, false, false, false, false, false, false, false, false];
[] call (md get "clear");
[getResolution select [0, 2], worldName, getPosASL player]
