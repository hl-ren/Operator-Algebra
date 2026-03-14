# DerivativeOperator v2 配套习题（博士课程风格）

> 适用对象：偏微分方程、计算数学、连续介质力学、电磁计算方向博士生与研究人员。  
> 建议：配合 `docs/Tutorial.md` 与 `src/DerivativeOperators.wl` 一起完成。

---

## 0. 预备

```wl
Get["./src/DerivativeOperators.wl"]
```

---

## Part A. 理论证明题（算子代数）

### A1. Leibniz 复合公式
证明对于
$$A=a(x)\partial^\alpha,\quad B=b(x)\partial^\beta$$
有
$$A\circ B=\sum_{\gamma\le\alpha}\binom{\alpha}{\gamma}a\,\partial^\gamma b\,\partial^{\alpha-\gamma+\beta}.$$

### A2. 结合律（线性算子域）
在足够光滑函数空间上证明
$$(A\circ B)\circ C=A\circ(B\circ C).$$

### A3. 单位元与零元
证明 `dOp[]` 对应恒等算子，`0` 对应零算子，且满足双侧单位/零性质。

### A4. 矩阵算子复合
证明
$$(\mathcal A\circ\mathcal B)_{ij}=\sum_k A_{ik}\circ B_{kj}$$
与函数作用定义兼容。

### A5. 双线性型一致性
证明
$$B(w,u)=\langle w,\mathcal Lu\rangle$$
对 $u$ 与 $w$ 分别线性（在系数独立假设下）。

---

## Part B. 基础计算题（单算子）

### B1. 一阶复合
计算：
$$\partial_x\circ a(x).$$
并用 `ComposeOp[dOp[x], a[x]]` 验证。

### B2. 二阶复合
计算：
$$\partial_{xx}\circ a(x).$$

### B3. 作用到函数
设
$$L=a(x)\partial_x+b(x),$$
计算 $L[u]$。

### B4. 混合项
计算
$$\partial_x\circ(a(x)\partial_y).$$

### B5. 归一化
把
$$a(x)\partial_x+b(x)\partial_x$$
化为同类项并合并。

---

## Part C. 矩阵算子代数题

### C1. 2x2 算子矩阵作用
给定
$$\mathcal L=\begin{bmatrix}\partial_x&2\\0&\partial_y\end{bmatrix},\quad u=\binom{u_1}{u_2},$$
写出 $\mathcal Lu$。

### C2. 2x2 复合
给定
$$\mathcal A=\operatorname{diag}(\partial_x,\partial_y),\quad
\mathcal B=\operatorname{diag}(a(x),b(y)),$$
求 $\mathcal A\circ\mathcal B$。

### C3. 向量左乘
验证
$$w^T\mathcal L$$
的每一分量是否等价于列复合定义。

### C4. 三重复合
构造 3x3 算子矩阵 $K_1,K_2,K_3$，比较
$K_1(K_2(K_3u))$ 与 $(K_1K_2K_3)u$。

### C5. 双线性型
对 C1 的 $\mathcal L$ 写出
$$B(w,u)=w^T\mathcal Lu.$$

---

## Part D. PDE 强式到算子矩阵

### D1. Stokes 提取
把二维 Stokes 系统写成 `PDEToOperatorMatrix` 输入并提取 `Matrix/RHS`。

### D2. 反应扩散耦合
对
$$\partial_t u-D_u\Delta u+a_{11}u+a_{12}v=f_u,$$
$$\partial_t v-D_v\Delta v+a_{21}u+a_{22}v=f_v$$
提取算子矩阵。

### D3. 非线性失败案例
对方程
$$u_x+u^2=f$$
运行提取并解释为何失败。

### D4. Oseen 线性化
将不可压 Navier–Stokes 在给定 $\bar u$ 下线性化后写成块算子矩阵。

---

## Part E. 弱式与张量题

### E1. 弱式 integrand
对 Stokes 动量方程写出测试函数 $w$ 下的 integrand。

### E2. 2D 小应变
写出
$$\varepsilon(u)=\frac12(\nabla u+\nabla u^T)$$
并与 `SymGrad2D` 结果比较。

### E3. 四阶张量缩并
验证 `Tensor4Contract[C,E]` 与手工索引求和一致。

### E4. 双缩并
验证 `DoubleContract[A,B]=\sum_{ij}A_{ij}B_{ij}`。

### E5. 弹性能量一致性
验证
$$\varepsilon(w):\mathbb C:\varepsilon(u)$$
与 `ElasticBilinear2D` 一致。

---

## Part F. 电磁场题

### F1. Faraday 分量表达
写出二维/三维下你使用的分量形式。

### F2. Helmholtz 向量形式
写出
$$-\Delta E-\omega^2\mu_0\varepsilon_0E=J$$
对应分量残量。

### F3. 弱式
用向量测试函数 $v$ 写
$$v\cdot(-\Delta E-\omega^2\mu_0\varepsilon_0E-J).$$

### F4. LaTeX 导出
导出电磁强式与弱式到 `.tex`。

---

## Part G. 显示与文档工程题

### G1. 结构显示
使用 `PrettyOperator` 展示算子并确认不触发计算。

### G2. 矩阵显示
使用 `PrettyOperatorArray` 展示 3x3 块算子。

### G3. 操作报告导出
使用 `ExportOperationTeX` 导出“原始/规范化/结果”报告。

### G4. 复现实验附录
组织一个 `tests/tmp/` 输出目录，自动生成全部公式文件。

---

## Part H. 综合大题（研究型）

### H1. Saddle-point 结构
给出混合形式离散前的块算子结构，讨论 Schur 补近似。

### H2. 多物理耦合
构造“流固耦合”线性化块结构，指出每块算子的物理意义。

### H3. 伴随问题
给定双线性型，手推形式伴随并说明如何在当前库中半自动实现。

### H4. 主符号
对二阶椭圆系统写主符号矩阵并讨论条件数/椭圆性。

---

## 提交建议

1. 理论题：写完整推导（可 LaTeX）。
2. 计算题：给公式 + Mathematica 验证代码。
3. 工程题：提交 `.wl`/`.nb` 与 `.tex` 输出文件。

