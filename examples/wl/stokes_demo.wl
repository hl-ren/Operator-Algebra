moduleDir = DirectoryName[$InputFileName];
repoRoot = ParentDirectory[ParentDirectory[moduleDir]];
Get[FileNameJoin[{repoRoot, "src", "DerivativeOperators.wl"}]];

nu = Symbol["nu"];
rep = PDEToOperatorMatrix[
 {
  -nu (D[ux[x, y], {x, 2}] + D[ux[x, y], {y, 2}]) + D[p[x, y], x] == fx[x, y],
  -nu (D[uy[x, y], {x, 2}] + D[uy[x, y], {y, 2}]) + D[p[x, y], y] == fy[x, y],
  D[ux[x, y], x] + D[uy[x, y], y] == 0
 },
 {ux[x, y], uy[x, y], p[x, y]}
];

Print["Operator matrix:"];
Print[rep["Matrix"] // MatrixForm];
Print["RHS:"];
Print[rep["RHS"]];

out = FileNameJoin[{repoRoot, "tests", "tmp", "stokes_demo_report.tex"}];
ExportExpressionTeX[out, rep["Matrix"]];
Print["Exported: ", out];
Exit[0];
