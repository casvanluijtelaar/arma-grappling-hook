# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""Holds what is published to the build the gates passed (docs/releasing.md; spec/07-tech-stack.md, section 4).

`hemtt publish` uploads no build that is there: it builds and signs the release again, each time with a new key. So the
build the gates run on is kept, and the one about to be uploaded is compared with it, file by file.

    python tools/release/gated.py keep              after `hemtt release`: keeps .hemttout/release for the gates
    python tools/release/gated.py compare           the release folder, while `hemtt publish` waits for its answer
    python tools/release/gated.py compare <folder>  any other copy, such as the item as Steam installed it

It reads and copies files on this machine, and publishes nothing. It exits 0 only when all is as it must be.
"""
import hashlib
import json
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
BUILT = ROOT / ".hemttout" / "release"
KEPT = ROOT / "releases" / "gated"
RECORD = ROOT / "releases" / "gated.json"


def fail(text):
    sys.exit("gated: " + text)


def run(*args):
    done = subprocess.run(args, cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace")
    return done.returncode, (done.stdout + done.stderr).strip()


def commit():
    """The commit of the checkout, which must hold nothing else: HEMTT packs whatever lies in addons/."""
    code, state = run("git", "status", "--porcelain")
    if code or state:
        fail("the checkout is not clean, so no commit is what it builds:\n" + state)
    code, sha = run("git", "rev-parse", "HEAD")
    if code:
        fail(sha)
    return sha


def hemtt():
    code, text = run("hemtt", "--version")
    if code:
        fail(text)
    return text


def is_signature(name):
    return name.endswith(".bisign") or name.endswith(".bikey")


def files(folder):
    """The content of every file by its path, without the signatures, and without the time HEMTT writes into meta.cpp."""
    out = {}
    for path in sorted(folder.rglob("*")):
        if not path.is_file():
            continue
        name = path.relative_to(folder).as_posix()
        if is_signature(name):
            continue
        data = path.read_bytes()
        if name == "meta.cpp":
            data = re.sub(rb"\s*timestamp\s*=\s*\d+\s*;\s*", b"\n", data).strip()
        out[name] = hashlib.sha256(data).hexdigest()
    return out


def key_of(folder):
    """The folder's one key, once it has verified every addon."""
    keys = list((folder / "keys").glob("*.bikey"))
    if len(keys) != 1:
        fail(f"{folder} holds {len(keys)} keys, not one")
    pbos = sorted((folder / "addons").glob("*.pbo"))
    if not pbos:
        fail(f"{folder} holds no addon")
    for pbo in pbos:
        code, text = run("hemtt", "utils", "verify", str(pbo), str(keys[0]))
        if code:
            fail(f"{pbo.name} is not signed by {keys[0].name}:\n{text}")
    return keys[0]


def keep():
    if not BUILT.is_dir():
        fail("no .hemttout/release; run hemtt release first")
    sha = commit()
    key = key_of(BUILT)
    record = {"commit": sha, "hemtt": hemtt(), "files": files(BUILT)}
    if KEPT.exists():
        shutil.rmtree(KEPT)
    shutil.copytree(BUILT, KEPT)
    RECORD.write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")
    print(f"gated: kept {len(record['files'])} files of {sha} by {record['hemtt']}, key {key.name}, in {KEPT}")


def compare(folder):
    if not RECORD.is_file() or not KEPT.is_dir():
        fail("no kept build; run keep on the build the gates run on")
    record = json.loads(RECORD.read_text(encoding="utf-8"))
    if files(KEPT) != record["files"]:
        fail(f"{KEPT} is not as it was kept, so it is not what the gates ran on")
    if not folder.is_dir():
        fail(f"no folder {folder}")
    if folder == BUILT:
        sha = commit()
        if sha != record["commit"]:
            fail(f"the checkout is at {sha}, the gates ran on {record['commit']}")
    now = files(folder)
    wrong = [f"  {name}: " + ("missing" if name not in now else "not in the build the gates passed" if name not in record["files"] else "differs")
             for name in sorted(set(now) | set(record["files"])) if now.get(name) != record["files"].get(name)]
    if wrong:
        fail(f"NOT the build the gates passed. Do not publish it.\n" + "\n".join(wrong) + f"\nkept by {record['hemtt']}, now {hemtt()}")
    key = key_of(folder)
    same = key.read_bytes() == next((KEPT / "keys").glob("*.bikey")).read_bytes()
    print(f"gated: the same {len(now)} files as the build the gates passed, {record['commit']}, every addon signed by its {key.name}")
    if not same:
        print(f"gated: its key is its own. A server that has the kept build's {key.name} needs this one: {key}")


if __name__ == "__main__":
    if sys.argv[1:] == ["keep"]:
        keep()
    elif sys.argv[1:2] == ["compare"] and len(sys.argv) <= 3:
        compare(pathlib.Path(sys.argv[2]).resolve() if len(sys.argv) == 3 else BUILT)
    else:
        sys.exit(__doc__)
