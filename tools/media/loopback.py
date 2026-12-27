# SPDX-License-Identifier: GPL-2.0-or-later
"""Records what the machine's default speakers play, the game's sound among it, to a WAV file (DOC-03, docs/releasing.md).

FFmpeg on Windows reads no speaker, only a microphone, so this asks Windows for the default output device's loopback
(WASAPI, IAudioClient with AUDCLNT_STREAMFLAGS_LOOPBACK) by itself, with Python's own ctypes and nothing installed.
Windows gives no packet while nothing plays, so a gap is filled with silence from the packets' own times. The WAV's
first sample is at `start`, in seconds of the wall clock, which places the sound on the film's frames.
"""
import ctypes as C
import struct
import threading
import time
from ctypes import wintypes as W

ole32 = C.OleDLL("ole32")
ole32.CoTaskMemFree.restype = None
ole32.CoTaskMemFree.argtypes = [C.c_void_p]


class GUID(C.Structure):
    _fields_ = [("a", W.DWORD), ("b", W.WORD), ("c", W.WORD), ("d", C.c_ubyte * 8)]

    def __init__(self, text):
        super().__init__()
        ole32.CLSIDFromString(C.c_wchar_p("{" + text + "}"), C.byref(self))


CLSID_ENUMERATOR = "BCDE0395-E52F-467C-8E3D-C4579291692E"
IID_ENUMERATOR = "A95664D2-9614-4F35-A746-DE8DB63617E6"
IID_CLIENT = "1CB9AD4C-DBFA-4C32-B178-C2F568A703B2"
IID_CAPTURE = "C8ADBD64-E71E-48A0-A4DE-185C395CD317"
LOOPBACK = 0x00020000
SILENT = 0x2


def call(pointer, index, *args):
    """Calls method `index` of a COM object's table; a failure raises OSError."""
    table = C.cast(pointer, C.POINTER(C.POINTER(C.c_void_p))).contents
    method = C.WINFUNCTYPE(C.HRESULT, C.c_void_p, *[type(a) if not hasattr(a, "_obj") else C.c_void_p for a in args])(table[index])
    return method(pointer, *[C.cast(a, C.c_void_p) if hasattr(a, "_obj") else a for a in args])


def release(pointer):
    if pointer:
        table = C.cast(pointer, C.POINTER(C.POINTER(C.c_void_p))).contents
        C.WINFUNCTYPE(C.c_ulong, C.c_void_p)(table[2])(pointer)


def qpc_seconds():
    count, rate = C.c_longlong(), C.c_longlong()
    C.windll.kernel32.QueryPerformanceCounter(C.byref(count))
    C.windll.kernel32.QueryPerformanceFrequency(C.byref(rate))
    return count.value / rate.value


class Loopback(threading.Thread):
    """`start()` records until `finish()`, which returns the wall clock second the WAV begins at."""

    def __init__(self, path):
        super().__init__(daemon=True)
        self.path = path
        self.stop_asked = threading.Event()
        self.ready = threading.Event()
        self.error = None
        self.began = None

    def run(self):
        try:
            self.record()
        except Exception as error:  # given to finish(), in the caller's thread
            self.error = error
        finally:
            self.ready.set()

    def finish(self):
        self.stop_asked.set()
        self.join(10)
        if self.is_alive():
            raise RuntimeError("the sound's recording did not stop within 10 s")
        if self.error:
            raise RuntimeError(f"the sound could not be recorded: {self.error}")
        return self.began

    def record(self):
        ole32.CoInitializeEx(None, 0)
        enumerator, device, client, capture, mix = (C.c_void_p() for _ in range(5))
        try:
            ole32.CoCreateInstance(C.byref(GUID(CLSID_ENUMERATOR)), None, 23, C.byref(GUID(IID_ENUMERATOR)), C.byref(enumerator))
            call(enumerator, 4, C.c_int(0), C.c_int(0), C.byref(device))
            call(device, 3, C.byref(GUID(IID_CLIENT)), W.DWORD(23), C.c_void_p(), C.byref(client))
            call(client, 8, C.byref(mix))
            _, channels, rate, _, block, bits, _ = struct.unpack("<HHIIHHH", C.string_at(mix, 18))
            if bits != 32:
                raise RuntimeError(f"the speakers mix in {bits} bits, not in 32 bit floats")
            call(client, 3, C.c_int(0), W.DWORD(LOOPBACK), C.c_longlong(10_000_000), C.c_longlong(0), mix, C.c_void_p())
            call(client, 14, C.byref(GUID(IID_CAPTURE)), C.byref(capture))
            with open(self.path, "wb") as wav:
                wav.write(bytes(44))
                call(client, 10)
                wall = time.time() - qpc_seconds()
                first = qpc_seconds()
                self.began = first + wall
                frames = 0
                self.ready.set()
                while not self.stop_asked.wait(0.01):
                    frames = self.drain(capture, wav, first, rate, block, frames)
                call(client, 11)
                missing = round((qpc_seconds() - first) * rate) - frames
                if missing > 0:
                    wav.write(bytes(missing * block))
                    frames += missing
                size = frames * block
                wav.seek(0)
                wav.write(struct.pack("<4sI4s4sIHHIIHH4sI", b"RIFF", 36 + size, b"WAVE", b"fmt ", 16, 3, channels, rate, rate * block, block, bits, b"data", size))
        finally:
            if mix:
                ole32.CoTaskMemFree(mix)
            for pointer in (capture, client, device, enumerator):
                release(pointer)
            ole32.CoUninitialize()

    @staticmethod
    def drain(capture, wav, first, rate, block, frames):
        """Writes every packet that waits, each at its own time, with silence where none came."""
        while True:
            count = C.c_uint32()
            call(capture, 5, C.byref(count))
            if not count.value:
                return frames
            data, flags, at = C.c_void_p(), W.DWORD(), C.c_uint64()
            call(capture, 3, C.byref(data), C.byref(count), C.byref(flags), C.c_void_p(), C.byref(at))
            place = round((at.value / 10_000_000 - first) * rate)
            # A packet a little off its place is the clocks' jitter; only a gap of 20 ms or more is silence.
            if place - frames > rate // 50:
                wav.write(bytes((place - frames) * block))
                frames = place
            if place >= 0 or frames > 0:
                wav.write(bytes(count.value * block) if flags.value & SILENT else C.string_at(data, count.value * block))
                frames += count.value
            call(capture, 4, C.c_uint32(count.value))
