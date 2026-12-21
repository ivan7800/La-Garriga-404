#!/bin/sh
set -eu
cd "$(dirname "$0")"
exec ./LaGarriga.x86_64 --rendering-method forward_plus -- --ultra
