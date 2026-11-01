---
type: Research
title: "Engine: throwing, projectiles, sound and the hook in flight"
description: "How Arma 3 throws and fires a projectile, reports where it lands, lets a gun fire without ammunition, puts a missed hook on the ground, gives items weight and Arsenal presence, and plays sounds that players and AI hear."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:58:00+01:00 }
sources:
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: stories, resource: "spec/stories/player/ (US-001, US-013, US-016, US-017, US-018, US-028)", read: 2026-10-30 }
  - { id: cfgammo, resource: "https://web.archive.org/web/20250316122423/https://community.bistudio.com/wiki/CfgAmmo_Config_Reference (oldid 370831)", read: 2026-10-30 }
  - { id: cfgmags, resource: "https://web.archive.org/web/20250226235150/https://community.bistudio.com/wiki/CfgMagazines_Config_Reference (oldid 370827)", read: 2026-10-30 }
  - { id: cfgweapons, resource: "https://web.archive.org/web/20250526044445/https://community.bistudio.com/wiki/CfgWeapons_Config_Reference (oldid 373257)", read: 2026-10-30 }
  - { id: cfgvehicles, resource: "https://web.archive.org/web/20250528004641/https://community.bistudio.com/wiki/CfgVehicles_Config_Reference (oldid 373261)", read: 2026-10-30 }
  - { id: weapguide, resource: "https://web.archive.org/web/20241007051120/https://community.bistudio.com/wiki/Arma_3:_Weapon_Config_Guidelines (oldid 351509)", read: 2026-10-30 }
  - { id: iteminfo, resource: "https://web.archive.org/web/20250214142230/https://community.bistudio.com/wiki/Arma_3:_ItemInfo_Config_Reference (oldid 370830)", read: 2026-10-30 }
  - { id: gear, resource: "https://web.archive.org/web/20250325025944/https://community.bistudio.com/wiki/Arma_3:_Characters_And_Gear_Encoding_Guide (oldid 372999)", read: 2026-10-30 }
  - { id: eh, resource: "https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)", read: 2026-10-30 }
  - { id: meh, resource: "https://web.archive.org/web/20250327162537/https://community.bistudio.com/wiki/Arma_3:_Mission_Event_Handlers (oldid 373075)", read: 2026-10-30 }
  - { id: damage, resource: "https://web.archive.org/web/20250119065535/https://community.bistudio.com/wiki/Arma_3:_Damage_Description (oldid 363298)", read: 2026-10-30 }
  - { id: simtypes, resource: "https://community.bistudio.com/wiki/Models_%26_Classnames:_Simulation_Types (oldid 255892, read live through Firecrawl)", read: 2026-10-30 }
  - { id: shotparents, resource: "https://web.archive.org/web/20250210123900/https://community.bistudio.com/wiki/getShotParents (oldid 349222)", read: 2026-10-30 }
  - { id: setshotparents, resource: "https://web.archive.org/web/20250114220104/https://community.bistudio.com/wiki/setShotParents (oldid 349182)", read: 2026-10-30 }
  - { id: shotinfo, resource: "https://web.archive.org/web/20250119125915/https://community.bistudio.com/wiki/getShotInfo (oldid 369767)", read: 2026-10-30 }
  - { id: triggerammo, resource: "https://web.archive.org/web/20250217033445/https://community.bistudio.com/wiki/triggerAmmo (oldid 339152)", read: 2026-10-30 }
  - { id: createvehicle, resource: "https://web.archive.org/web/20250226161323/https://community.bistudio.com/wiki/createVehicle (oldid 369555)", read: 2026-10-30 }
  - { id: setammo, resource: "https://web.archive.org/web/20250420074409/https://community.bistudio.com/wiki/setAmmo (oldid 369275)", read: 2026-10-30 }
  - { id: reloadtime, resource: "https://web.archive.org/web/20250120022037/https://community.bistudio.com/wiki/setWeaponReloadingTime (oldid 364086)", read: 2026-10-30 }
  - { id: forcefire, resource: "https://web.archive.org/web/20250418101932/https://community.bistudio.com/wiki/forceWeaponFire (oldid 369347)", read: 2026-10-30 }
  - { id: fire, resource: "https://web.archive.org/web/20250216222353/https://community.bistudio.com/wiki/fire (oldid 369149)", read: 2026-10-30 }
  - { id: weaponstate, resource: "https://web.archive.org/web/20210308081314/https://community.bistudio.com/wiki/weaponState (oldid 247999)", read: 2026-10-30 }
  - { id: uaeh, resource: "https://web.archive.org/web/20250420120401/https://community.bistudio.com/wiki/addUserActionEventHandler (oldid 364188)", read: 2026-10-30 }
  - { id: additemcargo, resource: "https://web.archive.org/web/20250221163813/https://community.bistudio.com/wiki/addItemCargoGlobal (oldid 337494)", read: 2026-10-30 }
  - { id: addmagcargo, resource: "https://web.archive.org/web/20250316005319/https://community.bistudio.com/wiki/addMagazineCargoGlobal (oldid 337492)", read: 2026-10-30 }
  - { id: say3d, resource: "https://web.archive.org/web/20250117151904/https://community.bistudio.com/wiki/say3D (oldid 369254)", read: 2026-10-30 }
  - { id: say, resource: "https://web.archive.org/web/20250307194723/https://community.bistudio.com/wiki/say (oldid 338267)", read: 2026-10-30 }
  - { id: ps3d, resource: "https://web.archive.org/web/20250414213540/https://community.bistudio.com/wiki/playSound3D (oldid 364719)", read: 2026-10-30 }
  - { id: psui, resource: "https://web.archive.org/web/20250416063709/https://community.bistudio.com/wiki/playSoundUI (oldid 343785)", read: 2026-10-30 }
  - { id: cfgsfx, resource: "https://web.archive.org/web/20250216105403/https://community.bistudio.com/wiki/CfgSFX (oldid 364030)", read: 2026-10-30 }
  - { id: soundsource, resource: "https://web.archive.org/web/20240918211454/https://community.bistudio.com/wiki/createSoundSource (oldid 369256)", read: 2026-10-30 }
  - { id: descext, resource: "https://web.archive.org/web/20250510031952/https://community.bistudio.com/wiki/Description.ext (oldid 373282), section CfgSounds", read: 2026-10-30 }
  - { id: shaders, resource: "https://web.archive.org/web/20240619142110/https://community.bistudio.com/wiki/Arma_3:_Sound:_cfgSoundShaders (oldid 364298)", read: 2026-10-30 }
  - { id: targeting, resource: "https://web.archive.org/web/20250327172454/https://community.bistudio.com/wiki/Arma_3:_Targeting_Config_Reference (oldid 370821)", read: 2026-10-30 }
  - { id: reveal, resource: "https://web.archive.org/web/20250226164623/https://community.bistudio.com/wiki/reveal (oldid 369307)", read: 2026-10-30 }
  - { id: knows, resource: "https://web.archive.org/web/20250524200029/https://community.bistudio.com/wiki/knowsAbout (oldid 347557)", read: 2026-10-30 }
  - { id: ace, resource: "https://github.com/acemod/ACE3 at tag v3.21.2 (2ba82d4), addons/grenades/CfgWeapons.hpp and addons/ballistics/CfgWeapons.hpp", read: 2026-10-30 }
  - { id: a3ro, resource: "https://github.com/NeroTheHero111/A3RO at a4e49c448a, A3RO_A3/CfgAmmo_Explosive_A3.hpp and CfgWeapons_Attachment_A3.hpp (a community rebalance mod; its comments give the vanilla values it replaces)", read: 2026-10-30 }
  - { id: t1, resource: "https://github.com/Tier1Operations/tier1units at b115471f61, t1_ammo_fix/config.cpp (a unit mod loaded after ACE ballistics)", read: 2026-10-30 }
  - { id: agm, resource: "https://github.com/KoffeinFlummi/AGM at 9006bdfbbd, .devfiles/configs/weapon_config.txt (AGM 0.931 config with a commented copy of the 2014 vanilla Throw weapon)", read: 2026-10-30 }
  - { id: t-proj, resource: "research/tests/hook-projectile/README.md (run 2026-10-31, singleplayer and dedicated, VR, @aght_t08)", read: 2026-10-31 }
  - { id: t-gun, resource: "research/tests/grapple-gun-no-ammo/README.md (run 2026-10-31, singleplayer, with and without ACE; manual run 2026-11-01, singleplayer and dedicated, with and without ACE, observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-hear, resource: "research/tests/ai-hearing/README.md (run 2026-10-31, singleplayer, @aght_t08 only)", read: 2026-10-31 }
  - { id: t-cfg, resource: "research/tests/vanilla-config-values/README.md (run 2026-10-31; manual run 2026-11-01 of the Arsenal and Eden's crate inventory observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-drop, resource: "research/tests/hook-ground-item/README.md (run 2026-10-31, dedicated, with and without ACE; manual run 2026-11-01, dedicated, with and without ACE, observed by human:casvanluijtelaar)", read: 2026-11-01 }
---

# Engine: throwing, projectiles, sound and the hook in flight

This file answers topic 8 of the research plan for THR-01 to THR-03, GL-01, GL-02, GUN-01, GUN-04, GUN-06, ITM-03, ITM-04, ROPE-02, SIG-01 and FB-02[^req], and the stories US-001, US-013, US-016, US-017, US-018 and US-028[^stories].

**How the wiki was read.** On 2026-10-30 the live wiki at community.bistudio.com answered every request from `curl` and WebFetch with a Cloudflare challenge (HTTP 403). Every wiki page below is therefore cited by its most recent Wayback Machine snapshot, which carries the capture date, and by the wiki revision (`oldid`) the snapshot shows. One page with no snapshot was read live through Firecrawl. A later revision of a page may say more.

**Projectile event handlers.** The wiki has no separate page for them; they are a section of the Event Handlers page[^eh], which is what is cited.

## 1. A thrown hook that catches instead of exploding (THR-01, THR-02)

### How a throwable is built

- A throwable is three config classes: an ammo in `CfgAmmo`, a magazine in `CfgMagazines` that holds that ammo, and a weapon muzzle that fires that magazine[^cfgammo][^cfgmags]. The magazine's `ammo` names the `CfgAmmo` class it holds, `count` the rounds, and `initSpeed` the "starting speed of missile"[^cfgmags].
- The hand throw is the vanilla weapon `Throw`. Its muzzles inherit from `ThrowMuzzle`, one muzzle per throwable, each listing its magazines (`HandGrenadeMuzzle` with `HandGrenade`, `SmokeShellMuzzle` with `SmokeShell`, and so on), with `reloadTime = 0`, `magazineReloadTime = 2.5` and `autoReload = 1` on `ThrowMuzzle` `(unconfirmed)`: read in a commented copy of the 2014 vanilla config inside AGM 0.931[^agm], not in the game or on the wiki. The CfgWeapons Config Reference describes muzzles in general ("normally only encountered on grenade launcher weapons") but not the `Throw` weapon[^cfgweapons].
- A mod adds its throwable by extending `Throw`: `muzzles[] += {...}` plus one class per muzzle that inherits `ThrowMuzzle` and lists its magazine. ACE3 adds its flares, M84 and others this way[^ace] `(unconfirmed)`: read in a mod's source, not on the wiki. The test `hook-projectile` loads such a muzzle[^t-proj].
- Throwing a magazine consumes it, as any shot does: the hook leaves the inventory when thrown, and comes back only as an item picked up (section 3) `(inference)`.

### Which simulation

The ammo's `simulation` sets how the projectile behaves and how it affects what it hits[^cfgammo]. The CfgAmmo reference sends readers to "Models & Classnames: Simulation Types" for the list[^cfgammo], but that page covers Operation Flashpoint only[^simtypes]. The wiki has no Arma 3 list of simulation types, so what each type does below is read from the config reference's other entries or is marked.

| Simulation | What the wiki says | Fit for a hook |
|---|---|---|
| `shotGrenade` | Not described. `explosionTime` "declares after how many seconds ammo will explode (e.g. used on timed hand grenades)", and `-1` makes it an impact grenade[^cfgammo]. `deflecting`, `deflectionSlowDown` set bouncing[^cfgammo]. | Throws and bounces like a grenade. Where it lands must be read from `Deflected` events or from where it comes to rest, because it does not "hit" in the shell sense `(unconfirmed)`. It explodes at `explosionTime` unless deleted first. |
| `shotShell` | The model is shown only up to an `initSpeed` of about 390 to 450 m/s[^cfgammo]. Changing `shotShell` to `shotBullet` lets a shell pass through trees and removes the recoil on the firing vehicle[^cfgammo]. | Impact projectile: `HitPart` on first contact with position, surface normal, object and surface type, then deleted `(unconfirmed)`. The 40mm grenades use it `(unconfirmed)`: `G_40mm_HE` is a `shotShell` in community configs[^a3ro]. |
| `shotBullet` | See above. Passes through trees[^cfgammo]. | No visible model at speed; not suited. `(inference)` |
| `shotSubmunitions` | `SubmunitionCreated` fires each time a submunition is created[^eh]. `triggerAmmo` triggers a submunition shot as if it hit[^triggerammo]. | A carrier that releases another projectile; no reason to use it for a hook. `(inference)` |
| `shotDeploy` | Not described on any page read. | Unknown; not needed. |

A harmless hook is an ammo with `hit = 0`, `indirectHit = 0`, `indirectHitRange = 0`, `explosive = 0` (fully kinetic), and no `explosionEffects` or `CraterEffects`[^cfgammo]. `hit` is damage on impact, `indirectHit` and `indirectHitRange` are the splash, `explosive` the share of the damage done by explosion[^cfgammo].

**Recommendation** `(inference)`: build the thrown hook as a `ThrowMuzzle` magazine whose ammo is a harmless `shotShell`. It raises `HitPart` once, where the hook first touches something, with the data the edge check of topic 7 needs. A `shotGrenade` gives a truer bounce but no single impact event and a fuse to defuse. In the game, a thrown `shotGrenade` hook raised no `HitPart`: it bounced to rest about 31 m out and went off at its 20 s fuse; a thrown `shotShell` hook raised `HitPart` with position, normal and surface on its first contact, against a wall at 7 m or the ground at 18 m[^t-proj].

### Finding the landing point and the surface

- `FiredMan` fires when a soldier fires any weapon, on foot or from a vehicle, and returns the unit, weapon, muzzle, mode, ammo, magazine, the projectile object and the vehicle[^eh]. `Fired` does the same but not for a unit firing out of a vehicle[^eh]. `FiredNear` "works with thrown weapons (using the 'Throw' weapon) like grenades"[^eh].
- A handler on the projectile reports what happens to it[^eh]:
  - `HitPart`: "triggered when the projectile hits any surface", with the hit object, the shooter, position (ASL), velocity, surface normal, the hit components, radius and surface type. It triggers only for direct hits, not splash.
  - `Deflected`: position, velocity and the object that deflected it.
  - `Explode`: position and velocity; local argument.
  - `HitExplosion`, `Penetrated`, `SubmunitionCreated`, `Deleted`.
  - Projectile event handlers exist since Arma 3 2.10[^eh]. An ammo can also carry config event handlers `init`, `fired` and `ammoHit`[^eh].
- The mission event `ProjectileCreated` fires whenever a projectile is created, since 2.10[^meh]. It catches a hook thrown by a mod that creates the projectile itself rather than through `Fired` `(inference)`; whether ACE advanced throwing and animated throw mods do that is topic 9 and 10's question (CMP-01, CMP-02).
- `getShotParents` returns `[vehicle, instigator]` for a projectile[^shotparents]; `setShotParents` sets them, runs on the server only[^setshotparents]. `getShotInfo` (2.18) returns time to live, fuse distance left, time to explosion and whether the shot is set for deletion[^shotinfo].
- **Locality.** Unguided bullets, shells and rockets are simulated on each machine locally, with no network traffic for their flight[^damage]. The entity `HitPart` handler fires only on the shooter's machine[^eh]. `Fired` and `FiredMan` on a remote unit fire only when that unit is within a range of the camera set by the ammo's highest `visibleFire` and `audibleFire`, scaled by muzzle attachments[^eh]. So a quiet hook may raise no `Fired` on a server or a distant client at all `(inference)`, and each machine's copy of the hook may land in a slightly different place `(inference)`. On a dedicated server, `FiredMan` on the remote unit fired on the server and on a client 20 m and 150 m away for hooks with `audibleFire` and `visibleFire` 0.5; their projectile `HitPart` fired there for hits on the ground, within 0.7 m of the shooter's position at up to 67 m, but not for hits on a building, which only the shooter's machine saw[^t-proj].
- **Consequence for authority** `(inference)`: the shooter's machine reads the landing from its own projectile and sends the server the origin, the hit position, the normal and the hit object; the server runs the edge check and the range check (section 4) itself and decides catch or miss (MP-04; topic 6).

### Catch and miss

- On a catch the mod deletes the projectile and creates the anchor and rope (topic 4) `(inference)`.
- On a miss the hook must visibly fall (FB-01) and then lie on the ground as a pickable item (THR-03). A `shotShell` hook is gone after `HitPart` `(unconfirmed)`, so the falling hook is a new object made at the hit point: a physics weapon holder that holds the hook magazine falls and becomes the item to pick up in one object `(inference)`; see section 3.

## 2. A grapple gun with no ammunition that cannot fire while its hook is out (ITM-04, GUN-01, GUN-04, US-028)

### What the config offers

- `magazines[]` lists the magazines a weapon takes, and `magazineWell[]` the wells whose magazines it also takes[^cfgweapons][^weapguide]. `autoReload` reloads the weapon "automatically once magazine is empty"[^cfgweapons]. `reloadTime` is the delay between shots, in a fire mode[^cfgweapons]. `magazineReloadTime` is the time to change magazines, in a muzzle[^cfgweapons]. `drySound[]` is the click when an empty weapon is fired[^cfgweapons].
- `deleteIfEmpty` decides whether an empty magazine is removed: 0 never, 1 always, -1 (default) removes a magazine of `count = 1` once empty[^cfgmags]. So a one-hook magazine must set `deleteIfEmpty = 0`, or the hook's magazine vanishes on firing[^cfgmags].
- `setAmmo` sets the round count of the loaded magazine of a weapon or muzzle, clipped to the magazine's capacity; the argument must be local, the effect is global[^setammo]. `weaponState` returns weapon, muzzle, fire mode, magazine and round count[^weaponstate].
- `setWeaponReloadingTime` sets the reload phase of the current round, 0 (ready) to 1 (started); "this command does not change a weapon's magazine reloading time"; local argument, local effect[^reloadtime]. A community note says it can "delay or stop the reload event indefinitely" and that the effect is once only `(unconfirmed)`[^reloadtime].
- `forceWeaponFire` and `fire` make a unit fire a muzzle from script; both take local arguments and have global effect[^forcefire][^fire].
- `addUserActionEventHandler` (2.06) runs code when a key action is activated, deactivated or moved; the effect is local[^uaeh]. The full list of action names is on `inputAction/actions`, a page not read. In the game, pulling the trigger on a weapon with no magazine raised `defaultAction`, and so did every left click in the inventory screen[^t-gun].
- `createVehicle` can create ammo classes: the wiki's own example creates `ClaymoreDirectionalMine_Remote_Ammo_Scripted`[^createvehicle]. The wiki does not say whether a projectile created this way flies like a fired one; in the game it flies with `setVelocity` and raises `HitPart` (approach B)[^t-gun].

### The approaches

**A. A magazine of one hook, refilled by script.** The gun takes one magazine, `count = 1`, `deleteIfEmpty = 0`, the weapon `autoReload = 0`. The engine fires the hook; when the hook is back in the gun (caught line reeled in, or a miss reeled back), the server tells the shooter's machine to `setAmmo` the gun back to 1[^setammo] `(inference)`.

- For: the engine plays the shot, the animation and the recoil, raises `Fired`/`FiredMan` for every other mod, and makes AI hear the shot from the ammo's `audibleFire` (section 5). An empty gun clicks dry when fired (`drySound`)[^cfgweapons], which tells the player at once that the hook is out (US-028).
- Against: the player may be able to unload the empty magazine or carry a second one and reload it while the hook is out; Arsenal and crates may list the magazine. Hiding the magazine with `scope = 1` keeps it out of the editor while scripts still use it[^cfgvehicles] `(inference)`: the wiki defines `scope` for `CfgVehicles`, and for magazines only as "private, protected, public"[^cfgmags]. In the game the empty magazine stays in the gun, an empty gun does not fire, and `setAmmo` refills it; but a spare magazine loads with `reload` while the hook is out[^t-gun]. The user saw the gun fire once, refuse while the hook was out, and fire again after the 5 s scripted refill. The inventory screen showed the gun with an empty magazine slot even when loaded, so there was no magazine to drag out, while the HUD showed the magazine by its short name and its one round. The gun could be dropped and picked up and still fired[^t-gun].

**B. No magazine; the fire key launches a scripted hook.** The gun lists no magazines. A `defaultAction` handler, or a CBA keybind (topic 9), creates the hook projectile with `createVehicle` and gives it a velocity `(inference)`.

- For: nothing to unload, carry or refill; the mod alone decides when the gun fires.
- Against: no engine shot, so no `Fired` event, no animation or recoil, no sound and no AI hearing unless the mod makes them; `getShotParents` stays empty unless the server sets it[^setshotparents]; and a scripted projectile flies and raises `HitPart`, but about 40 times as it slid down a wall face[^t-gun]. The user fired gun B by the trigger: it fired a hook, refused for the 5 s the hook was out, then fired again, with "no gun sounds or animations"[^t-gun]. On a dedicated server, a second client saw something leave the shooter's gun "for a frame or two" on both tries; those shots were fired while the shooter's window was in the background, and on the shooter's machine each hook was created and deleted in the same second with no `HitPart`, while the second client logged it at one spot 1.35 m in front of the shooter and then no more[^t-gun]. What a second client sees of a hook that flies normally was not caught.

**C. A normal magazine, with fire blocked while the hook is out** by `setWeaponReloadingTime`. Resting on a community note[^reloadtime], and still needing a refill, it adds nothing to A `(inference)`.

**Recommendation** `(inference)`: approach A, with the magazine hidden (`scope = 1`), the server keeping the gun's "hook out" state, and the refill done only on the server's word. A spare magazine loads while the hook is out[^t-gun], so the mod removes stray copies of it on `Put` and `Take`[^eh], or falls back to B. The loaded magazine itself does not show in the inventory screen, so it cannot be dragged out there[^t-gun]. With CBA and ACE loaded, both guns behaved as without them[^t-gun].

## 3. A missed hook as an item on the ground (THR-03, GL-02)

- A ground item is a weapon holder in `CfgVehicles` (class `WeaponHolder`) holding the item as cargo[^cfgvehicles][^gear]. `forceSupply`, "found only in weapon holders", makes the holder disappear when empty[^cfgvehicles].
- The hook items are magazines: the thrown hook is a `Throw` magazine and the 40mm grapple round a 40mm magazine (sections 1, 6). So the server fills the holder with `addMagazineCargoGlobal`, whose argument and effect are global and which is "MP synchronized"[^addmagcargo]. `addItemCargoGlobal` is the same for items that are not magazines[^additemcargo].
- A player picks it up like any ground item. In the game a player was offered "Take" with the hook's display name both in the scroll menu and in the inventory screen's ground list, for a thrown hook in each of the four holder classes and for a 40mm hook, took each, and raised `Take`[^t-drop]. With CBA and ACE loaded the scroll action and the inventory worked the same; ACE interaction on a hook offered a drag, not a pick-up[^t-drop]. The `Take` event on the unit returns the unit, the container and the class taken, and since 2.14 can be added to a container[^eh]; the mod uses it to tie a pickup to the rope it belongs to `(inference)`.
- A player who picks up a 40mm grapple round's hook gets the 40mm grapple round back (GL-02): the player who took the 40mm hook from its holder received `AGHT_mag_hook_40mm`, the magazine it held[^t-drop].
- Which holder class: `GroundWeaponHolder` lies where it is put; `WeaponHolderSimulated` falls under physics and would show the hook falling (FB-01). Neither class is described on the wiki pages read; in the game all four (`GroundWeaponHolder`, `WeaponHolderSimulated` and their `_Scripted` forms) exist with `scope` 1, and `forceSupply` is 1 on the first two and 0 on the `_Scripted` forms[^t-cfg]. A server-made holder and its hook show on every client and on one who joins later, a `WeaponHolderSimulated` made 3 m up falls to the ground, and an emptied `GroundWeaponHolder` deletes itself[^t-drop]. A player took the hook from all four classes; a player who joined later saw the same holders with the same hooks in the same places as the first[^t-drop]. A scripted `TakeMagazine` took only from the `GroundWeaponHolder`s, which says more about the script's targeting than the classes `(inference)`.

## 4. Range checks for a hook (ROPE-02, GUN-06, US-018)

- The hook's origin is the projectile's position when `FiredMan` fires, and the landing is the `HitPart` position, both ASL[^eh] `(inference)`.
- **Thrown hook and 40mm round** `(inference)`: catch only when the straight distance from the origin to the anchor is at most the item's rope length. A rope that runs from the anchor back towards the thrower and hangs down is never shorter than that distance, so a longer edge can never get a rope. A rope that reaches the edge but not the ground is allowed (CLB-07).
- **Grapple gun** `(inference)`: catch only when the distance from the muzzle to the anchor is at most the gun's server-set maximum range. Because the range is a setting, not config, the hook in flight is checked by script and treated as a miss once it passes the range, rather than relying on the ammo's `timeToLive`, which only removes a projectile after a fixed time[^cfgammo]. `getShotInfo` reads the time to live left on a shot[^shotinfo].
- The throw's own reach is set by the magazine's `initSpeed`[^cfgmags]; the vanilla hand grenade has `initSpeed` 18 and `mass` 10[^t-cfg].
- The server repeats both checks on the data the shooter sends (section 1) `(inference)`.

## 5. Sound that players and AI hear (SIG-01, FB-02, US-013)

### Sound commands

| Command | Who hears it | Notes |
|---|---|---|
| `say3D` | Local effect: only the machine that runs it[^say3d]. | Sound from `CfgSounds`. Optional max distance (default 100 m), pitch, speech/sound channel, offset, speed-of-sound delay (2.18). Returns the sound source object since 2.00. An object says one sound at a time[^say3d]. |
| `say` | Local effect[^say]. | Mimics `say3D` in game scenes; heard only if the camera is within range[^say]. |
| `playSound3D` | Global effect: one call from any machine plays on every machine[^ps3d]. | Plays a file by path at an object or an ASL position, with volume (capped at 5), pitch and a max distance (0 = unlimited); `local = true` keeps it to one machine. A leading backslash must not be used for an addon sound file. Not heard by players who join while it plays (community note)[^ps3d]. |
| `playSoundUI` | Local, through the UI channel[^psui]. | Not positional; for the player's own feedback only. |
| `createSoundSource` | Global[^soundsource]. | Always looping; for ambient sounds, not a one-shot[^soundsource]. |

- `CfgSounds` entries give file, volume (0 to 5), pitch and max distance (default volume × 1000 m)[^descext]. An addon's main config can hold `CfgSounds`; a mission's `description.ext` reaches an addon sound by prefixing `@`[^descext]. `CfgSFX` is for repeating random sounds, where each machine may pick a different sound[^cfgsfx].
- Weapon and impact sounds use sound shaders, with `volume` and a `range` in metres past which the sound is silent[^shaders].
- **For FB-02** `(inference)`: the catch or miss is decided by the server, after the impact, so its sound is a scripted sound: the server calls `playSound3D` once at the anchor or the landing point, with a max distance that sets "nearby". `say3D` would need sending to every machine.

### How AI hear

- `audibleFire`: "how much can AI hear when given weapon is fired"[^cfgammo]. `visibleFire`: how much AI see a unit firing; `visibleFireTime`: how long a shot stays noticeable, values under 5 discouraged because AI test in 5 s cycles[^cfgammo].
- A suppressor scales these through `ItemInfo >> AmmoCoef`: `visibleFire`, `audibleFire`, `visibleFireTime` and `audibleFireTime` are "coefficients for detection upon shooting the weapon"[^weapguide]. The wiki's sample suppressor uses `audibleFire = 0.8`[^weapguide].
- `dangerRadiusHit`: how far AI are alerted by a projectile's impact or explosion; -1 derives it from `hit`, `indirectHit` and `indirectHitRange`[^cfgammo]. `suppressionRadiusHit`: how far AI are suppressed by the impact; -1 turns it off[^cfgammo]. `dangerRadiusBulletClose` works only for bullets[^cfgammo].
- `FiredNear` fires on units within about 69 m of a shot[^eh].
- Vehicle seats can hear through the `CanSeeEar` flag of `xxxCanSee`[^targeting], which shows hearing is a sensor of its own, separate from sound playback `(inference)`.
- **Scripted sounds.** No wiki page read says that `say3D`, `say` or `playSound3D` alert AI; their pages describe only who hears the sound[^say3d][^say][^ps3d]. They do not: `say3D` on a unit or an object and `playSound3D` left OPFOR riflemen at 10 to 80 m behind a wall at `knowsAbout` 0 and `SAFE`[^t-hear].
- **Alerting AI by script.** `reveal` raises a group's knowledge of a target, never lowers it, and with the alternative syntax sets it to a given value from 0 to 4; arguments are global, the effect local, so it runs where the AI group is local[^reveal]. `knowsAbout` reads the knowledge, 0 to 4, and its notes describe how AI spot and lose targets[^knows].

### Vanilla values for comparison

None of these values is on the wiki. The test `vanilla-config-values` dumps them from the running game (2.22, with and without CBA and ACE)[^t-cfg]; the community readings are kept beside them.

| Value | In the game | Community reading |
|---|---|---|
| `G_40mm_HE` `audibleFire` | 30[^t-cfg] | 30, from a comment "30 > 20" in a rebalance mod that lowers it[^a3ro]. |
| `GrenadeHand` `audibleFire` | 0.05[^t-cfg] | 0.05, from a comment "0.05 > 1" in the same mod[^a3ro]. |
| `B_65x39_Caseless` (6.5 mm) `audibleFire` | 40[^t-cfg] | 45 in a unit mod's override, loaded after ACE[^t1]. |
| `B_556x45_Ball` (5.56 mm) `audibleFire` | 35[^t-cfg] | 37 in the same unit mod[^t1]; 33.72 in the rebalance mod[^a3ro]. |
| Suppressor `AmmoCoef` `audibleFire` / `audibleFireTime` | 0.04 / 0.5 for `muzzle_snds_H` and `_M`, 0.03 for `_L`; ACE sets `audibleFire` to 0.1 on all four[^t-cfg] | 0.1 / 0.5 in ACE3 ballistics[^ace]; the rebalance mod has the same for `muzzle_snds_smg_01_F`[^a3ro]. |

A suppressed 6.5 mm shot therefore reaches AI with an effective `audibleFire` of about 40 × 0.04 = 1.6 without ACE and 40 × 0.1 = 4 with ACE, and a suppressed 5.56 mm shot about 1.4 and 3.5 `(inference)`. How the engine turns that number into a distance is not documented.

**For SIG-01** `(inference)`:

- *Grapple gun firing.* With approach A the gun's ammo `audibleFire` decides what AI hear. A value well below the suppressed rifle's effective value, for example 1 to 2, keeps it quieter: hook rounds with `audibleFire` 0.5, 2 and 8 alerted no rifleman at 10 to 80 m behind a wall, where a suppressed 6.5 mm shot alerted the one at 10 m and an unsuppressed one those at 10 and 20 m[^t-hear]. The weapon's own sound shader `range` decides what players hear[^shaders].
- *Hook landing.* AI hear the impact through `dangerRadiusHit`, set to a small radius rather than left at -1, which with `hit = 0` derives to almost nothing[^cfgammo]. Players hear the scripted catch or miss sound from `playSound3D` within its max distance[^ps3d].
- *If scripted sounds do not reach AI,* the server reveals the thrower or shooter to AI groups within the chosen radius (`reveal` with a low value)[^reveal]; scripted sounds do not reach AI[^t-hear], so it is needed if the hook should alert AI at all. A landing with `dangerRadiusHit` 10, 5 m behind a rifleman, did not alert him either[^t-hear].
- SIG-01 does not define "nearby" in metres, nor how AI react; topic 13 should propose both.

## 6. The 40mm grapple round (GL-01, GL-02)

- Since 1.80, weapons list magazine wells in `magazineWell[]`, and `CfgMagazineWells` holds each well as named arrays of magazine classes; a mod adds its own array to an existing well without inheritance[^weapguide]. The first magazine in a weapon's `magazines[]` is the Arsenal default, and Eden's crate widget lists the compatible magazines from it[^weapguide].
- The 40mm grapple round is therefore a magazine whose ammo is the harmless hook (section 1), added to the 40mm wells. The wells of vanilla, RHS, CUP and 3CB, and any CBA well, are topic 10's. The test addon adds to the vanilla `UGL_40x36` well `(unconfirmed)`: the name is read nowhere in this topic's sources; the test `vanilla-config-values` dumps it[^t-cfg].

## 7. Inventory weight, Arsenal and crates (ITM-03)

- `mass` sets "how much an item weighs and how much inventory space it will use"; examples: first aid kit 8, helmet 30, uniform 40, plate carrier 80[^iteminfo]. A weapon's mass is in `WeaponSlotsInfo >> mass`[^weapguide]; an item's in `ItemInfo >> mass`[^iteminfo]; a magazine's in its `CfgMagazines` class, as `Titan_AT` with `mass = 100`[^cfgvehicles]. The wiki gives no conversion from mass to kilograms.
- `scope = 2` makes a class public, `1` protected (usable by script, not listed in the editor), `0` private (base only)[^cfgvehicles]. `scopeArsenal = 2` or `0` shows or hides a class in the Virtual Arsenal, and `scopeCurator` in Zeus[^gear]. A new uniform, vest or headgear is visible in the Arsenal unless `scopeArsenal = 0`[^gear]. `baseWeapon` keeps only base weapons in the Arsenal list[^weapguide].
- A throwable listed in the Arsenal under Throwables and the 40mm round in the launcher's magazine list follow from `scope = 2` and the muzzle and well entries. In the game, with the test addon's `scope = 2` items (two hooks on new `Throw` muzzles, two handguns with `scopeArsenal = 2`, 40mm hooks in `UGL_40x36`), the user found the hooks among the throwables, both guns among the handguns and the 40mm hooks among the MX 3GL's magazines, "everything is there"; Eden's ammo box Equipment Storage listed them all and could add them[^t-cfg]. Whether `scope = 1` keeps a magazine out of both was not tried.
- Scripts put items in crates with `addMagazineCargoGlobal` and `addItemCargoGlobal`[^addmagcargo][^additemcargo].

## What this means for the spec

- **THR-01**: the thrown hook is a magazine fired through a new `Throw` muzzle, so it throws and aims like a grenade[^ace]; a `shotShell` hook gives one `HitPart` at first contact, a `shotGrenade` hook none[^t-proj].
- **THR-02**: the catch decision is made on the server from the shooter's report of the `HitPart` data, because each machine simulates its own copy of the hook[^damage][^eh].
- **THR-03**: a missed hook becomes a weapon holder with the hook magazine, made by the server with `addMagazineCargoGlobal`[^addmagcargo]; pickup is the vanilla "Take" in the scroll menu and the inventory, which works from every holder class and for a player who joins later[^t-drop]. With ACE, ACE interaction offers only a drag, so CTL-02's pick-up in ACE interaction is the mod's own action `(inference)`.
- **GL-01**: the 40mm grapple round is a magazine added to the 40mm magazine wells[^weapguide]; the wells are topic 10's.
- **GL-02**: the dropped holder holds the 40mm grapple round magazine, so the pickup returns the round[^t-drop].
- **GUN-01**: the grapple gun is a weapon whose magazine holds one hook (approach A); the mod must stop a spare magazine being loaded while the hook is out[^t-gun]. Approach B fires with no sound or animation, and a second client may barely see its hook[^t-gun].
- **GUN-04**: "reels back" is the server telling the shooter's machine to `setAmmo` the gun back to one hook[^setammo]; the spec could say how long a reel-back takes. The gun can be dropped and picked up and keeps working[^t-gun], so the refill follows the gun to whoever holds it, and the spec could say what happens to a hook that is out when its gun is dropped `(inference)`.
- **GUN-06**: the maximum range is checked by script in flight and on the server, not by `timeToLive`[^cfgammo].
- **ITM-03**: every item sets `mass`, `scope = 2` and `scopeArsenal = 2`[^iteminfo][^gear], which put the test items in the Arsenal and Eden's crate inventory[^t-cfg]; the gun's internal hook magazine is `scope = 1` and is not an item the player handles `(inference)`.
- **ITM-04**: "uses no ammunition" holds for the player even with approach A, because the one-hook magazine is never offered as an item and does not show in the gun's inventory slot[^t-gun]; the HUD still names it and counts its round, so its short name should read as the hook `(inference)`. The spec could say whether firing while the hook is out gives the dry click.
- **ROPE-02**: the reach is the straight distance from the throw or fire position to the anchor against the rope length `(inference)`.
- **SIG-01**: the spec should define "nearby" in metres for players, and how AI react (alert only, or reveal the thrower). The engine's hook for AI is `audibleFire` for the gun shot and `dangerRadiusHit` for the landing[^cfgammo]; scripted sounds do not reach AI, and neither did a hook landing with `dangerRadiusHit` 10 five metres away[^t-hear].
- **FB-02**: the catch and miss sounds are scripted, played once by the server with `playSound3D`[^ps3d].
- **US-013**: "quieter than a suppressed weapon" can be stated for AI as an `audibleFire` below the suppressed rifle's effective value, which is about 1.6 for a suppressed 6.5 mm rifle without ACE and 4 with ACE[^t-cfg].
- **US-016**: the miss sound and the visible fall come from the scripted sound and a falling holder `(inference)`.
- **US-017**: no holder is made for a grapple gun miss; the hook is counted back into the gun.
- **US-028**: with approach A the gun clicks dry while the hook is out[^cfgweapons], which tells the player at once.

## Open questions

- The live wiki blocked every request on 2026-10-30; all wiki claims rest on snapshots from 2024-06 to 2025-05 (`weaponState` 2021-03). A reader with wiki access should check for later changes to the projectile event handlers and the sound commands.
- **Test `hook-projectile`**[^t-proj]: the roof-edge throws (they need aiming), the ACE repeat, and why some scripted throws did not leave the hand are open; the run was on VR, not Stratis.
- **Test `grapple-gun-no-ammo`**[^t-gun]: what a second client sees of gun B's scripted hook when the shooter's window is in the foreground and the hook flies to a wall; why a hook fired from a background window was deleted at once with no `HitPart`; whether the user hears gun A's dry click while the hook is out (not reported); and whether a spare gun A magazine can be dragged into the gun in the inventory (not run).
- Whether `scope = 1` keeps the gun's hook magazine out of the Arsenal and Eden's crate inventory; the test items were all `scope = 2` (test `vanilla-config-values`).
- Who refills grapple gun A when it is dropped or handed over while its hook is out (GUN-04); test `grapple-gun-no-ammo` dropped it only while loaded.
- Whether `WeaponHolderSimulated` deletes itself once a player empties it, as `GroundWeaponHolder` does: in the manual run of test `hook-ground-item` the user dropped each hook back, so only the `GroundWeaponHolder` logged a deletion.
- **Test `ai-hearing`**[^t-hear]: run without ACE or an AI mod; the ACE and LAMBS repeats, and a hook fired up rather than into a wall, are open. Each result is one sample.
- How the engine turns `audibleFire` into a hearing distance is not documented anywhere read; the test `ai-hearing` gives only points on that curve.
- What `shotDeploy` does; no page read describes it. It is not needed for this mod.
- The full list of key actions (`inputAction/actions`) was not read; `defaultAction` is the fire key in the game (test `grapple-gun-no-ammo`), and it also fires on clicks in the inventory screen, so a handler must ignore those `(inference)`.
- The wiki gives no conversion from `mass` to kilograms; topic 13 can scale the hooks' mass against the examples on the ItemInfo page instead.
- Whether ACE advanced throwing and the animated throw mods fire a custom throwable through `Fired` or create the projectile themselves, and so whether `ProjectileCreated` is needed: topics 9 and 10.

[^req]: spec/client-requirements.md
[^stories]: spec/stories/player/ (US-001, US-013, US-016, US-017, US-018, US-028)
[^cfgammo]: https://web.archive.org/web/20250316122423/https://community.bistudio.com/wiki/CfgAmmo_Config_Reference (oldid 370831)
[^cfgmags]: https://web.archive.org/web/20250226235150/https://community.bistudio.com/wiki/CfgMagazines_Config_Reference (oldid 370827)
[^cfgweapons]: https://web.archive.org/web/20250526044445/https://community.bistudio.com/wiki/CfgWeapons_Config_Reference (oldid 373257)
[^cfgvehicles]: https://web.archive.org/web/20250528004641/https://community.bistudio.com/wiki/CfgVehicles_Config_Reference (oldid 373261)
[^weapguide]: https://web.archive.org/web/20241007051120/https://community.bistudio.com/wiki/Arma_3:_Weapon_Config_Guidelines (oldid 351509)
[^iteminfo]: https://web.archive.org/web/20250214142230/https://community.bistudio.com/wiki/Arma_3:_ItemInfo_Config_Reference (oldid 370830)
[^gear]: https://web.archive.org/web/20250325025944/https://community.bistudio.com/wiki/Arma_3:_Characters_And_Gear_Encoding_Guide (oldid 372999)
[^eh]: https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)
[^meh]: https://web.archive.org/web/20250327162537/https://community.bistudio.com/wiki/Arma_3:_Mission_Event_Handlers (oldid 373075)
[^damage]: https://web.archive.org/web/20250119065535/https://community.bistudio.com/wiki/Arma_3:_Damage_Description (oldid 363298), section "Ballistics and Network Code"
[^simtypes]: https://community.bistudio.com/wiki/Models_%26_Classnames:_Simulation_Types (oldid 255892)
[^shotparents]: https://web.archive.org/web/20250210123900/https://community.bistudio.com/wiki/getShotParents (oldid 349222)
[^setshotparents]: https://web.archive.org/web/20250114220104/https://community.bistudio.com/wiki/setShotParents (oldid 349182)
[^shotinfo]: https://web.archive.org/web/20250119125915/https://community.bistudio.com/wiki/getShotInfo (oldid 369767)
[^triggerammo]: https://web.archive.org/web/20250217033445/https://community.bistudio.com/wiki/triggerAmmo (oldid 339152)
[^createvehicle]: https://web.archive.org/web/20250226161323/https://community.bistudio.com/wiki/createVehicle (oldid 369555)
[^setammo]: https://web.archive.org/web/20250420074409/https://community.bistudio.com/wiki/setAmmo (oldid 369275)
[^reloadtime]: https://web.archive.org/web/20250120022037/https://community.bistudio.com/wiki/setWeaponReloadingTime (oldid 364086)
[^forcefire]: https://web.archive.org/web/20250418101932/https://community.bistudio.com/wiki/forceWeaponFire (oldid 369347)
[^fire]: https://web.archive.org/web/20250216222353/https://community.bistudio.com/wiki/fire (oldid 369149)
[^weaponstate]: https://web.archive.org/web/20210308081314/https://community.bistudio.com/wiki/weaponState (oldid 247999)
[^uaeh]: https://web.archive.org/web/20250420120401/https://community.bistudio.com/wiki/addUserActionEventHandler (oldid 364188)
[^additemcargo]: https://web.archive.org/web/20250221163813/https://community.bistudio.com/wiki/addItemCargoGlobal (oldid 337494)
[^addmagcargo]: https://web.archive.org/web/20250316005319/https://community.bistudio.com/wiki/addMagazineCargoGlobal (oldid 337492)
[^say3d]: https://web.archive.org/web/20250117151904/https://community.bistudio.com/wiki/say3D (oldid 369254)
[^say]: https://web.archive.org/web/20250307194723/https://community.bistudio.com/wiki/say (oldid 338267)
[^ps3d]: https://web.archive.org/web/20250414213540/https://community.bistudio.com/wiki/playSound3D (oldid 364719)
[^psui]: https://web.archive.org/web/20250416063709/https://community.bistudio.com/wiki/playSoundUI (oldid 343785)
[^cfgsfx]: https://web.archive.org/web/20250216105403/https://community.bistudio.com/wiki/CfgSFX (oldid 364030)
[^soundsource]: https://web.archive.org/web/20240918211454/https://community.bistudio.com/wiki/createSoundSource (oldid 369256)
[^descext]: https://web.archive.org/web/20250510031952/https://community.bistudio.com/wiki/Description.ext (oldid 373282), section CfgSounds
[^shaders]: https://web.archive.org/web/20240619142110/https://community.bistudio.com/wiki/Arma_3:_Sound:_cfgSoundShaders (oldid 364298)
[^targeting]: https://web.archive.org/web/20250327172454/https://community.bistudio.com/wiki/Arma_3:_Targeting_Config_Reference (oldid 370821)
[^reveal]: https://web.archive.org/web/20250226164623/https://community.bistudio.com/wiki/reveal (oldid 369307)
[^knows]: https://web.archive.org/web/20250524200029/https://community.bistudio.com/wiki/knowsAbout (oldid 347557)
[^ace]: https://github.com/acemod/ACE3 at tag v3.21.2 (2ba82d4), addons/grenades/CfgWeapons.hpp and addons/ballistics/CfgWeapons.hpp
[^a3ro]: https://github.com/NeroTheHero111/A3RO at a4e49c448a, A3RO_A3/CfgAmmo_Explosive_A3.hpp and CfgWeapons_Attachment_A3.hpp
[^t1]: https://github.com/Tier1Operations/tier1units at b115471f61, t1_ammo_fix/config.cpp
[^agm]: https://github.com/KoffeinFlummi/AGM at 9006bdfbbd, .devfiles/configs/weapon_config.txt
[^t-proj]: research/tests/hook-projectile/README.md (run 2026-10-31, singleplayer and dedicated, VR, @aght_t08)
[^t-gun]: research/tests/grapple-gun-no-ammo/README.md (run 2026-10-31, singleplayer, with and without ACE; manual run 2026-11-01, singleplayer and dedicated, with and without ACE, observed by human:casvanluijtelaar)
[^t-hear]: research/tests/ai-hearing/README.md (run 2026-10-31, singleplayer, @aght_t08 only)
[^t-cfg]: research/tests/vanilla-config-values/README.md (run 2026-10-31; manual run 2026-11-01 of the Arsenal and Eden's crate inventory observed by human:casvanluijtelaar)
[^t-drop]: research/tests/hook-ground-item/README.md (run 2026-10-31, dedicated, with and without ACE; manual run 2026-11-01, dedicated, with and without ACE, observed by human:casvanluijtelaar)
