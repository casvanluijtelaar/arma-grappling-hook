---
okf_version: "0.2"
title: Findings of M00
description: "The findings of milestone M00, one Finding concept per file."
---

# Findings of M00

* [US-064 promises a 15 m let go kills, but with ACE the game's own 15 m fall does not always kill](001-us-064-promises-a-15-m-let-go-kills-but-with-ace-the-game-s-own-15-m-fall-does-not-always-kill.md) - With ACE loaded, a 15 m fall leaves a unit dead or incapacitated at random, so US-064 criterion 2 and CLB-02 cannot both hold; the spec must say which one a let go with ACE is held to.
* [A player who lets go can stay hanging in the air instead of falling](002-a-player-who-lets-go-can-stay-hanging-in-the-air-instead-of-falling.md) - In two singleplayer runs, letting go while holding 2 m, 3 m and 5 m up put the player off the rope but left them in the air, with the game's clock standing still for minutes and no fall and no fall damage.
* [The M00 report says the acceptance suite has no check of US-009 and US-064, though it has nine](003-the-m00-report-says-the-acceptance-suite-has-no-check-of-us-009-and-us-064-though-it-has-nine.md) - docs/milestones/m00.md gives the exit criterion on G6 as not done because the acceptance suite has no check yet, while acceptance/README.md lists nine checks of US-009, US-064, CLB-02 and CTL-01 that have run in all four runs.
* [A let go 8 m up now and then does more leg damage than the game's own fall from there](004-a-let-go-8-m-up-now-and-then-does-more-leg-damage-than-the-game-s-own-fall-from-there.md) - Without ACE, a let go from a still hold 8 m up did legs 0.683 in 1 of 10 let gos at a climb speed of 2 m/s and in 6 of 10 at the default speeds, where the game's own fall from the same point, the same unit at rest, did 0.625 every time.
* [ROPE-01 puts a placed rope's coil on the side it was placed from, which is the top](005-rope-01-puts-a-placed-rope-s-coil-on-the-side-it-was-placed-from-which-is-the-top.md) - ROPE-01 says the spare length coils on the side the rope was thrown, fired or placed from; for a placed hook that side is the top the placer stands on, while docs/placed-rope.md coils it out from the face.
