# DerivativeOperator v2 Exercises (English)

These exercises are designed for graduate/PhD-level learning in PDE operator algebra.

## Part A. Theory

1. Prove the Leibniz composition formula for \((a\partial^\alpha)\circ(b\partial^\beta)\).
2. Prove associativity of operator composition on smooth function spaces.
3. Prove identity and zero operator properties for `dOp[]` and `0`.
4. Prove matrix-operator composition consistency:
   $$
   (\mathcal A\circ\mathcal B)_{ij}=\sum_k A_{ik}\circ B_{kj}.
   $$
5. Prove bilinearity of
   $$
   B(w,u)=\langle w,\mathcal Lu\rangle
   $$
   under coefficient independence assumptions.

## Part B. Scalar operator calculations

1. Compute \(\partial_x\circ a(x)\).
2. Compute \(\partial_{xx}\circ a(x)\).
3. For \(L=a(x)\partial_x+b(x)\), compute \(L[u]\).
4. Compute \(\partial_x\circ(a(x)\partial_y)\).
5. Normalize and combine:
   $$a(x)\partial_x + b(x)\partial_x.$$

## Part C. Matrix operator algebra

1. For
   $$
   \mathcal L = \begin{bmatrix}\partial_x & 2\\0 & \partial_y\end{bmatrix},
   $$
   derive \(\mathcal L u\).
2. For
   $$
   \mathcal A=\mathrm{diag}(\partial_x,\partial_y),\;\mathcal B=\mathrm{diag}(a(x),b(y)),
   $$
   derive \(\mathcal A\circ\mathcal B\).
3. Verify left vector multiplication consistency with column-wise composition.
4. Build a 3x3 triple composition and compare nested apply vs composed matrix apply.
5. Build the bilinear form \(w^T\mathcal L u\).

## Part D. PDE extraction

1. Use `PDEToOperatorMatrix` for 2D Stokes.
2. Use it for a coupled reaction-diffusion system.
3. Show failure on a nonlinear PDE like \(u_x+u^2=f\).
4. Construct an Oseen linearized operator matrix from Navier-Stokes.

## Part E. Weak form and tensors

1. Build weak integrand for Stokes momentum equations.
2. Verify `SymGrad2D` against analytical \(\varepsilon(u)\).
3. Verify `Tensor4Contract` vs manual index sum.
4. Verify `DoubleContract[A,B]=\sum_{ij}A_{ij}B_{ij}`.
5. Verify `ElasticBilinear2D` consistency with explicit tensor contractions.

## Part F. Electromagnetics

1. Write component-wise Faraday form used in your model.
2. Write vector Helmholtz residual components.
3. Build weak integrand with test vector \(v\).
4. Export strong/weak expressions to LaTeX.

## Part G. Display and reporting

1. Display structure with `PrettyOperator` without forcing simplification intent.
2. Display block operator arrays with `PrettyOperatorArray`.
3. Export operator report with `ExportOperationTeX`.
4. Reproduce all `.tex` outputs under `tests/tmp/`.

## Part H. Research-level synthesis

1. Discuss saddle-point block structure and Schur complement approximation.
2. Propose a multiphysics block operator coupling.
3. Derive formal adjoint of a selected bilinear form.
4. Extract principal symbols and discuss ellipticity/hyperbolicity.
