---
type: Research
title: "Mod ecosystem: CBA and ACE3"
description: "How the mod uses CBA settings, keybinds, events and magazine wells, and how it uses ACE3 interaction, unconsciousness, advanced throwing and advanced fatigue without failing on a server that has no ACE."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:40:00+01:00 }
sources:
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: cba-rel, resource: "gh release list -R CBATeam/CBA_A3 (latest: v3.19.0, 2026-08-11)", read: 2026-10-30 }
  - { id: cba-src, resource: "https://github.com/CBATeam/CBA_A3 at tag v3.19.0 (commit 1fb8cbcb1c81d6af09435f3cfa6d5989d1a2f5ac)", read: 2026-10-30 }
  - { id: cba-settings, resource: "https://github.com/CBATeam/CBA_A3/wiki/CBA-Settings-System", read: 2026-10-30 }
  - { id: cba-keys, resource: "https://github.com/CBATeam/CBA_A3/wiki/Keybinding", read: 2026-10-30 }
  - { id: cba-events, resource: "https://github.com/CBATeam/CBA_A3/wiki/Custom-Events-System", read: 2026-10-30 }
  - { id: cba-xeh, resource: "https://github.com/CBATeam/CBA_A3/wiki/Extended-Event-Handlers-(new)", read: 2026-10-30 }
  - { id: ace-rel, resource: "gh release list -R acemod/ACE3 (latest: v3.21.2, 2026-08-18)", read: 2026-10-30 }
  - { id: ace-src, resource: "https://github.com/acemod/ACE3 at tag v3.21.2 (commit 2ba82d43019deaaabdb86901498c1c3d7467536f)", read: 2026-10-30 }
  - { id: ace-docs, resource: "https://github.com/acemod/ACE3/tree/v3.21.2/docs/wiki (the source of https://ace3.acemod.org)", read: 2026-10-30 }
  - { id: bi-cfgpatches, resource: "http://web.archive.org/web/20250210135303/https://community.bistudio.com/wiki/CfgPatches", read: 2026-10-30 }
  - { id: ag-repo, resource: "https://github.com/casvanluijtelaar/Advanced-Grappling at commit 54fcf86819f7220c3f55dd362ff3f648a6295767 (dependencies only)", read: 2026-10-30 }
  - { id: ws-cba, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=450814997", read: 2026-10-30 }
  - { id: ws-ace, resource: "https://steamcommunity.com/sharedfiles/filedetails/?id=463939057", read: 2026-10-30 }
  - { id: t-throw, resource: "research/tests/throw-mod-hook/README.md (runs 2026-10-31, singleplayer, vanilla throw; manual runs 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-addon, resource: "research/tests/ace-optional-addon-start/README.md (runs 2026-10-31, dedicated; manual runs 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-leave, resource: "research/tests/player-leaves-rope/README.md (run 2026-10-31, singleplayer, no mods; manual runs 2026-11-01 with and without ACE, observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-drop, resource: "research/tests/hook-ground-item/README.md (runs 2026-10-31, dedicated, with and without ACE; manual runs 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-gun, resource: "research/tests/grapple-gun-no-ammo/README.md (runs 2026-10-31, singleplayer, with and without ACE; manual runs 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
---

# Mod ecosystem: CBA and ACE3

CBA is a hard dependency of the mod. ACE3 is optional: the mod uses it when it is loaded and must start without it (CMP-01, CMP-05)[^req]. This file reads both at their latest release tags: CBA_A3 v3.19.0, released 2026-08-11[^cba-rel], and ACE3 v3.21.2, released 2026-08-18[^ace-rel]. Every function named below was read in the source at those tags. None of their code is to be copied; the mod calls their public APIs.

## 1. CBA version and what requiring it costs

- The current release is CBA_A3 v3.19.0[^cba-rel]. Its addons declare `requiredVersion = 2.20`, so the game must be at 2.20 or later[^cba-src].
- On the Workshop CBA_A3 has about 3.18 million current subscribers, and the item is 5 MB[^ws-cba]. ACE3, CUP Weapons and the 3CB mods already require it (see [10-throw-mods-launchers-buildings.md](10-throw-mods-launchers-buildings.md)), so most servers that would run this mod already load CBA (inference).
- ACE3 v3.21.2 requires CBA 3.18.5 or later and game version 2.22[^ace-src]. On the Workshop ACE3 has about 1.47 million current subscribers and lists CBA_A3 as its one requirement[^ws-ace].
- CBA checks addon versions between server and clients through its `versioning` addon: the server publishes its versions and each client compares them on join[^cba-src]. A server and its clients therefore need matching CBA builds (inference).
- A mission costs nothing beyond loading CBA. Mission settings are stored in `mission.sqm`, or in an optional `cba_settings.sqf` in the mission folder that is read only when `cba_settings_hasSettingsFile = 1` is set[^cba-settings]. That flag crashes a mission on a dedicated server if the file is missing[^cba-settings].

## 2. CBA settings (CFG-01, CFG-02, CFG-03, US-042)

**API.** `CBA_fnc_addSetting [_setting, _settingType, _title, _category, _valueInfo, _isGlobal, _script, _needRestart]`[^cba-src]. The setting name becomes a global variable and must carry the mod's tag[^cba-settings]. It must run on every machine, and the wiki recommends running it in an XEH preInit so the setting also shows in the Eden editor[^cba-settings].

**Types.** `CHECKBOX` (bool), `EDITBOX` (string), `SLIDER` (`[min, max, default, decimals, isPercentage]`), `LIST` (`[values, names, defaultIndex]`), `COLOR` and `TIME` (`[min, max, default]` in seconds)[^cba-src][^cba-settings]. A sub-category is given as `[category, subCategory]`[^cba-src].

- Rope lengths, ranges, speeds and the rope limit fit `SLIDER` (inference).
- Each item's on/off switch (CFG-02) fits `CHECKBOX` (inference).

**Three sources and their priority.** A value comes from the client, the mission or the server, each with a priority 0, 1 or 2[^cba-src]:

- Client settings are set in the in-game menu and stored in the profile[^cba-settings].
- Mission settings are set in Eden; they do not affect players unless "Overwrite Clients" is ticked[^cba-settings].
- Server settings are set by an admin who is logged in, on the **Server** tab of the settings menu; they are broadcast to all clients but only override them when "Overwrite Clients" is ticked. "Overwrite Mission" on the server beats a forced mission setting[^cba-settings].
- The wiki's cheat sheet: with nothing forced, Client > Mission > Server; with the server forcing once, Server > Client > Mission; with the server forcing twice, Server > All[^cba-settings].
- In a settings file the priorities are written as a prefix: none, `force`, or `force force`[^cba-src].
- A server can also load a `cba_settings.sqf` from `userconfig` (needs `-filePatching`) or from a `cba_settings_userconfig` PBO; settings set there cannot be changed in the menu[^cba-settings].

**Forcing every client.** `_isGlobal = 1` makes a setting always overwrite the clients, so every machine has the same value; `2` makes it never overwritable[^cba-settings]. For CFG-01 and CFG-03 the server's value is what counts, so these settings should be `_isGlobal = 1` (inference). Since the server decides every action (MP-04), a client's local value of a server-side setting is not trusted either way (inference).

**Change hooks.** `_script` runs when the setting changes, and the `CBA_SettingChanged` event fires with `[setting, value]` for any setting[^cba-settings]. `_needRestart` marks a setting as needing a mission restart in the menu[^cba-settings]. `CBA_settingsInitialized` fires once all settings are read[^cba-src].

## 3. CBA keybinds (CTL-01, US-014)

**API.** `CBA_fnc_addKeybind [_addon, _action, _title, _downCode, _upCode, _defaultKeybind, _holdKey, _holdDelay, _overwrite]`[^cba-src]. The default key is `[DIK, [shift, ctrl, alt]]`; mouse buttons and the 20 "custom user action" slots have their own codes (0xF0 to 0x10D)[^cba-src]. Players rebind under Controls, "Configure Addons"[^cba-keys]. A changed key survives mission reloads, and calling the function again does not overwrite what the player chose unless `_overwrite` is set[^cba-keys][^cba-src]. If `_downCode` returns `true` the key is blocked for everything else, including the game's own actions[^cba-keys].

**Held keys.** `_holdKey` makes the down code run again while the key stays down, and `_holdDelay` delays the first run[^cba-src]. The repeat is driven by the display's `KeyDown` events, not by a frame loop[^cba-src], so it fires at the keyboard's repeat rate (inference). For climb up and climb down the steady pattern is a down code that sets a "held" flag and an up code that clears it, with movement done each frame while the flag is set; ACE's own "drop mode (hold)" key uses this down/up pair[^ace-src]. Keybinds are registered on clients only (`hasInterface`)[^ace-src].

## 4. CBA events and XEH (MP-04, CTL-03)

- `CBA_fnc_serverEvent` runs a named event on the server, also in singleplayer; `CBA_fnc_globalEvent` on every machine including the caller; `CBA_fnc_targetEvent` on the machines where the given objects or groups are local; `CBA_fnc_globalEventJIP` also on players who join later, with an ID that can be overwritten or removed, or tied to an object's lifetime[^cba-src][^cba-events].
- Events are never replayed for players who join in progress, except the JIP variant; the wiki advises `publicVariable` or public variables for state that must reach late joiners[^cba-events].
- Events travel by `publicVariable`/`publicVariableServer` and a public-variable event handler[^cba-src]. The handler is given only the event name and arguments, so the server cannot tell which client raised it (inference). A request that the server must authorise by sender (MP-04) needs `remoteExec` with `remoteExecutedOwner` instead; see [06-engine-multiplayer.md](06-engine-multiplayer.md) (inference).
- Allowed argument types are boolean, number, string, object, group, team member, code and arrays of these[^cba-events].
- XEH gives `Extended_PreInit`, `PostInit` and `PreStart` handlers, run in `requiredAddons` order, and per-class handlers such as `Extended_Init_EventHandlers` and `Extended_InitPost_EventHandlers` that apply to a class and its children[^cba-xeh]. `CBA_fnc_addClassEventHandler [class, event, code, allowInheritance, excluded, applyInitRetroactively]` adds the same from script[^cba-src]. `CBA_fnc_addPlayerEventHandler` fires on player changes such as `unit`, `weapon` and `loadout`[^ace-src].

## 5. CBA 40mm magazine wells (GL-01)

CBA's `jam` addon defines the 40mm wells[^cba-src]:

| Well | Meaning (CBA's comment where it has one) | Vanilla magazines CBA puts in it |
|---|---|---|
| `CBA_40mm_M203` | no comment; single rounds | the vanilla `1Rnd_*_Grenade_shell` and `UGL_Flare*` rounds |
| `CBA_40mm_EGLM` | "for longer grenades that can only fit side breech-loading" | none |
| `CBA_40mm_3GL` | no comment; three-round magazines | the vanilla `3Rnd_*` rounds |
| `CBA_40mm_GP` | single grenade for GP-25/GP-30/GP-34 | none |
| `CBA_40mm_GP_6rnds` | six loose GP grenades for RG-6/6G30 | none |
| `CBA_40mm_M203_6rnds` | six loose M203 grenades for the M32 MGL | none |
| `CBA_40mm_M203_12rnds` | twelve rounds for the Hawk MM-1 | none |

- CBA adds `CBA_40mm_M203` and `CBA_40mm_EGLM` to the vanilla `UGL_F` muzzle, and `CBA_40mm_3GL`, `CBA_40mm_M203` and `CBA_40mm_EGLM` to the MX's `GL_3GL_F` muzzle[^cba-src]. A single round in `CBA_40mm_M203` therefore loads in every vanilla underbarrel launcher that inherits `UGL_F` without changing its well list, the MX 3GL included (inference).
- ACE3 registers its own single 40mm rounds (flares, HuntIR) in both `CBA_40mm_M203` and the vanilla well `UGL_40x36`; the HuntIR file notes `UGL_40x36` as "Vanilla and RHS"[^ace-src].
- ACE's documentation for its long CLGP round says long grenades use `CBA_40mm_EGLM` and fit the M320 but not the M203[^ace-docs].
- The GP wells are for the Russian caseless VOG-25 family, a different round from the 40x46mm M203 family (inference from CBA's naming and the RHS well contents in topic 10).

Which wells RHS, CUP and 3CB launchers use is in [10-throw-mods-launchers-buildings.md](10-throw-mods-launchers-buildings.md).

## 6. ACE interaction (CTL-02, CTL-03)

**Two ways in.** Actions go in config (`ACE_Actions` for actions on an object, `ACE_SelfActions` for the player on himself, `ACE_ZeusActions`), or are added from script in two steps: build the action with `ace_interact_menu_fnc_createAction`, then attach it with `ace_interact_menu_fnc_addActionToClass` or `ace_interact_menu_fnc_addActionToObject`[^ace-docs].

- `createAction [name, displayName, icon, statement, condition, insertChildren, params, position, distance, [showDisabled, enableInside, canCollapse, runOnHover, doNotCheckLOS], modifierFunction]`[^ace-docs].
- `addActionToClass [type, 0 or 1, parentPath, action, useInheritance, excludedClasses]`; inheritance is off by default[^ace-docs][^ace-src].
- `addActionToObject [object, 0 or 1, parentPath, action]`[^ace-docs].
- The condition and statement receive `_target`, `_player` and the params; `ace_common_fnc_canInteractWith` is not checked for script actions and must be called in the condition[^ace-docs].

**Locality and join in progress.** Both script functions are marked "NOT global" and return at once on a machine without an interface[^ace-src]. `addActionToObject` stores the action in a variable on the object, set without the public flag[^ace-src]. So:

- an action added with `addActionToObject` exists only on the machine that added it, and a player who joins later does not have it (inference);
- an action added by class, in config or with `addActionToClass` run in every client's postInit, exists on every client including late joiners, because each client builds it itself at start (inference). ACE compiles class menus per client when it first meets the class, and fires `ace_interact_menu_newControllableObject` for self-actions[^ace-src].

For CTL-03 the mod's ACE actions belong on classes, added on every client, never on single objects from one machine (inference).

**In the game.** With ACE loaded, ACE interaction on a test hook lying in a ground weapon holder offered a drag and no pick-up; the vanilla "Take" in the scroll menu and the inventory still took it[^t-drop]. ACE's own pick-up was offered on a thrown hook that was still a projectile (section 8)[^t-throw]. The Windows key did not reach the game, so the user bound ACE interaction to another key under Controls, "Configure Addons"[^t-throw].

## 7. ACE unconscious state (CLB-05, US-021)

- ACE raises `ace_unconscious` with `[_unit, _state]` as a global CBA event whenever a unit's unconscious state changes[^ace-docs][^ace-src].
- The state is the object variable `ACE_isUnconscious`, set with the public flag[^ace-src].
- ACE also calls the engine command `setUnconscious` on the unit[^ace-src], and its public `ace_common_fnc_isAwake` is `lifeState _unit in ["HEALTHY", "INJURED"]`[^ace-src]. A check on `lifeState` therefore covers both vanilla and ACE unconsciousness without referring to ACE (inference).
- The `ace_unconscious` event lets the mod react the moment it happens; it is only seen when ACE is loaded, so the mod needs a vanilla path as well (inference).
- In the game, a held player (attached to a helper 6 m up) put unconscious with `ace_medical_fnc_setUnconscious` for 20 s read `lifeState` `INCAPACITATED` 3 s and 23 s later, still attached and in the hanging animation: ACE kept them unconscious past the 20 s asked for. The user saw the screen go black, then come back with them stuck in the air, able to shoot but not to move or look, until a console line detached them[^t-leave]. Without ACE the player woke stuck at the hanging spot in the same way[^t-leave].
- Held agents made unconscious or killed by the engine commands with ACE loaded stayed attached in the log while the user saw them lying prone on the ground; an agent with hurt legs stayed up, `HEALTHY`[^t-leave].
- So the `lifeState` check sees ACE unconsciousness, and neither the engine nor ACE takes a held player off the rope: the mod has to detach the player itself on `INCAPACITATED` or `DEAD`, with or without ACE (inference).

## 8. ACE advanced throwing (CMP-01, US-044)

**How ACE finds throwables.** ACE reads the magazines of the `Throw` weapon: `compatibleMagazines "throw"` at preInit, and the `magazines[]` of every muzzle in `CfgWeapons >> Throw >> muzzles[]` at preStart[^ace-src]. Selecting uses `currentThrowable` and `throwables`[^ace-src]. A custom hook needs nothing ACE-specific to be selectable: a magazine in a `Throw` muzzle is enough (inference).

**How ACE throws.** ACE does not use the engine's throw:

1. On priming it removes the magazine, sets the muzzle's ammo to 0 to block a vanilla throw, and creates the magazine's `ammo` class with `createVehicle`[^ace-src].
2. It raises its own "fired" event to all machines; that calls the unit's CBA XEH fired handlers (`cba_xeh_fired`), the `fired` entries under the `Throw` muzzle's `EventHandlers`, and the `fired` entries under the ammo's `CfgAmmo >> EventHandlers`[^ace-src].
3. 0.3 s later it sets the projectile's velocity from the camera, the throw mode and the magazine's `initSpeed`, adds torque, and raises the local event `ace_throwableThrown` with `[_unit, _projectile]`[^ace-src].

**In the game.** ACE's own throw (Shift+G, left mouse) of a test hook raised `ace_firedPlayer` and CBA XEH `fired` in the same frame and `ace_throwableThrown` 0.3 s later, and no engine `Fired` or `FiredMan`. A vanilla throw (G) with ACE loaded raised the engine events, CBA XEH `fired` and `ace_firedPlayer`, without `ace_throwableThrown`[^t-throw].

- When Shift+G readied the throw, a scan for the hook's ammo class already found a hook standing still at the player's hand, 1.2 to 1.4 s before the fired events[^t-throw].
- ACE interaction offered a pick-up on a hook thrown with Shift+G, and it took the hook from the ground. The scroll menu offered no pick-up for hooks thrown either way[^t-throw].
- By the user's count the pick-up did not give the hook back: 2 hooks before the throw, 1 after it, still 1 after the pick-up. Five hooks had been added 13 s before the throw, so the count of 2 may predate them[^t-throw].
- Thrown test hooks were deleted on the ground, 20 s after a vanilla throw and 58 s after an ACE throw; the user saw them "explode and disappear"[^t-throw]. The test ammo is a `GrenadeHand` with a fuse, so this is its own fuse running out rather than ACE (inference).

What this means for the hook (inference):

- An engine `Fired` or `FiredMan` handler added with `addEventHandler` does not see an ACE throw, as the game showed[^t-throw]. The hook must be detected through CBA XEH `fired` (class handler on `CAManBase`), the ammo's config `fired` event handler, or `ace_throwableThrown`.
- A scan for the hook's ammo class also finds a hook ACE has primed in the hand, so a scan used as a fallback must tell a held hook from a thrown one, by its speed or by waiting for a fired event.
- The throw speed comes from the magazine's `initSpeed`. Optional config `ace_advanced_throwing_torqueDirection[]` and `ace_advanced_throwing_torqueMagnitude` on the ammo set its spin; ACE sets them on `Grenade`, `GrenadeBase` and `FlareBase`[^ace-src].
- `ace_advanced_throwing_replaceWith` on the ammo makes ACE spawn another class instead ("weird scripted grenades (RHS)")[^ace-src].
- ACE's "pick up" interaction scans `nearObjects ["GrenadeHand", …]` and offers every non-smoke throwable on the ground[^ace-src]; in the game it took a landed test hook and, by the user's count, did not give it back[^t-throw]. A missed hook left as a `GrenadeHand` projectile competes with the mod's own pick-up (THR-03), may be lost to it, and is deleted by its fuse. The mod should replace the landed projectile with its own object, or set `ace_advanced_throwing_disablePickUp` on what it attaches to. ACE offers a hook in a ground weapon holder only as a drag (section 6), so a hook put in one is not taken by ACE's grenade pick-up (inference).
- Advanced throwing is a client setting `ace_advanced_throwing_enabled`, on by default; players can still throw the vanilla way when it is on[^ace-src]. Both paths must work (inference).

## 9. ACE advanced fatigue (CLB-04, GUN-07)

- ACE switches off the vanilla stamina system on the player with `enableStamina false`, and switches it back on for a unit the player leaves[^ace-src]. With ACE fatigue on, `getStamina`/`setStamina` and the vanilla stamina bar are not what the player feels (inference).
- ACE simulates aerobic and anaerobic reserves once a second in client globals (`ace_advanced_fatigue_ae1Reserve`, `ae2Reserve`, `anReserve`, `anFatigue`, `muscleDamage`), and shows its own bar[^ace-src]. They are internal ("Public: No")[^ace-src].
- Work is computed only while the player is not in a vehicle, moves faster than 0.1 m/s and touches the ground or is underwater; otherwise the work is the resting rate[^ace-src]. A player hanging on or climbing a rope is off the ground, so ACE treats the climb as rest and recovers stamina (inference). CLB-04 with ACE needs the mod to add the load itself.
- The only hook for extra load is `ace_advanced_fatigue_fnc_addDutyFactor`, marked "Public: No", and its factors are applied inside the same ground-only branch[^ace-src]. ACE has no public API to drain stamina off the ground (inference).
- Effects ACE applies at high fatigue: no sprint, forced walk at full fatigue, more weapon sway, slower animations when swimming, breathing sounds and a dark vignette[^ace-docs][^ace-src].
- Settings: `ace_advanced_fatigue_enabled` (needs a mission restart), performance, recovery, load, terrain and sway factors[^ace-docs].

For GUN-07 ACE needs nothing: the motor moves the player off the ground, where ACE adds no work (inference). The grapple-gun test found no difference with ACE loaded in how either test gun fires, refuses a second shot and refills, in the log or to the user[^t-gun]. For CLB-04 the options are writing ACE's internal reserves, or holding climbing to the mod's own rule while ACE runs; both are open questions.

## 10. Using ACE when present without failing when absent (CMP-01, CMP-05, US-033)

**The engine rules.** In `CfgPatches`, `requiredAddons[]` sets load order, and "when any of the addons are missing, a pop-up warning will appear when launching the game"[^bi-cfgpatches]. Since Arma 3 2.14, `skipWhenMissingDependencies = 1` makes the game ignore the whole config, with no error and a line in the RPT, when any required addon is missing[^bi-cfgpatches]. Sub-folders of a PBO with their own `config.cpp` count as separate addons[^bi-cfgpatches].

**How ACE and CBA do it.** Every ACE compat addon (for RHS, CUP and others) ships inside ACE's own `addons` folder, requires the other mod's load-order addon, and sets `skipWhenMissingDependencies = 1`: 143 such files at v3.21.2[^ace-src]. CBA's `jam_rf` sub-addon does the same for the Reforger CDLC[^cba-src]. ACE's documentation asks third-party mods to make their own compat PBOs and notes that most ACE config entries are inert without ACE[^ace-docs].

**The pattern for this mod (inference):**

1. One PBO, for example `<tag>_compat_ace`, with `requiredAddons[] = {"<tag>_main", "ace_interact_menu", …}` and `skipWhenMissingDependencies = 1`, shipped in the mod's normal `addons` folder.
2. Everything that names an ACE class, function or config entry lives in that PBO: config `ACE_Actions`, XEH handlers that call `ace_*` functions or listen for `ace_*` events.
3. The core PBOs never call an `ace_*` function. Where a core script must branch, it tests `isClass (configFile >> "CfgPatches" >> "ace_main")`.
4. Config values that only ACE reads (`ace_advanced_throwing_torqueMagnitude` on the hook ammo) can stay in the core, because unknown config entries are inert[^ace-docs].

**Why Advanced Grappling's ACE addon stopped a server without ACE.** Its `compat_ace` PBO sits in the main `addons` folder and declares `requiredAddons[] = {"ag_grappling", "ace_main"}` without `skipWhenMissingDependencies`[^ag-repo]. Without ACE, `ace_main` is missing, so the engine raises its missing-addon error at start[^bi-cfgpatches]. The wiki calls it a pop-up warning; on a dedicated server it stops the start: a test addon built the same way left the server running but stuck at that warning, with no mission loaded, and `skipWhenMissingDependencies = 1` let it start[^t-addon]. A client started normally with that addon and without ACE shows the box "Addon 'aght_t09_noskip' requires addon 'ace_main'" and waits at it until the player clicks it away, then reaches the main menu; under `-autotest` the box is not shown[^t-addon]. With `skipWhenMissingDependencies = 1`, a client joining a dedicated server without ACE shows nothing, from the window opening to standing in the mission, and logs one "Skipped loading" line[^t-addon]. The player reports are in [01-advanced-grappling.md](01-advanced-grappling.md).

## What this means for the spec

- **CMP-04**: CBA is required, at v3.19.0 or later (game 2.20+); the spec should say "requires CBA", not "works alongside".
- **CFG-01, CFG-03, US-042**: every tunable value is a CBA setting with `_isGlobal = 1`, read on the server; admins set it on the Server tab or in a server `cba_settings.sqf`.
- **CFG-02**: each item gets a CBA checkbox setting, global, checked by the server on every action.
- **CTL-01, US-014**: climb up, climb down and let go are `CBA_fnc_addKeybind` keys with down and up code; climbing runs while a held flag is set.
- **CTL-02, CTL-03**: ACE actions are added per class on every client (config in the ACE compat PBO, or `addActionToClass` at client postInit), never with `addActionToObject` from one machine. ACE offers no pick-up of its own for a hook in a ground weapon holder, so the mod's pick-up must be added to ACE interaction.
- **CLB-05, US-021**: unconsciousness is read from `lifeState`, which covers ACE; `ace_unconscious` is an optional faster trigger. Neither the engine nor ACE takes a held player off the rope, and a player left attached wakes stuck in the air; the mod detaches the player itself.
- **CLB-04**: with ACE fatigue on, climbing off the ground drains nothing unless the mod adds it; the spec must say how climbing fatigue works under ACE.
- **GUN-07**: holds under ACE without extra work. ACE changes nothing in how the test grapple guns fire and refill (GUN-01, GUN-04).
- **CMP-01, US-044**: the hook must be recognised without engine `Fired` (CBA XEH fired, ammo config fired, or `ace_throwableThrown`), and a scan must not take a hook primed in the hand for a thrown one.
- **THR-03**: the landed hook must not stay a `GrenadeHand` projectile, which ACE offers to pick up as a grenade without, by the one count made, giving the hook back.
- **CMP-01, CMP-05, US-033**: all ACE-specific content lives in one PBO with `skipWhenMissingDependencies = 1`; no core PBO names ACE. Without the flag a dedicated server without ACE stops before the mission and a client stops at a warning box; with it neither shows anything.
- **GL-01**: the grapple round goes in `CBA_40mm_M203` and `UGL_40x36` at least; see topic 10 for the other wells.
- **MP-04**: requests that the server authorises use `remoteExec`, because CBA events do not carry the sender.

## Open questions

- Answered: an addon requiring `ace_main` without `skipWhenMissingDependencies` stops a dedicated server without ACE at `Warning Message: Addon ... requires addon 'ace_main'`, with the process still running and no mission loaded, and holds a normally started client at a warning box until it is clicked away; with `skipWhenMissingDependencies = 1` server and client log one "Skipped loading" line and run with nothing shown, and with ACE loaded the addon loads[^t-addon].
- Does a mission saved in Eden with CBA settings record a CBA addon in `mission.sqm`'s `addons[]`? Not read in a source.
- CLB-04 under ACE: write ACE's internal reserves (not a public API, may break between ACE releases), or define climbing fatigue differently when ACE fatigue is on? A decision for the spec.
- Answered: ACE's own throw of a custom throwable raises `ace_firedPlayer`, CBA XEH `fired` and `ace_throwableThrown` and no engine `Fired` or `FiredMan`; a vanilla throw with ACE loaded raises the engine events, CBA XEH `fired` and `ace_firedPlayer`[^t-throw].
- Does ACE's pick-up give a custom throwable back as its magazine? The one count made says no, but its first number may predate five hooks added 13 s before the throw[^t-throw]. It matters only if the mod leaves a landed hook as a projectile (THR-03).

[^req]: spec/client-requirements.md
[^cba-rel]: gh release list -R CBATeam/CBA_A3
[^cba-src]: https://github.com/CBATeam/CBA_A3 at v3.19.0 (1fb8cbc): addons/settings/fnc_addSetting.sqf, fnc_priority.sqf, fnc_export.sqf; addons/keybinding/fnc_addKeybind.sqf; addons/events/fnc_serverEvent.sqf, fnc_globalEvent.sqf, fnc_targetEvent.sqf, fnc_globalEventJIP.sqf, fnc_keyHandlerDown.sqf, script_component.hpp; addons/xeh/fnc_addClassEventHandler.sqf; addons/jam/magwells_40mm.hpp, CfgWeapons.hpp, jam_finish/CfgWeapons.hpp, jam_rf/config.cpp; addons/versioning; addons/main/script_mod.hpp
[^cba-settings]: https://github.com/CBATeam/CBA_A3/wiki/CBA-Settings-System
[^cba-keys]: https://github.com/CBATeam/CBA_A3/wiki/Keybinding
[^cba-events]: https://github.com/CBATeam/CBA_A3/wiki/Custom-Events-System
[^cba-xeh]: https://github.com/CBATeam/CBA_A3/wiki/Extended-Event-Handlers-(new)
[^ace-rel]: gh release list -R acemod/ACE3
[^ace-src]: https://github.com/acemod/ACE3 at v3.21.2 (2ba82d4): addons/interact_menu (functions/fnc_addActionToClass.sqf, fnc_addActionToObject.sqf, XEH_clientInit.sqf); addons/medical_status/functions/fnc_setUnconsciousState.sqf; addons/medical_engine/functions/fnc_setUnconsciousAnim.sqf; addons/common/functions/fnc_isAwake.sqf; addons/advanced_throwing (XEH_preStart.sqf, XEH_postInit.sqf, CfgAmmo.hpp, initSettings.inc.sqf, functions/fnc_prime.sqf, fnc_throw.sqf, fnc_throwFiredXEH.sqf, fnc_renderPickUpInteraction.sqf); addons/weaponselect/XEH_preInit.sqf; addons/advanced_fatigue (functions/fnc_mainLoop.sqf, fnc_handlePlayerChanged.sqf, fnc_handleEffects.sqf, fnc_addDutyFactor.sqf); addons/grenades/CfgMagazineWells.hpp; addons/huntir/CfgMagazineWells.hpp; addons/compat_*/config.cpp; addons/main/script_mod.hpp
[^ace-docs]: https://github.com/acemod/ACE3/tree/v3.21.2/docs/wiki: framework/interactionMenu-framework.md, framework/events-framework.md, framework/advanced-fatigue-framework.md, feature/advanced-fatigue.md, feature/missile-clgp.md, development/modularity-and-pbo-structure.md
[^bi-cfgpatches]: http://web.archive.org/web/20250210135303/https://community.bistudio.com/wiki/CfgPatches
[^ag-repo]: https://github.com/casvanluijtelaar/Advanced-Grappling at 54fcf86: addons/compat_ace/config.cpp
[^ws-cba]: https://steamcommunity.com/sharedfiles/filedetails/?id=450814997
[^ws-ace]: https://steamcommunity.com/sharedfiles/filedetails/?id=463939057
[^t-throw]: research/tests/throw-mod-hook/README.md (runs 2026-10-31, singleplayer, vanilla throw; manual runs 2026-11-01 observed by human:casvanluijtelaar)
[^t-addon]: research/tests/ace-optional-addon-start/README.md (runs 2026-10-31, dedicated; manual runs 2026-11-01 observed by human:casvanluijtelaar)
[^t-leave]: research/tests/player-leaves-rope/README.md (run 2026-10-31, singleplayer, no mods; manual runs 2026-11-01 with and without ACE, observed by human:casvanluijtelaar)
[^t-drop]: research/tests/hook-ground-item/README.md (runs 2026-10-31, dedicated, with and without ACE; manual runs 2026-11-01 observed by human:casvanluijtelaar)
[^t-gun]: research/tests/grapple-gun-no-ammo/README.md (runs 2026-10-31, singleplayer, with and without ACE; manual runs 2026-11-01 observed by human:casvanluijtelaar)
