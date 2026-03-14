moduleDir = DirectoryName[$InputFileName];
repoRoot = ParentDirectory[ParentDirectory[moduleDir]];
Get[FileNameJoin[{repoRoot, "src", "DerivativeOperators.wl"}]];
dOp = DerivativeOperator`dOp;
Op = DerivativeOperator`Op;
OpArray = DerivativeOperator`OpArray;
scalarQ = DerivativeOperator`scalarQ;
differentialQ = DerivativeOperator`differentialQ;
NormalizeOp = DerivativeOperator`NormalizeOp;
ComposeOp = DerivativeOperator`ComposeOp;
ApplyOp = DerivativeOperator`ApplyOp;
DotOp = DerivativeOperator`DotOp;
InnerOp = DerivativeOperator`InnerOp;
TensorOp = DerivativeOperator`TensorOp;
ContractOp = DerivativeOperator`ContractOp;
BilinearOp = DerivativeOperator`BilinearOp;
WeakIntegrand = DerivativeOperator`WeakIntegrand;
WeakForm = DerivativeOperator`WeakForm;
SymGrad2D = DerivativeOperator`SymGrad2D;
Tensor4Contract = DerivativeOperator`Tensor4Contract;
DoubleContract = DerivativeOperator`DoubleContract;
ElasticBilinear2D = DerivativeOperator`ElasticBilinear2D;
PDEForm = DerivativeOperator`PDEForm;
ToTeXString = DerivativeOperator`ToTeXString;
ExportExpressionTeX = DerivativeOperator`ExportExpressionTeX;
ExportOperationTeX = DerivativeOperator`ExportOperationTeX;
PrettyOperator = DerivativeOperator`PrettyOperator;
PrettyOperatorArray = DerivativeOperator`PrettyOperatorArray;
PDEToOperatorMatrix = DerivativeOperator`PDEToOperatorMatrix;

sameOperatorQ[a_List, b_List] := (Dimensions[a] === Dimensions[b]) && And @@ Flatten @ MapThread[sameOperatorQ, {a, b}, 1];
sameOperatorQ[a_, b_] := Expand[a - b] === 0;

report = TestReport[{

VerificationTest[dOp[][x^2 + y], x^2 + y, TestID -> "dOp-identity"],
VerificationTest[dOp[x][x^3], 3 x^2, TestID -> "dOp-first"],
VerificationTest[dOp[x, y][x^2 y^3], 6 x y^2, TestID -> "dOp-mixed"],
VerificationTest[dOp[x]^3, dOp[x, x, x], TestID -> "dOp-power"],

VerificationTest[scalarQ[a[x] + b[y] + 3], True, TestID -> "scalarQ-scalar"],
VerificationTest[scalarQ[dOp[x]], False, TestID -> "scalarQ-diff"],
VerificationTest[differentialQ[a[x] dOp[x] + b[y]], True, TestID -> "differentialQ"],

VerificationTest[NormalizeOp[a[x] dOp[y] + 2 dOp[x] dOp[y]], a[x] dOp[y] + 2 dOp[x, y], SameTest -> sameOperatorQ, TestID -> "normalize-times-with-multi-dOp"],
VerificationTest[NormalizeOp[dOp[y, x] + dOp[x, y]], 2 dOp[x, y], SameTest -> sameOperatorQ, TestID -> "normalize-merge-like-terms"],
VerificationTest[NormalizeOp[3 + 2], 5, TestID -> "normalize-scalar"],

VerificationTest[ComposeOp[dOp[x], dOp[y]], dOp[x, y], TestID -> "compose-pure"],
VerificationTest[ComposeOp[dOp[x], a[x]], D[a[x], x] + a[x] dOp[x], SameTest -> sameOperatorQ, TestID -> "compose-leibniz-1"],
VerificationTest[ComposeOp[dOp[x, x], a[x]], D[a[x], {x, 2}] + 2 D[a[x], x] dOp[x] + a[x] dOp[x, x], SameTest -> sameOperatorQ, TestID -> "compose-leibniz-2"],
VerificationTest[ComposeOp[dOp[x], a[x] dOp[y]], D[a[x], x] dOp[y] + a[x] dOp[x, y], SameTest -> sameOperatorQ, TestID -> "compose-onto-weighted-derivative"],
VerificationTest[ComposeOp[a[x] dOp[x], b[x] dOp[y]], a[x] D[b[x], x] dOp[y] + a[x] b[x] dOp[x, y], SameTest -> sameOperatorQ, TestID -> "compose-weighted-onto-weighted"],
VerificationTest[ComposeOp[dOp[x], a[x]], D[a[x], x] + a[x] dOp[x], SameTest -> sameOperatorQ, TestID -> "centerdot-equals-composeop"],
VerificationTest[ComposeOp[dOp[x], 1], dOp[x], TestID -> "compose-right-identity"],
VerificationTest[ComposeOp[1, dOp[x]], dOp[x], TestID -> "compose-left-identity"],
VerificationTest[ComposeOp[dOp[x], 0], 0, TestID -> "compose-right-zero"],
VerificationTest[ComposeOp[0, dOp[x]], 0, TestID -> "compose-left-zero"],

VerificationTest[ApplyOp[dOp[x], x^4], 4 x^3, TestID -> "applyop-derivative"],
VerificationTest[ApplyOp[a[x] dOp[x] + b[x], u[x]], a[x] D[u[x], x] + b[x] u[x], TestID -> "applyop-linear"],
VerificationTest[ApplyOp[ComposeOp[dOp[x], a[x]], u[x]], D[a[x], x] u[x] + a[x] D[u[x], x], TestID -> "applyop-composed"],
VerificationTest[ApplyOp[ComposeOp[dOp[x, x], a[x]], u[x]], D[a[x], {x, 2}] u[x] + 2 D[a[x], x] D[u[x], x] + a[x] D[u[x], {x, 2}], TestID -> "applyop-composed-second"],

VerificationTest[Op[dOp[x]][x^2], 2 x, TestID -> "op-apply"],
VerificationTest[Normal[Op[a[x] dOp[x] + b[x]]], a[x] dOp[x] + b[x], TestID -> "op-normal"],
VerificationTest[(Op[dOp[x]]^2)[x^3], 6 x, TestID -> "op-power"],
VerificationTest[Op[ComposeOp[dOp[x], a[x]]][u[x]], D[a[x], x] u[x] + a[x] D[u[x], x], TestID -> "op-centerdot"],
VerificationTest[(Op[(x^2 - 1)/(x - 1) dOp[y]] // Simplify[#, x != 1] &), Op[(x + 1) dOp[y]], TestID -> "op-simplify"],
VerificationTest[Expand[Op[(a + b) dOp[x]]], Op[a dOp[x] + b dOp[x]], TestID -> "op-expand"],
VerificationTest[(Op[dOp[x] + c] /. x -> y), Op[dOp[y] + c], TestID -> "op-replaceall"],

VerificationTest[DotOp[{w1, w2}, {v1, v2}], w1 v1 + w2 v2, TestID -> "dotop-vector-inner"],
VerificationTest[InnerOp[{w1, w2}, {v1, v2}], w1 v1 + w2 v2, TestID -> "innerop-basic"],

VerificationTest[
  DotOp[{{dOp[x], 2}, {0, dOp[y]}}, {u[x, y], v[x, y]}],
  {D[u[x, y], x] + 2 v[x, y], D[v[x, y], y]},
  TestID -> "dotop-matrix-vector"
],

VerificationTest[
  DotOp[{{dOp[x], 0}, {0, dOp[y]}}, {{a[x], 0}, {0, b[y]}}],
  {{D[a[x], x] + a[x] dOp[x], 0}, {0, D[b[y], y] + b[y] dOp[y]}},
  SameTest -> sameOperatorQ,
  TestID -> "dotop-matrix-matrix-compose"
],

VerificationTest[
  BilinearOp[{w1[x, y], w2[x, y]}, {{dOp[x], 2}, {0, dOp[y]}}, {u[x, y], v[x, y]}],
  w1[x, y] (D[u[x, y], x] + 2 v[x, y]) + w2[x, y] D[v[x, y], y],
  TestID -> "bilinearop"
],

VerificationTest[
  TensorOp[{a1, a2}, {b1, b2, b3}],
  {{a1 b1, a1 b2, a1 b3}, {a2 b1, a2 b2, a2 b3}},
  TestID -> "tensorop-outer"
],

VerificationTest[
  ContractOp[{{a11, a12}, {a21, a22}}, {{b11, b12}, {b21, b22}}, {{2, 3}, {1, 4}}],
  a11 b11 + a21 b12 + a12 b21 + a22 b22,
  TestID -> "contractop-double"
],

VerificationTest[
  OpArray[{{dOp[x], 0}, {0, dOp[y]}}][{u[x, y], v[x, y]}],
  {D[u[x, y], x], D[v[x, y], y]},
  TestID -> "oparray-apply"
],

VerificationTest[
  Normal[OpArray[DotOp[{{dOp[x], 0}, {0, dOp[y]}}, {{a[x], 0}, {0, b[y]}}]]],
  {{D[a[x], x] + a[x] dOp[x], 0}, {0, D[b[y], y] + b[y] dOp[y]}},
  SameTest -> sameOperatorQ,
  TestID -> "oparray-compose"
],

VerificationTest[
  Dimensions[OpArray[{{1, 2}, {3, 4}}]],
  {2, 2},
  TestID -> "oparray-dimensions"
],

VerificationTest[
  dOp[] [u[x, y]],
  u[x, y],
  TestID -> "dOp-empty-identity-apply"
],

VerificationTest[
  ComposeOp[dOp[], dOp[x, y]],
  dOp[x, y],
  TestID -> "compose-with-empty-left"
],

VerificationTest[
  ComposeOp[dOp[x, y], dOp[]],
  dOp[x, y],
  TestID -> "compose-with-empty-right"
],

VerificationTest[
  ComposeOp[dOp[x], a[x] + b[x]],
  D[a[x], x] + D[b[x], x] + (a[x] + b[x]) dOp[x],
  SameTest -> sameOperatorQ,
  TestID -> "compose-right-linearity-sum"
],

VerificationTest[
  ComposeOp[a[x] + b[x], dOp[y]],
  a[x] dOp[y] + b[x] dOp[y],
  SameTest -> sameOperatorQ,
  TestID -> "compose-left-linearity-sum"
],

VerificationTest[
  ComposeOp[dOp[x], a[x], dOp[y]],
  ComposeOp[ComposeOp[dOp[x], a[x]], dOp[y]],
  SameTest -> sameOperatorQ,
  TestID -> "compose-multi-arg-equals-fold"
],

VerificationTest[
  ComposeOp[ComposeOp[dOp[x], a[x] dOp[y]], b[y]],
  ComposeOp[dOp[x], ComposeOp[a[x] dOp[y], b[y]]],
  SameTest -> sameOperatorQ,
  TestID -> "compose-associativity-sample"
],

VerificationTest[
  NormalizeOp[(a[x] + b[x]) dOp[y] + 2 dOp[y] - dOp[y]],
  a[x] dOp[y] + b[x] dOp[y] + dOp[y],
  SameTest -> sameOperatorQ,
  TestID -> "normalize-collect-terms"
],

VerificationTest[
  NormalizeOp[a[x] dOp[x] + b[x] dOp[x]],
  (a[x] + b[x]) dOp[x],
  SameTest -> sameOperatorQ,
  TestID -> "normalize-merge-same-derivative"
],

VerificationTest[
  ApplyOp[3, u[x]],
  3 u[x],
  TestID -> "applyop-scalar-only"
],

VerificationTest[
  ApplyOp[dOp[], u[x]],
  u[x],
  TestID -> "applyop-identity-operator"
],

VerificationTest[
  ApplyOp[NormalizeOp[a[x] dOp[x] + b[x] dOp[x]], u[x]],
  a[x] D[u[x], x] + b[x] D[u[x], x],
  TestID -> "applyop-after-normalize"
],

VerificationTest[
  (Op[dOp[x]]^1)[x^3],
  3 x^2,
  TestID -> "op-power-one"
],

VerificationTest[
  Quiet[NormalizeOp[Sin[dOp[x]]]],
  $Failed,
  TestID -> "normalize-invalid-expr-fails"
],

VerificationTest[
  Quiet[ComposeOp[Sin[dOp[x]], dOp[y]]],
  $Failed,
  TestID -> "compose-invalid-expr-fails"
],

VerificationTest[
  Quiet[ApplyOp[Sin[dOp[x]], u[x]]],
  $Failed,
  TestID -> "applyop-invalid-expr-fails"
],

VerificationTest[
  DotOp[{{1, 2}, {3, 4}}, {p, q}],
  {p + 2 q, 3 p + 4 q},
  TestID -> "dotop-numeric-matrix-vector"
],

VerificationTest[
  DotOp[{{1, 2}, {3, 4}}, {{5, 6}, {7, 8}}],
  {{19, 22}, {43, 50}},
  TestID -> "dotop-numeric-matrix-matrix"
],

VerificationTest[
  DotOp[{w1, w2}, {{dOp[x], 2}, {0, dOp[y]}}],
  {w1 dOp[x], 2 w1 + w2 dOp[y]},
  SameTest -> sameOperatorQ,
  TestID -> "dotop-left-vector-matrix"
],

VerificationTest[
  Quiet[DotOp[{{dOp[x], 2}}, {u1, u2, u3}]],
  $Failed,
  TestID -> "dotop-dim-mismatch-matrix-vector"
],

VerificationTest[
  Quiet[DotOp[{{dOp[x], 2}}, {{a, b}, {c, d}, {e, f}}]],
  $Failed,
  TestID -> "dotop-dim-mismatch-matrix-matrix"
],

VerificationTest[
  Quiet[DotOp[{w1, w2, w3}, {{dOp[x], 2}, {0, dOp[y]}}]],
  $Failed,
  TestID -> "dotop-dim-mismatch-vector-matrix"
],

VerificationTest[
  Quiet[InnerOp[{w1, w2}, {v1}]],
  $Failed,
  TestID -> "innerop-dim-mismatch"
],

VerificationTest[
  Quiet[BilinearOp[{w1, w2, w3}, {{dOp[x], 2}, {0, dOp[y]}}, {u, v}]],
  $Failed,
  TestID -> "bilinearop-dim-mismatch"
],

VerificationTest[
  TensorOp[{{a11, a12}, {a21, a22}}, {b1, b2}],
  {
    {{a11 b1, a11 b2}, {a12 b1, a12 b2}},
    {{a21 b1, a21 b2}, {a22 b1, a22 b2}}
  },
  TestID -> "tensorop-matrix-vector"
],

VerificationTest[
  ContractOp[{a1, a2, a3}, {b1, b2, b3}, {{1, 2}}],
  a1 b1 + a2 b2 + a3 b3,
  TestID -> "contractop-vector-dot"
],

VerificationTest[
  Normal[OpArray[{{dOp[x], 0}, {0, dOp[y]}}][{u[x, y], v[x, y]}]],
  {D[u[x, y], x], D[v[x, y], y]},
  TestID -> "oparray-apply-via-normal"
],

VerificationTest[
  Dot[{w1, w2}, OpArray[{{dOp[x], 2}, {0, dOp[y]}}]],
  {w1 dOp[x], 2 w1 + w2 dOp[y]},
  SameTest -> sameOperatorQ,
  TestID -> "dot-left-vector-oparray"
],

VerificationTest[
  Dot[OpArray[{{dOp[x], 2}, {0, dOp[y]}}], {u[x, y], v[x, y]}],
  {D[u[x, y], x] + 2 v[x, y], D[v[x, y], y]},
  TestID -> "dot-oparray-right-vector"
],

VerificationTest[
  Part[OpArray[{{1, 2}, {3, 4}}], 1, 2] // Normal,
  2,
  TestID -> "oparray-part"
],

VerificationTest[
  ComposeOp[dOp[x, x], a[x] dOp[y] + b[x]],
  a[x] dOp[x, x, y] + 2 D[a[x], x] dOp[x, y] + D[a[x], {x, 2}] dOp[y] + b[x] dOp[x, x] + 2 D[b[x], x] dOp[x] + D[b[x], {x, 2}],
  SameTest -> sameOperatorQ,
  TestID -> "compose-second-order-on-sum"
],

VerificationTest[
  ApplyOp[
    ComposeOp[dOp[x, x], a[x] dOp[y] + b[x]],
    u[x, y]
  ],
  a[x] D[u[x, y], x, x, y] + 2 D[a[x], x] D[u[x, y], x, y] + D[a[x], {x, 2}] D[u[x, y], y] + b[x] D[u[x, y], {x, 2}] + 2 D[b[x], x] D[u[x, y], x] + D[b[x], {x, 2}] u[x, y],
  TestID -> "applyop-second-order-on-sum"
],

VerificationTest[
  WeakIntegrand[w[x], dOp[x], u[x]],
  w[x] D[u[x], x],
  TestID -> "weakintegrand-scalar"
],

VerificationTest[
  WeakIntegrand[{w1[x], w2[x]}, {{dOp[x], 1}, {0, dOp[x]}}, {u1[x], u2[x]}],
  w1[x] (D[u1[x], x] + u2[x]) + w2[x] D[u2[x], x],
  TestID -> "weakintegrand-vector"
],

VerificationTest[
  WeakForm[w[x], dOp[x], u[x], {{x, 0, 1}}],
  Integrate[w[x] D[u[x], x], {x, 0, 1}],
  TestID -> "weakform-basic"
],

VerificationTest[
  SymGrad2D[{u1[x, y], u2[x, y]}, {x, y}],
  {
    {D[u1[x, y], x], (D[u1[x, y], y] + D[u2[x, y], x])/2},
    {(D[u1[x, y], y] + D[u2[x, y], x])/2, D[u2[x, y], y]}
  },
  TestID -> "symgrad2d-basic"
],

VerificationTest[
  Quiet[SymGrad2D[{u1[x], u2[x], u3[x]}, {x, y}]],
  $Failed,
  TestID -> "symgrad2d-dim-fail"
],

VerificationTest[
  Tensor4Contract[
    Array[C, {2, 2, 2, 2}],
    {{e11, e12}, {e21, e22}}
  ],
  Table[Sum[C[i, j, k, l] {{e11, e12}, {e21, e22}}[[k, l]], {k, 1, 2}, {l, 1, 2}], {i, 1, 2}, {j, 1, 2}],
  TestID -> "tensor4-contract-basic"
],

VerificationTest[
  DoubleContract[{{a11, a12}, {a21, a22}}, {{b11, b12}, {b21, b22}}],
  a11 b11 + a12 b12 + a21 b21 + a22 b22,
  TestID -> "double-contract"
],

VerificationTest[
  Quiet[DoubleContract[{{1, 2}}, {{1, 2}, {3, 4}}]],
  $Failed,
  TestID -> "double-contract-dim-fail"
],

VerificationTest[
  ElasticBilinear2D[
    {w1[x, y], w2[x, y]},
    {u1[x, y], u2[x, y]},
    Array[C, {2, 2, 2, 2}],
    {x, y}
  ],
  DoubleContract[
    SymGrad2D[{w1[x, y], w2[x, y]}, {x, y}],
    Tensor4Contract[Array[C, {2, 2, 2, 2}], SymGrad2D[{u1[x, y], u2[x, y]}, {x, y}]]
  ],
  TestID -> "elastic-bilinear-2d"
],

VerificationTest[
  Head[PDEForm[dOp[x][u[x]]]],
  TraditionalForm,
  TestID -> "pdeform-head"
],

VerificationTest[
  StringContainsQ[ToTeXString[dOp[x][u[x]]], "u"],
  True,
  TestID -> "totexstring-contains-partial"
],

VerificationTest[
  Module[{f = FileNameJoin[{repoRoot, "tests", "tmp", "expr.tex"}], s},
    ExportExpressionTeX[f, dOp[x][u[x]]];
    s = Import[f, "String"];
    StringContainsQ[s, "\\["] && StringContainsQ[s, "u"]
  ],
  True,
  TestID -> "export-expression-tex-file"
],

VerificationTest[
  Module[{f = FileNameJoin[{repoRoot, "tests", "tmp", "operation_report.tex"}], s},
    ExportOperationTeX[f, a[x] dOp[x] + b[x], u[x]];
    s = Import[f, "String"];
    StringContainsQ[s, "Original Operator"] && StringContainsQ[s, "Result"] && StringContainsQ[s, "partial"]
  ],
  True,
  TestID -> "export-operation-tex-file"
],

VerificationTest[
  Dot[{w1, w2}, OpArray[{{dOp[x], 0}, {0, dOp[y]}}]],
  {w1 dOp[x], w2 dOp[y]},
  SameTest -> sameOperatorQ,
  TestID -> "dot-left-vector-oparray-diagonal"
],

VerificationTest[
  WeakForm[{w1[x], w2[x]}, {{dOp[x], 1}, {0, dOp[x]}}, {u1[x], u2[x]}, {{x, 0, 1}}],
  Integrate[w1[x] (D[u1[x], x] + u2[x]) + w2[x] D[u2[x], x], {x, 0, 1}],
  TestID -> "weakform-vector"
],

VerificationTest[
  StringContainsQ[ToString[MakeBoxes[dOp[x, y], TraditionalForm], InputForm], "Private`sub$"],
  False,
  TestID -> "dOp-makeboxes-no-private-sub"
],

VerificationTest[
  Head[PrettyOperator[dOp[x] + a[x] dOp[y]]],
  DerivativeOperator`PrettyOperator,
  TestID -> "pretty-operator-head"
],

VerificationTest[
  Head[PrettyOperatorArray[{{dOp[x], 1}, {0, dOp[y]}}]],
  DerivativeOperator`PrettyOperatorArray,
  TestID -> "pretty-operator-array-head"
],

VerificationTest[
  StringContainsQ[ToString[InputForm[PrettyOperator[dOp[x] + a[x] dOp[y]]]], "Unevaluated["],
  False,
  TestID -> "pretty-operator-no-unevaluated-head"
],

VerificationTest[
  StringContainsQ[ToString[InputForm[PrettyOperatorArray[{{dOp[x], 0}, {0, dOp[y]}}]]], "asMatrix$"],
  False,
  TestID -> "pretty-operator-array-no-private-leak"
],

VerificationTest[
  Module[{rep},
    rep = PDEToOperatorMatrix[
      {
        -nu (D[ux[x, y], {x, 2}] + D[ux[x, y], {y, 2}]) + D[p[x, y], x] == fx[x, y],
        -nu (D[uy[x, y], {x, 2}] + D[uy[x, y], {y, 2}]) + D[p[x, y], y] == fy[x, y],
        D[ux[x, y], x] + D[uy[x, y], y] == 0
      },
      {ux[x, y], uy[x, y], p[x, y]}
    ];
    MatchQ[rep, _Association] && Dimensions[rep["Matrix"]] === {3, 3}
  ],
  True,
  TestID -> "pde-to-operator-matrix-stokes-shape"
],

VerificationTest[
  Module[{rep},
    rep = PDEToOperatorMatrix[
      {
        -nu (D[ux[x, y], {x, 2}] + D[ux[x, y], {y, 2}]) + D[p[x, y], x] == fx[x, y],
        -nu (D[uy[x, y], {x, 2}] + D[uy[x, y], {y, 2}]) + D[p[x, y], y] == fy[x, y],
        D[ux[x, y], x] + D[uy[x, y], y] == 0
      },
      {ux[x, y], uy[x, y], p[x, y]}
    ];
    sameOperatorQ[
      rep["Matrix"],
      {
        {-nu (dOp[x, x] + dOp[y, y]), 0, dOp[x]},
        {0, -nu (dOp[x, x] + dOp[y, y]), dOp[y]},
        {dOp[x], dOp[y], 0}
      }
    ] && rep["RHS"] === {fx[x, y], fy[x, y], 0}
  ],
  True,
  TestID -> "pde-to-operator-matrix-stokes-content"
],

VerificationTest[
  Quiet[
    PDEToOperatorMatrix[
      {D[u[x], x] + u[x]^2 == f[x]},
      {u[x]}
    ]
  ],
  $Failed,
  TestID -> "pde-to-operator-matrix-nonlinear-fail"
]

}];

Print[report["TestResults"] // Length, " tests executed."];
Print["Tests failed: ", report["TestsFailedCount"]];
If[report["TestsFailedCount"] > 0,
  Print[
    "Failed Test IDs: ",
    Cases[
      report["TestResults"],
      tr_ /; tr["Outcome"] =!= "Success" :> tr["TestID"]
    ]
  ]
];

If[report["TestsFailedCount"] > 0, Exit[1], Exit[0]];
