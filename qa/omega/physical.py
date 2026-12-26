"""Review three full Godot benchmarks and a warm-up. Does not certify hardware."""
from pathlib import Path
import argparse
import json
from math import isclose, isfinite
from statistics import median

BUDGET = json.loads((Path(__file__).resolve().parents[2] / "PERFORMANCE_BUDGET.json").read_text())
GOAL = BUDGET["physical_target"]
STAGES = BUDGET["cloud"]["campaign"]["stages"]
FIELDS = ("gpu", "cpu", "engine", "renderer", "quality", "resolution", "scale_3d", "platform", "display")


def review(runs):
    if len(runs) != 4:
        raise ValueError("Se necesita un calentamiento y tres recorridos")
    for run in runs:
        if any(run[key] != runs[0][key] or run[key] == "" for key in FIELDS):
            raise ValueError("Configuraciones diferentes o incompletas")
        if run["short"] is not False or run["quality"] != 0 or run["renderer"] != "gl_compatibility":
            raise ValueError("Usa Medir-GPU en modo completo con Compatibility y calidad ligera")
        if run["resolution"] != str(tuple(GOAL["output_px"])) or not isclose(run["scale_3d"], GOAL["requested_scale"], abs_tol=1e-5):
            raise ValueError("Resolución o escala distinta del objetivo")
        gpu = run["gpu"].lower()
        if "intel" not in gpu or "uhd" not in gpu or any(s in gpu for s in ("llvmpipe", "swiftshader", "software")):
            raise ValueError("El adaptador informado no identifica Intel UHD")
        if run["display"].lower() == "headless" or [s["stage"] for s in run["stages"]] != STAGES:
            raise ValueError("Falta pantalla o el recorrido no coincide")
        for stage in run["stages"]:
            for key in ("seconds", "frames", "avg_fps", "low_1", "p95_ms", "p99_ms"):
                if not isfinite(stage[key]) or stage[key] <= 0:
                    raise ValueError(f"Medición inválida en {key}")
            if stage["seconds"] < 60 or not isclose(stage["frames"] / stage["seconds"], stage["avg_fps"], rel_tol=0.001):
                raise ValueError("Tramo corto o FPS inconsistentes")
            if stage["p99_ms"] < stage["p95_ms"] or stage["low_1"] > stage["avg_fps"] + 1e-6:
                raise ValueError("Percentiles inconsistentes")
    passed = True
    lines = []
    for group in zip(*(run["stages"] for run in runs[1:])):
        fps, low, p95, p99 = ([s[key] for s in group] for key in ("avg_fps", "low_1", "p95_ms", "p99_ms"))
        ok = (median(fps) >= GOAL["proposed_min_avg_fps"] and median(low) >= GOAL["proposed_min_low_1_fps"]
              and median(p95) <= GOAL["proposed_max_p95_ms"])
        passed = passed and ok
        lines.append(f"{group[0]['stage']} · {median(fps):.2f} FPS ({min(fps):.2f}–{max(fps):.2f}), "
                     f"1% low {median(low):.2f}, p95 {median(p95):.2f} ms, p99 {median(p99):.2f} ms · "
                     + ("dentro del objetivo" if ok else "revisar"))
    return passed, lines


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs=4, type=Path, help="Calentamiento y tres JSON por orden de ejecución")
    args = parser.parse_args()
    try:
        blobs = [p.read_bytes() for p in args.files]
        if len(set(blobs)) < 4:
            raise ValueError("Informe duplicado")
        passed, lines = review([json.loads(blob) for blob in blobs])
    except (OSError, KeyError, TypeError, ValueError) as error:
        parser.error(str(error))
    print("Medianas por tramo. Verificar equipo, controlador, SHA y estabilidad por separado.")
    print(*lines, sep="\n")
    raise SystemExit(0 if passed else 1)
