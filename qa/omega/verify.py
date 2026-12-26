"""Check the recorded evidence independently of Godot. Never treats fixtures as full runs."""
import csv
import json
from pathlib import Path
import re
from statistics import median

BASE = Path(__file__).resolve().parent
ENDINGS = {0: "La huida", 1: "El pacto", 2: "La portada", 4: "La beca", 5: "Puertas abiertas"}


def require(condition, label):
    if not condition:
        raise ValueError(label)


def read(name, *markers):
    text = (BASE / name).read_text(encoding="utf-8")
    require(not re.search(r"ERROR:|FAIL:|ObjectDB instances were leaked|^FIXTURE ", text, re.M), name)
    for marker in markers:
        require(text.count(marker) == 1, f"{name} · {marker}")
    return text


def route(text, length):
    require(re.findall(r"^START (\d+) to (\d+) ", text, re.M) == [("1", str(length))], "inicio")
    require(not re.search(r"^FIXTURE ", text, re.M), "perfil preparado")
    progress = re.findall(r"^COMPLETE (\d+) t ([\d.]+)$", text, re.M)
    require([int(i) for i, t in progress] == list(range(1, length + 1)), "orden de entregas")
    times = [float(t) for i, t in progress]
    require(all(a < b for a, b in zip([0] + times, times)), "tiempo de recorrido")
    return times[-1]


def verify():
    read("base.log", "LG404_QA 479/479 passed", "pass 43", "fail 0")
    for run in ("self", "installed"):
        read(run + ".log", "LG404_QA 490/490 passed")
    read("check.log", "LG404_SAVE_QA 25/25", "LG404_DRIVE 29/29 passed", "LG404_MODES true")
    read("collisions.log", "LG404_CONTACTS true")
    read("check.log", "LG404_CONTACTS true")
    read("classic.log", "pass 43", "fail 0")
    read("../routes/assistance.log", "LG404_CONTACT_FIXTURES checked 63 failed 0")
    read("web.log", "LG404_READY", "LG404_MENU_PLAY", "LG404_TOUCH_PHONE", "LG404_WEB_READY")
    pilot_web = read("web-pilot.log", "LG404_WEB_RETURN", "LG404_PILOT_BOOT")
    require(pilot_web.count("LG404_READY") == 2, "vuelta al menú")
    for votes, title in ENDINGS.items():
        text = read(f"story-{votes}.log", "JOURNEY 45/45 in ")
        seconds = route(text, 45)
        require(f"JOURNEY 45/45 in {seconds} seconds {title} · " in text, title)
        choices = re.findall(r"^CHOICE chapter (\d+) publish (true|false)$", text, re.M)
        require(choices == [(str(n), str(i < votes).lower()) for i, n in enumerate((7, 17, 24, 34, 44))], title)
        print(title, seconds)
    for i in range(1, 4):
        text = read(f"slice-{i}.log", "LG404_SLICE true", "CAFE true")
        report = json.loads(re.search(r"^SLICE (.+)$", text, re.M)[1])
        require(report[0] == 10 and 600 <= report[1] <= 900 and report[2:] == [True] * 10, "slice")
        require(re.findall(r"^COMPLETE (\d+) ", text, re.M) == list(map(str, range(1, 11))), "slice")
    for name, count in (("packaged-pilot", 6), ("pilot", 94), ("stress", 373), ("candidate-stress", 94), ("realtime", 94)):
        text = read(name + ".log", f"LG404_PILOT ok=true laps={count} ", "LG404_LOSS Interceptado", "LG404_LOSS Ganó el rival")
        laps = re.findall(r"^LG404_LAP (\d+) chase=(true|false) wet=(true|false) Meta .* gates=6 .* nodes=(\d+)$", text, re.M)
        require(len(laps) == count and len(set(row[3] for row in laps)) == 1, name)
        for i, row in enumerate(laps):
            require(row[:3] == (str(i + 1), str(i % 2 == 1).lower(), str(i % 3 == 2).lower()), name)
    require(float(re.search(r"^wall_s ([\d.]+) exit 0$", text, re.M)[1]) >= 1800, "wall time")
    with (BASE / "resources.csv").open() as stream:
        samples = list(csv.DictReader(stream))[1:]
    require(float(samples[-1]["elapsed_s"]) >= 1800, "muestras de memoria")
    print("RSS pico KiB", max(int(row["rss_kib"]) for row in samples))
    budget = json.loads((BASE.parents[1] / "PERFORMANCE_BUDGET.json").read_text())["cloud"]["campaign"]
    render = read("render.log", "LG404_RENDER_600 ")
    stats = json.loads(render.split("LG404_RENDER_600 ")[1])
    require(stats["mean_ms"] * stats["frames"] >= 600000, "duración de render")
    measured = []
    for group in ("before", "after"):
        for i in range(4):
            run = json.loads((BASE / f"bench/{group}{i}.json").read_text())
            require([s["stage"] for s in run["stages"]] == budget["stages"], group)
            require(run["quality"] == 0 and run["short"] and abs(run["scale_3d"] - 0.6) < 1e-5, group)
            if group == "after" and i:
                measured.extend(run["stages"])
        log = read("stream-" + group + ".log")
        tail = [int(x) for x in re.findall(r"^lap=[123] visible=578 .*p99_us=(\d+)", log, re.M)]
        require(len(tail) == 3 and median(tail) / 1000 == budget["streaming_p99_ms_median"][group], group)
    for key, peak in budget["observed_after_max"].items():
        require(peak == max(row[key] for row in measured), key)
    text = read("../routes/1-80-after.log", "CONTRACTS 80/80 in ", "CLEAN 1 80 recoveries ")
    require(f"CONTRACTS 80/80 in {route(text, 80)} seconds" in text, "80 encargos")
    print("Evidencias automáticas verificadas")


if __name__ == "__main__":
    verify()
