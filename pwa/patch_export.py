#!/usr/bin/env python3
"""Add the project-scoped install metadata to Godot's generated web shell."""
from pathlib import Path
import sys

path = Path(sys.argv[1])
html = path.read_text(encoding="utf-8")
if "../manifest.webmanifest" in html:
    raise SystemExit("PWA metadata already exists in exported HTML")
marker = "</head>"
if marker not in html:
    raise SystemExit("Godot web export has no closing head tag")
metadata = '''\t\t<meta name="theme-color" content="#08151b">
\t\t<meta name="apple-mobile-web-app-capable" content="yes">
\t\t<meta name="apple-mobile-web-app-title" content="La Garriga 404">
\t\t<link rel="manifest" href="../manifest.webmanifest">
\t\t<link rel="apple-touch-icon" href="../pwa/icons/icon-192.png">
\t\t<script defer src="../pwa/install.js"></script>
'''
path.write_text(html.replace(marker, metadata + marker, 1), encoding="utf-8")
