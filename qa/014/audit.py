"""Audit Alpha 0.14 logs. Keep historical failures outside the passing set."""
from pathlib import Path
import re
import sys

base = Path(__file__).resolve().parent
sys.path.insert(0, str(base.parent / 'omega'))
# Load the shared parser under its own name when called as a script.
from verify import ENDINGS, require, route


def check(name, *markers):
    text = (base / (name + ".log")).read_text(encoding="utf-8")
    require(not re.search(r"ERROR:|FAIL:|ObjectDB instances were leaked", text), name)
    for marker in markers:
        require(text.count(marker) == 1, f"{name} · {marker}")
    return text


def audit():
    check("classic", "pass 43", "fail 0")
    check("self", "LG404_QA 490/490 passed")
    check("omega", "LG404_DRIVE 42/42 passed", "LG404_SAVE_QA 25/25",
          "LG404_MODES true", "LG404_CONTACTS true", "FOLLOWING 5/5",
          "LG404_FEEDBACK true", "LG404_PILOT ok=true laps=6 ")
    check("installed", "LG404_QA 490/490 passed")
    check("pilot", "LG404_PILOT ok=true laps=6 ")
    check("stress", "LG404_PILOT ok=true laps=94 ")
    check("web", "LG404_MENU_PLAY", "LG404_TOUCH_PHONE", "LG404_WEB_READY")
    check("web-pilot", "LG404_WEB_RETURN")
    require(check("slice").count("LG404_SLICE true") == 3, "slice")
    for count, title in ENDINGS.items():
        log = check(f"story-{count}", "JOURNEY 45/45 in ")
        seconds = route(log, 45)
        require(f"JOURNEY 45/45 in {seconds} seconds {title} · " in log, title)
        choices = re.findall(r"^CHOICE chapter (\d+) publish (true|false)$", log, re.M)
        require(choices == [(str(n), str(i < count).lower()) for i, n in enumerate((7, 17, 24, 34, 44))], title)
        print(title, seconds)
    log = check("routes/full", "CLEAN 1 80 recoveries ", "CONTRACTS 80/80 in ")
    require(f"CONTRACTS 80/80 in {route(log, 80)} seconds" in log, "contracts")
    notices = len(re.findall("^Contact ", log, re.M))
    require(log.strip().endswith(f"CLEAN 1 80 recoveries {notices}"), "contacts")
    print("80/80", notices, "avisos")


if __name__ == "__main__":
    audit()
