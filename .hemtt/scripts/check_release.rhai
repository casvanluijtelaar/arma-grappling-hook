// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// The release contents of G8 (spec/07-tech-stack.md, sections 4 and 5; GEN-03, DOC-01, DOC-02), run with
// `hemtt script check_release` after `hemtt release`. It reads the release folder, .hemttout/release, and
// ends with `fatal` on the first thing missing: the GPL-2.0 text, LICENSE; the README with the copyright and
// no-warranty notice, the license and what it allows, the credits to CBA_A3 and ACE3, the source at the
// release's tag and the written offer, and the player's and the server admin's documentation; the license of
// the CBA_A3 headers the mod includes; one .bikey, the release's own key; and every addon of addons/ packed,
// with its signature by that key. It prints the line below when all of them hold.

// The child of `dir` named `name`, compared as text, or ().
fn child(dir, name) {
    if !dir.is_dir() {
        return ();
    }
    for c in dir.list() {
        if c.file_name() == name {
            return c;
        }
    }
    ()
}

fn need(dir, name, what) {
    let c = child(dir, name);
    if type_of(c) == "()" {
        fatal("G8 release contents: no " + what + " (" + name + ")");
    }
    c
}

fn need_text(text, part, what) {
    if text.index_of(part) < 0 {
        fatal("G8 release contents: the README does not hold " + what + ": " + part);
    }
}

let root = HEMTT_RFS;
let out = need(root, ".hemttout", "build output");
let rel = need(out, "release", "release folder; run hemtt release first");

let license = need(rel, "LICENSE", "GPL-2.0 text").open_file().read();
if license.index_of("GNU GENERAL PUBLIC LICENSE") < 0 || license.index_of("Version 2, June 1991") < 0 {
    fatal("G8 release contents: LICENSE is not the GPL-2.0 text");
}

let readme = need(rel, "README.md", "README").open_file().read();
need_text(readme, "Copyright (C)", "the copyright notice");
need_text(readme, "WITHOUT ANY WARRANTY", "the no-warranty notice");
need_text(readme, "GNU General Public License", "the license's name");
need_text(readme, "repack and redistribute", "what the license lets players and units do");
need_text(readme, "CBA_A3", "the credit to CBA_A3");
need_text(readme, "ACE3", "the credit to ACE3");
need_text(readme, "https://github.com/casvanluijtelaar/arma-grappling-hook", "the repository");
need_text(readme, "at the tag of the release", "the source at the release's tag");
need_text(readme, "Written offer", "the written offer");
need_text(readme, "For players", "the player documentation (DOC-02)");
need_text(readme, "For server admins", "the server admin documentation (DOC-01)");
need_text(readme, "remoteexec.txt", "the BattlEye exclusion (DOC-01)");
need_text(readme, "class CfgRemoteExec", "the whitelist entries (DOC-01)");

let cba = need(need(need(need(rel, "include", "vendored headers' licenses"), "x", "include\\x"), "cba", "include\\x\\cba"), "LICENSE.md", "CBA_A3's license");

let keys = need(rel, "keys", "keys folder").list().filter(|k| k.file_ext() == "bikey");
if keys.len() != 1 {
    fatal("G8 release contents: the keys folder holds " + keys.len() + " .bikey files, not the release's one");
}
let key = keys[0].file_name();
let authority = key.sub_string(0, key.len() - 6);

let addons = need(rel, "addons", "addons folder");
let names = [];
for c in addons.list() {
    names.push(c.file_name());
}
let packed = 0;
for a in root.join("addons").list() {
    if !a.is_dir() {
        continue;
    }
    let pbo = "agh_" + a.file_name() + ".pbo";
    if !names.contains(pbo) {
        fatal("G8 release contents: the addon " + a.file_name() + " is not packed as " + pbo);
    }
    let sig = pbo + "." + authority + ".bisign";
    if !names.contains(sig) {
        fatal("G8 release contents: " + pbo + " has no signature by the release's key, " + sig);
    }
    packed += 1;
}

print("G8 release contents: LICENSE, the README of GEN-03 with DOC-01 and DOC-02, CBA_A3's license, the key " + key + " and " + packed + " signed addons");
