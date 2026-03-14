#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
"$ROOT/scripts/run_unit_tests.sh"
"$ROOT/scripts/run_stress_tests.sh"
