#!/usr/bin/env bash
# Build every package under packages/ into out/*.axp and regenerate index.txt.
# Toolchain: $TOOLS/abcc and $TOOLS/aet (compiled from aether-linux main repo);
# native packages also need $MAIN_SRC/system/common/agp_client.c.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOLS="${TOOLS:-$ROOT/.tools}"
MAIN_SRC="${MAIN_SRC:-/tmp/aether-linux}"
OUT="$ROOT/out"
mkdir -p "$OUT"
fail=0

meta_of() { # $1=appinfo path $2=key
  grep -m1 "^$2=" "$1" 2>/dev/null | cut -d= -f2- | tr -d '\r' || true
}

for dir in "$ROOT"/packages/*/; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")
  info="$dir/aether.appinfo"
  if [ ! -f "$info" ]; then echo "ERROR $name: missing aether.appinfo"; fail=1; continue; fi
  id=$(meta_of "$info" id); ver=$(meta_of "$info" version); mode=$(meta_of "$info" mode); entry=$(meta_of "$info" entry)
  typ=$(meta_of "$info" type)
  if [ -z "$id" ] || [ -z "$ver" ] || [ -z "$mode" ] || [ -z "$entry" ]; then
    echo "ERROR $name: aether.appinfo missing id/version/mode/entry"; fail=1; continue
  fi
  if [ "$typ" != "application" ]; then echo "ERROR $name: type must be application"; fail=1; continue; fi
  case "$id" in *.*) ;; *) echo "ERROR $name: id should be reverse-DNS style (e.g. org.geek.name)"; fail=1; continue;; esac
  build="$ROOT/.build/$name"
  rm -rf "$build"; mkdir -p "$build/code"
  cp "$info" "$build/aether.appinfo"
  case "$mode" in
    bytecode)
      if [ ! -f "$dir/app.a" ]; then echo "ERROR $name: bytecode package requires app.a"; fail=1; continue; fi
      "$TOOLS/abcc" "$dir/app.a" -o "$build/code/app.abc"
      ;;
    native)
      if [ ! -f "$dir/main.c" ]; then echo "ERROR $name: native package requires main.c"; fail=1; continue; fi
      gcc -O2 -Wall -I"$MAIN_SRC/system/common" -o "$build/code/app" "$dir/main.c" "$MAIN_SRC/system/common/agp_client.c"
      ;;
    *) echo "ERROR $name: unknown mode '$mode'"; fail=1; continue;;
  esac
  if [ -d "$dir/res" ]; then cp -a "$dir/res" "$build/res"; fi
  if [ -f "$dir/icon.png" ]; then
    isz=$(stat -c %s "$dir/icon.png")
    if [ "$isz" -gt 65536 ]; then echo "ERROR $name: icon.png larger than 64KB"; fail=1; continue; fi
    cp "$dir/icon.png" "$build/icon.png"
  fi
  rm -f "$OUT/$name.axp"
  "$TOOLS/aet" build "$build" -o "$OUT/$name.axp"
  size=$(stat -c %s "$OUT/$name.axp")
  if [ "$size" -gt 1048576 ]; then echo "ERROR $name: package too large ($size > 1 MiB)"; fail=1; fi
done

# regenerate index.txt: name|kind|version|description|filename|sha256
: > "$ROOT/index.txt"
for pkg in "$OUT"/*.axp; do
  [ -f "$pkg" ] || continue
  base=$(basename "$pkg" .axp)
  tmp=$(mktemp -d)
  python3 - "$pkg" "$tmp" <<'PY'
import sys, zipfile
zipfile.ZipFile(sys.argv[1]).extract('aether.appinfo', sys.argv[2])
PY
  info="$tmp/aether.appinfo"
  ver=$(meta_of "$info" version); desc=$(meta_of "$info" description)
  sum=$(sha256sum "$pkg" | awk '{print $1}')
  echo "$base|application|$ver|$desc|out/$(basename "$pkg")|$sum" >> "$ROOT/index.txt"
  rm -rf "$tmp"
done
sort -o "$ROOT/index.txt" "$ROOT/index.txt"
rm -rf "$ROOT/.build"
echo "index.txt:"; cat "$ROOT/index.txt"
exit $fail
