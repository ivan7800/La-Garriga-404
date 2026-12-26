"""Reproduce the per-notice inventory from the archived continuous journey."""
import csv
import math
import re
from collections import Counter
from pathlib import Path

here = Path(__file__).resolve().parent
import argparse

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--current", action="store_true", help="Use the new full run instead of the baseline")
current = parser.parse_args().current
source = here / "full.log" if current else here.parents[1] / "routes" / "1-80-after.log"
lines = source.read_text().splitlines()
if [int(s.split()[1]) for s in lines if s.startswith("COMPLETE ")] != list(range(1,81)):
    raise ValueError("Incomplete route")
if not lines[-1].startswith("CLEAN 1 80 recoveries ") or any(s.startswith("FIXTURE") for s in lines):
    raise ValueError("Expected a fresh profile")
categories = {
    "StaticBody3D": "estático",
    "AnimatableBody3D": "animable",
    "CharacterBody3D": "cinemático",
    "none": "sin contacto lateral registrado",
}
events = []
leg = None
episode = 0
for i, line in enumerate(lines):
    if line.startswith("Leg "):
        leg = line.split()[1]
        previous = None
    if not line.startswith("Contact "):
        continue
    _, body, _, idx, _, driving, _, job = line.split()
    if not leg or leg.split(".")[0] != job or not lines[i+1].startswith("Obstacle "):
        raise ValueError(f"Incomplete notice at {i+1}")
    coords = re.findall(r"-?\d+(?:\.\d+)?", lines[i+1])
    x, _, z, tx, _, tz, t = map(float, coords)
    if previous is None or t-previous[2] > 15 or math.dist((x,z), previous[:2]) > 10:
        episode += 1
        attempt = 0
    attempt += 1
    previous = x, z, t
    detour = lines[i-2].startswith("DETOUR ") or lines[i-1].startswith("Foot detour ")
    events.append([i+1, job, leg, idx, round(t,2), x, z, tx, tz,
                   "coche" if driving=="true" else "a pie", categories[body],
                   episode, attempt, "sí" if detour else "no"])

if len(events) != (int(lines[-1].split()[-1]) if current else 176) or sum(line.startswith("Obstacle ") for line in lines) != len(events):
    raise ValueError("Check source log version and notice format")
with (here / ("current.csv" if current else "notices.csv")).open("w", newline="") as out:
    table = csv.writer(out, lineterminator="\n")
    table.writerow("línea encargo fase nodo segundos x z objetivo_x objetivo_z medio contacto grupo aviso_en_grupo desvío".split())
    table.writerows(events)
print(len(events), "avisos en", episode, "grupos")
print(Counter((e[9],e[10]) for e in events))
print(Counter(e[1] for e in events).most_common(6))
