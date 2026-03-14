#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
"$ROOT/run_math.sh" script "$ROOT/tests/stress/DerivativeOperatorsStressTests.wl"
