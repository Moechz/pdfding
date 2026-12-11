#!/bin/bash
# Functional smoke test for the Pdfding TOS package.
#
# Usage: bash test/smoke.sh http://127.0.0.1:8056
#
# Exercises the real user flow, not just the health endpoint:
#   1. GET /healthz and GET / (unauthenticated home -> login page)
#   2. create a throw-away account through /accountsignup/
#   3. open /pdf/add and read the collection choices from the real form
#   4. upload a minimal valid PDF through the multipart form
#   5. verify the PDF name appears in the PDF list
# Any failure exits non-zero. The account lives only in the test database.
set -u

BASE="${1:?usage: bash test/smoke.sh <base-url>}"
BASE="${BASE%/}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
JAR="$TMP/cookies.txt"
FAIL=0

say()  { echo "  [smoke] $*"; }
ok()   { echo "  [smoke] OK  $*"; }
bad()  { echo "  [smoke] FAIL $*"; FAIL=1; }
code() { curl -sS -o "$2" -w '%{http_code}' -m 20 "$1" 2>/dev/null || echo 000; }

csrf() {  # csrf <html-file>
  python3 - "$1" <<'PY' 2>/dev/null
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
m = re.search(r'name="csrfmiddlewaretoken"\s+value="([^"]+)"', text)
print(m.group(1) if m else "")
PY
}

# --- 1. liveness ------------------------------------------------------------
c=$(code "$BASE/healthz" "$TMP/health")
[ "$c" = 200 ] && ok "GET /healthz -> 200" || bad "GET /healthz -> $c"
grep -q "ok" "$TMP/health" 2>/dev/null || true

c=$(curl -sS -L -o "$TMP/home" -w '%{http_code}' -m 20 -c "$JAR" -b "$JAR" "$BASE/" 2>/dev/null || echo 000)
if [ "$c" = 200 ] && grep -qi "pdfding\|sign in\|login\|sign up" "$TMP/home"; then
  ok "GET / -> 200 and looks like the app"
else
  bad "GET / -> $c (or not a PdfDing page)"
fi

# --- 2. create an account (registration is usable without e-mail) ----------
EMAIL="smoke-$$-$(date +%s)@example.invalid"
PASS="Smoke-$$-pass-1"
c=$(curl -sS -o "$TMP/signup" -w '%{http_code}' -m 20 -c "$JAR" -b "$JAR" "$BASE/accountsignup/" 2>/dev/null || echo 000)
[ "$c" = 200 ] || bad "GET /accountsignup/ -> $c"
TOKEN=$(csrf "$TMP/signup")
[ -n "$TOKEN" ] || bad "signup page has no CSRF token"
c=$(curl -sS -o "$TMP/signup-post" -w '%{http_code}' -m 25 -c "$JAR" -b "$JAR" \
  -e "$BASE/accountsignup/" \
  --data-urlencode "csrfmiddlewaretoken=$TOKEN" \
  --data-urlencode "email=$EMAIL" \
  --data-urlencode "password1=$PASS" \
  --data-urlencode "password2=$PASS" \
  "$BASE/accountsignup/" 2>/dev/null || echo 000)
case "$c" in
  200|302) ok "signup POST -> $c" ;;
  *) bad "signup POST -> $c"; head -c 300 "$TMP/signup-post"; echo ;;
esac

# --- 3. authenticated add form + collection choices -------------------------
c=$(curl -sS -L -o "$TMP/add" -w '%{http_code}' -m 20 -c "$JAR" -b "$JAR" "$BASE/pdf/add" 2>/dev/null || echo 000)
if [ "$c" = 200 ] && grep -q 'name="collection"' "$TMP/add"; then
  ok "GET /pdf/add -> 200 with the collection field"
else
  # fall back to a login POST if signup did not create a session
  curl -sS -o "$TMP/login" -m 20 -c "$JAR" -b "$JAR" "$BASE/accountlogin/" >/dev/null 2>&1
  TOKEN=$(csrf "$TMP/login")
  curl -sS -o /dev/null -m 20 -c "$JAR" -b "$JAR" -e "$BASE/accountlogin/" \
    --data-urlencode "csrfmiddlewaretoken=$TOKEN" \
    --data-urlencode "login=$EMAIL" --data-urlencode "password=$PASS" \
    "$BASE/accountlogin/" >/dev/null 2>&1
  c=$(curl -sS -L -o "$TMP/add" -w '%{http_code}' -m 20 -c "$JAR" -b "$JAR" "$BASE/pdf/add" 2>/dev/null || echo 000)
  if [ "$c" = 200 ] && grep -q 'name="collection"' "$TMP/add"; then
    ok "login fallback worked; /pdf/add has the collection field"
  else
    bad "cannot open the authenticated upload form (HTTP $c)"
  fi
fi

COLL=$(python3 - "$TMP/add" <<'PY' 2>/dev/null
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
m = re.search(r'<select[^>]+name="collection".*?</select>', text, re.S)
if m:
    opt = re.search(r'<option[^>]+value="([^"]+)"', m.group(0))
    print(opt.group(1) if opt else "")
PY
)
[ -n "$COLL" ] || bad "no collection option found in the upload form"

TOKEN=$(csrf "$TMP/add")
[ -n "$TOKEN" ] || bad "upload form has no CSRF token"

# --- 4. upload a minimal valid PDF ------------------------------------------
python3 - "$TMP/smoke.pdf" <<'PY'
import sys
stream = b"BT /F1 12 Tf 20 100 Td (smoke) Tj ET"
objs = [
 b"<< /Type /Catalog /Pages 2 0 R >>",
 b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
 b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>",
 b"<< /Length %d >>\nstream\n" % len(stream) + stream + b"\nendstream",
 b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
]
out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
offs = []
for i, body in enumerate(objs, 1):
    offs.append(len(out))
    out += f"{i} 0 obj\n".encode() + body + b"\nendobj\n"
xref = len(out)
out += f"xref\n0 {len(objs)+1}\n".encode()
out += b"0000000000 65535 f \n"
for off in offs:
    out += f"{off:010d} 00000 n \n".encode()
out += f"trailer\n<< /Size {len(objs)+1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode()
open(sys.argv[1], "wb").write(out)
PY
NAME="smoke-$$-$(date +%s)"
c=$(curl -sS -o "$TMP/upload" -w '%{http_code}' -m 40 -c "$JAR" -b "$JAR" \
  -e "$BASE/pdf/add" \
  -F "csrfmiddlewaretoken=$TOKEN" \
  -F "name=$NAME" \
  -F "description=smoke test upload" \
  -F "file_directory=" \
  -F "tag_string=smoke" \
  -F "collection=$COLL" \
  -F "file=@$TMP/smoke.pdf;type=application/pdf;filename=$NAME.pdf" \
  "$BASE/pdf/add" 2>/dev/null || echo 000)
case "$c" in
  200|302) ok "upload POST -> $c" ;;
  *) bad "upload POST -> $c"; head -c 500 "$TMP/upload"; echo ;;
esac

# --- 5. the uploaded PDF is listed -----------------------------------------
c=$(curl -sS -o "$TMP/list" -w '%{http_code}' -m 20 -c "$JAR" -b "$JAR" "$BASE/pdf/" 2>/dev/null || echo 000)
if [ "$c" = 200 ] && grep -q "$NAME" "$TMP/list"; then
  ok "uploaded PDF '$NAME' appears in the PDF list"
else
  bad "uploaded PDF '$NAME' not found in /pdf/ (HTTP $c)"
  c2=$(curl -sS -o "$TMP/query" -w '%{http_code}' -m 20 -c "$JAR" -b "$JAR" "$BASE/pdf/query/?search=$NAME" 2>/dev/null || echo 000)
  say "list API /pdf/query/ -> $c2 $(grep -c "$NAME" "$TMP/query" 2>/dev/null || true) match(es)"
fi

if [ "$FAIL" -ne 0 ]; then
  echo "  [smoke] FAILED"
  exit 1
fi
echo "  [smoke] PASSED (home, signup, upload, list)"
