"""One row for every pilot recovery. An unlogged contact is unknown."""
from collections import Counter
import csv
from pathlib import Path
import re

root = Path(__file__).parent
for name in ["vespre", "012"]:
    log = (root / f"journey-{name}.txt").read_text().splitlines()
    events = []
    for line, text in enumerate(log, 1):
        if text.startswith("Leg "):
            leg, mode = text.split()[1:3]
        if not text.startswith("Obstacle "):
            continue
        coords = re.findall(r"[-+]?\d+(?:\.\d+)?", text)
        previous = log[line - 2]
        contact = "unknown"
        if previous.startswith("Contact "):
            contact = re.search("StaticBody3D|AnimatableBody3D|CharacterBody3D|none", previous)[0]
        events.append([line, leg, mode, contact, coords[0], coords[2], coords[3], coords[5], round(float(coords[6]), 2)])
    with (root / f"obstacles-{name}.csv").open("w", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow("line leg mode contact x z aim_x aim_z seconds".split())
        writer.writerows(events)
    print(name, len(events), Counter(row[3] for row in events), Counter(row[1] for row in events).most_common(5))
