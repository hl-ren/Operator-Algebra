# DerivativeOperator v2 Exercise Solutions (English)

## 0. Setup

```wl
Get["./src/DerivativeOperators.wl"]
sameOperatorQ[a_, b_] := Expand[a - b] === 0;
```

## A. Key theoretical answers

- A1: Leibniz composition follows by repeated one-dimensional Leibniz rule plus commuting mixed partials.
- A2: Associativity follows from composition of linear maps on smooth function spaces.
- A3: `dOp[]` is identity by definition; `0` is zero map.
- A4: Matrix composition follows from component-wise operator composition and linearity.
- A5: Bilinearity holds if coefficients are independent of trial/test unknowns.

## B. Scalar calculations

```wl
ComposeOp[dOp[x], a[x]]
ComposeOp[dOp[x,x], a[x]]
ApplyOp[a[x] dOp[x] + b[x], u[x]]
ComposeOp[dOp[x], a[x] dOp[y]]
NormalizeOp[a[x] dOp[x] + b[x] dOp[x]]
```

## C. Matrix algebra checks

```wl
L = {{dOp[x], 2}, {0, dOp[y]}};
DotOp[L, {u1[x,y], u2[x,y]}];

A = {{dOp[x], 0}, {0, dOp[y]}};
B = {{a[x], 0}, {0, b[y]}};
DotOp[A, B];

K1 = {{dOp[x],1,0},{0,dOp[y],1},{1,0,dOp[x]+dOp[y]}};
K2 = {{a[x],0,dOp[x]},{dOp[y],b[y],0},{0,dOp[x],c[x,y]}};
K3 = {{1,dOp[x],0},{0,1,dOp[y]},{dOp[x],0,1}};
u = {x^3+2xy+y^2, x^2 y+y^3+1, x y^2+x^2+y};
left = DotOp[K1, DotOp[K2, DotOp[K3, u]]];
right = DotOp[DotOp[DotOp[K1,K2],K3], u];
And @@ Thread[Expand[left-right] == 0]
```

## D. PDE extraction

```wl
rep = PDEToOperatorMatrix[
 {
  -nu (D[ux[x,y],{x,2}] + D[ux[x,y],{y,2}]) + D[p[x,y],x] == fx[x,y],
  -nu (D[uy[x,y],{x,2}] + D[uy[x,y],{y,2}]) + D[p[x,y],y] == fy[x,y],
  D[ux[x,y],x] + D[uy[x,y],y] == 0
 },
 {ux[x,y], uy[x,y], p[x,y]}
];
rep["Matrix"];
rep["RHS"];

Quiet[PDEToOperatorMatrix[{D[u[x],x] + u[x]^2 == f[x]}, {u[x]}]]
(* $Failed *)
```

## E. Tensor checks

```wl
w = {w1[x,y], w2[x,y]};
u = {u1[x,y], u2[x,y]};
Ciso = Table[
  lambda KroneckerDelta[i,j] KroneckerDelta[k,l] +
  mu (KroneckerDelta[i,k] KroneckerDelta[j,l] + KroneckerDelta[i,l] KroneckerDelta[j,k]),
  {i,1,2},{j,1,2},{k,1,2},{l,1,2}
];

a1 = ElasticBilinear2D[w, u, Ciso, {x,y}];
a2 = DoubleContract[SymGrad2D[w,{x,y}], Tensor4Contract[Ciso, SymGrad2D[u,{x,y}]]];
Expand[a1 - a2] === 0
```

## F/G. EM and reporting

```wl
Efield = {Ex[x,y,t], Ey[x,y,t], Ez[x,y,t]};
J = {Jx[x,y,t], Jy[x,y,t], Jz[x,y,t]};
omega = Symbol["omega"]; mu0 = Symbol["mu0"]; eps0 = Symbol["eps0"];
helmholtz = {
  -(dOp[x,x] + dOp[y,y])[Efield[[1]]] - omega^2 mu0 eps0 Efield[[1]] - J[[1]],
  -(dOp[x,x] + dOp[y,y])[Efield[[2]]] - omega^2 mu0 eps0 Efield[[2]] - J[[2]],
  -(dOp[x,x] + dOp[y,y])[Efield[[3]]] - omega^2 mu0 eps0 Efield[[3]] - J[[3]]
};

PrettyOperatorArray[{{dOp[x],0,dOp[y]},{0,dOp[y],1}}];
ExportExpressionTeX["./tests/tmp/em_weak.tex", Inactive[Integrate][{v1[x,y],v2[x,y],v3[x,y]}.helmholtz, {x,0,1},{y,0,1}]];
ExportOperationTeX["./tests/tmp/op_report_en.tex", a[x] dOp[x] + b[x], u[x]];
```

## H. Research comments

- For saddle-point systems, use block operator forms and discuss Schur complement approximation rather than exact symbolic inversion.
- For nonlinear systems, linearize first, then apply `PDEToOperatorMatrix`.
- For publication-quality reproducibility, include scripts + outputs (`tests/tmp/*.tex`) in supplementary materials.
