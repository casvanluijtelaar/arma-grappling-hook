---
type: Finding
title: "M06-014 The build that is published is not the build the gates passed"
description: "By the runbook of a release, hemtt publish builds and signs the release again after G8 and G7 have passed on the build of hemtt release and after the tag, with a new key and a changed file, where spec/07-tech-stack.md has the gates run on the signed build the release ships."
id: M06-014
milestone: M06
raised_by: tester
for: backend
checks: []
stories: [US-082, US-063]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T10:25:00+01:00, note: "The video and its id are in the release commit, before the gates and the tag. HEMTT cannot publish a build that is there, so the build the gates run on is kept, and the user holds the one hemtt publish is about to send to it with tools/release/gated.py compare, at the question HEMTT asks before it connects to Steam: every file but the signatures, the key and the time in meta.cpp must be the same. The published key is another than the one of G7, and the runbook says which a server takes. spec/07-tech-stack.md, section 4; plan/milestones/m06.md; docs/releasing.md; docs/building.md; research/17-releasing-on-the-workshop.md. Two builds of one commit were compared; hemtt publish was not run." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T12:55:00+01:00 }
---

# M06-014 The build that is published is not the build the gates passed

## The promise

`spec/07-tech-stack.md`, section 4, "A release, in order": "(2) G8 and G7 run on the signed build of `hemtt release`, which the release ships". The same section: `hemtt release` "signs it with a key pair it makes for that release, authority `agh_<version>`", and no private key is kept. GEN-03 and the README place the complete source of a release at its tag, `v<version>`.

## What the documents have the release do

`docs/releasing.md`, "A release, in order", at `5f45933`:

- Step 3 runs `hemtt release`, G8 and G7 on it, and tags the release commit.
- Step 4, after the tag, puts the video's id into `.hemtt/publish.toml`, a tracked file. No step commits it, so the tag does not hold it.
- Step 5, the dry run, "builds the release".
- Step 6 runs `hemtt publish`, which "builds your project using `hemtt release` and uploads the build to the Steam Workshop" (`research/17-releasing-on-the-workshop.md`, section 2).

`hemtt release` makes a new key pair on each run (`research/17-releasing-on-the-workshop.md`, section 1). So the build of step 6 is a third one, with its own key. The keys of steps 3, 5 and 6 are all named `agh_0.1.0.bikey` and none verifies the PBOs of another. What reaches subscribers is built from whatever is in the checkout then, and no gate, and neither of the user's two looks, was at that build. Whether the PBOs come out byte for byte the same was not looked at. Section 4 of the spec has the same order, so it contradicts itself: the build of its step 2 is not what its step 5 ships.

This is read from the documents alone. No `hemtt release` or `hemtt publish` was run for it.

## What it costs the player

- An admin who has `agh_0.1.0.bikey` from any build but the published one, such as the one tried on the user's own server in G7, has a key with the right name that kicks every player for a wrong signature.
- A change left in the checkout after the gates goes to the item's 4,288 subscribers unchecked, and Steam keeps no earlier version for them.

## The check

None: publishing cannot be checked on Shakedown, and nobody runs `hemtt publish` for a check. The verify reads the runbook and section 4 for an order in which what is shipped is what the gates passed, or for the words that say what is checked of the build that ships and where its key comes from.

## The verify of 2026-12-27

`docs/releasing.md`, "A release, in order", and `spec/07-tech-stack.md`, section 4, agree: the video's id is in the release commit, the gates run on that commit's `hemtt release` and the tag names it, and the build `hemtt publish` makes is held to the one the gates ran on before anything goes to Steam. The steps that need no Steam were done in a clean checkout of `4e2528e`: `hemtt release`, `gated.py keep` (12 files), `hemtt publish --dry-run`, and `gated.py compare`, which found the same 12 files and named the key as the build's own. With one line added to a file of the build, `compare` exits 1 and names the file. Closed. `hemtt publish` itself was not run.
