---
type: Research
title: Real equipment
description: "What real grappling hooks, ropes, launched grapnels, pneumatic launchers and powered ascenders weigh, reach and sound like, how a hand-held launcher is built, and how fast a soldier climbs a rope, as the basis for milsim defaults and for the models."
status: stable
generated: { by: "claude-code/research", at: 2026-10-30T23:45:00+01:00 }
sources:
  - { id: apa5, resource: "https://cdn.shopify.com/s/files/1/0515/5127/3131/files/Atlas-Devices_APA-5_Fact-Sheet_2021.pdf", read: 2026-10-30 }
  - { id: apa4, resource: "https://hhenriksen.com/wp-content/uploads/2021/11/Atlas-Devices_APA-4_Fact-Sheet_2021.pdf", read: 2026-10-30 }
  - { id: apa2, resource: "https://cdn.shopify.com/s/files/1/0515/5127/3131/files/Atlas-Devices_APA-2_Fact-Sheet_2023.3.pdf", read: 2026-10-30 }
  - { id: icx, resource: "https://cdn.shopify.com/s/files/1/0186/4505/7600/files/Skylotec_ICX_Manual_Master_Rev_1_v9.pdf", read: 2026-10-30 }
  - { id: icxds, resource: "https://cdn.shopify.com/s/files/1/0186/4505/7600/files/1029067_datasheet_00_enGB.pdf", read: 2026-10-30 }
  - { id: rebspl, resource: "https://cdn.shopify.com/s/files/1/0515/5127/3131/files/rebs-pneumatic-launcher-fact-sheet_2021.pdf", read: 2026-10-30 }
  - { id: rebscl, resource: "https://cdn.shopify.com/s/files/1/0515/5127/3131/files/rebs-compact-launcher-fact-sheet_2021.pdf", read: 2026-10-30 }
  - { id: al50, resource: "https://web.archive.org/web/20140903043220/http://www.plumett.co.uk/page5.html", read: 2026-10-30 }
  - { id: al50ns, resource: "https://web.archive.org/web/20160729203544/http://plumett.co.uk/page12a.html", read: 2026-10-30 }
  - { id: al6309, resource: "https://web.archive.org/web/20160717162543/http://plumett.co.uk/page4.html", read: 2026-10-30 }
  - { id: al35, resource: "https://web.archive.org/web/20160729203151/http://plumett.co.uk/page3.html", read: 2026-10-30 }
  - { id: al95, resource: "https://web.archive.org/web/20160717101712/http://plumett.co.uk/page8.html", read: 2026-10-30 }
  - { id: plumettladder, resource: "https://web.archive.org/web/20160729204555/http://plumett.co.uk/page12.html", read: 2026-10-30 }
  - { id: lgh, resource: "https://web.archive.org/web/20040405114609/http://www.saa-intl.com:80/Lgh.htm", read: 2026-10-30 }
  - { id: lghpatent, resource: "https://patents.google.com/patent/US5448937", read: 2026-10-30 }
  - { id: navylt, resource: "https://tpub.com/gunners/72.htm", read: 2026-10-30 }
  - { id: fm39761, resource: "https://www.globalsecurity.org/military/library/policy/army/fm/3-97-61/ch3.htm", read: 2026-10-30 }
  - { id: fm39761c4, resource: "https://www.globalsecurity.org/military/library/policy/army/fm/3-97-61/ch4.htm", read: 2026-10-30 }
  - { id: fm30611, resource: "https://www.globalsecurity.org/military/library/policy/army/fm/3-06-11/ch3.htm", read: 2026-10-30 }
  - { id: fm32330, resource: "https://www.globalsecurity.org/military/library/policy/army/fm/3-23-30/ch1.htm", read: 2026-10-30 }
  - { id: mcrp, resource: "https://archive.org/stream/MManuals/UsMarinesPhysicalReadinessCombatTraining2004_djvu.txt", read: 2026-10-30 }
  - { id: marlow, resource: "https://cdn.shopify.com/s/files/1/0672/6707/files/marlow-ropes-access-rescue-ropes-issue-6.pdf", read: 2026-10-30 }
  - { id: singingrock, resource: "https://es.singingrock.com/data/downloads/pdf4/Technical_parameters_ropes_2023.pdf", read: 2026-10-30 }
  - { id: rebshooks, resource: "https://hhenriksen.com/rebs-hooks-range/", read: 2026-10-30 }
  - { id: mrhook, resource: "https://botach.com/mr-grappling-hook/", read: 2026-10-30 }
  - { id: m320, resource: "https://en.wikipedia.org/wiki/M320_Grenade_Launcher_Module", read: 2026-12-17 }
  - { id: m320photo, resource: "https://commons.wikimedia.org/wiki/File:PEO_M320_Grenade_Launcher.jpg", read: 2026-12-17 }
  - { id: m320sights, resource: "https://commons.wikimedia.org/wiki/File:M320_Sights.jpg", read: 2026-12-17 }
  - { id: m320peo, resource: "https://peo360portfolio.com/product-details/product/211", read: 2026-12-17 }
  - { id: ag36, resource: "https://en.wikipedia.org/wiki/Heckler_%26_Koch_AG36", read: 2026-12-17 }
  - { id: lmts, resource: "https://www.defense-technology.com/wp-content/uploads/2020/04/40mm-Tactical-Single-Launcher-04.23.pdf", read: 2026-12-17 }
  - { id: rebsclp, resource: "https://hhenriksen.com/rebs-launcher-compact-launcher/", read: 2026-12-17 }
---

# Real equipment

This file gathers the numbers the spec needs for milsim defaults: how heavy a hook and its rope are, how far and high a hook gets by hand, by rifle and by compressed air, how fast a motor and a soldier move up a rope, and how loud a launcher is. Manufacturer data sheets, field manuals and training publications are the source of record. Retailer and distributor pages are marked `(unconfirmed)`. Where no source gives a number, the file says so and any value it offers is marked `(inference)`.

## 1. Hand-thrown grappling hooks

### What doctrine says

- US Army urban doctrine does not recommend a grappling hook and rope for getting into a building. Experiments and training found that ascending by grappling hook and rope "is extremely difficult for the average soldier, and makes a unit more likely to fail their mission". The manual keeps the hook for clearing wire, clearing booby-trapped obstacles and descending to lower floors[^fm30611].
- The same manual tells a soldier climbing a wall on a rope to keep his weapon slung over the firing shoulder and to avoid silhouetting himself in uncleared windows[^fm30611].

### Weight

No military specification sheet for a thrown climbing hook was found. Commercial hooks give these weights:

| Hook | Weight | Rated load | Source |
|---|---|---|---|
| REBS 2.5 in titanium grapnel | 0.37 kg | 1,400 kg | distributor page `(unconfirmed)`[^rebshooks] |
| REBS 5 in titanium grapnel | 0.75 kg | 1,800 kg | distributor page `(unconfirmed)`[^rebshooks] |
| REBS 7 in titanium grapnel | 0.83 kg | 1,350 kg | distributor page `(unconfirmed)`[^rebshooks] |
| REBS 8 in dual titanium grapnel | 2.4 kg | 660 kg | distributor page `(unconfirmed)`[^rebshooks] |
| MR collapsible aluminium hook | 0.72 kg (1.59 lb) or 0.91 kg (2.00 lb); the page gives both | 1,360 kg (3,000 lb) on two blades | retailer page `(unconfirmed)`[^mrhook] |

A thrown climbing hook weighs about 0.4 to 1.0 kg; heavier hooks (2 kg and more) are pole- or launcher-mounted, not thrown `(inference)` from the table above.

### Throwing distance and height

- No field manual or data sheet read gives a throwing distance or height for a grappling hook. The Army's throwing guidance for climbing rope says to throw "up and out" with a few preliminary swings, and into the wind in a cross wind, but gives no distance[^fm39761c4].
- The closest measured figures are for hand grenades. The average soldier throws a 14 oz (397 g) M67 fragmentation grenade 35 m, 15.5 to 19 oz (440 to 540 g) smoke and riot-control grenades 35 to 40 m, and a 32 oz (907 g) M14 incendiary grenade 25 m[^fm32330].
- A hook of 0.5 to 1 kg trailing a rope throws shorter than a grenade of the same weight, because the rope adds drag and mass that grows with distance. A practical horizontal throw is about 10 to 20 m, and a practical height is about 5 to 10 m, roughly a second- or third-floor window or roof edge `(inference)`. This is the weakest number in this file and needs a source or a measured test (see Open questions).

### Rope used with them

No source read names a rope for thrown hooks. A thrown hook uses the same 8 to 11 mm kernmantle rope as the rest of this file (section 2) `(inference)`. The REBS compact launcher, the lightest launched system, uses 6.5 mm static Technora rope with the APA ascenders[^apa5].

## 2. Rope

### Types and issued lengths

- All ropes and cord for military mountaineering are kernmantle: a nylon core inside a woven sheath. Static rope stretches about 1 to 2 percent and is for rope installations; dynamic rope stretches up to a third of its length and is for climbing where the user may fall[^fm39761].
- "For most military applications, a standard 10.5- or 11-millimeter by 50-meter dynamic rope and 11-millimeter by 45-meter static rope will be sufficient"[^fm39761]. Prusik cord on an 11 mm rope is 5 to 7 mm[^fm39761].
- FM 3-97.61 (2002) is superseded by TC 3-97.61 (2012); the 2012 text was not read (see Open questions).
- Atlas Devices sells its ascender ropes in 150 ft (45.7 m) lengths: 6.5 mm, 9.0 mm and 10.5 mm static Technora kernmantle "Toughline"[^apa5][^apa4].
- Rope ladders fired from Plumett launchers are 20 m (AL6309, AL50NS) and 30 m (AL95) at most[^plumettladder].

### Weight per metre

| Rope | Diameter | Weight | Source |
|---|---|---|---|
| Accessory cord | 8 mm | 39.8 g/m | Singing Rock data sheet[^singingrock] |
| Marlow Static LSK (EN 1891 B) | 9 mm | 53 g/m | Marlow data sheet[^marlow] |
| Singing Rock Static 9.0 (EN 1891 B) | 9 mm | 54 g/m | Singing Rock data sheet[^singingrock] |
| Marlow Static LSK (EN 1891 A) | 10.5 mm | 67.2 g/m | Marlow data sheet[^marlow] |
| Singing Rock Static 10.5 (EN 1891 A) | 10.5 mm | 69 g/m | Singing Rock data sheet[^singingrock] |
| Marlow Static LSK (EN 1891 A) | 11 mm | 73.8 g/m | Marlow data sheet[^marlow] |
| Singing Rock Static 11.0 (EN 1891 A) | 11 mm | 80 g/m | Singing Rock data sheet[^singingrock] |
| Singing Rock Patron dynamic | 11 mm | 79 g/m | Singing Rock data sheet[^singingrock] |
| Marlow Static LSK | 12 mm | 90.3 g/m | Marlow data sheet[^marlow] |

Marlow sells its static rope in 50, 60, 100 and 200 m lengths; average break load is 25.4 kN for 9 mm and 35.3 kN for 11 mm[^marlow].

Worked weights `(inference)` from the table: 15 m of 9 mm rope weighs 0.8 kg, 30 m of 9 mm weighs 1.6 kg, and the issued 45 m of 11 mm static weighs 3.3 to 3.6 kg.

### Short and long rope

No source defines a "short" and a "long" grappling rope. Two reference points exist: the issued 45 m static rope[^fm39761] and the 30 to 50 m vertical reach of pneumatic launchers (section 3). A short rope of about 15 m reaches a second- or third-floor edge, and a long rope of about 30 m reaches a five- to eight-storey roof or most cliffs a thrown or launched hook can reach `(inference)`.

## 3. Launched grapnels

### 40 mm grapple rounds

No fielded or catalogued 40 mm grapple or line-throwing round was found in manufacturer, field-manual or procurement sources. The closest real systems fire from the rifle muzzle (below). A 40 mm grapple round is therefore a game invention; its numbers have to be borrowed from the rifle-launched and pneumatic systems `(inference)`.

### Rifle-launched grapnels and line throwers

- **Launched Grapnel Hook (LGH), SAA International.** Built to a US Army requirement to defeat tripwire mines and booby traps, type classified, NSN 1095-01-412-4150. It fits the M16, M4 and G3. Range is "approximately 100 meters with the M-16" and "close to 200 meters with the G-3". It is reusable at least 20 times. The package is grapnel, bullet trap, bridle and retrieval line[^lgh].
- The LGH patent gives a half-pound (0.23 kg) projectile launched at about 100 m/s from a standard military rifle, towing a retrieval line to about 100 m; it can be fired once with a live round and many times with blanks[^lghpatent] `(unconfirmed)`: a patent is not a data sheet.
- The LGH is a horizontal, single-pull tool for dragging tripwires, not a climbing anchor; no source gives a vertical reach or a climbing load for it[^lgh].
- **US Navy rifle line-throwing projectile.** Fired from the M14 with the M64 cartridge or the M16A1 with the M195 cartridge. The nylon shot line is about 550 ft (168 m) long with a 125 lb (57 kg) tensile strength. Maximum reliable range is about 90 yd (82 m) from the M14 and 85 yd (78 m) from the M16A1, with a dry line; a wet line shortens it[^navylt]. It carries a line, not a climbing rope.

### Pneumatic grapnel launchers

| Launcher | Weight | Climbing rope and grapnel: vertical / horizontal | Other | Source |
|---|---|---|---|---|
| Plumett AL50 | not given | 8 mm rope: 35 m / 70 m at 160 bar; 45 m / 95 m at 210 bar | 15 m rope ladder: 20 to 25 m vertical; silenced barrel, no flash or heat; in service with "more than 20 countries"; submersible to 10 m | archived manufacturer page[^al50] |
| Plumett AL50NS (silent) | 7.2 kg, 530 mm long | at 120 bar: 6 mm rope 40 m / 110 m; 8 mm rope 35 m / 90 m; 9 mm rope 30 m / 75 m | 2 kJ muzzle energy; 4 shots from a 500 cc bottle | archived manufacturer page[^al50ns] |
| Plumett AL6309 | 5.2 kg | 8 mm rope 45 m / 110 m; 12.5 mm rope 35 m / 80 m at 80 bar | 20 m rope ladder; up to 9 shots per 500 cc bottle | archived manufacturer page[^al6309] |
| Plumett AL35 mini | 3.2 kg | pilot line only: 40 to 50 m vertical, 110 to 150 m horizontal | 3 shots per charge | archived manufacturer page[^al35] |
| Plumett AL95 (ground-fired) | 14.5 kg | 8 mm rope 95 m vertical; 12 mm 80 m; 15 mm 55 m | 20 shots per 5 l bottle; range up to 400 m with a messenger line | archived manufacturer page[^al95] |
| REBS Compact Launcher | 4.4 kg, 78 cm | 35 m maximum height with grapnel | rope ladder 16 m; 4,500 psi cylinder; multi-shot | Atlas Devices fact sheet[^rebscl] |
| REBS Pneumatic Launcher | 7 kg, 104 cm | 50 m maximum height; 100 m maximum length with grapnel | rope ladder 25 m; multi-shot | Atlas Devices fact sheet[^rebspl] |

What the table shows: a hand-held launcher with an 8 to 9 mm climbing rope reaches 30 to 50 m vertically and 70 to 110 m horizontally, weighs 4.4 to 7.2 kg, and fires 4 to 9 times per air charge. A thicker or longer rope shortens the reach[^al50ns][^al6309][^rebscl][^rebspl].

### How a hand-held launcher is built

What the photographs and data sheets show of the parts, for the grapple gun's model (GUN-01). No real launcher of a grapnel with its line on a spool in the size of a handgun was found: the launchers that carry a climbing rope are 78 cm long and more[^rebscl]. The nearest real weapon that size is the stand-alone single-shot 40 mm launcher.

| Launcher | Length | Barrel | Weight | Action | Source |
|---|---|---|---|---|---|
| M320, stand-alone | 285 mm (11.2 in), by the photograph without its stock `(inference)` | 216 mm (8.5 in) | 1.55 kg (3.42 lb) mounted and empty; 2.9 kg (6.48 lb) stand-alone | single shot, double-action trigger, the breech swings out to the side | programme office page[^m320peo] |
| M320, AG36 | 350 mm | 280 mm | 1.5 kg | the same; the AG36 is 90 mm wide and 210 mm high | `(unconfirmed)`[^m320][^ag36] |
| 40 mm single launcher (less lethal) | 635 to 711 mm with its stock | 356 mm | 1.6 kg | single shot | data sheet, search extract `(unconfirmed)`[^lmts] |

- **The 40 mm launcher.** In the M320's photograph[^m320photo] a slab-sided alloy frame, about 70 mm high, encloses the barrel and is open at both sides through a long round-ended window that shows it. The barrel ends in a collar ahead of the frame. The barrel's hinge, two knuckles and a coil spring on an upright pin, is at the front of the frame and its latch at the rear. The pistol grip, about 38 mm deep and raked back, hangs under the frame's rear end in one polymer part with the trigger housing and guard, held by cross pins, with a lever safety on both sides marked white and red. Ahead of the guard a folding foregrip takes the second hand. Barrels are steel and frames aluminium and polymer[^ag36]. Its leaf sight folds and stands on a bracket at the left[^m320sights].
- **The grapnel launcher.** The REBS Compact Launcher, aluminium and nylon, has a tube barrel on a pistol grip with a guard, and its rope in a drum-shaped container slung straight under the barrel, ahead of the grip; the rope leaves the container's front and loops up round the muzzle to the grapnel's tail[^rebscl]. The container mounts on the barrel and holds 35 m (115 ft) of 8 mm rope[^rebsclp]. The grapnel has spring-loaded arms of titanium and stainless steel[^rebscl].
- **What fits the handgun slot** `(inference)`: the 40 mm launcher's frame, barrel, grip and hinge at their real size, 45 mm barrel and all, without stock and foregrip; the grapnel launcher's place for the rope, with a spool for the container, a motor on its axle as an ascender has (section 4), and the line led through a ring under the muzzle to the grapnel's tail; and sights on a rail in line with the barrel, where a weapon held as a pistol needs them. A spool that size, 84 mm across and 42 mm wide, would hold about 7 m of 5 mm line; the game's line is as long as GUN-06 sets.

The photographs are references to look at: none is in the repository, and the model carries no maker's name or mark. A search for a model of such a launcher under a licence that fits the GPL (`research/12-rules-and-licenses.md`) found none worth using: the detailed ones are sold or under custom licences, and the one CC0 pack found holds simple shapes for an old style of game `(unconfirmed)`. The model is made new.

## 4. Powered rope ascenders

| Ascender | Speed | Max load | Weight | Battery and reach per charge | Source |
|---|---|---|---|---|---|
| Atlas APA-2 | variable, 0 to 0.66 m/s (2.15 ft/s) | 158 kg (350 lb) | 6.2 kg body; 8.1 kg with low-profile battery, 9.6 kg standard, 11.9 kg high capacity | low-profile battery: 90+ m (295 ft) at 113 kg; high-capacity: 427 m (1,400 ft) typical reach | fact sheet[^apa2] |
| Atlas APA-4 ("speed model") | variable, 0 to 1.1 m/s (3.5 ft/s) | 158 kg (350 lb) direct, 317 kg (700 lb) with 2:1 rigging | 7 kg body; 10.3 kg with standard battery | standard battery 3.3 kg: 213 m (700 ft) at 113 kg (250 lb); high-capacity: 427 m | fact sheet[^apa4] |
| Atlas APA-5 | "variable" (no figure) | 272 kg (600 lb) | 6.7 kg body; 10 kg with standard battery | standard battery 3.3 kg: 213 m (700 ft) at 113 kg | fact sheet[^apa5] |
| ActSafe ICX (industrial) | 0 to 0.4 m/s (24 m/min) up and down | 185 kg or one person | 6.8 kg body; 8.1 kg with 1.3 kg battery | about 230 m at 100 kg, continuous ascent at 20 °C; 80 min to charge | manual and data sheet[^icx][^icxds] |

- Speed and load: the APA-5 offers a "high-speed ascent" option "with lower max lift capacity", so a faster motor trades lifting capacity[^apa5]. No data sheet gives separate loaded and unloaded speeds; each gives one variable speed range up to its rated load[^apa2][^apa4][^icx].
- All Atlas models allow an emergency mechanical descent without battery and have a battery that stays safe if punctured by a bullet[^apa5][^apa4][^apa2].
- Reach per charge, in lifts: at 213 m per standard battery, an APA-4 lifts one 113 kg soldier up a 20 m wall about 10 times, and an APA-2 with the low-profile battery about 4 times `(inference)`.
- The motor makes 76 dB (ICX)[^icx].

## 5. Climbing a rope by hand

- The USMC physical readiness test has a rope-climb event meant to resemble "entering and leaving a hovering helicopter, using ropes in house-to-house fighting, and ascending and descending landing nets". The Marine starts seated at the bottom with hands as high as they reach, climbs to touch the 20 ft (6.1 m) mark, then descends "without sliding or dropping". The test is done in full utilities, cartridge belt, suspenders, two full canteens, rifle and helmet[^mcrp].
- Pass is 30 s or less (80 points). Full marks (100 points) is 10 s or less. The scoring table runs to 45 s (65 points)[^mcrp]. As speeds over 6.1 m, including the start from sitting: 0.61 m/s for full marks, 0.20 m/s to pass, 0.14 m/s at the bottom of the table `(inference)`.
- No time is given for the descent[^mcrp]. No source read gives a slide-down speed.
- The load in that test is light (belt, canteens, rifle, helmet), not a combat load with armour and pack. No source read measures how a heavier load slows a rope climb. FM 3-06.11's finding that the average soldier finds hook-and-rope ascent "extremely difficult" stands as the doctrinal statement on fatigue[^fm30611].
- A rope climb is limited by grip and arm strength rather than by aerobic capacity, so a fit soldier tires after one or two building storeys, and added load lowers both speed and the height reached before stopping `(inference)`.

## 6. Sound

- Plumett measured its AL50NS silent launcher down range against a 57 dB background: 65 dB at 50 m and 63 dB at 100 m when fired at 50 bar; 67 dB at 50 m and 65 dB at 100 m at 100 bar. The maker says it fires "without making the explosive noise that is normally emitted by air powered devices"[^al50ns].
- The AL50 has a silencer built into its double-skinned barrel, and compressed air means no flash or heat signature[^al50]. The AL95 also produces no heat, flash or smoke[^al95].
- No source read gives a sound level for an ordinary (non-silenced) pneumatic launcher, the rifle-launched grapnel, or a hook landing on a roof or wall. The rifle-launched systems fire a rifle cartridge, live or blank, so they are as loud as an unsuppressed rifle shot `(inference)` from[^lgh][^navylt].
- A powered ascender runs at 76 dB[^icx].

## Candidate values

Values the spec could adopt as defaults. "Quality" says what backs each one.

| Quantity | Real range | Candidate default | Quality |
|---|---|---|---|
| Thrown hook weight (hook only) | 0.4 to 1.0 kg | 0.8 kg | `(unconfirmed)`: distributor and retailer pages[^rebshooks][^mrhook] |
| Grenade-weight throw distance | 25 m (0.9 kg) to 35 to 40 m (0.4 to 0.5 kg) | reference only | field manual[^fm32330] |
| Thrown hook reach with rope | none sourced | 15 m horizontal, 8 m vertical | `(inference)` |
| Rope type and diameter | 8 to 11 mm kernmantle, static for fixed lines | 9 to 11 mm static | field manual and data sheets[^fm39761][^marlow] |
| Rope weight | 40 to 80 g/m | 55 g/m (9 mm) short; 75 g/m (11 mm) long | data sheets[^marlow][^singingrock] |
| Issued rope length | 45 m static, 50 m dynamic | long rope ceiling 45 m | field manual[^fm39761] |
| Short / long rope | none sourced | 15 m / 30 m | `(inference)` |
| Thrown hook item weight (hook + rope) | none sourced | short 1.6 kg; long 3.0 kg | `(inference)` from the rows above |
| Grapple gun (pneumatic) vertical reach, climbing rope | 30 to 50 m | 40 m | archived manufacturer pages and fact sheets[^al50][^al50ns][^al6309][^rebscl][^rebspl] |
| Grapple gun horizontal reach | 70 to 110 m | 75 m | same[^al50][^al50ns][^al6309][^rebspl] |
| Grapple gun weight | 4.4 to 7.2 kg | 5 kg | same[^rebscl][^al6309][^al50ns][^rebspl] |
| Rifle-launched grapnel range (horizontal, line only) | 78 to 100 m | reference for the 40 mm round | manufacturer page and Navy manual[^lgh][^navylt] |
| 40 mm grapple round reach | no real round exists | short 15 m / long 30 m rope, capped by rope length | `(inference)` |
| Motor (ascender) speed | 0.4 to 1.1 m/s | 0.66 m/s | data sheets[^apa2][^apa4][^icx] |
| Motor load limit | 158 to 272 kg | not modelled (GUN-07) | data sheets[^apa2][^apa5] |
| Motor reach per battery | 90 to 230 m at 100 to 113 kg; up to 427 m with large battery | not modelled | data sheets[^apa2][^apa4][^icxds] |
| Hand climb up, light load | 0.14 to 0.61 m/s; pass 0.20 m/s | 0.3 m/s | training publication[^mcrp] |
| Hand climb down | none sourced | 0.5 m/s | `(inference)` |
| Slide down | none sourced | 3 m/s | `(inference)` |
| Silent launcher noise | 63 to 67 dB at 50 to 100 m (background 57 dB) | 65 dB at 50 m; comparison with a suppressed weapon left to topic 8 | archived manufacturer page[^al50ns] |
| Ascender motor noise | 76 dB | reference only | manual[^icx] |

## What this means for the spec

- **GEN-02**: Doctrine calls hook-and-rope ascent extremely difficult for the average soldier[^fm30611]; milsim defaults favour slow hand climbing, short thrown reach and a motor that is clearly faster.
- **ITM-02**: Real ropes give a short/long split of about 15 m and 30 m with a 45 m ceiling; the long version weighs 1.5 to 2 times the short one `(inference)`.
- **ITM-03**: Inventory weights: thrown hook about 1.6 kg short and 3 kg long, grapple gun about 5 kg, 40 mm round about 0.25 kg plus rope `(inference)`.
- **THR-01**: Real hand throws of a 0.9 kg object reach 25 m on the flat[^fm32330]; a hook with rope reaches less, about 15 m `(inference)`.
- **THR-02**: The rope's length, not the throw, limits the thrown hook in most cases `(inference)`.
- **ROPE-02**: Fixed rope lengths per version match how ropes are issued: in fixed lengths, 45 to 50 m for the issued military ropes[^fm39761].
- **GL-01**: No real 40 mm grapple round exists; the closest real systems (rifle-launched grapnel, rifle line thrower) reach 78 to 100 m horizontally with a light line[^lgh][^navylt]. The round's numbers are a design choice.
- **GUN-01**: A real hand-held grapple launcher is a 4.4 to 7.2 kg pneumatic device[^rebscl][^al50ns]. In the handgun slot it takes the shape of a stand-alone 40 mm launcher with the line's spool under its barrel (section 3) `(inference)`.
- **GUN-02**: Real powered ascenders move 0.4 to 1.1 m/s[^apa2][^apa4][^icx], two to five times the light-load hand climb pass speed[^mcrp] `(inference)`.
- **GUN-06**: A real launcher with climbing rope reaches 30 to 50 m vertically and 70 to 110 m horizontally[^al50ns][^rebspl]; a server default of 40 m vertical / 75 m line fits.
- **GUN-07**: Real ascenders hold one speed range up to a rated load of 158 to 272 kg, so "load does not slow it" matches reality for one soldier with kit[^apa2][^apa5].
- **CLB-01**: Hand climb up 0.14 to 0.61 m/s with a light load[^mcrp]; no source gives climb-down or slide speed.
- **CLB-04**: No source quantifies how load slows a rope climb; the stamina and load model has to be a design choice backed by doctrine's "extremely difficult" finding[^fm30611].
- **SIG-01**: A silent pneumatic launcher measures 63 to 67 dB at 50 to 100 m over a 57 dB background[^al50ns]; this is the only measured launcher sound found. "Nearby" for the gun is under 100 m for a silent launcher `(inference)`.

## Open questions

- **Thrown hook distance and height**: no field manual, data sheet or test gives how far or how high a soldier throws a grappling hook with rope. FM 90-10-1 (1993) is thought to have a grappling-hook section; its PDF on globalsecurity.org is a scan whose text could not be extracted. Read it by eye, or settle the default by a recorded throwing test.
- **TC 3-97.61 (2012)** supersedes FM 3-97.61 (2002); confirm the 10.5/11 mm × 50 m dynamic and 11 mm × 45 m static ropes still stand.
- **Hook weights** come from a distributor (REBS via H. Henriksen) and a retailer (Botach); find a manufacturer data sheet for a thrown tactical grapnel.
- **Climb-down and slide speed**: no source. TC 21-24 (rappelling) and the FRIES/fast-rope publications were not read in full text; they may give descent rates.
- **Load and rope climbing**: no source measures how body armour and pack slow a rope climb. A DTIC study on protective equipment and climbing (ADA567881) could not be downloaded (DTIC returned an HTML page).
- **Unloaded vs loaded motor speed**: data sheets give one variable range; whether the motor runs faster unloaded is unknown.
- **Launcher sound**: only the silenced Plumett AL50NS has measured figures; there is no figure for a standard pneumatic launcher or for a hook striking a roof or wall. The comparison with a suppressed weapon belongs to topic 8.
- **LGH patent** figures (0.23 kg projectile, 100 m/s, 100 m line) are `(unconfirmed)` until matched by the Army type classification or a technical manual for NSN 1095-01-412-4150.
- **40 mm grapple round**: confirm with topic 10 and the user that a fictional round is acceptable, since no real one exists.

[^apa5]: https://cdn.shopify.com/s/files/1/0515/5127/3131/files/Atlas-Devices_APA-5_Fact-Sheet_2021.pdf
[^apa4]: https://hhenriksen.com/wp-content/uploads/2021/11/Atlas-Devices_APA-4_Fact-Sheet_2021.pdf
[^apa2]: https://cdn.shopify.com/s/files/1/0515/5127/3131/files/Atlas-Devices_APA-2_Fact-Sheet_2023.3.pdf
[^icx]: https://cdn.shopify.com/s/files/1/0186/4505/7600/files/Skylotec_ICX_Manual_Master_Rev_1_v9.pdf
[^icxds]: https://cdn.shopify.com/s/files/1/0186/4505/7600/files/1029067_datasheet_00_enGB.pdf
[^rebspl]: https://cdn.shopify.com/s/files/1/0515/5127/3131/files/rebs-pneumatic-launcher-fact-sheet_2021.pdf
[^rebscl]: https://cdn.shopify.com/s/files/1/0515/5127/3131/files/rebs-compact-launcher-fact-sheet_2021.pdf
[^al50]: https://web.archive.org/web/20140903043220/http://www.plumett.co.uk/page5.html
[^al50ns]: https://web.archive.org/web/20160729203544/http://plumett.co.uk/page12a.html
[^al6309]: https://web.archive.org/web/20160717162543/http://plumett.co.uk/page4.html
[^al35]: https://web.archive.org/web/20160729203151/http://plumett.co.uk/page3.html
[^al95]: https://web.archive.org/web/20160717101712/http://plumett.co.uk/page8.html
[^plumettladder]: https://web.archive.org/web/20160729204555/http://plumett.co.uk/page12.html
[^lgh]: https://web.archive.org/web/20040405114609/http://www.saa-intl.com:80/Lgh.htm
[^lghpatent]: https://patents.google.com/patent/US5448937
[^navylt]: https://tpub.com/gunners/72.htm (US Navy Gunner's Mate training manual, chapter 3, line-throwing projectile)
[^fm39761]: https://www.globalsecurity.org/military/library/policy/army/fm/3-97-61/ch3.htm (FM 3-97.61, 2002, para 3-3a)
[^fm39761c4]: https://www.globalsecurity.org/military/library/policy/army/fm/3-97-61/ch4.htm (FM 3-97.61, 2002, para 4-6)
[^fm30611]: https://www.globalsecurity.org/military/library/policy/army/fm/3-06-11/ch3.htm (FM 3-06.11, paras 3-10 and 3-11)
[^fm32330]: https://www.globalsecurity.org/military/library/policy/army/fm/3-23-30/ch1.htm (FM 3-23.30, paras 1-5 to 1-8)
[^mcrp]: https://archive.org/stream/MManuals/UsMarinesPhysicalReadinessCombatTraining2004_djvu.txt (MCRP 3-02A, formerly FMFRP 0-1B, 1988, para 6007 and figure 6-1)
[^marlow]: https://cdn.shopify.com/s/files/1/0672/6707/files/marlow-ropes-access-rescue-ropes-issue-6.pdf
[^singingrock]: https://es.singingrock.com/data/downloads/pdf4/Technical_parameters_ropes_2023.pdf
[^rebshooks]: https://hhenriksen.com/rebs-hooks-range/
[^mrhook]: https://botach.com/mr-grappling-hook/
[^m320]: https://en.wikipedia.org/wiki/M320_Grenade_Launcher_Module
[^m320photo]: https://commons.wikimedia.org/wiki/File:PEO_M320_Grenade_Launcher.jpg (US Army photograph)
[^m320sights]: https://commons.wikimedia.org/wiki/File:M320_Sights.jpg (US Army photograph)
[^m320peo]: https://peo360portfolio.com/product-details/product/211 (M320/M320A1, US Army programme office)
[^ag36]: https://en.wikipedia.org/wiki/Heckler_%26_Koch_AG36
[^lmts]: https://www.defense-technology.com/wp-content/uploads/2020/04/40mm-Tactical-Single-Launcher-04.23.pdf
[^rebsclp]: https://hhenriksen.com/rebs-launcher-compact-launcher/
