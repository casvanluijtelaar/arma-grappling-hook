// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
//
// Gate G2, the name check (spec/07-tech-stack.md, section 5; PLAT-02), run with `hemtt script check_names`.
// Every file and folder under addons/ is lower case, and every path the config and scripts name matches a
// file in case: each #include, each \z\agh\addons\... path written in a file, and each CfgFunctions entry
// AGH_CFGFUNC(name,file), whose file is functions\fn_<file>.sqf of its addon. A path into \x\cba\ is
// looked up in include/x/cba; a path into the game's own files (\A3\...) is not, since those are not in the
// repository. $PBOPREFIX$ is HEMTT's prefix file and is not named by the game. Names are compared as text,
// from the folder listings of the real file system, never by opening a path, so the result is the same on
// a file system that ignores case as on one that does not. It ends with `fatal` on the first name that
// fails, and prints the line below when every name holds.
//
// It also holds the tags of the backend's in-game checks (spec/07-tech-stack.md, section 6.7, "In-game checks
// (G7)"): every check under tests/backend/ that hands over (skd_fnc_handOver) lies in tests/backend/g7/ and every
// check there carries the tags G7 and G7-mNN and no other, so no selection by a tag of the other checks, `backend`,
// an area, a milestone or an ID, starts a hand over; and no other check carries a G7 tag.

// The exact-case path of `rel` (parts split on \ or /) below `base`, or () when a part matches no name of
// its folder in case.
fn resolve_exact(base, rel) {
    let r = rel;
    r.replace("/", "\\");
    let here = base;
    for part in r.split("\\") {
        if part == "" || part == "." {
            continue;
        }
        if part == ".." {
            here = here.parent();
            continue;
        }
        if !here.is_dir() {
            return ();
        }
        let found = ();
        for child in here.list() {
            if child.file_name() == part {
                found = child;
                break;
            }
        }
        if type_of(found) == "()" {
            return ();
        }
        here = found;
    }
    here
}

// A path as the game names it, looked up in the repository: () when it matches nothing in case, "outside"
// for the game's own files.
fn resolve_game(root, path, from_dir) {
    let lower = path.to_lower();
    if lower.starts_with("\\z\\agh\\addons\\") {
        return resolve_exact(root.join("addons"), path.sub_string(14));
    }
    if lower.starts_with("\\x\\cba\\") {
        return resolve_exact(root.join("include").join("x").join("cba"), path.sub_string(7));
    }
    if path.starts_with("\\") {
        return "outside";
    }
    resolve_exact(from_dir, path)
}

// Whether a character may stand in a path written in a file.
fn path_char(c) {
    (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '.' || c == '\\'
}

let root = HEMTT_RFS;
let addons = root.join("addons");

// Every file and folder under addons/, with its path relative to the root, walked with a stack.
let stack = [[addons, "addons"]];
let files = [];
while stack.len() > 0 {
    let top = stack.pop();
    let dir = top[0];
    let rel = top[1];
    for child in dir.list() {
        let name = child.file_name();
        let child_rel = rel + "\\" + name;
        if name != "$PBOPREFIX$" && name != name.to_lower() {
            fatal("G2: not lower case: " + child_rel);
        }
        if child.is_dir() {
            stack.push([child, child_rel]);
        } else {
            files.push([child, child_rel]);
        }
    }
}

let named = 0;
for entry in files {
    let file = entry[0];
    let rel = entry[1];
    let ext = file.file_ext().to_lower();
    if !(ext == "sqf" || ext == "cpp" || ext == "hpp" || ext == "inc" || ext == "ext") {
        continue;
    }
    // The addon is the first folder below addons\.
    let addon = rel.split("\\")[1];
    let text = file.open_file().read();
    let paths = [];
    for raw in text.split("\n") {
        let line = raw;
        line.trim();
        if line.starts_with("#include") {
            let a = line.index_of("\"");
            if a >= 0 {
                let b = line.index_of("\"", a + 1);
                if b > a {
                    paths.push(line.sub_string(a + 1, b - a - 1));
                }
            }
        }
        // Each \z\agh\addons\... path written on the line.
        let at = line.to_lower().index_of("\\z\\agh\\addons\\");
        while at >= 0 {
            let end = at;
            while end < line.len() && path_char(line[end]) {
                end += 1;
            }
            paths.push(line.sub_string(at, end - at));
            at = line.to_lower().index_of("\\z\\agh\\addons\\", end);
        }
        // Each AGH_CFGFUNC(name,file) entry, but its own #define.
        if !line.starts_with("#define") {
            let f = line.index_of("AGH_CFGFUNC(");
            while f >= 0 {
                let close = line.index_of(")", f);
                if close < 0 {
                    break;
                }
                let args = line.sub_string(f + 12, close - f - 12).split(",");
                if args.len() == 2 {
                    let fn_file = args[1];
                    fn_file.trim();
                    let want = addon + "\\functions\\fn_" + fn_file + ".sqf";
                    named += 1;
                    if type_of(resolve_exact(addons, want)) == "()" {
                        fatal("G2: " + rel + ": no file matches addons\\" + want + " in case");
                    }
                }
                f = line.index_of("AGH_CFGFUNC(", close);
            }
        }
    }
    for p in paths {
        named += 1;
        if type_of(resolve_game(root, p, file.parent())) == "()" {
            fatal("G2: " + rel + ": no file matches " + p + " in case");
        }
    }
}

// The backend's checks: their tags and whether they hand over.
let g7 = 0;
let tstack = [[root.join("tests").join("backend"), "tests\\backend"]];
while tstack.len() > 0 {
    let top = tstack.pop();
    for child in top[0].list() {
        let child_rel = top[1] + "\\" + child.file_name();
        if child.is_dir() {
            tstack.push([child, child_rel]);
            continue;
        }
        if child.file_ext().to_lower() != "sqf" {
            continue;
        }
        let in_g7 = child_rel.starts_with("tests\\backend\\g7\\");
        let tags = [];
        let hands = false;
        for raw in child.open_file().read().split("\n") {
            let line = raw;
            line.trim();
            if line.starts_with("// @tags") {
                for t in line.sub_string(8).split(" ") {
                    let tag = t;
                    tag.trim();
                    if tag != "" {
                        tags.push(tag);
                    }
                }
            } else if !line.starts_with("//") && line.index_of("skd_fnc_handOver") >= 0 {
                hands = true;
            }
        }
        let g7_tags = tags.filter(|t| t == "G7" || t.starts_with("G7-"));
        if hands && !in_g7 {
            fatal("G2: " + child_rel + " hands over but is not in tests\\backend\\g7");
        }
        if in_g7 {
            g7 += 1;
            if tags.len() != 2 || !tags.contains("G7") || g7_tags.len() != 2 {
                fatal("G2: " + child_rel + ": an in-game check carries the tags G7 and G7-mNN and no other, not " + tags);
            }
        } else if g7_tags.len() > 0 {
            fatal("G2: " + child_rel + ": only an in-game check carries a G7 tag");
        }
    }
}

print("G2: every name under addons is lower case, and each of the " + named + " paths named matches a file in case; the " + g7 + " in-game checks carry the G7 tags alone");
