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
| `tools/media/` | What makes the pictures and the video, below. |

## A release, in order

1. **The version and the texts.** Set the version in `addons/main/script_version.hpp`, three numbers: HEMTT reads no changelog entry of a version of four. In `CHANGELOG.md` give the release's entry its date in place of "Unreleased"; it names what the release adds, what it takes away and what a server admin must do. `tools/media/page/description.md` says what the release does and nothing a later release adds, and has one link, to the source.
2. **The pictures and the video**, from the release candidate's build, by the commands of "The pictures and the video" below. The session that makes them looks at every picture and every clip and retakes what shows a body in a wall, the HUD or debug text. Then `python tools/media/media.py check`.
3. **The gates.** G1 to G6, then `hemtt release` and G8 and G7 on its signed build (`spec/07-tech-stack.md`, section 5). The milestone report records what `hemtt --version` printed. The release commit gets the tag `v<version>`.
4. **The video goes to YouTube (the user).** Upload `tools/media/out/advanced-grappling.mp4`, as unlisted or public. Put the 11 characters after `watch?v=` into `.hemtt/publish.toml` as the first entry of `additional_previews`: `{ type = "youtube", video_id = "..." },`.
5. **The dry run (the user looks).** `hemtt publish --dry-run`. It builds the release and prints the item, the version, the title, the description, the change note, the pictures, the video and the required item, connects to no Steam and sends nothing. Look at it, at every picture and at the video.
6. **Publishing (the user).** Push the tag, start Steam with the account that owns the item, and run `hemtt publish` in a terminal of your own. It prints the same summary and asks before it connects.

**Never run `hemtt publish` without `--dry-run` from a script or an agent.** HEMTT asks for a confirmation only in an interactive terminal; anywhere else it publishes at once.

## The pictures and the video

`tools/media/media.py` makes them, with Python's own library, Shakedown and FFmpeg (`spec/07-tech-stack.md`, section 2) and nothing else. Run it from the root of a checkout that has its `shakedown.local.toml`, after `tests\backend\rebuild.cmd` has put that checkout's build in the game folder, with the machine's lock held (`CLAUDE.md`) and nobody at the screen: the game's window must stay on top.

```
python tools/media/media.py pictures           # all pictures, about 2 minutes
python tools/media/media.py pictures 2-hook    # one scene again
python tools/media/media.py film               # the clips, with the game's sound
python tools/media/media.py cut                # tools/media/out/advanced-grappling.mp4
python tools/media/media.py check              # the page, and the video where there is one
```

- **The scenes.** Each file of `tools/media/scenes` stages itself in the setup `media` (`shakedown.toml`), singleplayer in Agia Marina on Stratis with CBA and the mod alone, with the helpers of `tools/media/stage.sqf`. Its header names the picture it is for and how many seconds of it are filmed; the film plays the scenes in the order of their names. The hooks, ropes, climbs and moves are the mod's own, called as the mod's keys call them; a script cannot aim, so the scene sets the course of a hook the soldier has thrown or fired.
- **The pictures** are the game's `screenshot`, 1920 x 1080, kept as the best JPEG HEMTT takes.
- **The film** is of the game's window, by FFmpeg's `gdigrab`, with the graphics card's encoder where its driver has it, else the processor's. The window is 40 lines higher than the film, which leaves its top out, where Steam draws its frame counter for a user who has that on.
- **The sound** is what the default speakers play, which `tools/media/loopback.py` records by Windows' loopback, laid on the picture by the machine's clock. So nothing else may play sound on the machine, and the speakers must not be muted in the game's own mixer. Shakedown starts a game silent unless `session start --sound` asks for its sound, which Shakedown has from 0.2.6: `film` refuses an older one, and refuses a clip in which nothing is heard, so no silent video is made.
- **`cut`** fades the clips into each other at 60 frames a second and refuses a video that is silent or not 60 to 90 s long.

## What a publish does to the item

A publish replaces the item's whole gallery, tags and required items by those of `.hemtt/publish.toml`, so nothing is added on the Workshop page by hand. HEMTT cannot check a tag's name, the video or the required item without a real publish: look at the item's page after it.

Steam keeps no earlier version for subscribers. How 0.1.0 is taken back is in `plan/milestones/m06.md`, "The way back"; a later release is taken back by publishing the tag before it, with a version above both.
