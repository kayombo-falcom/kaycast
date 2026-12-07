"""Writes live.json: which YouTube stations in stations.json are live now.

Run by .github/workflows/live.yml every 15 minutes. Reads each station's
/live page, the same page a viewer would open, so no API key is needed.

    python live/check_live.py OUTPUT [PREVIOUS_URL]

PREVIOUS_URL is the last published live.json; the station logos and the
hours each station was seen live are carried over from it.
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

# Times seen live per hour of the day (UTC) before "usually live" is shown.
MIN_SIGHTINGS = 3
# The counts are halved past this total, so old habits fade.
MAX_SIGHTINGS = 400

CANONICAL = re.compile(r'<link rel="canonical" href="https://www\.youtube\.com/watch\?v=([\w-]{11})"')
CHANNEL_PAGE = re.compile(r'<link rel="canonical" href="https://www\.youtube\.com/channel/UC[\w-]{22}"')
PAGE_TITLE = re.compile(r"<title>([^<]*)")
TITLE = re.compile(r'"videoDetails":\{"videoId":"[\w-]{11}","title":"((?:[^"\\]|\\.)*)"')
OWNER = re.compile(r'"videoDetails":\{.*?"channelId":"(UC[\w-]{22})"')
UPCOMING = re.compile(r'"upcomingEventData":\{"startTime":"(\d+)"')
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


def describe(page):
    """What YouTube sent instead of a channel or video page, for the log."""
    title = PAGE_TITLE.search(page)
    hints = [word for word in ("consent", "not a bot", "captcha", "unusual traffic") if word in page.lower()]
    return f"unexpected page: {title.group(1) if title else 'no title'}, {len(page)} bytes, hints {hints}"


def check(station):
    """The station's live or upcoming video, from its /live page."""
    page = fetch(f"https://www.youtube.com/channel/{station['channelId']}/live")
    canonical = CANONICAL.search(page)
    owner = OWNER.search(page)
    # Without a live or scheduled video, /live shows the channel page.
    if not canonical:
        if CHANNEL_PAGE.search(page):
            return {"status": "offline"}
        raise ValueError(describe(page))
    if not owner or owner.group(1) != station["channelId"]:
        return {"status": "offline"}

    title = TITLE.search(page)
    upcoming = UPCOMING.search(page)
    video = {
        "videoId": canonical.group(1),
        "title": json.loads(f'"{title.group(1)}"') if title else None,
        "embeddable": '"playableInEmbed":true' in page,
    }
    if upcoming and '"isUpcoming":true' in page:
        starts = datetime.fromtimestamp(int(upcoming.group(1)), timezone.utc)
        return {"status": "upcoming", "startsAt": starts.isoformat(), **video}
    if '"isLive":true' in page:
        return {"status": "live", **video}
    return {"status": "offline"}


def logo(station, previous):
    if previous.get("logo"):
        return previous["logo"]
    match = AVATAR.search(fetch(f"https://www.youtube.com/channel/{station['channelId']}"))
    return match.group(1) if match else None


def usual_hour(counts):
    """The UTC hour the station is most often live, once seen enough."""
    best = max(range(24), key=lambda hour: counts[hour])
    return best if counts[best] >= MIN_SIGHTINGS else None


def main(output, previous_url=None):
    previous = load_previous(previous_url)
    now = datetime.now(timezone.utc)
    stations = []
    failed = 0
    for station in json.loads(STATIONS.read_text(encoding="utf-8")):
        before = previous.get(station["id"], {})
        if before.get("channelId") != station["channelId"]:
            before = {}  # A new channel: its logo and hours start over.
        try:
            state = check(station)
            station_logo = logo(station, before)
        except Exception as error:  # One bad station must not stop the rest.
            print(f"{station['name']}: {error}")
            failed += 1
            state, station_logo = {"status": "offline"}, before.get("logo")

        counts = before.get("hourCounts") or [0] * 24
        if state["status"] == "live":
            counts[now.hour] += 1
            if sum(counts) > MAX_SIGHTINGS:
                counts = [count // 2 for count in counts]

        stations.append({
            **station,
            "logo": station_logo,
            **state,
            "usualHour": usual_hour(counts),
            "hourCounts": counts,
        })
        print(f"{station['name']}: {state['status']}")

    # Most pages unreadable means YouTube blocked or changed the pages, not
    # that everyone went off air: fail, so the last good list stays online.
    if failed > len(stations) // 2:
        sys.exit(f"{failed} of {len(stations)} stations could not be read; not publishing.")

    Path(output).parent.mkdir(parents=True, exist_ok=True)
    Path(output).write_text(
        json.dumps({"updated": now.isoformat(), "stations": stations}, ensure_ascii=False, indent=1),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main(*sys.argv[1:])
