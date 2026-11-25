#!/bin/sh
# Exports the printable STLs. Usage: ./export.sh [extra openscad args, e.g. -D rj12_h=16]
OPENSCAD=${OPENSCAD:-openscad}
cd "$(dirname "$0")"
for p in tray lid; do
    "$OPENSCAD" -D "part=\"$p\"" "$@" -o "pos-dongle-case-$p.stl" pos-dongle-case.scad
done
