# SPDX-License-Identifier: GPL-3.0-or-later
"""Extract device-specific observations from willfaust/Madeira, without logs or user identifiers."""
import hashlib
import json
import re
from pathlib import Path
from urllib.request import urlopen

REVISION = "bbe835dea74c158cd93e5fa5f418316b9aedee0a"
URL = f"https://raw.githubusercontent.com/willfaust/Madeira/{REVISION}/app/Madeira/run-status.json"
SHA256 = "076420aa2ce64d5e7ac965080660ebdc9ed3e457f4e2bf9cb3aa316654a94445"


def observation(result):
    text = result["summary"]
    fps = re.search(r"\b(?:usually |about )?(\d+(?:\.\d+)?) FPS\b", text)
    duration = re.search(r"^(?:Drew for|Ran) (\d+(?:\.\d+)? (?:min|s))\b", text)
    out = {k: result[k] for k in ("device", "tier", "build")}
    if fps and not re.search(r"[-–/]|\b(?:drop|limit|cap)", text[:fps.start()], re.I):
        out["fps"] = fps[1]
    if duration:
        out["duration"] = duration[1]
    return out


def generate(source):
    if hashlib.sha256(source).hexdigest() != SHA256:
        raise ValueError("Unexpected Madeira run-status snapshot")
    data = json.loads(source)
    games = []
    for game in data["games"]:
        latest = {r["device"]: r for r in game["results"]}
        games.append(dict(title=game["title"],
                          ids=[int(k[6:]) for k in game["keys"] if k.startswith("steam:")],
                          results=[observation(latest[d]) for d in ("iPhone", "iPad", "unknown") if d in latest]))
    target = Path(__file__).resolve().parents[1] / "app/PlayportKit/Titles/duo-ratings.json"
    target.write_text(json.dumps(dict(source=URL, generated=data["generated"], games=games),
                                 ensure_ascii=False, separators=(",", ":")).replace('},{"title":', '},\n{"title":') + "\n",
                      encoding="utf-8")


if __name__ == "__main__":
    with urlopen(URL, timeout=45) as response:
        generate(response.read())
