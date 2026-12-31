"""Verify the visual plaza against the exact OSM snapshot bundled in the repo."""
import json
import re
from pathlib import Path
import xml.etree.ElementTree as ET
import zipfile

root = Path(__file__).resolve().parents[2]
city = (root / "premium-godot/city.gd").read_text()
polygon = json.loads(re.search(r"const CHURCH_PLAZA:=(\[.*\])", city).group(1))
map_data = json.loads((root / "premium-godot/data/city.json").read_text())
ox, oz = map_data["origin"]
lat0, lon0 = map_data["source"]["origin"]
with zipfile.ZipFile(root / "data/OSM-LaGarriga-2026-12-18.zip") as archive:
    osm = ET.fromstring(archive.read("center.osm"))
nodes = {n.attrib["id"]: n.attrib for n in osm.findall("node")}
ways = {w.attrib["id"]: w for w in osm.findall("way")}
way = ways["794902638"]
raw = [
    [
        round(round((float(nodes[n.attrib["ref"]]["lon"]) - lon0) * 83100, 2) - ox, 2),
        round(round(-(float(nodes[n.attrib["ref"]]["lat"]) - lat0) * 111195, 2) - oz, 2),
    ]
    for n in way.findall("nd")
]
assert raw[0] == raw[-1]
assert polygon == raw[:-1], "Plaza no longer matches OSM footprint"
ids = {"920965563", "920965564", "920965566", "920965567"}
assert ids <= ways.keys()
assert ids <= {str(b["id"]) for b in map_data["buildings"]}
print("LG404_OSM_HERITAGE_OK", len(polygon), "plaza vertices; 4 existing footprints")
