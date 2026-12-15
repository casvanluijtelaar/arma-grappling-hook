# SPDX-License-Identifier: GPL-2.0-or-later
# arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
# terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
# NO WARRANTY; see the LICENSE file at the root of the repository.
"""What the Blender scripts of tools/ share (docs/animations.md, docs/assets.md): where the repository, the
Arma 3 Object Builder add-on and Arma 3 Tools are, and a fresh empty scene. Imported by a script that Blender
runs headless, `blender --background --python tools/<script>.py -- <arguments>`, never run by itself."""

import importlib
import os
import subprocess
import sys
import winreg

import bpy

# The versions spec/07-tech-stack.md, section 2, names. A script stops on another Blender, so a rebuild on
# another version cannot write other bytes unnoticed.
BLENDER = (4, 2)
ADDON_VERSION = (2, 5, 1)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def fail(text):
    print("tools: " + text)
    sys.exit(1)


def args():
    """The arguments after `--` on Blender's command line."""
    return sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def check_versions():
    if tuple(bpy.app.version[:2]) != BLENDER:
        fail("Blender %d.%d is needed, this is %s." % (BLENDER + (bpy.app.version_string,)))
    mod = addon()
    found = tuple(sys.modules[mod].bl_info["version"]) if hasattr(sys.modules[mod], "bl_info") else None
    manifest = os.path.join(os.path.dirname(sys.modules[mod].__file__), "blender_manifest.toml")
    if found is None and os.path.isfile(manifest):
        with open(manifest, encoding="utf-8") as f:
            for line in f:
                if line.startswith("version"):
                    found = tuple(int(x) for x in line.split("=")[1].strip().strip('"').split("."))
                    break
    if found != ADDON_VERSION:
        fail("the Arma 3 Object Builder add-on v%d.%d.%d is needed, this is %s." % (ADDON_VERSION + (found,)))


def addon():
    """The module name of the Arma 3 Object Builder add-on, enabled in Blender's preferences."""
    for item in bpy.context.preferences.addons:
        if item.module.endswith("Arma3ObjectBuilder"):
            return item.module
    fail("the Arma 3 Object Builder add-on is not enabled in Blender.")


def addon_module(name):
    return importlib.import_module(addon() + "." + name)


def arma3_tools():
    """The Arma 3 Tools folder, as its own installer registers it."""
    try:
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Software\Bohemia Interactive\Arma 3 Tools") as key:
            path = winreg.QueryValueEx(key, "path")[0]
    except OSError:
        fail("Arma 3 Tools is not installed: no registry key HKCU\\Software\\Bohemia Interactive\\Arma 3 Tools.")
    if not os.path.isdir(path):
        fail("Arma 3 Tools is registered at %s, which does not exist." % path)
    return path


def empty_scene():
    bpy.ops.wm.read_homefile(use_empty=True)
    # A saved .blend is the source in git: no .blend1 copy beside it.
    bpy.context.preferences.filepaths.save_version = 0
    scene = bpy.context.scene
    scene.render.fps = 30
    scene.render.fps_base = 1
    return scene


def hemtt_paa(png, paa):
    """Converts a PNG with alpha into a PAA with HEMTT, which must be on the path."""
    if os.path.exists(paa):
        os.remove(paa)
    result = subprocess.run(["hemtt", "utils", "paa", "convert", png, paa], capture_output=True, text=True)
    if result.returncode != 0 or not os.path.isfile(paa):
        fail("hemtt utils paa convert %s failed: %s %s" % (png, result.stdout, result.stderr))
