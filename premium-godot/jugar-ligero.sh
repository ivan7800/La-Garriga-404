#!/bin/sh
set -eu
cd "$(dirname "$0")"
exec ./LaGarriga.x86_64 --rendering-method gl_compatibility --windowed --resolution 1280x720 -- --lite
