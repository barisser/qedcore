#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SUPP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
THREADS="${1:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)}"

echo "=== Step 1/3: Exact rational SOS basin certificate verification (pure Python stdlib) ==="
python3 "$SUPP_DIR/verify_basin.py"

echo ""
echo "=== Step 2/3: Compiling zero-dependency C99 rigorous ball-arithmetic verifier ==="
CC="${CC:-cc}"
"$CC" -O2 -ffp-contract=off -fno-fast-math -Wall -Wextra -Werror \
    "$SCRIPT_DIR/lorenz_hybrid_verifier.c" -lm -lpthread \
    -o "$SCRIPT_DIR/lorenz_hybrid_verifier"
echo "Compiled lorenz_hybrid_verifier cleanly."

echo ""
echo "=== Step 3/3: Running full 23-slice rigorous ODE verification for rho in [13.52, 13.922] ($THREADS threads) ==="
"$SCRIPT_DIR/lorenz_hybrid_verifier" --threads "$THREADS"
