"""Check reviewed edition hashes and MP3 frame windows. Requires ffmpeg.

Run without arguments to check the included offline story. Supply a sample
directory and --fetch to check all editions for the first time.
Only approved CC BY publisher sections in the checked-in manifest are requested.
An offline re-run uses the unchanged originals. No fuzzy or inferred matching.
"""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path
from urllib.request import urlopen

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("samples", type=Path, nargs="?")
parser.add_argument("--fetch", action="store_true")
args = parser.parse_args()
if args.samples:
    args.samples.mkdir(exist_ok=True, parents=True)
elif args.fetch:
    parser.error("--fetch requires a sample directory")
data = json.loads(Path("assets/data/reading_editions.json").read_text())
count = 0
for edition in data["editions"]:
    if not edition.get("clips") or (not args.samples and not edition.get("included")):
        continue
    assert edition["license"] in ("CC BY 3.0", "CC BY 4.0")
    key = edition["id"]
    lida = edition["provider"] == "lida"
    for n, clip in enumerate(edition["clips"], 2):
        name = f"{edition['provider']}-{key}-{n:02d}.mp3"
        if args.samples:
            path = args.samples / name
        else:
            folder = f"{edition['provider']}_{key}"
            path = Path("assets/library", folder, f"{n:02d}.mp3")
        if args.fetch and not path.exists():
            url = (f"https://lidastories.net/media/audio/en/{key}/mp3/{n:02d}.mp3" if lida else
                   "https://gitlab.com/api/v4/projects/6909116/repository/files/"
                   f"en%2F{key}%2Fmp3%2F{n:02d}.mp3/raw?ref=master")
            with urlopen(url, timeout=25) as response:
                raw = response.read(clip["bytes"] + 1)
            if hashlib.sha256(raw).hexdigest() != clip["source"]:
                raise ValueError(f"Publisher bytes changed: {name}")
            path.write_bytes(raw)
        raw = path.read_bytes()
        assert len(raw) == clip["bytes"] and hashlib.sha256(raw).hexdigest() == clip["source"]
        start, end = clip["fromByte"], clip["toByte"]
        assert 0 <= start < end <= len(raw)
        pcm = subprocess.run(["ffmpeg", "-v", "fatal", "-f", "mp3", "-i", "pipe:0",
                             "-ac", "1", "-ar", "16000", "-f", "s16le", "pipe:1"],
                             input=raw[start:end], capture_output=True, check=True).stdout
        duration = round(len(pcm) / 32)
        assert abs(duration - clip["duration"]) <= 1, (name, duration, clip["duration"])
        assert abs(clip["endMs"] - clip["startMs"] - duration) <= 1
        print(f"{key}  {n-1:02d}    {start:6d}..{end:6d} bytes   "
              f"{clip['startMs']:5d}..{clip['endMs']:5d} ms   {duration:5d} ms   SHA-256 OK", flush=True)
        count += 1
print(f"Verified {count} exact audio windows")
