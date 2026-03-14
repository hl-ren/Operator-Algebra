# DerivativeOperator v2 高阶教程：从入门到矩阵算子代数与物理数学应用

> 面向对象：希望把 PDE/算子理论落实到可计算符号系统中的研究者（博士生、科研工程师、专家用户）。
>
> 目标：把 `src/DerivativeOperators.wl` 作为“算子中间层”来组织强式、弱式、矩阵算子、张量算子、以及 LaTeX 文档导出。

---

## 目录

1. [定位与能力边界](#1-定位与能力边界)
2. [数学基础：标量微分算子代数](#2-数学基础标量微分算子代数)
3. [矩阵算子代数：从标量核到块系统](#3-矩阵算子代数从标量核到块系统)
4. [库的核心设计与求值策略](#4-库的核心设计与求值策略)
5. [快速开始（基础 API）](#5-快速开始基础-api)
6. [中阶案例：耦合反应-扩散系统](#6-中阶案例耦合反应-扩散系统)
7. [高阶案例 A：不可压流体（Stokes/Oseen）](#7-高阶案例-a不可压流体stokesoseen)
8. [高阶案例 B：电磁场（Faraday/Gauss/Helmholtz）](#8-高阶案例-b电磁场faradaygausshelmholtz)
9. [高阶案例 C：线弹性与四阶张量算子](#9-高阶案例-c线弹性与四阶张量算子)
10. [PDE 自动提取为算子矩阵](#10-pde-自动提取为算子矩阵)
11. [强式/弱式/显示层与 LaTeX 导出](#11-强式弱式显示层与-latex-导出)
12. [高级主题：伴随、Schur 补、预条件视角](#12-高级主题伴随schur-补预条件视角)
13. [常见陷阱与工程实践](#13-常见陷阱与工程实践)
14. [完整工作流清单](#14-完整工作流清单)

---

## 1. 定位与能力边界

### 1.1 这个库“擅长什么”

`DerivativeOperator v2` 的定位是 **符号算子中间层（operator IR）**：

- 把 PDE 写成算子表达（标量/向量/矩阵/张量）
- 做算子复合与作用（含 Leibniz）
- 抽取线性 PDE 的算子矩阵
- 构造弱式 integrand
- 生成可追溯的 LaTeX 报告

它非常适合做：

- 方程推导与校核
- 多场耦合模型原型
- 自动化文档/论文附录产出
- 下游数值离散器（FEM/FVM/FDM）的“上游符号装配”

### 1.2 它“不直接做什么”

- 不直接替代高性能数值求解器
- 不直接做大规模稀疏线性代数并行内核
- `PDEToOperatorMatrix` 当前面向线性未知量抽取（非线性需先线性化）

---

## 2. 数学基础：标量微分算子代数

设变量为 $x=(x_1,\dots,x_d)$，多指标为 $\alpha=(\alpha_1,\dots,\alpha_d)$。

$$
\partial^\alpha = \partial_{x_1}^{\alpha_1}\cdots\partial_{x_d}^{\alpha_d},\qquad
|\alpha| = \sum_{i=1}^d \alpha_i.
$$

线性微分算子写作：

$$
L = \sum_{|\alpha|\le m} a_\alpha(x)\,\partial^\alpha.
$$

库中 `dOp[x,y,x]` 可看作 $\partial_x\partial_y\partial_x$（变量顺序在交换偏导情形下会规范化）。

### 2.1 复合不是普通乘法

若

$$
A=a(x)\partial^\alpha,\qquad B=b(x)\partial^\beta,
$$

则

$$
A\circ B
=\sum_{\gamma\le \alpha}
\binom{\alpha}{\gamma}
\,a(x)\,\partial^\gamma b(x)\,\partial^{\alpha-\gamma+\beta}.
$$

这就是 `ComposeOp` 的核心语义。

### 2.2 normal form

库内部把标量算子收敛到

$$
\sum_i c_i(x)\,dOp[\text{vars}_i],
$$

对应 API：`NormalizeOp`。

---

## 3. 矩阵算子代数：从标量核到块系统

对于向量未知量 $u=(u_1,\dots,u_n)^T$，矩阵算子

$$
\mathcal{L}=(L_{ij})_{n\times n},
$$

定义

$$
(\mathcal{L}u)_i = \sum_{j=1}^n L_{ij}[u_j].
$$

库对应：`DotOp[L, u]`。

两个算子矩阵复合：

$$
(\mathcal{A}\circ\mathcal{B})_{ij}
=\sum_k A_{ik}\circ B_{kj},
$$

库对应：`DotOp[A, B]`（当 `A,B` 为矩阵时）。

内积与双线性型：

$$
\langle w, v\rangle = \sum_i w_i v_i,
\qquad
B(w,u)=\langle w,\mathcal{L}u\rangle.
$$

库对应：`InnerOp` 与 `BilinearOp`。

---

## 4. 库的核心设计与求值策略

### 4.1 三层结构

1. 标量核：`NormalizeOp / ComposeOp / ApplyOp`
2. 容器层：`DotOp / InnerOp / TensorOp / ContractOp / BilinearOp / OpArray`
3. 表达与导出层：`PrettyOperator / PrettyOperatorArray / ToTeXString / Export...`

### 4.2 显示与计算分离

- 计算对象：`Op`, `OpArray`, `ComposeOp`, `ApplyOp` 等
- 显示对象：`PrettyOperator`, `PrettyOperatorArray`（`HoldAllComplete`）

这保证你可以“先展示结构，再决定是否计算”。

---

## 5. 快速开始（基础 API）

```wl
Get["./src/DerivativeOperators.wl"]
```

### 5.1 标量算子

```wl
op = a[x] dOp[x] + b[x];
NormalizeOp[op]
ApplyOp[op, u[x]]
ComposeOp[dOp[x], a[x] dOp[y]]
```

### 5.2 包装器

```wl
Op[op][u[x]]
Op[dOp[x]]^2
```

### 5.3 只显示不计算

```wl
PrettyOperator[-nu (dOp[x,x] + dOp[y,y]) + dOp[x]]
PrettyOperatorArray[{{dOp[x], 0, dOp[y]}, {0, dOp[y], 1}}]
```

---

## 6. 中阶案例：耦合反应-扩散系统

考虑二维双组分系统：

$$
\begin{cases}
\partial_t u - D_u\Delta u + a_{11}u + a_{12}v = f_u,\\
\partial_t v - D_v\Delta v + a_{21}u + a_{22}v = f_v.
\end{cases}
$$

写成矩阵算子：

$$
\mathcal{L}=
\begin{bmatrix}
\partial_t - D_u\Delta + a_{11} & a_{12}\\
a_{21} & \partial_t - D_v\Delta + a_{22}
\end{bmatrix}.
$$

```wl
Du = Symbol["Du"]; Dv = Symbol["Dv"];
A11 = Symbol["a11"]; A12 = Symbol["a12"]; A21 = Symbol["a21"]; A22 = Symbol["a22"];

Lrd = {
  {dOp[t] - Du (dOp[x,x] + dOp[y,y]) + A11, A12},
  {A21, dOp[t] - Dv (dOp[x,x] + dOp[y,y]) + A22}
};

uv = {u[x,y,t], v[x,y,t]};
frd = {fu[x,y,t], fv[x,y,t]};
res = DotOp[Lrd, uv] - frd;
```

弱式 integrand：

```wl
wrd = {wu[x,y,t], wv[x,y,t]};
rdWeakIntegrand = BilinearOp[wrd, Lrd, uv] - wrd.frd;
```

---

## 7. 高阶案例 A：不可压流体（Stokes/Oseen）

### 7.1 Stokes 强式

$$
-\nu\Delta u + \nabla p = f,
\qquad
\nabla\cdot u = 0.
$$

算子矩阵：

$$
\mathcal{L}_{\text{Stokes}}=
\begin{bmatrix}
-\nu\Delta & 0 & \partial_x\\
0 & -\nu\Delta & \partial_y\\
\partial_x & \partial_y & 0
\end{bmatrix}.
$$

```wl
nu = Symbol["nu"];
stokesOp = {
  {-nu (dOp[x,x] + dOp[y,y]), 0, dOp[x]},
  {0, -nu (dOp[x,x] + dOp[y,y]), dOp[y]},
  {dOp[x], dOp[y], 0}
};

unk = {ux[x,y], uy[x,y], p[x,y]};
rhs = {fx[x,y], fy[x,y], 0};
stokesStrong = DotOp[stokesOp, unk] - rhs;
```

### 7.2 Oseen 线性化

给定对流速度 $\bar u$：

$$
\rho(\bar u\cdot\nabla)u - \nu\Delta u + \nabla p = f.
$$

可以把对流项作为附加算子块加入对角项。

```wl
rho = Symbol["rho"];
ubar = {ubx[x,y], uby[x,y]};
conv = rho (ubar[[1]] dOp[x] + ubar[[2]] dOp[y]);

oseenOp = {
  {conv - nu (dOp[x,x] + dOp[y,y]), 0, dOp[x]},
  {0, conv - nu (dOp[x,x] + dOp[y,y]), dOp[y]},
  {dOp[x], dOp[y], 0}
};
```

---

## 8. 高阶案例 B：电磁场（Faraday/Gauss/Helmholtz）

### 8.1 一组典型强式

Faraday（示意分量形式）：

$$
\nabla\times E + \partial_t B = 0.
$$

Gauss：

$$
\nabla\cdot E = \frac{\rho_e}{\varepsilon_0}.
$$

频域向量 Helmholtz：

$$
-\Delta E - \omega^2\mu_0\varepsilon_0 E = J.
$$

```wl
eps0 = Symbol["eps0"]; mu0 = Symbol["mu0"]; omega = Symbol["omega"];

E = {Ex[x,y,t], Ey[x,y,t], Ez[x,y,t]};
J = {Jx[x,y,t], Jy[x,y,t], Jz[x,y,t]};

helmholtzE = {
  -(dOp[x,x] + dOp[y,y])[E[[1]]] - omega^2 mu0 eps0 E[[1]] - J[[1]],
  -(dOp[x,x] + dOp[y,y])[E[[2]]] - omega^2 mu0 eps0 E[[2]] - J[[2]],
  -(dOp[x,x] + dOp[y,y])[E[[3]]] - omega^2 mu0 eps0 E[[3]] - J[[3]]
};

vE = {v1[x,y], v2[x,y], v3[x,y]};
emWeakIntegrand = vE.helmholtzE;
```

---

## 9. 高阶案例 C：线弹性与四阶张量算子

小应变：

$$
\varepsilon(u)=\frac{1}{2}(\nabla u + \nabla u^T),
\qquad
\sigma = \mathbb{C}:\varepsilon(u).
$$

双线性型：

$$
a(w,u)=\varepsilon(w):\mathbb{C}:\varepsilon(u).
$$

```wl
w = {w1[x,y], w2[x,y]};
u = {u1[x,y], u2[x,y]};

Ciso = Table[
  lambda KroneckerDelta[i,j] KroneckerDelta[k,l] +
  mu (KroneckerDelta[i,k] KroneckerDelta[j,l] + KroneckerDelta[i,l] KroneckerDelta[j,k]),
  {i,1,2},{j,1,2},{k,1,2},{l,1,2}
];

epsW = SymGrad2D[w, {x,y}];
epsU = SymGrad2D[u, {x,y}];
sigmaU = Tensor4Contract[Ciso, epsU];
aWU = DoubleContract[epsW, sigmaU];

(* 等价封装 *)
aWU2 = ElasticBilinear2D[w, u, Ciso, {x,y}];
```

---

## 10. PDE 自动提取为算子矩阵

这是把“人工推导”变成“程序化抽取”的关键接口。

```wl
rep = PDEToOperatorMatrix[
 {
  -nu (D[ux[x,y],{x,2}] + D[ux[x,y],{y,2}]) + D[p[x,y],x] == fx[x,y],
  -nu (D[uy[x,y],{x,2}] + D[uy[x,y],{y,2}]) + D[p[x,y],y] == fy[x,y],
  D[ux[x,y],x] + D[uy[x,y],y] == 0
 },
 {ux[x,y], uy[x,y], p[x,y]}
];

L = rep["Matrix"];
b = rep["RHS"];
```

输出满足：

$$
L\,u - b = 0.
$$

### 10.1 非线性提示

对于

$$
u_x + u^2 = f,
$$

`PDEToOperatorMatrix` 会返回 `$Failed`，因为对未知量非线性。

这符合“先线性化，再提取算子矩阵”的工程流程。

---

## 11. 强式/弱式/显示层与 LaTeX 导出

### 11.1 强式与弱式

```wl
strong = DotOp[stokesOp, {ux[x,y], uy[x,y], p[x,y]}] - {fx[x,y], fy[x,y], 0};
weakIntegrand = WeakIntegrand[{w1[x,y], w2[x,y]}, stokesOp[[1;;2,1;;3]], {ux[x,y], uy[x,y], p[x,y]}];
weak = Inactive[Integrate][weakIntegrand, {x,0,1}, {y,0,1}];
```

### 11.2 只展示结构

```wl
PrettyOperator[strong]
PrettyOperatorArray[stokesOp]
```

### 11.3 LaTeX 导出

```wl
ToTeXString[strong]
ExportExpressionTeX["./tests/tmp/fluid_strong.tex", strong]

ExportOperationTeX[
 "./tests/tmp/operation_report.tex",
 a[x] dOp[x] + b[x],
 u[x]
]
```

---

## 12. 高级主题：伴随、Schur 补、预条件视角

### 12.1 块算子与 Schur 补

对于 saddle-point 结构：

$$
\mathcal{K}=
\begin{bmatrix}
A & B^T\\
B & 0
\end{bmatrix},
$$

理论上的 Schur 补是

$$
S = -B A^{-1} B^T.
$$

在本库里，通常用块结构表达并进行符号级推导与近似闭包，不直接做 $A^{-1}$ 数值求解。

### 12.2 伴随算子（研究建议）

本库当前未提供全自动形式伴随构造器。

建议流程：
1. 用 `BilinearOp` 组织双线性型。
2. 手动/半自动积分分部，得到伴随形式。
3. 用 `PrettyOperator` + `ToTeXString` 导出验证文档。

### 12.3 主符号与椭圆性（理论接口层）

研究上可对每个项 $a_\alpha \partial^\alpha$ 提取主阶项，构造符号

$$
\sigma_m(L)(x,\xi)=\sum_{|\alpha|=m} a_\alpha(x)\,(i\xi)^\alpha.
$$

当前库未内建主符号分析器，但算子 normal form 已提供实现基础。

---

## 13. 常见陷阱与工程实践

### 13.1 显示与计算混淆

- 想“看结构”：用 `PrettyOperator` / `PrettyOperatorArray`
- 想“算结果”：用 `ApplyOp` / `ComposeOp` / `DotOp`

### 13.2 线性提取失败

`PDEToOperatorMatrix` 仅支持线性未知量抽取。非线性请先做线性化（Fréchet 导数 / Newton 线性化）。

### 13.3 矩阵维度一致性

`DotOp` 的三种重载必须维度匹配：

- matrix-vector
- matrix-matrix
- vector-matrix

### 13.4 建议回归顺序

1. 单测：`run_operator_tests_v2.sh`
2. 压测：`run_operator_stress.sh`
3. 复杂模型导出：检查 `tests/tmp/*.tex`

---

## 14. 完整工作流清单

1. 写 PDE 强式（符号级）  
2. `PDEToOperatorMatrix` 抽取线性块  
3. `DotOp` / `BilinearOp` 组织弱式 integrand  
4. `PrettyOperatorArray` 审查块结构  
5. `ToTeXString` / `Export...TeX` 产出报告  
6. 下游离散与求解（外部数值框架）

---

## 附：关键文件

- 核心库：`./src/DerivativeOperators.wl`
- 单元测试：`./tests/unit/DerivativeOperatorsTests.wl`
- 压力测试：`./tests/stress/DerivativeOperatorsStressTests.wl`
- Notebook 模板：`./OperatorWorkflowTemplate.nb`
- 本教程：`./docs/Tutorial.md`
