# SPDX-License-Identifier: GPL-2.0-or-later
"""Makes the pictures and the video of a release's Workshop page from the game, and the README's banner from its main
picture (DOC-03, docs/releasing.md).

    python tools/media/media.py pictures [scene ...]   takes the pictures into tools/media/page
    python tools/media/media.py film [scene ...]       films the scenes, with the game's sound, into tools/media/out
    python tools/media/media.py cut                    cuts the clips into tools/media/out/advanced-grappling.mp4
    python tools/media/media.py check                  checks the page and, when it is there, the video
    python tools/media/media.py banner                 makes tools/media/banner.jpg, the README's banner, without the game

Each scene of tools/media/scenes is an SQF file that stages itself in the game of the Shakedown setup `media`
(shakedown.toml). Its header names what is made of it: `@picture <file under page/>` and `@film <seconds>`. The file is
sent to the game once for each phase, with the phase as its argument: "stage", then "picture" or "film". `pictures` and
`film` start a session and always stop it; a session somebody else runs is never touched. A film needs the game's sound,
so Shakedown 0.2.6 or later (`session start --sound`), and `film` refuses to make a silent one.
"""
import ctypes as C
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import time
from ctypes import wintypes as W

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
SCENES = HERE / "scenes"
PAGE = HERE / "page"
OUT = HERE / "out"
VIDEO = OUT / "advanced-grappling.mp4"
SETUP = "media"
WIDTH, HEIGHT = 1920, 1080
# While filming, the window is this much higher and the film leaves its top out: Steam draws its frame counter there, on a
# machine whose user has it on, and the video shows no such text (the milestone's exit criteria).
FILM_TOP = 40
# HEMTT refuses a picture of 1,000,000 bytes or more and a description or change note of 8,000 or more (docs/releasing.md).
PICTURE_BYTES, TEXT_BYTES = 1_000_000, 8_000
VIDEO_SECONDS = (60, 90)
FADE = 0.4
# Rope, wind and boots are far quieter than a shot. A quiet clip is raised by at most RAISE dB, to a peak of at most PEAK dB.
RAISE, PEAK = 10, -6
# The README's banner: the part of the main picture it shows, wide by high from a corner, and where its text begins. The
# font is Windows' own: Microsoft's font FAQ lets a picture drawn with it be passed on, and the font itself is not.
BANNER = HERE / "banner.jpg"
BANNER_WIDTH, BANNER_HEIGHT, BANNER_LEFT, BANNER_TOP = 1600, 660, 320, 110
BANNER_TEXT = 905
BANNER_FONT = pathlib.Path(os.environ.get("WINDIR", "C:/Windows")) / "Fonts" / "bahnschrift.ttf"


def stop(message):
    raise SystemExit(f"media: {message}")


def run(command, ceiling, **options):
    result = subprocess.run([str(c) for c in command], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=ceiling, **options)
    if result.returncode:
        stop(f"`{' '.join(str(c) for c in command[:4])} ...` ended with {result.returncode}:\n{(result.stdout + result.stderr)[-3000:]}")
    return result.stdout + result.stderr


def shakedown(*arguments, ceiling=300):
    return run(["shakedown", *arguments, "--project", ROOT], ceiling)


def scenes(names):
    found = {}
    for path in sorted(SCENES.glob("*.sqf")):
        text = path.read_text(encoding="utf-8")
        found[path.stem] = {
            "path": path,
            "picture": (re.search(r"^// @picture (\S+)", text, re.M) or [None, None])[1],
            "film": float((re.search(r"^// @film (\S+)", text, re.M) or [None, 0])[1]),
        }
    unknown = [n for n in names if n not in found]
    if unknown:
        stop(f"no scene {', '.join(unknown)}; the scenes are {', '.join(found)}")
    return {n: s for n, s in found.items() if not names or n in names}


# --- the game ------------------------------------------------------------------------------------------------------

def send(path, phase=None, ceiling=50):
    """Runs an SQF file on p1. `exec` takes code with no comments, so the lines that are one stay behind."""
    code = "\n".join(line for line in path.read_text(encoding="utf-8").splitlines() if not line.lstrip().startswith("//"))
    with tempfile.TemporaryDirectory() as folder:
        file = pathlib.Path(folder) / "scene.sqf"
        file.write_text(code, encoding="utf-8", newline="\n")
        answer = shakedown("exec", "--machine", "p1", "--ceiling", str(ceiling), "--args", json.dumps([phase]), "--file", file, ceiling=ceiling + 30)
    if " done " not in answer or "error on p1" in answer:
        stop(f"{path.stem} {phase}: {answer.strip()}")
    return answer


class Game:
    """A session of the setup `media`, its window as large as the pictures, stopped however the block ends."""

    def __init__(self, sound):
        self.sound = sound

    def __enter__(self):
        if "session: none" not in shakedown("status"):
            stop("a Shakedown session runs; wait until it is stopped")
        if self.sound and "--sound" not in run(["shakedown", "session", "start", "--help"], 30):
            stop("the video has the game's sound, and this Shakedown starts every game silent: install 0.2.6 or later (docs/releasing.md)")
        try:
            print(shakedown("session", "start", "--setup", SETUP, *(["--sound", "p1"] if self.sound else [])).strip().splitlines()[-1])
            self.window = find_window()
            size_window(self.window, HEIGHT + (FILM_TOP if self.sound else 0))
            print(send(HERE / "stage.sqf", "film" if self.sound else "picture").strip())
        except BaseException:
            self.__exit__()
            raise
        return self

    def __exit__(self, *_):
        print(shakedown("session", "stop", ceiling=120).strip())


user32 = C.WinDLL("user32", use_last_error=True)
user32.SetProcessDPIAware()


def find_window():
    found = []

    @C.WINFUNCTYPE(W.BOOL, W.HWND, W.LPARAM)
    def look(handle, _):
        title = C.create_unicode_buffer(256)
        user32.GetWindowTextW(handle, title, 256)
        if title.value.startswith("Arma 3 - p1 (") and user32.IsWindowVisible(handle):
            found.append((handle, title.value))
        return True

    user32.EnumWindows(look, 0)
    if len(found) != 1:
        stop(f"{len(found)} windows of p1's game, not one")
    return found[0]


def size_window(window, height=HEIGHT):
    """Gives the window an inside of WIDTH x height at the top left of the screen, above the other windows."""
    handle, _ = window
    inside, outside = W.RECT(), W.RECT()
    user32.GetClientRect(handle, C.byref(inside))
    user32.GetWindowRect(handle, C.byref(outside))
    wide = (outside.right - outside.left) - inside.right + WIDTH
    high = (outside.bottom - outside.top) - inside.bottom + height
    corner = W.POINT(0, 0)
    user32.ClientToScreen(handle, C.byref(corner))
    user32.SetWindowPos(handle, W.HWND(-1), outside.left - corner.x, 0, wide, high, 0x0040)
    for _ in range(50):
        user32.GetClientRect(handle, C.byref(inside))
        if (inside.right, inside.bottom) == (WIDTH, height):
            return
        time.sleep(0.1)
    stop(f"the game's window is {inside.right} x {inside.bottom} inside and does not take {WIDTH} x {height}")


def profile_folder():
    text = shakedown("status")
    return pathlib.Path(re.search(r"^\s*p1\s.*\bprofile (.+?)\s*$", text, re.M)[1])


# --- the pictures --------------------------------------------------------------------------------------------------

def jpeg(source, target):
    """The best JPEG under HEMTT's limit."""
    target.parent.mkdir(parents=True, exist_ok=True)
    for quality in range(2, 16):
        run(["ffmpeg", "-y", "-v", "error", "-i", source, "-frames:v", "1", "-pix_fmt", "yuvj444p" if quality < 4 else "yuvj420p", "-q:v", quality, target], 60)
        if target.stat().st_size < PICTURE_BYTES:
            return
    stop(f"{target.name} is not under {PICTURE_BYTES} bytes at any quality")


def pictures(names):
    chosen = {n: s for n, s in scenes(names).items() if s["picture"]}
    with Game(sound=False):
        folder = profile_folder()
        for name, scene in chosen.items():
            before = shots(folder)
            send(scene["path"], "stage")
            print(name, send(scene["path"], "picture").strip())
            shot = settled(folder, before, name)
            jpeg(shot, PAGE / scene["picture"])
            print(f"{name}: {PAGE / scene['picture']}")


def shots(folder):
    """Every picture under the folder with when it was written: a scene taken again writes over its own."""
    return {(path, path.stat().st_mtime_ns) for path in folder.rglob("*.png")}


def settled(folder, before, name):
    """The picture the game wrote, once its size stands still."""
    size = -1
    for _ in range(100):
        new = [path for path, _ in shots(folder) - before]
        if new and new[-1].stat().st_size == size > 0:
            return new[-1]
        size = new[-1].stat().st_size if new else -1
        time.sleep(0.2)
    stop(f"{name}: the game wrote no picture under {folder} within 20 s")


# --- the video -----------------------------------------------------------------------------------------------------

PROCESSOR = ["-c:v", "libx264", "-preset", "veryfast", "-crf", "16"]


def encoder():
    """What encodes beside the game, and the frames a second to film. The graphics card's NVENC leaves the game enough for
    60. Where its driver is too old for this FFmpeg's NVENC the card is asked by Windows' Media Foundation, else the
    processor encodes, and the film is of 30: there the game draws about 40 a second beside the film (docs/releasing.md),
    which 60 would show as an uneven motion and 30 shows as an even one."""
    ways = ((["-c:v", "h264_nvenc", "-preset", "p4", "-cq", "18", "-b:v", "0"], 60), (["-c:v", "h264_mf", "-hw_encoding", "1", "-b:v", "60M"], 30))
    for card, rate in ways:
        test = subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "testsrc2=s=640x360:d=0.2", "-pix_fmt", "yuv420p", *card, "-f", "null", "-"], capture_output=True, timeout=60)
        if test.returncode == 0:
            return card, rate
    return PROCESSOR, 30


def record(window, seconds, act, target, sound):
    """Films the game's window while act() plays, and the speakers with it, each on the clock of the machine."""
    card, rate = encoder()
    from loopback import Loopback
    film, wav = target.with_suffix(".film.mkv"), target.with_suffix(".wav")
    listener = Loopback(wav) if sound else None
    if listener:
        listener.start()
        listener.ready.wait(10)
    # gdigrab stamps each frame with the wall clock, which -copyts keeps, so the sound can be laid on it.
    camera = subprocess.Popen(["ffmpeg", "-y", "-v", "error", "-f", "gdigrab", "-draw_mouse", "0", "-framerate", str(rate), "-i", f"title={window[1]}",
                               "-copyts", "-vf", f"crop={WIDTH}:{HEIGHT}:0:{FILM_TOP}", *card, "-pix_fmt", "yuv420p", str(film)], stdin=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        for _ in range(100):
            if film.exists() and film.stat().st_size > 0:
                break
            if camera.poll() is not None:
                stop(f"FFmpeg films nothing: {camera.stderr.read().decode(errors='replace')[-1500:]}")
            time.sleep(0.05)
        began = time.time()
        act()
        time.sleep(max(0, began + seconds - time.time()))
    finally:
        try:
            camera.communicate(b"q", timeout=30)
        except subprocess.TimeoutExpired:
            camera.kill()
    heard = listener.finish() if listener else None
    first = float(run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "stream=start_time", "-of", "csv=p=0", film], 30).strip().strip(","))
    # The clip begins on a frame of the film: from between two, the small unevenness of their times would drop and repeat some.
    began = first + round((began - first) * rate) / rate
    command = ["ffmpeg", "-y", "-v", "error", "-ss", f"{max(0, began - first - 0.25 / rate):.4f}", "-i", film]
    if listener:
        command += ["-ss", f"{began - heard:.3f}", "-i", wav, "-map", "0:v", "-map", "1:a", "-c:a", "aac", "-b:a", "256k", "-ac", "2", "-ar", "48000"]
    run([*command, "-t", f"{seconds:.3f}", "-r", rate, "-vf", "format=yuv420p", *PROCESSOR, target], 300)
    film.unlink()
    if listener:
        wav.unlink()


def loudest(path):
    text = run(["ffmpeg", "-hide_banner", "-i", path, "-map", "0:a:0", "-af", "volumedetect", "-f", "null", "-"], 120)
    return float(re.search(r"max_volume: (-?[\d.]+|-inf) dB", text)[1])


def film(names):
    OUT.mkdir(exist_ok=True)
    with Game(sound=True) as game:
        for name, scene in scenes(names).items():
            if not scene["film"]:
                continue
            # Played once unfilmed: the textures the camera comes near load then, and not in the film as a halt.
            send(scene["path"], "stage")
            began = time.time()
            send(scene["path"], "film")
            time.sleep(max(0, began + scene["film"] - time.time()))
            send(scene["path"], "stage")
            clip = OUT / f"{name}.mp4"
            record(game.window, scene["film"], lambda: send(scene["path"], "film"), clip, sound=True)
            level = loudest(clip)
            if level < -60:
                stop(f"{name}: the clip's sound peaks at {level} dB, so the game was not heard; is its sound on the default speakers?")
            print(f"{name}: {clip}, the sound peaks at {level} dB, {distinct(clip):.0f} of {rate_of(clip)} frames a second differ", flush=True)


def rate_of(path):
    return round(float(run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "stream=r_frame_rate", "-of", "csv=p=0", path], 30).split("/")[0]))


def distinct(path):
    """How many frames a second differ from the one before: what the game drew and the film caught, still parts aside."""
    text = run(["ffmpeg", "-hide_banner", "-i", path, "-an", "-vf", "mpdecimate=hi=400:lo=200:frac=0.01", "-f", "null", "-"], 300)
    return int(re.findall(r"frame=\s*(\d+)", text)[-1]) / seconds_of(path)


def seconds_of(path):
    return float(run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path], 30).strip())


def cut():
    clips = [OUT / f"{n}.mp4" for n, s in scenes([]).items() if s["film"]]
    missing = [c.name for c in clips if not c.exists()]
    if missing:
        stop(f"no clip {', '.join(missing)}; run `film` first")
    command, graph, labels, rate = ["ffmpeg", "-y", "-v", "error"], [], "", max(rate_of(c) for c in clips)
    for i, clip in enumerate(clips):
        end, gain = seconds_of(clip) - FADE, max(0, min(RAISE, PEAK - loudest(clip)))
        command += ["-i", clip]
        graph.append(f"[{i}:v]fps={rate},format=yuv420p,fade=in:d={FADE},fade=out:st={end:.3f}:d={FADE}[v{i}];[{i}:a]volume={gain:.1f}dB,afade=in:d={FADE},afade=out:st={end:.3f}:d={FADE}[a{i}]")
        labels += f"[v{i}][a{i}]"
    graph.append(f"{labels}concat=n={len(clips)}:v=1:a=1[v][a]")
    run([*command, "-filter_complex", ";".join(graph), "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "slow", "-crf", "18",
         "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", VIDEO], 1200)
    check_video()


def check_video():
    long, level = seconds_of(VIDEO), loudest(VIDEO)
    if not VIDEO_SECONDS[0] <= long <= VIDEO_SECONDS[1]:
        stop(f"{VIDEO} is {long:.1f} s long, not {VIDEO_SECONDS[0]} to {VIDEO_SECONDS[1]}")
    if level < -60:
        stop(f"{VIDEO} is silent")
    print(f"{VIDEO}: {long:.1f} s, the sound peaks at {level} dB")


# --- the page ------------------------------------------------------------------------------------------------------

def banner():
    """The title on the main picture's open sky, which a shade from the climber to the right edge darkens behind it."""
    if not BANNER_FONT.exists():
        stop(f"no {BANNER_FONT}; the banner is drawn with the font Bahnschrift, which Windows 10 and 11 have")
    font = BANNER_FONT.as_posix().replace(":", "\\:")

    def line(text, size, top, weight):
        return f"drawtext=fontfile='{font}':text='{text}':fontsize={size}:fontcolor=white:borderw={weight}:bordercolor=white:x={BANNER_TEXT}:y={top}"

    ramp = "clip((X-660)/640,0,1)"
    graph = ";".join([
        f"[0]format=gbrp,crop={BANNER_WIDTH}:{BANNER_HEIGHT}:{BANNER_LEFT}:{BANNER_TOP}[picture]",
        f"color=0x10243c:s={BANNER_WIDTH}x{BANNER_HEIGHT},format=gbrp[ink]",
        f"color=black:s={BANNER_WIDTH}x{BANNER_HEIGHT},format=gray,geq=lum='205*{ramp}*{ramp}*(3-2*{ramp})'[mask]",
        "[ink][mask]alphamerge[shade]",
        ",".join(["[picture][shade]overlay=format=gbrp", line("ADVANCED", 120, 195, 3), line("GRAPPLING", 120, 307, 3), line("Throw a hook. Climb the rope.", 43, 446, 0)]),
    ])
    run(["ffmpeg", "-y", "-v", "error", "-i", PAGE / "main.jpg", "-filter_complex", graph, "-frames:v", "1", "-pix_fmt", "yuvj444p", "-q:v", "3", BANNER], 60)
    print(f"{BANNER}: {BANNER.stat().st_size} bytes")


def check():
    listed = (ROOT / ".hemtt" / "publish.toml").read_text(encoding="utf-8")
    listed = "\n".join(line for line in listed.splitlines() if not line.startswith("#"))
    for name, scene in scenes([]).items():
        if not scene["picture"]:
            continue
        picture = PAGE / scene["picture"]
        if not picture.exists():
            stop(f"{name}: no {picture}; run `pictures {name}`")
        if picture.stat().st_size >= PICTURE_BYTES:
            stop(f"{picture} is {picture.stat().st_size} bytes; HEMTT takes less than {PICTURE_BYTES}")
        if picture.relative_to(ROOT).as_posix() not in listed:
            stop(f"{picture.name} is not in .hemtt/publish.toml")
    text = (PAGE / "description.md").read_bytes()
    if len(text) >= TEXT_BYTES:
        stop(f"the description is {len(text)} bytes; HEMTT takes less than {TEXT_BYTES}")
    links = set(re.findall(rb"https?://[^\s)]+", text))
    if links != {b"https://github.com/casvanluijtelaar/arma-grappling-hook"}:
        stop(f"the description links to {links}; DOC-03 allows the source alone")
    print("the page holds")
    if VIDEO.exists():
        check_video()


def main():
    commands = {"pictures": lambda n: pictures(n), "film": lambda n: film(n), "cut": lambda n: cut(), "check": lambda n: check(), "banner": lambda n: banner()}
    if len(sys.argv) < 2 or sys.argv[1] not in commands:
        stop(__doc__)
    for tool in ("ffmpeg",) if sys.argv[1] == "banner" else ("shakedown", "ffmpeg", "ffprobe"):
        if not shutil.which(tool):
            stop(f"{tool} is not on the path (spec/07-tech-stack.md, section 2)")
    commands[sys.argv[1]](sys.argv[2:])


if __name__ == "__main__":
    main()
