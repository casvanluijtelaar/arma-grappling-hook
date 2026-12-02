---
type: Research
title: "Engine: ropes and physics"
description: "What Arma 3's rope commands do, what a rope can hang from, how long it can be, what breaks it, how it reaches other machines and what it costs, and whether a physics rope suits a rope players climb."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:51:00+01:00 }
sources:
  - { id: cat, resource: "https://web.archive.org/web/20250526104635/https://community.bistudio.com/wiki/Category:Command_Group:_Ropes_and_Sling_Loading (oldid 139105)", read: 2026-10-30 }
  - { id: ropecreate, resource: "https://web.archive.org/web/20250208101810/https://community.bistudio.com/wiki/ropeCreate (oldid 369210)", read: 2026-10-30 }
  - { id: ropedestroy, resource: "https://web.archive.org/web/20250324191801/https://community.bistudio.com/wiki/ropeDestroy (oldid 309944)", read: 2026-10-30 }
  - { id: ropecut, resource: "https://web.archive.org/web/20250420193252/https://community.bistudio.com/wiki/ropeCut (oldid 353360)", read: 2026-10-30 }
  - { id: ropeunwind, resource: "https://web.archive.org/web/20241214064936/https://community.bistudio.com/wiki/ropeUnwind (oldid 363666)", read: 2026-10-30 }
  - { id: ropeunwound, resource: "https://web.archive.org/web/20250320010240/https://community.bistudio.com/wiki/ropeUnwound (oldid 369179)", read: 2026-10-30 }
  - { id: ropelength, resource: "https://web.archive.org/web/20250119153719/https://community.bistudio.com/wiki/ropeLength (oldid 364981)", read: 2026-10-30 }
  - { id: ropesegments, resource: "https://web.archive.org/web/20241214221315/https://community.bistudio.com/wiki/ropeSegments (oldid 364777)", read: 2026-10-30 }
  - { id: ropeendpos, resource: "https://web.archive.org/web/20250324004615/https://community.bistudio.com/wiki/ropeEndPosition (oldid 369167)", read: 2026-10-30 }
  - { id: ropeattachto, resource: "https://web.archive.org/web/20250211111721/https://community.bistudio.com/wiki/ropeAttachTo (oldid 329674)", read: 2026-10-30 }
  - { id: ropeattachenabled, resource: "https://web.archive.org/web/20250304093654/https://community.bistudio.com/wiki/ropeAttachEnabled (oldid 309984)", read: 2026-10-30 }
  - { id: ropeattachedobjects, resource: "https://web.archive.org/web/20250217082321/https://community.bistudio.com/wiki/ropeAttachedObjects (oldid 349714)", read: 2026-10-30 }
  - { id: ropeattachedto, resource: "https://web.archive.org/web/20200603025755/https://community.bistudio.com/wiki/ropeAttachedTo (oldid 134662)", read: 2026-10-30 }
  - { id: ropesattachedto, resource: "https://web.archive.org/web/20250325014841/https://community.bistudio.com/wiki/ropesAttachedTo (oldid 352477)", read: 2026-10-30 }
  - { id: ropes, resource: "https://web.archive.org/web/20250315213500/https://community.bistudio.com/wiki/ropes (oldid 340878)", read: 2026-10-30 }
  - { id: ropedetach, resource: "https://web.archive.org/web/20250420123653/https://community.bistudio.com/wiki/ropeDetach (oldid 319665)", read: 2026-10-30 }
  - { id: ropesetcargomass, resource: "https://web.archive.org/web/20250214150228/https://community.bistudio.com/wiki/ropeSetCargoMass (oldid 310018)", read: 2026-10-30 }
  - { id: enableropeattach, resource: "https://web.archive.org/web/20250116111542/https://community.bistudio.com/wiki/enableRopeAttach (oldid 310266)", read: 2026-10-30 }
  - { id: settowparent, resource: "https://web.archive.org/web/20250215010937/https://community.bistudio.com/wiki/setTowParent (oldid 363514)", read: 2026-10-30 }
  - { id: a3ropes, resource: "https://web.archive.org/web/20241205122402/https://community.bistudio.com/wiki/Arma_3:_Ropes (oldid 308381)", read: 2026-10-30 }
  - { id: eh, resource: "https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)", read: 2026-10-30 }
  - { id: disablecoll, resource: "https://web.archive.org/web/20250330010812/https://community.bistudio.com/wiki/disableCollisionWith (oldid 370442)", read: 2026-10-30 }
  - { id: physflag, resource: "https://web.archive.org/web/20241206021636/https://community.bistudio.com/wiki/setPhysicsCollisionFlag (oldid 369752)", read: 2026-10-30 }
  - { id: allowdamage, resource: "https://web.archive.org/web/20250420065219/https://community.bistudio.com/wiki/allowDamage (oldid 364134)", read: 2026-10-30 }
  - { id: attachto, resource: "https://web.archive.org/web/20250419211229/https://community.bistudio.com/wiki/attachTo (oldid 364428)", read: 2026-10-30 }
  - { id: ace-deploy, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_deployRopes.sqf", read: 2026-10-30 }
  - { id: ace-serverpfh, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeServerPFH.sqf", read: 2026-10-30 }
  - { id: ace-localpfh, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeLocalPFH.sqf", read: 2026-10-30 }
  - { id: ace-ropebreak, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_onRopeBreak.sqf", read: 2026-10-30 }
  - { id: ace-cut, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_cutRopes.sqf", read: 2026-10-30 }
  - { id: ace-vehicles, resource: "https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/CfgVehicles.hpp", read: 2026-10-30 }
  - { id: req, resource: "spec/client-requirements.md", read: 2026-10-30 }
  - { id: t-hang, resource: "research/tests/rope-hang-and-rest/README.md (run 2026-10-31, singleplayer, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-sync, resource: "research/tests/rope-mp-sync/README.md (run 2026-10-31, dedicated, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)", read: 2026-11-01 }
  - { id: t-count, resource: "research/tests/rope-count-performance/README.md (run 2026-10-31, dedicated, no mods)", read: 2026-10-31 }
  - { id: t-break, resource: "research/tests/rope-break/README.md (run 2026-10-31, singleplayer, no mods)", read: 2026-10-31 }
---

# Engine: ropes and physics

The live Bohemia wiki answered every scripted fetch with a Cloudflare challenge (HTTP 403) on 2026-10-30, so each wiki page is read from its latest Wayback Machine snapshot and cited by that snapshot URL and the page's revision id. The wiki shows locality as two flags: arguments (global GA or local LA) and effect (global GE or local LE). Where a page shows no flag, this file says so. ACE3 is read at tag v3.21.2, the latest release on 2026-10-30, to learn how a maintained mod uses ropes; nothing from it is copied.

## 1. The rope commands

The wiki's rope command group lists 23 commands: `canSlingLoad`, `enableRopeAttach`, `getSlingLoad`, `getTowParent`, `ropeAttachedObjects`, `ropeAttachedTo`, `ropeAttachEnabled`, `ropeAttachTo`, `ropeCreate`, `ropeCut`, `ropeDestroy`, `ropeDetach`, `ropeEndPosition`, `ropeLength`, `ropes`, `ropesAttachedTo`, `ropeSegments`, `ropeSetCargoMass`, `ropeUnwind`, `ropeUnwound`, `setSlingLoad`, `setTowParent`, `slingLoadAssistantShown`[^cat]. The sling-load and tow commands serve helicopters and vehicles and are out of scope (hooks on vehicles are out of scope[^req]); `setTowParent` is noted only because its page shows a rope between two vehicles[^settowparent].

| Command | Arma 3 version | Locality (wiki) | What it does |
|---|---|---|---|
| `ropeCreate` | 1.34 (Take On Helicopters 1.00) | effect global; no argument flag shown | Creates a PhysX rope. Returns the rope object, or `objNull` on failure[^ropecreate]. |
| `ropeDestroy rope` | 1.34 (TKOH 1.00) | none shown | Destroys the rope; detaches it from a vehicle first[^ropedestroy]. |
| `ropeCut [rope, length]` | 1.34 | none shown | Shortens the rope to `length`; detaches whatever hung on its end; the rope stays attached to its transport and is not destroyed even at length 0 or below; a length greater than the current one does nothing[^ropecut]. |
| `ropeUnwind [rope, speed, length, relative]` | 1.34 | arguments local, effect global | Lengthens or shortens the rope with an animation. Speed 0.01–20 m/s, change 0.1–100 m; rope length is in range 0.5–100 m[^ropeunwind]. |
| `ropeUnwound rope` | 1.34 | none shown | False while a `ropeUnwind` animation runs, true when done[^ropeunwound]. |
| `ropeLength rope` | 1.34 | none shown | Length in metres set by `ropeCreate`, `ropeCut`, `ropeUnwind`; stays the same when the rope stretches[^ropelength]. |
| `ropeSegments rope` | 2.04 | none shown | The rope's segment objects. Since 2.12 `objectParent` of a segment returns its rope[^ropesegments]. |
| `ropeEndPosition rope` | 1.34 | none shown | `[startPos, endPos]` in PositionAGL, or `[]` on failure[^ropeendpos]. |
| `[entity, toPoint, downVector] ropeAttachTo rope` | 1.34; short syntax `entity ropeAttachTo rope` 2.10 | none shown | Attaches an entity to the rope's end[^ropeattachto]. |
| `ropeAttachEnabled entity` | 1.34 | none shown | True if the entity can be attached to a rope end[^ropeattachenabled]. |
| `entity enableRopeAttach bool` | 1.34 | arguments local, effect global | Enables or disables rope attachment for the entity[^enableropeattach]. |
| `ropeAttachedObjects transport` | 1.34 | none shown | Entities hanging on ropes from this transport[^ropeattachedobjects]. |
| `ropeAttachedTo cargo` | 1.34 | none shown | The transport a cargo hangs from[^ropeattachedto]. |
| `ropesAttachedTo cargo` | 2.10 | none shown | All transports a cargo hangs from[^ropesattachedto]. |
| `ropes transport` | 1.34 | none shown | All ropes from a transport[^ropes]. |
| `object ropeDetach rope` | 1.34 (TKOH 1.00) | none shown | Detaches the rope's end from the entity on it[^ropedetach]. |
| `ropeSetCargoMass` | TKOH 1.00 only | — | Not present in Arma 3; the wiki points to `setMass`[^ropesetcargomass]. |

`ropeCreate` in Arma 3 has two syntaxes[^ropecreate]:

- `ropeCreate [fromObject, fromPoint, toObject, toPoint, length, ropeStart, ropeEnd, ropeType, nSegments]`: a rope from one object to another.
- `ropeCreate [fromObject, fromPoint, length, ropeStart, ropeEnd, ropeType, nSegments]`: a rope with a free end.
- `fromPoint`/`toPoint` are a memory point name or a model-space offset. `length` defaults to -1. `ropeStart`/`ropeEnd` are `[type, downVector]`; the only end type is `"RopeEnd"` (a hook model from `CfgNonAIVehicles`), it shows only on an object-to-object rope, and there is no rope start type. `ropeType` (since 2.06) is a `CfgVehicles` class, default `"Rope"`. `nSegments` (since 2.14) is the segment count, at most 63. Since 2.14 optional arguments can be skipped with `nil`[^ropecreate].
- The TKOH-era syntax on the same page (`[fromObject, fromPoint, toObject, toPoint, segments, length]` and `[..., length, segments, unroll, ropeType]`) is the Take On Helicopters form[^ropecreate].

Two event handlers belong to ropes, both since 1.34, with no locality flag on the page: `RopeAttach` fires when a rope is attached to an object, `RopeBreak` when a rope is detached from one; both pass `[object1, rope, object2]`, and for sling loading they are added to the helicopter and fire once per rope[^eh]. ACE3 adds `RopeBreak` to the rope objects themselves and reads its arguments as `[rope, helper1, helper2]`[^ace-deploy][^ace-ropebreak]; which object it fires on and in which order the arguments come is `(unconfirmed)` (test `rope-break`).

A code comment in ACE3 says `ropeDetach` "seems a bit broken", and ACE3 does not use it to cut ropes[^ace-cut] `(unconfirmed)`.

## 2. What a rope hangs from, its ends, and its limits

- **The start must be a transport.** `fromObject` "has to be transport vehicle, alive with rope attachment enabled", and `toObject` an entity, alive, with rope attachment enabled[^ropecreate]. A community note lists simulations that count as transports: motorcycle, car, carx, tankx, airplanex, helicopterrtd, shipx, submarinex, paraglide, parachute[^ropecreate] `(unconfirmed)`. A building or a terrain object is not a transport, so a rope cannot start on a roof edge directly; it starts on a helper object placed there `(inference)`. ACE3 does this: its helper class `ace_fastroping_helper` inherits `Helicopter_Base_F`, has its own small model, `destrType = "DestructNo"`, and is created with `allowDamage false`[^ace-vehicles][^ace-deploy].
- **One end can hang free.** The free-end syntax makes a rope with nothing on its end[^ropecreate].
- **Where a free end comes to rest.** The wiki does not say. On flat ground every free end came to rest 0.2 to 0.4 m above the ground within 15 s[^t-hang]. A 30 m rope from an anchor above a cargo tower's roof ended 0.47 m above the ground straight below its start: it passed through the tower instead of lying on the roof, and in game the user saw "one rope going straight through the middle of the tower"[^t-hang].
- **Whether the anchor may have simulation off or be attached** to a building with `attachTo` and still hold a working rope is not on the wiki. ACE3's top hook helper is attached to the helicopter with `attachTo` and is the `toObject` of a rope; the hanging dummy that is the `fromObject` is a free, simulated helper[^ace-deploy]. A community note on `attachTo` says an object attached to some small objects freezes in place and, in multiplayer, may turn invisible[^attachto] `(unconfirmed)`. By the log, a quad bike with simulation off holds a rope in place, and so does one hidden with `hideObjectGlobal`; a quad bike with simulation on falls to the ground with its rope still on it[^t-hang]. An anchor attached to a building also held its rope[^t-hang].
- **A rope is drawn only from a simulated anchor.** None of the ropes from quad bikes 12 m up with simulation off was drawn ("none of the floating bikes have a visible rope"), although the log has each one hanging with its free end where its length puts it[^t-hang]. In multiplayer the same held on a client, for the server's rope and for a rope the client made itself[^t-sync]. Ropes from anchors attached to a tower or a wall with `attachTo`, simulation left on, were drawn, and so was the rope of a hidden (`hideObjectGlobal`) anchor attached to a wall: "I see a rope hanging from nothing"[^t-hang]. So the anchor helper is simulated, can be attached to a building, and can be hidden without hiding its rope `(inference)`. The fallen simulated anchor showed "a rope sticking up about 50 cm above the quadbike, and the rest spooled up on the floor under it"[^t-hang].
- **Length.** `ropeUnwind` states a rope length range of 0.5–100 m[^ropeunwind]. `ropeCreate` caps at 100 m too: a rope asked for 150 m was made 100 m long[^t-hang].
- **Segments.** At most 63 per rope[^ropecreate]. By default about 2 per metre (20 m: 40, 30 m: 60), capped at 63; asking for 64 gives 63[^t-hang]. Each segment is an object (`ropeSegments` returns objects)[^ropesegments]. A community note gives the vanilla segment model height as 0.3 m[^ropelength] `(unconfirmed)`.

## 3. Collision, sag and tension

- A rope is a PhysX object that stretches; the rope class sets `springFactor` ("higher == less stretchy rope"), `torqueFactor` and `dampingFactor[]`[^a3ropes]. It sags and swings under gravity as a chain of segments `(inference: PhysX rope with segments)`. Ropes from attached anchors showed hanging straight down, one "just barely not touching the ground"[^t-hang].
- `disableCollisionWith` does not disable collision between PhysX objects[^disablecoll]. `setPhysicsCollisionFlag` (2.18, arguments global, effect local) turns off PhysX and geometry collision of an object[^physflag]. Whether either acts on rope segments is `(unconfirmed)`.
- Whether rope segments collide with buildings, terrain and players is not on the wiki. A free end rests on terrain; a rope hung through a cargo tower instead of lying on its roof; a player walked through a hanging rope and its end did not move[^t-hang]. In game the user saw a rope pass through the tower's roof and one through a concrete wall's top ("the rope hangs straight through the wall"), and walked through a hanging rope: "I can pass through it, doesn't seem to have any effect"[^t-hang]. So a rope collides with terrain and not with buildings, walls or players `(inference: one tower, one wall, one player)`.
- A rope pulled straight between two points shows taut; the hook end `"RopeEnd"` model shows only on an object-to-object rope[^ropecreate]. FB-01's "taut rope" means a rope whose length is close to the anchor-to-ground distance, so it hangs straight `(inference)`.

## 4. What breaks a rope, and how to stop it

- **Overstretch.** A rope breaks when its current length exceeds `desiredLength * maxRelLenght + maxExtraLenght`; both keys are set on the rope's `CfgVehicles` class and are spelled "Lenght" on purpose[^a3ropes]. The wiki gives only an example class (`maxRelLenght = 1.1`, `maxExtraLenght = 20`); the vanilla `Rope` class has the same two values, `springFactor` and `torqueFactor` 0, and is the only rope class in the vanilla game[^t-hang]. A vanilla rope wound in from 32 m to 1 m under a 7.5 t cargo container did not break: it lifted the container 27.9 m[^t-break].
- **Gunfire and explosions.** A community note says ropes "can be destroyed/cut by shooting at them"[^ropecreate]. In singleplayer, a demolition charge at the middle of a hanging vanilla rope left it whole with damage 0, and so did 30 rifle bullets aimed at its middle; whether those bullets struck the rope is not recorded[^t-break]. The community note stays `(unconfirmed)` for a hit that is known to land.
- **Helpers being destroyed.** ACE3 treats a deleted hook helper as a lost rope and drops the player[^ace-localpfh][^ace-serverpfh]. When an anchor helper is deleted, its ropes go with it `(inference from ropeDestroy detaching from the vehicle first[^ropedestroy] and ACE3's handling)`.
- **A broken rope.** ACE3 marks the rope broken in its `RopeBreak` handler and detaches the unit if the top part broke[^ace-ropebreak]. Whether a broken rope object survives as a detached rope or is deleted is `(unconfirmed)`: no rope broke in test `rope-break`, and `RopeBreak` fired on no anchor or rope[^t-break].

How to stop breaking, for ROPE-06 `(inference)`:

1. A mod rope class: inherit `Rope`, set `maxRelLenght`/`maxExtraLenght` high, pass it as `ropeType` (2.06+)[^ropecreate][^a3ropes]. This stops overstretch breaks.
2. `allowDamage false` on the rope and its segments, run where they are local; the command works only on entities and lasts until locality changes[^allowdamage]. A rope set this way (R3) and a rope left as it was (R2) both survived a charge at their middle[^t-break], so the test does not show what `allowDamage false` adds.
3. A `RopeBreak` handler that recreates the rope at once, as a fallback.

## 5. Multiplayer: who sees a rope, who simulates it

- `ropeCreate` has a global effect[^ropecreate]: a rope made on one machine exists on all. `ropeUnwind` and `enableRopeAttach` take local arguments and have global effect[^ropeunwind][^enableropeattach], so they run where the rope or entity is local. The other rope commands show no flags.
- On a dedicated server, a rope the server makes is local to the server only (`owner` reads 0 there). It reaches a client present from the start and one who joins in progress, with the same 60 segments, length and anchor; but while its anchor has simulation off, `ropeEndPosition` on both clients reads its ends at the map origin, while the server reads them under the anchor[^t-sync]. No client draws that rope, under the anchor or at the origin; nor a rope a client made itself from an anchor with simulation off[^t-sync].
- **With a simulated anchor, each machine runs its own free end.** When the server switched simulation on for its anchor, the bike fell and every machine drew the rope from the anchor, but the free end lay in three places: on the client present from the start about 25 m from the bike towards 45° ("a super long rope shot off from it, into the distance"), on the client who joined in progress about 26 m towards 226°, and on the server 1–3 m from the bike. Each client saw only its own long rope, and both saw the server's markers for the free end about 1 m from the bike[^t-sync]. So the engine sends a rope's existence, length and anchor, not its free end; each machine simulates the free end from whatever start it had `(inference)`. The clients' long ropes fit a free end that started at the map origin, where their `ropeEndPosition` read it, and was pulled back toward the anchor until the rope ran out `(inference)`. A pushed free end and a moving anchor were not run[^t-sync]. The cross-machine rules for the state of a rope (who holds it) are in `research/06-engine-multiplayer.md`.
- ACE3 creates and changes its fast-ropes only on the server (the deploy action is a CBA server event, and the rope work runs in a server per-frame handler), while each client moves its own unit[^ace-vehicles][^ace-deploy][^ace-serverpfh][^ace-localpfh]. ACE3 also sets the hanging helper's mass, centre of mass and velocity each frame "to reduce twitching"[^ace-serverpfh], which suggests a rope carrying a moving load jitters without such help `(inference)`.

## 6. Cost and a rope limit

- The wiki states no cost and no limit on the number of ropes. Per rope it states up to 63 segment objects[^ropecreate][^ropesegments].
- No published figure was found. On the machine the research ran on, a dedicated server and one client near the ropes kept their frame rates at their caps (server about 47.6, client about 120) with 0, 10, 25, 50 and 100 still 30 m ropes, up to 6,000 segments[^t-count]. A cost below those caps does not show, and swinging or climbed ropes were not measured.
- **Proposed default, provisional:** 20 ropes up at once per server, counting editor and Zeus ropes. `(inference)`: a milsim mission rarely needs more than one or two ropes per fire team; 20 covers a platoon assault with spares; each rope is up to 63 physics objects plus its helpers, so 20 ropes are up to about 1,300 simulated objects. Test `rope-count-performance` found no cost from still ropes under the frame-rate caps[^t-count], so it does not replace this value.

## 7. Does a physics rope suit a climbable rope?

`(inference)` from sections 1 to 6 and ACE3's fast-rope:

- **Fit for looks and gravity.** A physics rope gives a rope that hangs, sags, swings and lies where ROPE-01 and FB-01 ask, and is seen by every player (global effect), though each machine places its free end itself (section 5).
- **Not fit to hold the player.** Nothing in the rope commands puts a unit on a rope or moves a unit along one; `ropeAttachTo` hangs an entity on the rope's end[^ropeattachto]. A climber is held and moved by script (see `research/05-engine-player-on-rope.md`), and the rope is drawn to match.
- **How ACE3 makes the rope follow the climber.** It splits one rope into two ropes that meet at a helper: a short top rope from the helper up to the hook, and a bottom rope from the helper hanging free. The unit is attached to the helper. As the unit descends, the server lengthens the top rope and shortens the bottom rope with `ropeUnwind`[^ace-deploy][^ace-serverpfh][^ace-localpfh]. The same pattern fits climbing up and down: the rope passes through the climber's hands at all times.
- **Risks.** Breaks from stretch and possibly from damage (section 4); a free end in a different place on each machine (section 5); cost (section 6); the start of a rope must be a transport helper (section 2). Each has a test.
- **Alternatives** (a static rope model, or a chain of simple objects) are surveyed in `research/02-competing-mods.md`. If the tests show breaks that cannot be stopped or drift that cannot be hidden, a static model posed from anchor to ground is the fallback; it gives up sway and the rope lying on the ground `(inference)`. Test `rope-mp-sync` shows that drift for a rope with a free end[^t-sync]; whether a rope with both ends on helpers is drawn the same on every machine is untested.

## What this means for the spec

- **ROPE-01**: a rope starts at an invisible helper object of the mod's own transport class at the anchor, not at the building; the helper is simulated, since a rope from a helper with simulation off is not drawn, and it may be attached to the building and hidden[^t-hang]. Its free end hangs and comes to rest on the ground; it does not rest on a roof or against a wall, so a rope over a roof edge or a wall top hangs through it (test `rope-hang-and-rest`). Rope length is at most 100 m.
- **ROPE-02**: each item's rope length is a value in the 0.5–100 m range.
- **ROPE-05**: `ropeCreate` has a global effect, so every player, including one who joins in progress, sees the rope from its anchor; but each machine simulates the free end itself, and on a dedicated server two clients and the server put it up to about 25 m apart (test `rope-mp-sync`[^t-sync]). A rope with a free end is not seen alike by every player, so ROPE-05 needs a rope whose bottom does not depend on each machine's simulation, or a looser promise `(inference)`.
- **ROPE-06**: the mod defines its own rope class with high stretch limits and keeps ropes from taking damage; in test `rope-break` neither a demolition charge, 30 rifle bullets aimed at the rope, nor a 7.5 t load broke a vanilla rope[^t-break].
- **FB-01**: "taut" is met by a rope whose length is close to the anchor-to-ground distance; spare length lies at the bottom.
- **CFG-03**: provisional default limit 20 ropes per server, editor and Zeus ropes included; 100 still ropes cost nothing visible under the frame-rate caps of the machine the research ran on[^t-count], so the limit is a choice for the spec, not an engine bound.
- **CLB-01**: the climber is moved by script, and the rope is split at the climber (ACE3's pattern) so it runs through their hands.
- **CLB-07**: the bottom end of a rope is known from `ropeEndPosition` on the server, so a climber can be stopped there; a client's `ropeEndPosition` for a server rope can be far from the server's[^t-sync], so the stop comes from the server's value or the rope's length `(inference)`.
- **MP-01, MP-04**: ropes are created and changed only on the server; `ropeUnwind` runs where the rope is local.

## Open questions

- Does a bullet that is known to strike a rope cut it, and in multiplayer? Test `rope-break` aimed 30 bullets at a rope without recording a hit[^t-break]. What `allowDamage false` adds is open, since a rope without it also survived a charge.
- On which object does `RopeBreak` fire, with which arguments? Nothing broke a rope in test `rope-break`, so it never fired[^t-break].
- Does a broken rope stay as an object or get deleted? Open for the same reason.
- Can a rope look the same on every machine? Each machine simulates the free end itself[^t-sync]. Open: whether a rope with both ends on helpers is drawn the same everywhere, how far a pushed free end and a moving anchor differ between machines, and whether a client's free end starts at the map origin for every server rope or only for one from an anchor with simulation off (test `rope-mp-sync`).
- Why is a rope from an anchor with simulation off not drawn on any machine, although it exists and has positions on the server[^t-hang][^t-sync]? Whether switching simulation on after the rope is made is enough is shown only for the server's rope, whose bike then fell[^t-sync].
- What do swinging or climbed ropes cost, below the frame-rate caps? Test `rope-count-performance` measured still ropes only.
- Is `ropeDetach` reliable? ACE3's comment says no `(unconfirmed)`; the mod does not need it if ropes never carry cargo.
- The transport simulation list on the `ropeCreate` page is a community note `(unconfirmed)`; the mod's helper class inherits a known transport base, as ACE3's does.

[^cat]: https://web.archive.org/web/20250526104635/https://community.bistudio.com/wiki/Category:Command_Group:_Ropes_and_Sling_Loading (oldid 139105)
[^ropecreate]: https://web.archive.org/web/20250208101810/https://community.bistudio.com/wiki/ropeCreate (oldid 369210)
[^ropedestroy]: https://web.archive.org/web/20250324191801/https://community.bistudio.com/wiki/ropeDestroy (oldid 309944)
[^ropecut]: https://web.archive.org/web/20250420193252/https://community.bistudio.com/wiki/ropeCut (oldid 353360)
[^ropeunwind]: https://web.archive.org/web/20241214064936/https://community.bistudio.com/wiki/ropeUnwind (oldid 363666)
[^ropeunwound]: https://web.archive.org/web/20250320010240/https://community.bistudio.com/wiki/ropeUnwound (oldid 369179)
[^ropelength]: https://web.archive.org/web/20250119153719/https://community.bistudio.com/wiki/ropeLength (oldid 364981)
[^ropesegments]: https://web.archive.org/web/20241214221315/https://community.bistudio.com/wiki/ropeSegments (oldid 364777)
[^ropeendpos]: https://web.archive.org/web/20250324004615/https://community.bistudio.com/wiki/ropeEndPosition (oldid 369167)
[^ropeattachto]: https://web.archive.org/web/20250211111721/https://community.bistudio.com/wiki/ropeAttachTo (oldid 329674)
[^ropeattachenabled]: https://web.archive.org/web/20250304093654/https://community.bistudio.com/wiki/ropeAttachEnabled (oldid 309984)
[^ropeattachedobjects]: https://web.archive.org/web/20250217082321/https://community.bistudio.com/wiki/ropeAttachedObjects (oldid 349714)
[^ropeattachedto]: https://web.archive.org/web/20200603025755/https://community.bistudio.com/wiki/ropeAttachedTo (oldid 134662)
[^ropesattachedto]: https://web.archive.org/web/20250325014841/https://community.bistudio.com/wiki/ropesAttachedTo (oldid 352477)
[^ropes]: https://web.archive.org/web/20250315213500/https://community.bistudio.com/wiki/ropes (oldid 340878)
[^ropedetach]: https://web.archive.org/web/20250420123653/https://community.bistudio.com/wiki/ropeDetach (oldid 319665)
[^ropesetcargomass]: https://web.archive.org/web/20250214150228/https://community.bistudio.com/wiki/ropeSetCargoMass (oldid 310018)
[^enableropeattach]: https://web.archive.org/web/20250116111542/https://community.bistudio.com/wiki/enableRopeAttach (oldid 310266)
[^settowparent]: https://web.archive.org/web/20250215010937/https://community.bistudio.com/wiki/setTowParent (oldid 363514)
[^a3ropes]: https://web.archive.org/web/20241205122402/https://community.bistudio.com/wiki/Arma_3:_Ropes (oldid 308381)
[^eh]: https://web.archive.org/web/20250327001933/https://community.bistudio.com/wiki/Arma_3:_Event_Handlers (oldid 373011)
[^disablecoll]: https://web.archive.org/web/20250330010812/https://community.bistudio.com/wiki/disableCollisionWith (oldid 370442)
[^physflag]: https://web.archive.org/web/20241206021636/https://community.bistudio.com/wiki/setPhysicsCollisionFlag (oldid 369752)
[^allowdamage]: https://web.archive.org/web/20250420065219/https://community.bistudio.com/wiki/allowDamage (oldid 364134)
[^attachto]: https://web.archive.org/web/20250419211229/https://community.bistudio.com/wiki/attachTo (oldid 364428)
[^ace-deploy]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_deployRopes.sqf
[^ace-serverpfh]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeServerPFH.sqf
[^ace-localpfh]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_fastRopeLocalPFH.sqf
[^ace-ropebreak]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_onRopeBreak.sqf
[^ace-cut]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/functions/fnc_cutRopes.sqf
[^ace-vehicles]: https://github.com/acemod/ACE3/blob/v3.21.2/addons/fastroping/CfgVehicles.hpp
[^req]: spec/client-requirements.md
[^t-break]: research/tests/rope-break/README.md (run 2026-10-31, singleplayer, no mods)
[^t-hang]: research/tests/rope-hang-and-rest/README.md (run 2026-10-31, singleplayer, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)
[^t-sync]: research/tests/rope-mp-sync/README.md (run 2026-10-31, dedicated, no mods; manual run 2026-11-01 observed by human:casvanluijtelaar)
[^t-count]: research/tests/rope-count-performance/README.md (run 2026-10-31, dedicated, no mods)
