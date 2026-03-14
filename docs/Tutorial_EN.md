# DerivativeOperator v2 Tutorial (English)

This document is the English companion for the project tutorial. It introduces the package from fundamentals to advanced operator-matrix workflows for PDE systems.

## 1. What the package is for

`DerivativeOperator v2` is a symbolic operator layer for PDE modeling in Wolfram Language.

It supports:
- Scalar differential operator normalization/composition/application
- Matrix/vector/tensor operator algebra
- Weak-form integrand construction
- Linear PDE-to-operator-matrix extraction
- Non-evaluating display wrappers for operator structures
- LaTeX export for expressions and operator reports

## 2. Mathematical core

For a multi-index \(\alpha\):

$$
L = \sum_{|\alpha|\le m} a_\alpha(x)\partial^\alpha.
$$

Operator composition is Leibniz-based, not plain multiplication:

$$
(a\partial^\alpha)\circ(b\partial^\beta)
=\sum_{\gamma\le\alpha}\binom{\alpha}{\gamma}
\,a\,(\partial^\gamma b)\,\partial^{\alpha-\gamma+\beta}.
$$

In code, this is implemented by `ComposeOp`.

## 3. Quick start

```wl
Get["./src/DerivativeOperators.wl"]

op = a[x] dOp[x] + b[x];
NormalizeOp[op]
ApplyOp[op, u[x]]
ComposeOp[dOp[x], a[x] dOp[y]]
```

## 4. Matrix operator algebra

```wl
L = {{dOp[x], 2}, {0, dOp[y]}};
u = {u1[x,y], u2[x,y]};
DotOp[L, u]
```

Matrix-matrix operator composition:

```wl
A = {{dOp[x], 0}, {0, dOp[y]}};
B = {{a[x], 0}, {0, b[y]}};
DotOp[A, B]
```

Bilinear form:

```wl
w = {w1[x,y], w2[x,y]};
BilinearOp[w, L, u]
```

## 5. Weak forms and tensor operators

```wl
WeakIntegrand[w[x], dOp[x], u[x]]
WeakForm[w[x], dOp[x], u[x], {{x,0,1}}]
```

2D elasticity helpers:
- `SymGrad2D`
- `Tensor4Contract`
- `DoubleContract`
- `ElasticBilinear2D`

## 6. PDE to operator matrix

```wl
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

Current scope: linear unknown extraction. Nonlinear PDEs should be linearized first.

## 7. Display-only wrappers (no automatic simplification intent)

```wl
PrettyOperator[-nu (dOp[x,x] + dOp[y,y]) + dOp[x]]
PrettyOperatorArray[{{dOp[x],0,dOp[y]}, {0,dOp[y],1}}]
```

These wrappers are meant for structural presentation.

## 8. LaTeX export

```wl
ToTeXString[ApplyOp[a[x] dOp[x] + b[x], u[x]]]
ExportExpressionTeX["./tests/tmp/expr.tex", dOp[x][u[x]]]
ExportOperationTeX["./tests/tmp/op_report.tex", a[x] dOp[x] + b[x], u[x]]
```

## 9. Suggested workflow

1. Write PDE strong form.
2. Extract linear operator matrix with `PDEToOperatorMatrix`.
3. Build weak integrands with `BilinearOp` / `WeakIntegrand`.
4. Validate operator blocks via `PrettyOperatorArray`.
5. Export reproducible formulas to LaTeX.
6. Pass the operator form to downstream numerical solvers.

## 10. Practical files

- Core package: `src/DerivativeOperators.wl`
- Unit tests: `tests/unit/DerivativeOperatorsTests.wl`
- Stress tests: `tests/stress/DerivativeOperatorsStressTests.wl`
- Notebook template: `examples/notebooks/OperatorWorkflowTemplate.nb`
