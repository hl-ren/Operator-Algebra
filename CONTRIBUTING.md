# Contributing

Thanks for your interest in contributing.

## Development setup
1. Install Mathematica / Wolfram Kernel.
2. Clone repository and run:
   ```bash
   ./scripts/run_all_tests.sh
   ```

## Pull request checklist
- Add/update tests for every behavior change.
- Keep APIs backward compatible when possible.
- Document any new public function in `docs/Tutorial.md`.
- Ensure both unit and stress tests pass.

## Coding notes
- Prefer deterministic symbolic transformations.
- Avoid introducing notebook-specific side effects into the core package.
- Keep display logic (`PrettyOperator*`) separate from compute logic (`ComposeOp`, `ApplyOp`, `DotOp`).
