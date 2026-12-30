"""Smoke test an already provisioned, isolated Android emulator. Never installs.
Use an English Adult World QA profile with onboarding completed, no other apps
running and no user data. Build with --dart-define=LEXICON_AUDIO_QA=true.
Set bilingual, English first and install the verified pack in Voices & reading.
The decoder check cannot establish audibility. Independently capture the
emulator's playback audio and listen to it before approving a release.
"""
import argparse
import re
import subprocess
import time
import xml.etree.ElementTree as ET

PACKAGE = "com.lexiconrealms.lexicon_realms"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("serial", help="isolated emulator-N serial")
    parser.add_argument("--story", choices=["Agostino", "What"], default="Agostino")
    args = parser.parse_args()
    if not re.fullmatch(r"emulator-\d+", args.serial):
        parser.error("A dedicated QA emulator is required")

    def adb(*cmd):
        return subprocess.check_output(["adb", "-s", args.serial, *cmd],
                                       timeout=20, text=True)

    def shell(*cmd):
        return adb("shell", *cmd).strip()

    if shell("getprop", "ro.kernel.qemu") != "1":
        raise RuntimeError("Not an emulator")
    shell("am", "start", "-W", "-n", PACKAGE + "/.MainActivity")
    pid = shell("pidof", "-s", PACKAGE)
    if not pid.isdigit():
        raise RuntimeError("App not running")

    def tap(label, timeout=25):
        deadline = time.monotonic()+timeout
        while time.monotonic() < deadline:
            raw = adb("exec-out", "uiautomator", "dump", "/dev/tty")
            if "<hierarchy" not in raw:
                time.sleep(1)
                continue
            tree = ET.fromstring(raw[raw.index("<hierarchy"):raw.index("</hierarchy>")+12])
            for node in tree.iter("node"):
                if node.get("package") != PACKAGE:
                    continue
                if not any(label in node.get(key, "").splitlines()
                           for key in ("text", "content-desc")):
                    continue
                x, y, right, bottom = map(int, re.findall(r"\d+",node.get("bounds")))
                shell("input", "tap", str((x+right)//2), str((y+bottom)//2))
                time.sleep(.7)
                return
        raise RuntimeError("Missing app control: "+label)

    tap("Library")
    tap("Search titles and authors")
    shell("input", "text", args.story)
    shell("input", "keyevent", "KEYCODE_ENTER")
    tap("Agostino's story" if args.story == "Agostino" else "What are they doing?")
    stamp = shell("date", "+%s.000")
    tap("Listen")
    end = time.monotonic()+70
    while time.monotonic() < end:
        lines = adb("logcat", "-d", "-T", stamp, "--pid="+pid, "flutter:I", "*:S")
        events = re.findall(r"BooksQA started (cache|tiny|native) (en|fa)", lines)
        if len(events) >= 2:
            if [e[1] for e in events[:2]] != ["en","fa"]:
                raise RuntimeError("Wrong order")
            if any(e[0] == "native" for e in events[:2]):
                raise RuntimeError("Pack path fell back to native")
            print("Confirmed decoder events", events[:2])
            tap("Pause")
            tap("Play")
            print("Pause/resume requested. Verify actual output independently.")
            return
        time.sleep(.5)
    raise RuntimeError("No confirmed bilingual output")


if __name__ == "__main__":
    main()
