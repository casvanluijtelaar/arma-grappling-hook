---
type: Deferred
title: ACE advanced fatigue on the rope
description: "Making climbing a rope drain ACE's advanced fatigue reserves when ACE fatigue is on, as climbing drains vanilla stamina (CLB-04)."
id: DEF-02
state: open
milestone: null
generated: { by: "claude-code/writer", at: 2026-11-01T12:30:00+01:00 }
---

# ACE advanced fatigue on the rope

## Summary

CLB-04 says climbing drains stamina at half the rate sprinting does, and holding still recovers it; without ACE the game does it, through the `stamina` value of the mod's animation states. Under ACE advanced fatigue, climbing costs nothing in the first version. Making it drain ACE's reserves is a later ACE compatibility feature.

## Current behaviour

- With ACE fatigue on, ACE switches off vanilla stamina on the player and simulates its own reserves once a second, so the rope states' `stamina` values do nothing.
- ACE does not read a state's `stamina` value. It takes a duty factor from the animation state's name, 1 for every `agh_rope_*` state, and counts work only while the player moves faster than 0.1 m/s touching the ground or under water (ACE3 3.21.4, `fnc_mainLoop`, `fnc_getAnimDuty`). A player on a rope touches neither, so ACE treats a climb as rest, and the player recovers (`backend/climb/CLB-04-with-ace-fatigue-the-mod-adds-nothing`).
- GUN-07 is not affected: the grapple gun's motor drains nothing anyway.

The research is in `research/09-cba-and-ace.md`, section 9.

## The gap

With ACE loaded, a climb costs a player nothing, so CLB-04 holds only without ACE. ACE has no public API to add work off the ground. Its reserves (`ace_advanced_fatigue_ae1Reserve`, `ae2Reserve`, `anReserve`) and `ace_advanced_fatigue_fnc_addDutyFactor` are marked "Public: No".

## Options

1. **Write ACE's internal reserves** while the player climbs. This is closest to CLB-04, but it may break between ACE releases.
2. **Keep the mod's own climbing rule while ACE runs**, separate from ACE's bar and effects.
3. **Ask ACE for a public API** to add work off the ground, and use it once it exists.

## Recommendation

Option 3 first. Fall back to option 1 behind an ACE compatibility addon pinned to the ACE versions it is tested against, if ACE gives no API.

## Acceptance criteria

- With ACE advanced fatigue on, climbing drains the player's ACE reserves at a rate comparable to half of sprinting, and holding still on the rope recovers them as standing still does.
- A player out of ACE stamina cannot climb further, but can hold on, climb down or let go (CLB-04).
- Climbing by the grapple gun's motor drains nothing (GUN-07).
- A server without ACE starts and runs without errors (CMP-01).
