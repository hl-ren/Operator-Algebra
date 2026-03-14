# DerivativeOperator v2 习题参考答案（含代码）

> 与 `DerivativeOperator_Exercises.md` 一一对应。  
> 本答案强调“可验证性”：每个关键结论尽量给出代码检查。

---

## 0. 初始化

```wl
Get["./src/DerivativeOperators.wl"]
sameOperatorQ[a_, b_] := Expand[a - b] === 0;
```

---

## A. 理论题要点

### A1.
多指标 Leibniz 展开直接来自重复一维 Leibniz 与多重导数交换性。库中 `ComposeOp` 即该展开的实现。

### A2.
在 $C^\infty$ 上算子复合本质是函数复合，满足结合律。压力测试中的随机结合律已程序验证。

### A3.
`dOp[]` 定义为恒等作用：`dOp[][f_] := f`；`0` 作用后为 `0`。

### A4.
矩阵算子定义按分量求和，和普通矩阵乘法同型，但“乘法”替换为算子复合。

### A5.
`BilinearOp[w,L,u]` 在系数与未知分离时对 `w,u` 线性；若系数依赖未知，需先线性化。

---

## B. 基础计算

### B1.
$$\partial_x\circ a = a_x + a\partial_x.$$

```wl
ComposeOp[dOp[x], a[x]]
(* D[a[x],x] + a[x] dOp[x] *)
```

### B2.
$$\partial_{xx}\circ a = a_{xx}+2a_x\partial_x+a\partial_{xx}.$$

```wl
ComposeOp[dOp[x,x], a[x]]
```

### B3.
$$L[u]=a(x)u_x+b(x)u.$$

```wl
ApplyOp[a[x] dOp[x] + b[x], u[x]]
```

### B4.
$$\partial_x\circ(a\partial_y)=a_x\partial_y+a\partial_{xy}.$$

```wl
ComposeOp[dOp[x], a[x] dOp[y]]
```

### B5.
```wl
NormalizeOp[a[x] dOp[x] + b[x] dOp[x]]
(* (a[x]+b[x]) dOp[x] *)
```

---

## C. 矩阵算子代数

### C1.
```wl
L = {{dOp[x], 2}, {0, dOp[y]}};
DotOp[L, {u1[x,y], u2[x,y]}]
(* {u1_x + 2 u2, u2_y} *)
```

### C2.
```wl
A = {{dOp[x], 0}, {0, dOp[y]}};
B = {{a[x], 0}, {0, b[y]}};
DotOp[A, B]
(* {{a_x + a dOp[x],0},{0,b_y + b dOp[y]}} *)
```

### C3.
```wl
w = {w1, w2};
DotOp[w, L]
```

### C4.
```wl
K1 = {{dOp[x],1,0},{0,dOp[y],1},{1,0,dOp[x]+dOp[y]}};
K2 = {{a[x],0,dOp[x]},{dOp[y],b[y],0},{0,dOp[x],c[x,y]}};
K3 = {{1,dOp[x],0},{0,1,dOp[y]},{dOp[x],0,1}};
u = {x^3+2xy+y^2, x^2 y+y^3+1, x y^2+x^2+y};
left = DotOp[K1, DotOp[K2, DotOp[K3, u]]];
right = DotOp[DotOp[DotOp[K1,K2],K3], u];
And @@ Thread[Expand[left-right] == 0]
```

### C5.
```wl
w = {w1[x,y], w2[x,y]};
u = {u1[x,y], u2[x,y]};
B = BilinearOp[w, L, u];
```

---

## D. PDE 提取

### D1. Stokes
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

### D2. 反应扩散
```wl
repRD = PDEToOperatorMatrix[
 {
  D[u[x,y,t],t] - Du (D[u[x,y,t],{x,2}] + D[u[x,y,t],{y,2}]) + a11 u[x,y,t] + a12 v[x,y,t] == fu[x,y,t],
  D[v[x,y,t],t] - Dv (D[v[x,y,t],{x,2}] + D[v[x,y,t],{y,2}]) + a21 u[x,y,t] + a22 v[x,y,t] == fv[x,y,t]
 },
 {u[x,y,t], v[x,y,t]}
];
```

### D3. 非线性失败
```wl
Quiet[PDEToOperatorMatrix[{D[u[x],x] + u[x]^2 == f[x]}, {u[x]}]]
(* $Failed *)
```

### D4. Oseen
给定 $\bar u$，把 $\rho(\bar u\cdot\nabla)$ 加到速度对角块。

---

## E. 弱式与张量

### E1.
```wl
w = {w1[x,y], w2[x,y]};
weakI = WeakIntegrand[w, rep["Matrix"][[1;;2,1;;3]], {ux[x,y], uy[x,y], p[x,y]}];
```

### E2.
```wl
SymGrad2D[{u1[x,y], u2[x,y]}, {x,y}]
```

### E3.
```wl
E = {{e11,e12},{e21,e22}};
C = Array[C, {2,2,2,2}];
Tensor4Contract[C,E]
```

### E4.
```wl
DoubleContract[{{a11,a12},{a21,a22}}, {{b11,b12},{b21,b22}}]
```

### E5.
```wl
Ciso = Table[
 lambda KroneckerDelta[i,j] KroneckerDelta[k,l] +
 mu (KroneckerDelta[i,k] KroneckerDelta[j,l] + KroneckerDelta[i,l] KroneckerDelta[j,k]),
 {i,1,2},{j,1,2},{k,1,2},{l,1,2}
];
w = {w1[x,y],w2[x,y]};
u = {u1[x,y],u2[x,y]};
a1 = ElasticBilinear2D[w,u,Ciso,{x,y}];
a2 = DoubleContract[SymGrad2D[w,{x,y}], Tensor4Contract[Ciso, SymGrad2D[u,{x,y}]]];
Expand[a1-a2]===0
```

---

## F. 电磁

### F1/F2/F3.
```wl
eps0 = Symbol["eps0"]; mu0 = Symbol["mu0"]; omega = Symbol["omega"];
E = {Ex[x,y,t], Ey[x,y,t], Ez[x,y,t]};
J = {Jx[x,y,t], Jy[x,y,t], Jz[x,y,t]};
helmholtz = {
 -(dOp[x,x]+dOp[y,y])[E[[1]]] - omega^2 mu0 eps0 E[[1]] - J[[1]],
 -(dOp[x,x]+dOp[y,y])[E[[2]]] - omega^2 mu0 eps0 E[[2]] - J[[2]],
 -(dOp[x,x]+dOp[y,y])[E[[3]]] - omega^2 mu0 eps0 E[[3]] - J[[3]]
};
weakI = {v1[x,y],v2[x,y],v3[x,y]}.helmholtz;
```

### F4. 导出
```wl
ExportExpressionTeX["./tests/tmp/em_weak.tex", weakI]
```

---

## G. 显示与文档

### G1/G2.
```wl
PrettyOperator[-nu (dOp[x,x]+dOp[y,y]) + dOp[x]]
PrettyOperatorArray[{{dOp[x],0,dOp[y]},{0,dOp[y],1},{dOp[x],0,0}}]
```

### G3.
```wl
ExportOperationTeX[
 "./tests/tmp/op_report.tex",
 a[x] dOp[x] + b[x],
 u[x]
]
```

### G4.
把每个案例的 strong/weak 表达都 `ExportExpressionTeX` 到 `tests/tmp/`。

---

## H. 综合题讨论提纲

### H1. Schur 补
对于
$$\begin{bmatrix}A&B^T\\B&0\end{bmatrix}$$
可讨论近似 Schur 补 $S\approx -BA^{-1}B^T$ 与压力预条件。

### H2. 多物理耦合
建议先写块结构，再逐块给出物理含义与量纲。

### H3. 伴随
先构造双线性型，再通过积分分部手推伴随并导出文档。

### H4. 主符号
从 `NormalizeOp` 后的主阶项提取符号矩阵，分析椭圆性/双曲性。

---

## 附：建议评分标准（可选）

- 理论严谨性：30%
- 代码正确性：30%
- 文档与可复现性：20%
- 复杂案例完成度：20%

