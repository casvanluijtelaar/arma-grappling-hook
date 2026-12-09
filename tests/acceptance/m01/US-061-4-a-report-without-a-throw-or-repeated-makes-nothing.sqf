// @check US-061-4 A landing report for a hook never thrown, or a report sent again, puts no rope up and leaves no missed hook
// @tags acceptance acceptance-m01 US-061 AUTH-03
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120
//
// US-061 criterion 4, as a modified client does it from its debug console ("forge"). p1 stands
// 6 m from a container's south lip with the short hook, and sends a true-looking report of a
// landing on the lip's top from where it stands, without throwing: within 4 s no rope, no
// missed hook and no decision come. Then p1 throws onto the lip and the rope goes up; the same
// report as the mod's own, sent again, brings no second rope, no missed hook and no decision.

private _acc = call skd_lib_acceptance_m01;
call (_acc get "cleanup");
["server", "agh_decided"] call skd_fnc_record;
["server", { ["agh_decided"] call ((call skd_lib_acceptance_m01) get "listen") }] call skd_fnc_on;
([6] call (_acc get "forgeScene")) params ["_obj", "_lip", "_top", "_block"];

["a report for a hook never thrown makes nothing", {
    params ["_top"];
    private _acc = call skd_lib_acceptance_m01;
    private _had = ["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on;
    private _sent = ["p1", {
        private _o = (eyePos player) vectorAdd [0, 0, -0.2];
        private _d = (_this select 0) vectorDiff _o;
        _d set [2, 0];
        [["agh_hook_short", _o, _this select 0, [0, 0, 1], acc_m01_forgeObj, ((vectorNormalized _d) vectorMultiply 8) vectorAdd [0, 0, -5]]] call ((call skd_lib_acceptance_m01) get "forge");
        [magazines player, _o]
    }, [_top]] call skd_fnc_on;
    private _now = [_had] call (_acc get "nothingComes");
    ["p1's magazines and the origin sent; [ropes, missed hooks, decisions] before and after", [_sent, _had, _now]] call skd_fnc_evidence;
    [(_sent select 0), "==", ["agh_hook_short"], "p1 still has its hook: it never threw it"] call skd_fnc_expect;
    [_now, "==", _had, "no rope, no missed hook and no decision come"] call skd_fnc_expect;
}, [_top]] call skd_fnc_step;

["the report of a caught throw, sent again, makes nothing", {
    params ["_top", "_obj"];
    private _acc = call skd_lib_acceptance_m01;
    private _seen0 = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = ["p1", "agh_hook_short", _top vectorAdd [0, 0, -0.1]] call (_acc get "throw");
    private _dec = [_seen0] call (_acc get "decided");
    [_dec select 2, "==", "catch", "the hook catches on the lip"] call skd_fnc_expect;
    ["server", { count (allMissionObjects "agh_anchor") > 0 }, "the rope is up", 5] call skd_fnc_waitUntil;
    private _had = ["server", { call ((call skd_lib_acceptance_m01) get "counts") }] call skd_fnc_on;
    (_shot select 1) params ["", "", "_pos", "_normal", "_hit", "_vel"];
    ["p1", { params ["_args"]; [_args] call ((call skd_lib_acceptance_m01) get "forge") }, [["agh_hook_short", (_shot select 0) select 1, _pos, _normal, _hit, _vel]]] call skd_fnc_on;
    private _now = [_had] call (_acc get "nothingComes");
    ["the contact sent again; [ropes, missed hooks, decisions] before and after", [_shot select 1, _had, _now]] call skd_fnc_evidence;
    [_now, "==", _had, "no second rope, no missed hook and no decision come"] call skd_fnc_expect;
    call (_acc get "takeDown");
}, [_top, _obj]] call skd_fnc_step;

deleteVehicle _obj;
if (!isNull _block) then { deleteVehicle _block };
