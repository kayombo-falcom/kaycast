"""Writes live.json: the YouTube stations in stations.json, with their logos.

Run by .github/workflows/live.yml. The app checks which stations are live
itself, because YouTube blocks its pages for servers like GitHub's.

    python live/check_live.py OUTPUT [PREVIOUS_URL]

PREVIOUS_URL is the last published live.json; logos are carried over from it,
since reading them from YouTube can fail here.
"""

import json
import re
import sys
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

STATIONS = Path(__file__).with_name("stations.json")
HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36",
    "Accept-Language": "en-US",
    "Cookie": "CONSENT=YES+1",
}

AVATAR = re.compile(r'<meta property="og:image" content="([^"]+)"')


def fetch(url):
    request = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(request, timeout=20) as response:
        return response.read().decode("utf-8", "replace")


def load_previous(url):
    if not url:
        return {}
    try:
        return {s["id"]: s for s in json.loads(fetch(url))["stations"]}
    except Exception as error:  # First run, or Pages not published yet.
        print(f"No previous live.json ({error}); starting fresh.")
        return {}


def logo(station, previous):
    if previous.get("logo"):
        return previous["logo"]
    match = AVATAR.search(fetch(f"https://www.youtube.com/channel/{station['channelId']}"))
    return match.group(1) if match else None


def main(output, previous_url=None):
    previous = load_previous(previous_url)
    stations = []
    for station in json.loads(STATIONS.read_text(encoding="utf-8")):
        before = previous.get(station["id"], {})
        if before.get("channelId") != station["channelId"]:
            before = {}  # A new channel: its logo starts over.
        try:
            station_logo = logo(station, before)
        except Exception as error:  # One bad station must not stop the rest.
            print(f"{station['name']}: no logo ({error})")
            station_logo = None
        stations.append({**station, "logo": station_logo})

    Path(output).parent.mkdir(parents=True, exist_ok=True)
    Path(output).write_text(
        json.dumps(
            {"updated": datetime.now(timezone.utc).isoformat(), "stations": stations},
            ensure_ascii=False,
            indent=1,
        ),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main(*sys.argv[1:])
