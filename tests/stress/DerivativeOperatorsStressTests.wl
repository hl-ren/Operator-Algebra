moduleDir = DirectoryName[$InputFileName];
repoRoot = ParentDirectory[ParentDirectory[moduleDir]];
Get[FileNameJoin[{repoRoot, "src", "DerivativeOperators.wl"}]];

dOp = DerivativeOperator`dOp;
ComposeOp = DerivativeOperator`ComposeOp;
ApplyOp = DerivativeOperator`ApplyOp;
DotOp = DerivativeOperator`DotOp;
ToTeXString = DerivativeOperator`ToTeXString;
ExportOperationTeX = DerivativeOperator`ExportOperationTeX;
WeakIntegrand = DerivativeOperator`WeakIntegrand;
SymGrad2D = DerivativeOperator`SymGrad2D;
Tensor4Contract = DerivativeOperator`Tensor4Contract;
DoubleContract = DerivativeOperator`DoubleContract;
ElasticBilinear2D = DerivativeOperator`ElasticBilinear2D;

sameOperatorQ[a_List, b_List] := (Dimensions[a] === Dimensions[b]) && And @@ Flatten @ MapThread[sameOperatorQ, {a, b}, 1];
sameOperatorQ[a_, b_] := Expand[a - b] === 0;
sameVectorExprQ[a_List, b_List] := (Length[a] === Length[b]) && And @@ MapThread[(Expand[#1 - #2] === 0) &, {a, b}];
sameMatrixExprQ[a_List, b_List] := (Dimensions[a] === Dimensions[b]) && And @@ Flatten@Table[Expand[a[[i, j]] - b[[i, j]]] === 0, {i, 1, Length[a]}, {j, 1, Length[a[[1]]]}];

assert[name_, cond_] := If[TrueQ[cond], Print["PASS: ", name], Print["FAIL: ", name]; Exit[1]];

SeedRandom[12345];

Print["[Stress 1] Random associativity checks..."];
pool = {dOp[x], dOp[y], a[x], b[y], a[x] dOp[x], b[y] dOp[y], a[x] + b[y], 1, 2};
Do[
  A = RandomChoice[pool];
  B = RandomChoice[pool];
  Cexpr = RandomChoice[pool];
  lhs = ComposeOp[ComposeOp[A, B], Cexpr];
  rhs = ComposeOp[A, ComposeOp[B, Cexpr]];
  assert["assoc-" <> ToString[i], sameOperatorQ[lhs, rhs]],
  {i, 1, 30}
];

Print["[Stress 2] Large matrix-vector operator apply..."];
n = 12;
L = Table[If[i == j, dOp[x] + i, If[j == i + 1, 1, 0]], {i, 1, n}, {j, 1, n}];
u = Table[Symbol["u" <> ToString[i]][x], {i, 1, n}];
{tMV, mvRes} = AbsoluteTiming[DotOp[L, u]];
manualMV = Table[Sum[ApplyOp[L[[i, j]], u[[j]]], {j, 1, n}], {i, 1, n}];
assert["matrix-vector-equality", sameVectorExprQ[mvRes, manualMV]];
Print["matrix-vector time(s): ", NumberForm[tMV, {5, 3}]];

Print["[Stress 3] Large matrix-matrix operator composition..."];
m = 8;
A = Table[If[i == j, dOp[x], If[Mod[i + j, 3] == 0, a[x], 0]], {i, 1, m}, {j, 1, m}];
B = Table[If[i == j, b[x], If[j == i + 1, dOp[x], 0]], {i, 1, m}, {j, 1, m}];
{tMM, mmRes} = AbsoluteTiming[DotOp[A, B]];
manualMM = Table[Sum[ComposeOp[A[[i, k]], B[[k, j]]], {k, 1, m}], {i, 1, m}, {j, 1, m}];
assert["matrix-matrix-equality", sameMatrixExprQ[mmRes, manualMM]];
Print["matrix-matrix time(s): ", NumberForm[tMM, {5, 3}]];

Print["[Stress 4] High-order derivative apply..."];
op = ComposeOp[dOp[x, x, x], a[x] dOp[x] + b[x]];
expr = Sum[c[k] x^k, {k, 0, 20}];
{tHO, resHO} = AbsoluteTiming[ApplyOp[op, expr]];
assert["high-order-nonempty", resHO =!= 0];
Print["high-order apply time(s): ", NumberForm[tHO, {5, 3}]];

Print["[Stress 5] TeX generation and export..."];
tex = ToTeXString[ApplyOp[a[x] dOp[x] + b[x], u[x]]];
assert["tex-nonempty", StringLength[tex] > 10];
texFile = FileNameJoin[{repoRoot, "tests", "tmp", "stress_operation_report.tex"}];
ExportOperationTeX[texFile, a[x] dOp[x] + b[x], u[x]];
texImported = Import[texFile, "String"];
assert["tex-file-has-sections", StringContainsQ[texImported, "Operator Report"] && StringContainsQ[texImported, "Result"]];

Print["[Stress 6] Repeated vector/matrix operator composition..."];
K1 = {
  {dOp[x], 1, 0},
  {0, dOp[y], 1},
  {1, 0, dOp[x] + dOp[y]}
};
K2 = {
  {a[x], 0, dOp[x]},
  {dOp[y], b[y], 0},
  {0, dOp[x], c[x, y]}
};
K3 = {
  {1, dOp[x], 0},
  {0, 1, dOp[y]},
  {dOp[x], 0, 1}
};
K4 = {
  {dOp[x, x], 0, 0},
  {0, dOp[y, y], 0},
  {0, 0, dOp[x, y]}
};
vpoly = {x^3 + 2 x y + y^2, x^2 y + y^3 + 1, x y^2 + x^2 + y};
chainRes = DotOp[K1, DotOp[K2, DotOp[K3, DotOp[K4, vpoly]]]];
chainMat = DotOp[DotOp[DotOp[K1, K2], K3], K4];
chainRes2 = DotOp[chainMat, vpoly];
assert["repeated-matrix-compose-apply", sameVectorExprQ[chainRes, chainRes2]];

Print["[Stress 7] Tensor/vector composite operator check..."];
lam = Symbol["lambda"];
mu = Symbol["mu"];
Ciso = Table[
  lam KroneckerDelta[i, j] KroneckerDelta[k, l] +
    mu (KroneckerDelta[i, k] KroneckerDelta[j, l] + KroneckerDelta[i, l] KroneckerDelta[j, k]),
  {i, 1, 2}, {j, 1, 2}, {k, 1, 2}, {l, 1, 2}
];
wvec = {w1[x, y], w2[x, y]};
uvec = {u1[x, y], u2[x, y]};
epsU = SymGrad2D[uvec, {x, y}];
sigma = Tensor4Contract[Ciso, epsU];
epsW = SymGrad2D[wvec, {x, y}];
energy1 = DoubleContract[epsW, sigma];
energy2 = ElasticBilinear2D[wvec, uvec, Ciso, {x, y}];
assert["tensor-elastic-energy-consistency", Expand[energy1 - energy2] === 0];

Print["[Stress 8] Fluid/EM strong-weak forms and LaTeX export..."];
rho = Symbol["rho"];
nu = Symbol["nu"];
eps0 = Symbol["eps0"];
mu0 = Symbol["mu0"];
omega = Symbol["omega"];

uF = {u1[x, y], u2[x, y]};
wF = {w1[x, y], w2[x, y]};
pF = p[x, y];
qF = q[x, y];
fF = {f1[x, y], f2[x, y]};

stokesOp = {
  {-nu (dOp[x, x] + dOp[y, y]), 0, dOp[x]},
  {0, -nu (dOp[x, x] + dOp[y, y]), dOp[y]},
  {dOp[x], dOp[y], 0}
};
stokesUnknown = {uF[[1]], uF[[2]], pF};
stokesStrongLinear = DotOp[stokesOp, stokesUnknown] - {fF[[1]], fF[[2]], 0};
convTerm = {
  rho (uF[[1]] D[uF[[1]], x] + uF[[2]] D[uF[[1]], y]),
  rho (uF[[1]] D[uF[[2]], x] + uF[[2]] D[uF[[2]], y]),
  0
};
fluidStrong = stokesStrongLinear + convTerm;
fluidWeakIntegrand = WeakIntegrand[wF, stokesOp[[1 ;; 2, 1 ;; 3]], stokesUnknown] + qF (D[uF[[1]], x] + D[uF[[2]], y]) - wF.fF;
fluidWeak = Inactive[Integrate][fluidWeakIntegrand, {x, 0, 1}, {y, 0, 1}];

Efield = {Ex[x, y, t], Ey[x, y, t], Ez[x, y, t]};
J = {Jx[x, y, t], Jy[x, y, t], Jz[x, y, t]};
emStrong = {
  dOp[y][Ez[x, y, t]] - dOp[t][Bx[x, y, t]],
  -dOp[x][Ez[x, y, t]] - dOp[t][By[x, y, t]],
  dOp[x][Ey[x, y, t]] - dOp[y][Ex[x, y, t]] + dOp[t][Bz[x, y, t]]
};
emGauss = dOp[x][Ex[x, y, t]] + dOp[y][Ey[x, y, t]] - rhoe[x, y, t]/eps0;
helmholtzStrong = {
  -(dOp[x, x] + dOp[y, y])[Ex[x, y, t]] - omega^2 mu0 eps0 Ex[x, y, t] - J[[1]],
  -(dOp[x, x] + dOp[y, y])[Ey[x, y, t]] - omega^2 mu0 eps0 Ey[x, y, t] - J[[2]],
  -(dOp[x, x] + dOp[y, y])[Ez[x, y, t]] - omega^2 mu0 eps0 Ez[x, y, t] - J[[3]]
};
vE = {v1[x, y], v2[x, y], v3[x, y]};
emWeakIntegrand = vE.helmholtzStrong;
emWeak = Inactive[Integrate][emWeakIntegrand, {x, 0, 1}, {y, 0, 1}];

fluidTexFile = FileNameJoin[{repoRoot, "tests", "tmp", "fluid_forms.tex"}];
fluidTexContent = StringRiffle[
  {
    "\\section*{Fluid Equations}",
    "\\subsection*{Strong Form}",
    "\\[" <> ToTeXString[fluidStrong] <> "\\]",
    "\\subsection*{Weak Form}",
    "\\[" <> ToTeXString[fluidWeak] <> "\\]"
  },
  "\n"
];
Export[fluidTexFile, fluidTexContent, "String"];

emTexFile = FileNameJoin[{repoRoot, "tests", "tmp", "em_forms.tex"}];
emTexContent = StringRiffle[
  {
    "\\section*{Electromagnetic Equations}",
    "\\subsection*{Strong Form (Faraday + Gauss + Vector Helmholtz)}",
    "\\[" <> ToTeXString[{emStrong, emGauss, helmholtzStrong}] <> "\\]",
    "\\subsection*{Weak Form}",
    "\\[" <> ToTeXString[emWeak] <> "\\]"
  },
  "\n"
];
Export[emTexFile, emTexContent, "String"];

fluidImported = Import[fluidTexFile, "String"];
emImported = Import[emTexFile, "String"];
assert["fluid-tex-export", StringContainsQ[fluidImported, "Fluid Equations"] && StringContainsQ[fluidImported, "Weak Form"]];
assert["em-tex-export", StringContainsQ[emImported, "Electromagnetic Equations"] && StringContainsQ[emImported, "Weak Form"]];

Print["All stress tests passed."];
Exit[0];
