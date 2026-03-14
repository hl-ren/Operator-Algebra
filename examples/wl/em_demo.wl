moduleDir = DirectoryName[$InputFileName];
repoRoot = ParentDirectory[ParentDirectory[moduleDir]];
Get[FileNameJoin[{repoRoot, "src", "DerivativeOperators.wl"}]];

eps0 = Symbol["eps0"]; mu0 = Symbol["mu0"]; omega = Symbol["omega"];
Efield = {Ex[x, y, t], Ey[x, y, t], Ez[x, y, t]};
J = {Jx[x, y, t], Jy[x, y, t], Jz[x, y, t]};

helmholtz = {
  -(dOp[x, x] + dOp[y, y])[Efield[[1]]] - omega^2 mu0 eps0 Efield[[1]] - J[[1]],
  -(dOp[x, x] + dOp[y, y])[Efield[[2]]] - omega^2 mu0 eps0 Efield[[2]] - J[[2]],
  -(dOp[x, x] + dOp[y, y])[Efield[[3]]] - omega^2 mu0 eps0 Efield[[3]] - J[[3]]
};

vE = {v1[x, y], v2[x, y], v3[x, y]};
weakI = vE.helmholtz;
weakForm = Inactive[Integrate][weakI, {x, 0, 1}, {y, 0, 1}];

Print["Weak integrand:"];
Print[weakI];
out = FileNameJoin[{repoRoot, "tests", "tmp", "em_demo_weak.tex"}];
ExportExpressionTeX[out, weakForm];
Print["Exported: ", out];
Exit[0];
