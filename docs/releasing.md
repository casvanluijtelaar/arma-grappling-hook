---
type: Documentation
title: Releasing the mod
description: "How a release's Workshop page, pictures, video and change note are made, how a release is checked, tagged and published to the Workshop item, and which steps are the user's."
---

# Releasing the mod

A release is an update of the Steam Workshop item 3123207499, Advanced Grappling, made with HEMTT (`spec/07-tech-stack.md`, section 4). This page is the runbook: the steps in order, who does each, and the files behind them. Everything up to the tag happens on the machine; pushing the tag, uploading the video and publishing are the user's.

## The files

| File | What it holds |
|---|---|
| `meta.cpp` | `publishedid = 3123207499`, the item every release updates. HEMTT packs it into the release. |
| `.hemtt/publish.toml` | What `hemtt publish` sets on the item: the title, the tags, CBA_A3 as the one required item, and the files of the description, the change note, the main picture and the gallery. |
| `CHANGELOG.md` | One entry per release. The entry of the version in `addons/main/script_version.hpp` is the update's change note (DOC-04). HEMTT turns its headings into Steam's and sends the rest as it is written, so an entry has headings and plain lists and no other markup. |
| `tools/media/page/` | The page of DOC-03: `description.md`, which HEMTT turns into Steam's markup, `main.jpg`, the main picture, and `gallery/`, the other pictures in their order. Each picture is under 1,000,000 bytes and the description under 8,000, which HEMTT refuses otherwise. |
| `tools/media/banner.jpg` | The banner of `README.md`, made from `main.jpg`. It is no part of the Workshop page. |
| `tools/media/` | What makes the pictures, the video and the banner, below. |

## A release, in order

1. **The version and the texts.** Set the version in `addons/main/script_version.hpp`, three numbers: HEMTT reads no changelog entry of a version of four. In `CHANGELOG.md` give the release's entry its date in place of "Unreleased"; it names what the release adds, what it takes away and what a server admin must do. `tools/media/page/description.md` says what the release does and nothing a later release adds, and has one link, to the source.
2. **The pictures and the video**, from the release candidate's build, by the commands of "The pictures and the video" below. The session that makes them looks at every picture and at frames across every clip, and retakes what shows a body in a wall, the HUD, debug text, a jump or a halt. Then `python tools/media/media.py banner`, when `main.jpg` is a new one, and `python tools/media/media.py check`.
3. **The user looks at them, and the video goes to YouTube (the user).** Upload `tools/media/out/advanced-grappling.mp4`, as unlisted or public. Put the 11 characters after `watch?v=` into `.hemtt/publish.toml` as the first entry of `additional_previews`: `{ type = "youtube", video_id = "..." },`.
4. **The release commit.** Commit all of it. Nothing is committed between this commit and the tag; a change after it starts again here.
5. **The gates.** G1 to G6 on the release commit. Then, in a checkout of it with nothing uncommitted, `hemtt release`, `hemtt script check_release`, and `python tools/release/gated.py keep`, which copies the signed build to `releases/gated` and records its commit and the hash of each file. G8 and G7 run on that copy (`spec/07-tech-stack.md`, section 5). The milestone report records what `hemtt --version` printed. The release commit gets the tag `v<version>`.
6. **The dry run (the user looks).** In that checkout, `hemtt publish --dry-run`. It builds the release and prints the item, the version, the title, the description, the change note, the pictures, the video and the required item, connects to no Steam and sends nothing. Then `python tools/release/gated.py compare`.
7. **Publishing (the user).** Push the tag, start Steam with the account that owns the item, and run `hemtt publish` in a terminal of your own, in that checkout. It prints the same summary and asks "Publish to the Steam Workshop?". Leave the question open, and in a second terminal run `python tools/release/gated.py compare`. Answer yes only when it says the files are the same as the build the gates passed; answer no at anything else, and nothing is sent.
8. **The key (the user).** A server that took the key of the kept build, as the one of G7, takes the published one instead: `keys/agh_<version>.bikey` in the mod's folder once Steam has installed the update. Both have the same name, and the kept build's does not verify the published addons. `python tools/release/gated.py compare <that folder>` holds what Steam installed to the build the gates passed. No release has been through this step yet: for 0.1.0 it is open in DEF-16 (`plan/deferred/16-what-0-1-0-was-published-without.md`).

**Why the comparison.** `hemtt publish` cannot upload a build that is there. It always builds the release again, by the steps of `hemtt release`, with a new key pair whose private half it keeps in memory only. For an item that exists it has built, signed and packed the release before it prints its summary and asks, and it connects to Steam only after a yes (HEMTT 1.25.0, `bin/src/commands/publish/mod.rs`, `execute`, and `update.rs`, `prepare`, read on 2026-12-27). So while the question waits, `.hemttout/release` holds what a yes sends; at the publish of 0.1.0 `compare` found the whole signed build there. Two builds of one commit differ in the signatures, the key and the time in `meta.cpp`, and in nothing else (`docs/milestones/m06.md`, "What is published"). A HEMTT that has updated itself since the gates, a file left in `addons/` or a commit after the gates shows as a difference, or is refused.

**Never run `hemtt publish` without `--dry-run` from a script or an agent.** HEMTT asks for a confirmation only in an interactive terminal; anywhere else it publishes at once.

## The pictures and the video

`tools/media/media.py` makes them, with Python's own library, Shakedown and FFmpeg (`spec/07-tech-stack.md`, section 2) and nothing else. `banner` needs FFmpeg alone and no game. For the others, run it from the root of a checkout that has its `shakedown.local.toml`, after `tests\backend\rebuild.cmd` has put that checkout's build in the game folder, with the machine's lock held (`CLAUDE.md`) and nobody at the screen: the game's window must stay on top.

```
python tools/media/media.py pictures           # all pictures, about 2 minutes
python tools/media/media.py pictures 2-hook    # one scene again
python tools/media/media.py film               # the clips, with the game's sound
python tools/media/media.py cut                # tools/media/out/advanced-grappling.mp4
python tools/media/media.py check              # the page, and the video where there is one
python tools/media/media.py banner             # the README's banner, without the game
```

- **The scenes.** Each file of `tools/media/scenes` stages itself in the setup `media` (`shakedown.toml`), singleplayer in Agia Marina on Stratis with CBA and the mod alone, with the helpers of `tools/media/stage.sqf`. Its header names the picture it is for and how many seconds of it are filmed; the film plays the scenes in the order of their names. The hooks, ropes, climbs and moves are the mod's own, called as the mod's keys call them; a script cannot aim, so the scene sets the course of a hook the soldier has thrown or fired.
- **The pictures** are the game's `screenshot`, 1920 x 1080, kept as the best JPEG HEMTT takes.
- **The film** is of the game's window, by FFmpeg's `gdigrab`. With the graphics card's `h264_nvenc` it is of 60 frames a second. Where the driver is too old for this FFmpeg's `h264_nvenc`, the same card encodes through Windows' Media Foundation (`h264_mf`), else the processor does, and the film is of 30: a machine that draws about 40 frames a second beside the film shows an uneven motion at 60 and an even one at 30. `film` plays each scene once unfilmed, so the textures the camera comes near are loaded, and prints how many of a clip's frames differ, still moments counted too. A halt that is left is taken again with `film <scene>`. The window is 40 lines higher than the film, which leaves its top out, where Steam draws its frame counter for a user who has that on.
- **The sound** is what the default speakers play, which `tools/media/loopback.py` records by Windows' loopback, laid on the picture by the machine's clock. So nothing else may play sound on the machine, and the speakers must not be muted in the game's own mixer. Shakedown starts a game silent unless `session start --sound` asks for its sound, which Shakedown has from 0.2.6: `film` refuses an older one, and refuses a clip in which nothing is heard, so no silent video is made. Nothing else tells the game's sound from another program's, so a clip much louder than another take of its scene is taken again.
- **`cut`** fades the clips into each other at the rate they were filmed at, raises the sound of a quiet clip by at most 10 dB, because ropes, boots and wind are far quieter than the shots, and refuses a video that is silent or not 60 to 90 s long.

- **`banner`** cuts `tools/media/banner.jpg`, 1600 x 660, out of `main.jpg`, and writes the title and the tagline on its sky with Windows' own font Bahnschrift. Microsoft's font FAQ (https://learn.microsoft.com/en-us/typography/fonts/font-faq) allows a picture drawn with a font of Windows to be passed on; the font itself is not in the repository. A new `main.jpg` with the climber or the sky elsewhere needs another cut: the numbers are the `BANNER_` constants at the top of the script. Look at it at 900 and at 360 pixels wide, a page's column on GitHub and on a phone.

## What a publish does to the item

A publish replaces the item's whole gallery, tags and required items by those of `.hemtt/publish.toml`, so nothing is added on the Workshop page by hand. HEMTT cannot check a tag's name, the video or the required item without a real publish: look at the item's page after it. Steam took the tags, the video and the required item of 0.1.0 as `.hemtt/publish.toml` names them.

Steam keeps no earlier version for subscribers. How 0.1.0 is taken back is in `plan/milestones/m06.md`, "The way back"; a later release is taken back by publishing the tag before it, with a version above both.
