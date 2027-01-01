"""Stamp the staged Pages directory after Godot export, before browser tests."""
import base64
import hashlib
import json
import os
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
dist = Path(sys.argv[1])
state = json.loads((root / "DEVELOPMENT-STATE-404.json").read_text())
version = state["version"]
stage = state["stage"]
gold = state["gold"]
labels = {"alpha": "Alpha", "release-candidate": "RC", "gold": "GOLD"}
if stage not in labels or type(gold) is not bool or gold != (stage == "gold"):
    raise SystemExit("Inconsistent release stage and GOLD flag")
release = labels[stage] + " " + version.rsplit(".", 1)[0]
for path in [dist / "index.html", root / "premium-godot/project.godot", root / "packaging/windows.nsi"]:
    if release.lower() not in path.read_text().lower():
        raise SystemExit(f"{path}: expected {release}")

digest = hashlib.sha256()
for path in sorted(dist.rglob("*")):
    if not path.is_file() or path.relative_to(dist).parts[0] == "downloads":
        continue
    digest.update(path.relative_to(dist).as_posix().encode())
    digest.update(hashlib.sha256(path.read_bytes()).digest())
build = digest.hexdigest()[:20]
worker = dist / "sw.js"
source = worker.read_text()
if source.count("__PAGES_BUILD__") != 1:
    raise SystemExit("Missing or repeated service worker build marker")
integrity = {}
for asset in ["premium/index.js", "premium/index.wasm", "premium/index.pck", "pwa/install.js"]:
    data = (dist / asset).read_bytes()
    if not data:
        raise SystemExit(f"Empty web asset: {asset}")
    integrity["./"+asset] = "sha256-" + base64.b64encode(hashlib.sha256(data).digest()).decode()
source = source.replace("__PAGES_BUILD__", build)
if "const integrity = {};" not in source:
    raise SystemExit("Missing integrity marker")
worker.write_text(source.replace("const integrity = {};", "const integrity = "+json.dumps(integrity)+";"))
for page in [dist / "index.html", dist / "premium/index.html"]:
    html = page.read_text()
    if "</head>" not in html:
        # The portal uses an implicit head.
        html = html.replace("<title>", '<meta name="lg404-build" content="'+build+'"><title>', 1)
    else:
        html = html.replace("</head>", '<meta name="lg404-build" content="'+build+'"></head>', 1)
    if build not in html:
        raise SystemExit(f"Cannot stamp {page}")
    page.write_text(html)
info = {"version": version, "stage": stage, "gold": gold, "build": build, "commit": os.getenv("GITHUB_SHA", "local")}
(dist / "version.json").write_text(json.dumps(info)+"\n")
print("LG404_RELEASE", info)
