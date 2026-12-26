"""Verify the three portable archives without extracting or launching any executable."""
import hashlib
from pathlib import Path
import sys
import zipfile

BASE = Path(__file__).resolve().parent
EXPECTED = {
    "Linux.zip": ("LaGarriga.pck", "LaGarriga.x86_64", "jugar-ligero.sh", "medir-gpu.sh", "instalar.sh"),
    "Windows.zip": ("LaGarriga.pck", "LaGarriga.exe", "JUGAR-LIGERO.cmd", "Instalar.cmd", "Medir-GPU.cmd"),
    "Web.zip": ("index.pck", "index.html", "index.wasm", "index.js"),
}


def verify(directory, sha):
    recorded = {name: digest for digest, name in (line.split() for line in (BASE / "SHA256.txt").read_text().splitlines())}
    packs = set()
    for name, entries in EXPECTED.items():
        path = directory / name
        with path.open("rb") as stream:
            if hashlib.file_digest(stream, "sha256").hexdigest() != recorded[name]:
                raise ValueError(f"{name} · SHA-256")
        with zipfile.ZipFile(path) as archive:
            if archive.testzip() is not None or len(set(archive.namelist())) != len(archive.namelist()):
                raise ValueError(f"{name} · ZIP")
            if archive.read("SOURCE.txt").decode().strip() != sha:
                raise ValueError(f"{name} · SOURCE.txt")
            for item in entries + ("ATTRIBUTION.md", "README.md"):
                if not archive.getinfo(item).file_size:
                    raise ValueError(f"{name} · {item}")
            with archive.open(entries[0]) as data:
                packs.add(hashlib.file_digest(data, "sha256").hexdigest())
        print(name, recorded[name])
    if len(packs) != 1:
        raise ValueError("Los datos del juego no coinciden entre plataformas")
    print("PCK", packs.pop(), "SOURCE", sha)


if __name__ == "__main__":
    import json
    sha = json.loads((BASE.parents[1] / "PERFORMANCE_BUDGET.json").read_text())["candidate"]
    verify(Path(sys.argv[1]), sha)
