#!/usr/bin/env bash
# Simple validation tests for the static site.
# Run from the project root: bash tests/validate.sh
set -euo pipefail

PASS=0
FAIL=0

pass() { echo "[PASS] $1"; PASS=$((PASS+1)); }
fail() { echo "[FAIL] $1"; FAIL=$((FAIL+1)); }

echo "=== Running project validation tests ==="
echo

# 1. Required files exist
for f in index.html css/style.css js/script.js README.md SECRETS_SETUP.md .env.example .github/workflows/ci-cd.yml tests/check_jmeter.py tests/jmeter/load-test.jmx; do
  if [ -f "$f" ]; then pass "File exists: $f"; else fail "Missing file: $f"; fi
done

# 2. index.html contains required elements
if grep -q "<h1" index.html; then pass "index.html contains an h1 heading"; else fail "index.html missing h1"; fi
if grep -q "id=\"main-heading\"" index.html; then pass "index.html has #main-heading id"; else fail "index.html missing #main-heading id"; fi
if grep -q "footer" index.html; then pass "index.html contains a footer"; else fail "index.html missing footer"; fi
if grep -qE "v[0-9]+\.[0-9]+\.[0-9]+" index.html; then pass "index.html contains version indicator (vX.Y.Z)"; else fail "index.html missing version indicator"; fi
if grep -q 'href="css/style.css"' index.html; then pass "index.html links to css/style.css"; else fail "index.html missing CSS link"; fi
if grep -q 'src="js/script.js"' index.html; then pass "index.html links to js/script.js"; else fail "index.html missing JS link"; fi

# 3. Basic HTML sanity checks
# Check DOCTYPE
if head -n 1 index.html | grep -qi "<!DOCTYPE html>"; then pass "DOCTYPE is present"; else fail "DOCTYPE missing"; fi
# Check closing tags for html/head/body
if grep -q "</html>" index.html; then pass "Closing </html> tag present"; else fail "Closing </html> missing"; fi
if grep -q "</head>" index.html; then pass "Closing </head> tag present"; else fail "Closing </head> missing"; fi
if grep -q "</body>" index.html; then pass "Closing </body> tag present"; else fail "Closing </body> missing"; fi

# 4. CSS file is non-empty
if [ -s css/style.css ]; then pass "css/style.css is not empty"; else fail "css/style.css is empty"; fi

# 5. JS file is non-empty
if [ -s js/script.js ]; then pass "js/script.js is not empty"; else fail "js/script.js is empty"; fi

# 6. No secrets/tokens accidentally committed patterns (basic scan)
if grep -RInE "(NETLIFY_AUTH_TOKEN|NETLIFY_SITE_ID)\s*[:=]\s*['\"][A-Za-z0-9_\-]{10,}" index.html css js .github/workflows 2>/dev/null; then
  fail "Possible hardcoded secret found in source files"
else
  pass "No hardcoded Netlify secrets found in source files"
fi

if grep -RInE "(password|passwd)\s*[:=]" index.html css js .github/workflows .env.example 2>/dev/null; then
  fail "Possible hardcoded password found in project files"
else
  pass "No hardcoded passwords found in project files"
fi

echo
echo "=== Results: $PASS passed, $FAIL failed ==="
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
echo "All tests passed."
