#!/usr/bin/env bash
# AGENTS.md Enforcement Gates - bash
#
# Exit codes:
#   0 - all gates passed (warnings allowed)
#   1 - one or more violations
#
# Requires: bash, grep, awk. Optional: lcov (we parse lcov.info directly,
# so the lcov binary is not required).

set -uo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

violations=0
warnings=0

pass() { echo -e "${GREEN}[PASS]${NC} $1"; }
fail() { echo -e "${RED}[FAIL]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
info() { echo -e "${CYAN}[INFO]${NC} $1"; }
gate() { echo -e "\n${BLUE}Gate $1: $2${NC}"; }

# List production .dart files (excludes generated, freezed, tests)
prod_files() {
  local root="${1:-lib}"
  [ -d "$root" ] || return 0
  find "$root" -type f -name '*.dart' \
    ! -name '*.g.dart' \
    ! -name '*.freezed.dart' \
    ! -path '*/test/*'
}

echo -e "${BLUE}Running AGENTS.md Enforcement Gates${NC}"
echo -e "${BLUE}===================================${NC}"

# ---------------------------------------------------------------------------
# Gate 1: Dependency direction
# ---------------------------------------------------------------------------
gate 1 "Dependency direction (domain layer purity)"

domain_files() {
  prod_files | grep -E '/features/[^/]+/domain/' || true
}

gate1_fail=0
check_domain() {
  local label="$1" pattern="$2"
  local hits
  hits=$(domain_files | xargs -I{} grep -lE "$pattern" {} 2>/dev/null || true)
  if [ -n "$hits" ]; then
    fail "Domain importing $label"
    echo "$hits" | head -5 | sed 's/^/  /'
    gate1_fail=1
  fi
}

check_domain "Flutter framework"       "import +'package:flutter[/_]"
check_domain "data layer"               "import +'package:[^']+/features/[^/]+/data/"
check_domain "presentation layer"       "import +'package:[^']+/features/[^/]+/presentation/"
check_domain "Hive (data concern)"      "import +'package:hive[/_]"
check_domain "Dio/HTTP (data concern)"  "import +'package:(dio|http)/"

if [ $gate1_fail -eq 0 ]; then
  pass "Domain layer is pure"
else
  violations=$((violations + 1))
fi

# ---------------------------------------------------------------------------
# Gate 2: Error handling
# ---------------------------------------------------------------------------
gate 2 "Error handling (no silent failures, no print)"

# Multi-line empty catch via awk (state machine across lines)
empty_catch=$(prod_files | while read -r f; do
  awk -v file="$f" '
    /catch[[:space:]]*\([^)]*\)[[:space:]]*\{[[:space:]]*$/ { in_catch=1; brace_line=NR; next }
    in_catch && /^[[:space:]]*\}[[:space:]]*$/ { print file ":" brace_line; in_catch=0; next }
    in_catch && /[^[:space:]]/ { in_catch=0 }
    /catch[[:space:]]*\([^)]*\)[[:space:]]*\{[[:space:]]*\}/ { print file ":" NR }
  ' "$f"
done)
if [ -n "$empty_catch" ]; then
  fail "Empty catch blocks"
  echo "$empty_catch" | head -5 | sed 's/^/  /'
  violations=$((violations + 1))
else
  pass "No empty catch blocks"
fi

# print() but not debugPrint / dev.print / sprint / commented-out lines
print_hits=$(prod_files | xargs grep -nE '(^|[^[:alnum:]_.])print[[:space:]]*\(' 2>/dev/null | grep -vE '^\s*//' || true)
if [ -n "$print_hits" ]; then
  fail "print() statements in production code"
  echo "$print_hits" | head -5 | sed 's/^/  /'
  violations=$((violations + 1))
else
  pass "No print() statements (debugPrint and dev.log are allowed)"
fi

# ---------------------------------------------------------------------------
# Gate 3: Repository implementations route through Either
# ---------------------------------------------------------------------------
gate 3 "Repository implementations don't throw out-of-band"

repo_files=$(prod_files | grep -E '/features/[^/]+/data/repositories/' || true)
throw_hits=""
if [ -n "$repo_files" ]; then
  throw_hits=$(echo "$repo_files" | xargs grep -nE '^[[:space:]]*(throw[[:space:]]+|orElse:[[:space:]]*\([[:space:]]*\)[[:space:]]*=>[[:space:]]*throw[[:space:]]+)' 2>/dev/null \
    | grep -v 'rethrow' || true)
fi

if [ -n "$throw_hits" ]; then
  warn "throw statements in repository implementations (use Either<Failure, T>)"
  echo "$throw_hits" | head -5 | sed 's/^/  /'
  warnings=$((warnings + 1))
else
  pass "Repository implementations route errors through Either"
fi

# ---------------------------------------------------------------------------
# Gate 4: Feature isolation
# ---------------------------------------------------------------------------
gate 4 "Feature isolation (no direct cross-feature imports)"

cross_feature=0
if [ -d lib/features ]; then
  for feature_dir in lib/features/*/; do
    [ -d "$feature_dir" ] || continue
    feature_name=$(basename "$feature_dir")
    # Escape regex metachars in feature name
    own_re=$(printf '%s' "$feature_name" | sed 's/[.[\*^$()+?{|\\]/\\&/g')
    cross_imports=$(prod_files "$feature_dir" \
      | xargs grep -nE "import +'package:[^']+/features/" 2>/dev/null \
      | grep -vE "/features/${own_re}/" || true)
    if [ -n "$cross_imports" ]; then
      fail "Feature '$feature_name' imports another feature"
      echo "$cross_imports" | head -3 | sed 's/^/  /'
      cross_feature=$((cross_feature + 1))
    fi
  done
fi

if [ $cross_feature -eq 0 ]; then
  pass "Features are isolated"
else
  violations=$((violations + 1))
fi

# ---------------------------------------------------------------------------
# Gate 5: Test coverage (parse lcov.info directly)
#
# Mirrors prod_files: ignores generated files (.g.dart, .freezed.dart) and
# anything under a test directory so the threshold matches Gate 1's view of
# production code.
# ---------------------------------------------------------------------------
gate 5 "Test coverage"

if [ -f coverage/lcov.info ]; then
  read -r lf lh < <(awk '
    /^SF:/ {
      file = substr($0, 4)
      skip = (file ~ /\.g\.dart$/) || (file ~ /\.freezed\.dart$/) || (file ~ /[\/\\]test[\/\\]/)
      next
    }
    skip { next }
    /^LF:/ { sub(/^LF:/, "", $0); lf += $0 + 0 }
    /^LH:/ { sub(/^LH:/, "", $0); lh += $0 + 0 }
    END   { printf "%d %d\n", lf, lh }
  ' coverage/lcov.info)
  if [ "${lf:-0}" -gt 0 ]; then
    pct=$(awk -v h="$lh" -v f="$lf" 'BEGIN { printf "%.2f", (h/f)*100 }')
    threshold_ok=$(awk -v p="$pct" 'BEGIN { print (p >= 80) ? 1 : 0 }')
    if [ "$threshold_ok" = "1" ]; then
      pass "Coverage ${pct}% (${lh}/${lf} lines)"
    else
      warn "Coverage ${pct}% is below 80% target (${lh}/${lf} lines)"
      warnings=$((warnings + 1))
    fi
  else
    warn "lcov.info exists but contains no LF/LH records"
    warnings=$((warnings + 1))
  fi
else
  warn "No coverage data. Run 'flutter test --coverage' first."
  warnings=$((warnings + 1))
fi

# ---------------------------------------------------------------------------
# Gate 6: PII in logs
# ---------------------------------------------------------------------------
gate 6 "No PII in logs"

pii_pattern='(log|logger|debugPrint|dev\.log|print)[^;]{0,200}(token|password|email|hrvReading|secret|apiKey|api_key|bearer|sessionToken|refreshToken)'
pii_hits=$(prod_files | xargs grep -niE "$pii_pattern" 2>/dev/null | grep -vE '^\s*//' || true)
if [ -n "$pii_hits" ]; then
  fail "Possible PII in log statements"
  echo "$pii_hits" | head -5 | sed 's/^/  /'
  violations=$((violations + 1))
else
  pass "No obvious PII logging"
fi

# ---------------------------------------------------------------------------
# Gate 7: Sealed Failure base class
# ---------------------------------------------------------------------------
# A sealed class only requires its BASE to be `sealed`. Subtypes are
# constrained by the Dart compiler. The previous version flagged subtypes
# as violations -- false positive.
gate 7 "Failure hierarchy is sealed at the base"

# Find lines declaring a base 'Failure' class (no `extends`).
failure_base=$(prod_files | xargs grep -nE '^[[:space:]]*(sealed[[:space:]]+)?class[[:space:]]+Failure([[:space:]]|\{)' 2>/dev/null \
  | grep -v 'extends' || true)

if [ -z "$failure_base" ]; then
  warn "No base 'Failure' class found under lib/"
  warnings=$((warnings + 1))
else
  unsealed=$(echo "$failure_base" | grep -vE '^[^:]+:[0-9]+:[[:space:]]*sealed[[:space:]]+class[[:space:]]+Failure' || true)
  if [ -n "$unsealed" ]; then
    fail "Base Failure class is not sealed"
    echo "$unsealed" | sed 's/^/  /'
    violations=$((violations + 1))
  else
    pass "Base Failure class is sealed"
  fi
fi

# ---------------------------------------------------------------------------
# Gate 8: Ban AI trailer signatures
# ---------------------------------------------------------------------------
gate 8 "No 'Made with Bob' trailers"

trailer_hits=$(find lib test .agents -type f \( -name '*.dart' -o -name '*.yaml' -o -name '*.yml' -o -name '*.ps1' -o -name '*.sh' \) ! -name 'enforce.ps1' ! -name 'enforce.sh' 2>/dev/null \
  | xargs grep -nF "Made with Bob" 2>/dev/null || true)
if [ -f build.yaml ]; then
  build_hit=$(grep -nF "Made with Bob" build.yaml 2>/dev/null || true)
  if [ -n "$build_hit" ]; then
    trailer_hits="${trailer_hits}"$'\n'"build.yaml:${build_hit}"
  fi
fi

if [ -n "$trailer_hits" ]; then
  fail "Found banned trailer text: 'Made with Bob'"
  echo "$trailer_hits" | sed '/^$/d' | head -5 | sed 's/^/  /'
  violations=$((violations + 1))
else
  pass "No banned trailer text found"
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo -e "\n${BLUE}========================================${NC}"
if [ $violations -eq 0 ]; then
  if [ $warnings -gt 0 ]; then
    echo -e "${YELLOW}PASSED with $warnings warning(s)${NC}"
  else
    echo -e "${GREEN}PASSED - all enforcement gates green${NC}"
  fi
  exit 0
else
  echo -e "${RED}FAILED - $violations violation(s), $warnings warning(s)${NC}"
  echo -e "${YELLOW}Fix violations above before committing.${NC}"
  exit 1
fi
