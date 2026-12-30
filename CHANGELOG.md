# Changelog

Every release of Advanced Grappling, the newest first. The entry of a release is the change note the Steam Workshop shows for its update (DOC-04, `docs/releasing.md`). The format is that of [Keep a Changelog](https://keepachangelog.com/en/1.0.0/). The Workshop shows an entry as plain text with headings, so an entry uses no other markup.

## [Unreleased]

### Added

- The 40 mm grapple round is back, as a new item, agh_40mm. Load it into any single-shot 40 mm grenade launcher and fire a hook with a rope of 100 m, about 50 m far. A server can set how fast it leaves the launcher, with the new setting agh_40mmSpeed. It weighs 3 kg.
- The rope lies over what is under it. It hangs from the hook, lies across a roof, a balcony, a wall or a rock, and hangs on down from there, for every player alike.
- Every hook you throw or fire leaves a rope. Near an edge it holds on it; with no edge near, it falls or slides until it lies still, and its rope starts there.
- You climb a rope one stretch at a time. You stop at each edge the rope hangs over, climb over onto it, and get on again on the side you face. A rope over a wall is climbed on both sides.

### Changed

- One grappling hook to throw and to place. The hook of 15 m and the hook of 30 m are each both: throw it as a grenade, or stand at an edge and choose "Place hook" in the scroll menu. There are no hooks to place of their own.
- "Place hook" is in the scroll menu only while you stand at an edge a hook can be placed on.
- The grapple gun has one round, with a rope of 100 m. A server can set the length of its rope and the 40 mm round's, with the new setting agh_ropeLengthRound.
- The hooks weigh less: 1 kg for the hook of 15 m and 2 kg for the hook of 30 m. The grapple gun's round weighs 3 kg.
- For mission makers: three item classes of 0.1.0 are replaced. Put agh_hook_short in the place of agh_placed_short, agh_hook_long in the place of agh_placed_long, and agh_gunhook_long in the place of agh_gunhook_short. The old classes still work in this release, in crates, loadouts and saved Arsenal kits, but the Arsenal does not list them, and the next release takes them away.
- The rope of a hook you place ends on the first thing below that you can stand on. To go on down from a balcony, place another hook there.
- You take a rope back from any point along it, not only at its foot or its hook, and get back the hook or round it was made with.
- You get on a rope within 2 m of it from the top of an edge too, and over a railing or a low wall that stands between.
- You hear one metal cling when a hook hits, wherever it lands.
- A hint that says why something is refused goes after 4 seconds.

### Fixed

- Each rope you place takes one hook from you, on a slow connection too.
- A hook you take back is never lost when your inventory fills up in the same moment: it goes in or lies at your feet.
- Other gear that lies with a hook on the ground stays when you take the hook.
- Climbing over works at the sloping handrail of a staircase.
- In singleplayer your feet stay on the wall while you turn fast on the rope.
- A hook that strikes the front edge of a balcony's floor, right under its parapet, holds on it.
- A hook holds on an edge up to 5 cm further up than the catch height setting, so a wall a little over 1 m above where it strikes counts. This also goes for a hook you place.

## [0.1.0] - 2026-12-27

This update replaces the old Advanced Grappling with a new mod, written from scratch. Read "Removed" and "What a server admin must do" before you update a server or a mission.

### Added

- Hooks to throw, with a 15 m or a 30 m rope. A hook holds on a real edge, such as a roof, a wall top, a container, a balcony or a rock lip, and falls and can be picked up again where there is none.
- Hooks to place at an edge you stand on, with a 15 m or a 30 m rope.
- The grapple gun, a handgun that fires a hook with its rope, with its own ammunition. With the gun in your hands its motor takes you up and down any rope, whatever you carry.
- Climbing by hand, up and down, sliding, walking along the wall, pushing off and swinging, climbing over at the top, and stepping off onto a balcony, a ledge or a roof beside the rope.
- Your weapons on the rope: aim, fire, reload and change between your primary weapon and your sidearm while you hang.
- Ropes everyone shares. The server decides every catch and who is on which rope, one player at a time, any player can climb or retrieve a free rope, and a player who joins later finds every rope as it is.
- Keys of your own for every move in the controls of CBA, and the same moves in the scroll menu.
- Server settings for the rope lengths, the speeds, the launch speeds and what counts as an edge.
- A license, the GNU General Public License version 2 or later: you may modify, repack and redistribute the mod under it.

### Removed

- The old items are gone: the thrown hook Grenade_Grappling_Hook and the 40mm round 1Rnd_Grappling_Hook_shell. A mission, a loadout or an arsenal list that names them loses them. The new hooks to throw are agh_hook_short and agh_hook_long.
- The 40mm round is not in this release. It returns in a later one.
- The single 100 m rope. Ropes are 15 m and 30 m long; a server can set both lengths, up to 100 m.
- Advanced Urban Rappelling is not required. You may take it out of your mod list if nothing else needs it.

### What a server admin must do

- Load CBA_A3 and this mod on the server and on every client. ACE3 is optional.
- On a server that checks signatures, copy this release's key, agh_0.1.0.bikey, from the mod's keys folder into the server's keys folder, and take the old Advanced Grappling key out. Every release has its own key.
- Replace the old item names in missions, loadouts and arsenal lists.
- If a mission whitelists remote execution, or BattlEye filters it, add the entries the README in the mod's folder lists.

### Known limits

- This release is for singleplayer and Windows dedicated servers. It has not been checked on player-hosted servers or on Linux dedicated servers.
- Animated Grenade Throwing does not throw the hooks yet. Throw them with the game's own throw.
- The advanced throw and the interaction menu of ACE3 do not support the hooks yet. Throw them with the game's own throw and use the scroll menu or your keys.
- With the advanced fatigue of ACE3 on, climbing costs no stamina.
