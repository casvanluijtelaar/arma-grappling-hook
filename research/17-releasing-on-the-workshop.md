---
type: Research
title: Releasing on the Steam Workshop
description: "How HEMTT signs a release and publishes it to an existing Steam Workshop item, and that publishing builds the release again, what that item, Advanced Grappling, holds on 2026-12-22, and what the media of its page can be made with on the machine."
status: draft
generated: { by: "claude-code/research", at: 2026-12-22T12:00:00+01:00 }
sources:
  - { id: hemtt-sign, resource: "https://github.com/BrettMayson/HEMTT/blob/v1.24.0/bin/src/modules/sign.rs", read: 2026-12-22 }
  - { id: hemtt-release, resource: "https://hemtt.dev/commands/release.html", read: 2026-12-22 }
  - { id: hemtt-publish, resource: "https://hemtt.dev/commands/publish.html", read: 2026-12-22 }
  - { id: hemtt-config, resource: "https://hemtt.dev/configuration/index.html", read: 2026-12-22 }
  - { id: hemtt-releases, resource: "https://github.com/BrettMayson/HEMTT/releases", read: 2026-12-22 }
  - { id: hemtt-publish-src, resource: "https://github.com/BrettMayson/HEMTT/blob/v1.25.0/bin/src/commands/publish/mod.rs, update.rs beside it, and ../release.rs", read: 2026-12-27 }
  - { id: hemtt-meta-src, resource: "https://github.com/BrettMayson/HEMTT/blob/v1.25.0/bin/src/modules/meta.rs and sign.rs beside it", read: 2026-12-27 }
  - { id: ws-api, resource: "https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/ (publishedfileids[0]=3123207499)", read: 2026-12-22 }
  - { id: r01, resource: "research/01-advanced-grappling.md", read: 2026-12-22 }
  - { id: old-repo, resource: "https://github.com/casvanluijtelaar/Advanced-Grappling (GitHub API: commits/master, releases)", read: 2026-12-22 }
  - { id: ffmpeg, resource: "winget package Gyan.FFmpeg 9.1, installed on the machine; ffmpeg -encoders", read: 2026-12-22 }
---

# Releasing on the Steam Workshop

## 1. How `hemtt release` signs

HEMTT 1.24.0 signs a release with a key pair it makes for that release. Unless the project names a private key, the sign step generates a 1024-bit BI key whose authority is `{prefix}_{version}`, writes only its public half to `keys/<authority>.bikey` in the release folder, signs every PBO with it as `<pbo>.<authority>.bisign`, and keeps the private half in memory only[^hemtt-sign]. For this mod the authority of release 0.1.0 is `agh_0.1.0`. No private key is written to disk, so a release made this way leaves no signing credential to keep.

A project can instead reuse one key: `[signing] private_key_hash` in its config names a password-encrypted `<authority>.hemttprivatekey` in the project folder, which HEMTT reads after asking for its password, and refuses in CI and when its prefix, name or first commit differ from the project's[^hemtt-sign]. The repository's `.gitignore` already leaves `.hemttprivatekey` and `*.biprivatekey` out.

`hemtt release` builds into `.hemttout/release` and makes `{name}-latest.zip` and `{name}-{version}.zip` in a `releases` folder; `[hemtt.release] sign` and `archive` turn signing and the zip off[^hemtt-release]. The docs name no check of a clean tree or a git tag[^hemtt-release].

## 2. How `hemtt publish` updates a Workshop item

`hemtt publish` "builds your project using `hemtt release` and uploads the build to the Steam Workshop, handling both initial creation and updates of existing items"; Steam must run and be logged in[^hemtt-publish]. It came in HEMTT 1.20.1; 1.22.0 added the description and change note, 1.23.0 a dry run, and 1.24.0 the Workshop metadata settings and a confirmation before publishing, skipped with `--yes`[^hemtt-releases].

- **Which item.** `meta.cpp` at the project root holds `publishedid`; without it publish creates an item[^hemtt-publish].
- **What it sets.** `.hemtt/publish.toml`, or `[hemtt.publish]` in `project.toml` but not both: `title` (at most 128 bytes), `language`, `visibility` (`public`, `friends_only`, `private`, `unlisted`), `tags` (Steam drops a tag it does not know, without error), `description` (a file under 8,000 bytes; Markdown is turned into Steam BBCode), `changelog` (a Keep a Changelog file that must hold the project version, sent as the change note), `preview` (the main picture), `required_items` (Workshop ids) and `additional_previews` (images and YouTube ids, in order; a local video cannot be uploaded)[^hemtt-publish].
- **On an update** "omitted settings preserve the corresponding Workshop metadata", and set ones replace it. When `additional_previews` is set, "every publish removes **all** additional previews on the item, including any added by hand"[^hemtt-publish].
- **What it does not change.** The item's `bis_displayName` is set only when publish creates the item[^hemtt-publish].
- **Safety.** `--dry-run` shows the update without connecting to Steam[^hemtt-publish].
- **What it uploads.** In the source of HEMTT 1.25.0, publish has no way to upload a build that exists: each run, the dry run too, removes the last release and builds and signs a new one, with a new key pair unless the project names a private key[^hemtt-publish-src][^hemtt-meta-src].
- **When it asks.** For an item that exists, publish finishes the release, signature and archive included, before it prints the summary and asks "Publish to the Steam Workshop?", and connects to Steam only after a yes. It does not ask with `--yes`, in CI, or without a terminal[^hemtt-publish-src]. So while the question waits, `.hemttout/release` holds what a yes uploads (inference, from the order of the calls; not seen in a real publish).
- **What differs between two builds.** A release build writes the time into `meta.cpp` of the release folder[^hemtt-meta-src].

Not documented: whether publish checks that the logged-in account owns the item, whether setting `required_items` removes an item missing from the list, and what an update does to an item Steam has removed.

## 3. The item the release updates

Workshop item 3123207499 is Advanced Grappling, the predecessor[^r01]. On 2026-12-22 Steam's public API reports: title "Advanced Grappling"; created 2023-12-26, updated 2026-02-22; 4,288 current subscribers, 9,504 over its life, 264 favourites; tags Mod, Equipment, Mechanics, Weapon; one preview picture; visibility public and not banned[^ws-api]. Its description says it adds a thrown grappling hook and a 40mm round, and that CBA and Advanced Urban Rappelling are required[^ws-api].

On 2026-10-30 the page, opened by its owner, said the item was removed for breaking the Steam Community & Content Guidelines, while the same API also reported it public and not banned[^r01]. So the API cannot tell whether the item is removed; only its owner's view of the page can. On 2026-12-22 its owner (`human:casvanluijtelaar`) found it not removed. What the research found could have caused the removal, and what a new release must avoid to stay listed, is in `01-advanced-grappling.md`, sections 5 and 6: assets it did not make, another mod's code shipped as its own, a native DLL, links or adverts in the description, and no stated license[^r01].

What the release changes for a subscriber of the old item (inference, from section 1 of `01-advanced-grappling.md` and `spec/`): the old classes `Grenade_Grappling_Hook` and `1Rnd_Grappling_Hook_shell` are gone, so a mission saved with them loses those items; the 40mm round comes back only with M07, in release 0.2.0; Advanced Urban Rappelling is no longer needed; and a server that checks signatures needs the release's own `.bikey`.

The old build's source is the repository `casvanluijtelaar/Advanced-Grappling`, whose last commit, `54fcf86` ("cleanup"), was pushed on 2026-02-22, the day of the item's last update, and has no GitHub release[^old-repo]. Building that commit is the way back to the old item's content; that it is byte for byte the published build is not checked.

## 4. Making the page's media on the machine

- **Stills.** The game's `screenshot` command saves the frame as it is drawn, so a scene staged and filmed in the game gives the mod's own in-game pictures, the kind of preview `01-advanced-grappling.md` found least likely to break Steam's rules[^r01].
- **Video.** FFmpeg 9.1 (the Gyan full build, installed with winget on 2026-12-22) has the GPU's encoders `h264_nvenc`, `hevc_nvenc` and `av1_nvenc` on this machine, an NVIDIA RTX 2000 Ada[^ffmpeg], and captures a window or the desktop on Windows. The Workshop takes a video only as a YouTube id (section 2), so a video made here reaches the page through a YouTube upload.
