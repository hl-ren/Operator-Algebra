# DerivativeOperator

Symbolic differential-operator algebra for PDE modeling in Wolfram Language/Mathematica.

This package provides a practical operator layer for:
- Scalar differential operator composition (`ComposeOp`) and application (`ApplyOp`)
- Matrix/vector/tensor operator algebra (`DotOp`, `InnerOp`, `TensorOp`, `ContractOp`)
- Weak-form integrands (`WeakIntegrand`, `WeakForm`)
- PDE-to-operator-matrix extraction (`PDEToOperatorMatrix`)
- Non-evaluating presentation (`PrettyOperator`, `PrettyOperatorArray`)
- Formula/report export to LaTeX (`ToTeXString`, `ExportExpressionTeX`, `ExportOperationTeX`)

## Author
- **Huilong Ren**  
  Associate Professor, Tongji University  
  Email: [hlren@tongji.edu.cn](mailto:hlren@tongji.edu.cn)

## Repository Layout

```text
src/
  DerivativeOperators.wl

tests/
  unit/DerivativeOperatorsTests.wl
  stress/DerivativeOperatorsStressTests.wl
  tmp/

docs/
  Tutorial.md
  Tutorial_EN.md
  Exercises.md
  Exercises_EN.md
  Exercises_Solutions.md
  Exercises_Solutions_EN.md

examples/
  wl/stokes_demo.wl
  wl/em_demo.wl
  notebooks/OperatorWorkflowTemplate.nb

scripts/
  run_unit_tests.sh
  run_stress_tests.sh
  run_all_tests.sh
  run_examples.sh
```

## Requirements
- Mathematica / Wolfram Kernel (tested with modern Wolfram versions)
- A runnable kernel command (`MathKernel`, `WolframKernel`, or `math`)

## Quick Start

From repository root:

```bash
./scripts/run_all_tests.sh
./scripts/run_examples.sh
```

In Mathematica:

```wl
Get["./src/DerivativeOperators.wl"]

op = a[x] dOp[x] + b[x];
NormalizeOp[op]
ApplyOp[op, u[x]]
```

## Core APIs

### Scalar core
- `NormalizeOp[expr]`
- `ComposeOp[A, B]`
- `ApplyOp[A, f]`
- `dOp[...]`, `Op[...]`, `CenterDot[...]`

### Container layer
- `DotOp[A, u]`
- `InnerOp[w, v]`
- `TensorOp[a, b]`
- `ContractOp[T, S, inds]`
- `BilinearOp[w, L, u]`
- `OpArray[array]`

### PDE / weak form / output
- `PDEToOperatorMatrix[eqns, unknowns]`
- `WeakIntegrand[w, L, u]`, `WeakForm[w, L, u, dom]`
- `PrettyOperator[expr]`, `PrettyOperatorArray[array]`
- `ToTeXString[expr]`, `ExportExpressionTeX[file, expr]`, `ExportOperationTeX[file, op, operand]`

## Example: Stokes Operator Matrix Extraction

```wl
Get["./src/DerivativeOperators.wl"];

rep = PDEToOperatorMatrix[
 {
  -nu (D[ux[x,y],{x,2}] + D[ux[x,y],{y,2}]) + D[p[x,y],x] == fx[x,y],
  -nu (D[uy[x,y],{x,2}] + D[uy[x,y],{y,2}]) + D[p[x,y],y] == fy[x,y],
  D[ux[x,y],x] + D[uy[x,y],y] == 0
 },
 {ux[x,y], uy[x,y], p[x,y]}
];

rep["Matrix"]
rep["RHS"]
```

## Documentation
- Chinese Tutorial: [`docs/Tutorial.md`](./docs/Tutorial.md)
- English Tutorial: [`docs/Tutorial_EN.md`](./docs/Tutorial_EN.md)
- Chinese Exercises: [`docs/Exercises.md`](./docs/Exercises.md)
- English Exercises: [`docs/Exercises_EN.md`](./docs/Exercises_EN.md)
- Chinese Solutions: [`docs/Exercises_Solutions.md`](./docs/Exercises_Solutions.md)
- English Solutions: [`docs/Exercises_Solutions_EN.md`](./docs/Exercises_Solutions_EN.md)

## Notes / Scope
- `PDEToOperatorMatrix` currently targets linear unknown extraction.
- Nonlinear PDEs should be linearized first (e.g., Newton/Frechet linearization).
- Package is designed as symbolic operator infrastructure; large-scale numerical solves should be handled by downstream solver frameworks.

## License
MIT License. See [`LICENSE`](./LICENSE).

## Citation
See [`CITATION.cff`](./CITATION.cff).
