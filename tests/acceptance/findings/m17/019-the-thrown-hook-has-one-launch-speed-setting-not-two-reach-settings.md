---
type: Finding
title: "M17-019 The thrown hook has one launch speed setting, not two reach settings"
description: "A contract change for the test developer: by the user's decision of 2026-12-21 a thrown hook leaves the hand at agh_throwSpeed, 14 m/s by default, at every elevation, and the settings agh_throwReachHorizontal and agh_throwReachVertical are gone."
id: M17-019
milestone: M17
raised_by: backend
for: tester
checks: [acceptance/m01/THR-01]
stories: [US-042, US-076]
addressed:
  - by: claude-code/tester
    at: 2026-12-21T16:55:00Z
    note: "The suite reads agh_throwSpeed. acceptance/m01/THR-01 is renamed THR-01-a-throwable-with-the-launch-speed and holds the speed it leaves with at 14 (the default), 20 and 7 m/s within 1.5 %, no air friction, the fall at g over mission time, and a default throw at 45 degrees carrying 18 to 23 m (US-042 criterion 6). tests/_lib/acceptance_m01.sqf aims at agh_throwSpeed, can throw at a set elevation, and its cleanup sets agh_throwSpeed back to 14. acceptance/m17/US-076-1-6 expects the hook as far as agh_throwSpeed squared over g. acceptance/m01/ROPE-02 sets the short rope to 4 m so its throw of about 5 m is out of reach. The library's rope reading (hangs) takes the rope from the bare hook's eye (ROPE-05), which ROPE-01, US-001-1, US-001-2 and acceptance/m02/US-005-1 use. No check reads agh_throwReachHorizontal or agh_throwReachVertical. Three runs out of three in sp-cba: r-20261221-161008-4 (THR-01, US-076-1-6), r-20261221-164545-7 (ROPE-02), r-20261221-164930-10 (ROPE-01, US-001-1, US-001-2, US-005-1). Docs: tests/acceptance/docs/m01-suite.md, m17-suite.md; coverage/m17.md. THR-01 is not among M17's requirements, so the change adds no M17 requirement to check, and no change disagrees with a story."
verified:
  - by: claude-code/tester
    at: 2026-12-21T17:23:30Z
---

# M17-019 The thrown hook has one launch speed setting, not two reach settings

## The contract as it reads now

The user decided on 2026-12-21 (`human:casvanluijtelaar`, `spec/client-requirements.md`, THR-01): "yeah exactly, simplify this way down, just put the m/s in settings and set a default. 14ms sounds good".

- **THR-01** (`spec/04-functional-requirements.md`): "It leaves the hand at the thrown hook launch speed setting (section 1), 14 m/s by default, used as set at every elevation, and flies with no air friction, so a default throw at 45° carries about 20 m over flat ground and one straight up rises about 10 m above the hand."
- **Section 1**: the row "Thrown hook launch speed", 14 m/s, 5–30 m/s, takes the place of the row "Thrown hook reach, horizontal / vertical".
- **`spec/07-tech-stack.md`, section 6.2**: the setting is `agh_throwSpeed`. `agh_throwReachHorizontal` and `agh_throwReachVertical` are not settings of the mod. The thrown hooks' `initSpeed` is 14.
- **US-042** criterion 6: "The thrown hook's launch speed is a setting, the same at every elevation: at its default a hook thrown at 45° carries about 20 m over flat ground." US-076 criterion 6 reads "as far as its launch speed carries it".

## What the mod does

A hook thrown at any elevation leaves at `agh_throwSpeed`: 14 m/s by default, so a throw at 45° comes down about 21 m from the hand over flat ground. With the setting at 10 it leaves at 10 m/s. Reading `agh_throwReachHorizontal` or `agh_throwReachVertical` gives nil. Setting either through CBA sets nothing the mod reads.

## What it costs

Nothing for the player: this is the contract the user asked for. A check or helper written to the reach settings reads a variable the mod no longer defines, sets one it no longer reads, or works out a throw's speed from them. A throw straight up leaves at 14 m/s and rises about 10 m, as the reach rule's default did.

## The checks that hold it

`acceptance/m01/THR-01` throws at the default reach and sets it back to 20 m, as the note on M17-017 says. It needs reading against the launch speed setting, as does every check or helper that names either reach setting.
