"""Screen one full report. Never certifies physical hardware or release readiness."""
import json
import math
import sys
from pathlib import Path

def check(report):
    device = report.get("gpu", "")
    if not isinstance(device, str) or not device.strip():
        raise ValueError("Falta el adaptador")
    if report.get("short") is not False:
        raise ValueError("Se requiere la prueba completa")
    stages = report["stages"]
    if [r["stage"] for r in stages] != ["passeig", "traffic", "rain", "pursuit", "night"]:
        raise ValueError("Faltan escenas o el orden es incorrecto")
    for row in stages:
        for key in ["seconds", "frames", "avg_fps", "low_1", "p99_ms"]:
            val = row[key]
            if type(val) not in [float, int] or not math.isfinite(val) or val <= 0:
                raise ValueError(key)
        if row["seconds"] < 60 or not math.isclose(row["frames"]/row["seconds"], row["avg_fps"], rel_tol=0.01):
            raise ValueError("Duración o FPS incoherentes")
    print(device, report["resolution"], report["platform"], "perfil", report["quality"])
    for row in stages:
        print("{stage:10} {avg_fps:6.2f} FPS  1% {low_1:6.2f} FPS  p99 {p99_ms:7.2f} ms".format(**row))
    if report.get("display", "").lower() in ["headless", ""] or any(x in device.lower() for x in
        ["llvmpipe", "swiftshader", "softpipe", "basic render", "software", "warp", "lavapipe", "virtualbox"]):
        print("Renderizado virtual o por software. Excluido de la aceptación física.")
        return 2
    print("Verificar manualmente el equipo, el controlador y el identificador de compilación.")
    return 0 if all(r["avg_fps"] >= 30 and r["p99_ms"] <= 50 for r in stages) else 3

if __name__ == "__main__":
    try:
        sys.exit(check(json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))))
    except (OSError, KeyError, TypeError, IndexError, ValueError) as err:
        sys.exit(f"Informe no válido. {err}")
