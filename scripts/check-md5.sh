#!/bin/bash
# Verify the C2 package-payload md5 embedded in a built package.
#
# The value in config.ini is MD5 over the byte concatenation of
#   config.ini (with the md5 field blank), <appid>.lang, <appid>.svg,
#   docker-compose.yml
# (see scripts/build.sh). A tarball cannot contain its own checksum, so the
# build pipeline records this canonical payload digest; the whole tarball is
# covered by the release .sha256 and the platform file_hash.
#
# Usage: scripts/check-md5.sh out/pdfdingdocker_x86_64.tar.gz
set -euo pipefail

PKG="${1:?usage: scripts/check-md5.sh <package.tar.gz>}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

tar xzf "$PKG" -C "$TMP"
APPID="$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['id'])" "$TMP/config.ini")"

python3 - "$TMP" "$APPID" <<'PY'
import hashlib, json, pathlib, re, sys
root, appid = pathlib.Path(sys.argv[1]), sys.argv[2]
cfg = root / "config.ini"
text = cfg.read_text(encoding="utf-8")
embedded = json.loads(text)["md5"]
blank, n = re.subn(r'"md5": "[0-9a-f]{32}"', '"md5": ""', text, count=1)
if n != 1:
    sys.exit("FAIL: config.ini has no populated md5 field")
cfg.write_text(blank, encoding="utf-8")
h = hashlib.md5()
for name in ("config.ini", f"{appid}.lang", f"{appid}.svg", "docker-compose.yml"):
    h.update((root / name).read_bytes())
computed = h.hexdigest()
print(f"embedded={embedded}")
print(f"computed={computed}")
sys.exit(0 if embedded == computed else 1)
PY
echo "md5 OK"
