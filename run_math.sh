#!/usr/bin/env bash
set -euo pipefail

# Prefer explicit override, then common binary names/paths.
if [[ -n "${MATH_CMD:-}" ]]; then
  KERNEL="$MATH_CMD"
elif command -v math >/dev/null 2>&1; then
  KERNEL="$(command -v math)"
elif command -v MathKernel >/dev/null 2>&1; then
  KERNEL="$(command -v MathKernel)"
elif command -v WolframKernel >/dev/null 2>&1; then
  KERNEL="$(command -v WolframKernel)"
elif [[ -x "/Applications/Mathematica.app/Contents/MacOS/MathKernel" ]]; then
  KERNEL="/Applications/Mathematica.app/Contents/MacOS/MathKernel"
elif [[ -x "/Applications/Mathematica.app/Contents/MacOS/WolframKernel" ]]; then
  KERNEL="/Applications/Mathematica.app/Contents/MacOS/WolframKernel"
elif [[ -x "/Applications/Wolfram.app/Contents/MacOS/MathKernel" ]]; then
  KERNEL="/Applications/Wolfram.app/Contents/MacOS/MathKernel"
elif [[ -x "/Applications/Wolfram.app/Contents/MacOS/WolframKernel" ]]; then
  KERNEL="/Applications/Wolfram.app/Contents/MacOS/WolframKernel"
else
  echo "Cannot find Mathematica kernel." >&2
  echo "Set MATH_CMD or add 'math/MathKernel/WolframKernel' to PATH." >&2
  exit 1
fi

MODE="${1:-}"
FILE="${2:-}"

case "$MODE" in
  batch)
    if [[ -z "$FILE" ]]; then
      echo "Usage: $0 batch <file.m> [output.txt]" >&2
      exit 2
    fi
    OUT="${3:-out.txt}"
    "$KERNEL" -noprompt < "$FILE" > "$OUT"
    echo "Batch finished. Output: $OUT"
    ;;
  script)
    if [[ -z "$FILE" ]]; then
      echo "Usage: $0 script <file.m>" >&2
      exit 2
    fi
    "$KERNEL" -script "$FILE"
    ;;
  shell)
    "$KERNEL"
    ;;
  *)
    cat >&2 <<USAGE
Usage:
  $0 shell
  $0 batch <file.m> [output.txt]
  $0 script <file.m>
USAGE
    exit 2
    ;;
esac
