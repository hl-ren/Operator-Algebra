(* ::Package:: *)

BeginPackage["DerivativeOperator`"]

dOp::usage = "dOp[x1, x2, ...] represents a commuting partial derivative operator. dOp[] is identity.";
Op::usage = "Op[expr] wraps a scalar differential operator expression.";
OpArray::usage = "OpArray[array] wraps vector/matrix/tensor containers of operator expressions.";
CenterDot::usage = "CenterDot[a,b] is operator composition for scalar operators.";
PrettyOperator::usage = "PrettyOperator[expr] shows operator expression without evaluating/simplifying.";
PrettyOperatorArray::usage = "PrettyOperatorArray[array] shows vector/matrix operator array without evaluating/simplifying.";

scalarQ::usage = "scalarQ[expr] returns True iff expr contains no dOp, Op, OpArray, or CenterDot.";
differentialQ::usage = "differentialQ[expr] is Not[scalarQ[expr]].";

NormalizeOp::usage = "NormalizeOp[expr] rewrites a scalar operator expression to normal form Sum[c_i dOp[vars_i]].";
ComposeOp::usage = "ComposeOp[A,B] composes scalar operators A and B using Leibniz rule.";
ApplyOp::usage = "ApplyOp[A,f] applies scalar operator A to expression f.";

DotOp::usage = "DotOp[A,u] applies operator matrix/vector contractions: matrix-vector, matrix-matrix composition, vector inner product.";
InnerOp::usage = "InnerOp[w,v] gives the scalar inner product Sum_i w_i v_i.";
TensorOp::usage = "TensorOp[a,b] gives Outer[Times,a,b].";
ContractOp::usage = "ContractOp[T,S,inds] computes TensorContract[TensorProduct[T,S], inds].";
BilinearOp::usage = "BilinearOp[w,L,u] computes InnerOp[w, DotOp[L,u]].";
WeakIntegrand::usage = "WeakIntegrand[w,L,u] returns the weak-form integrand. For vector fields it equals BilinearOp[w,L,u], for scalar fields w*ApplyOp[L,u].";
WeakForm::usage = "WeakForm[w,L,u,domainSpecs] computes Integrate[WeakIntegrand[w,L,u], Sequence@@domainSpecs].";

SymGrad2D::usage = "SymGrad2D[{u1,u2},{x,y}] returns the 2D symmetric gradient tensor.";
Tensor4Contract::usage = "Tensor4Contract[C,E] contracts 4th-order tensor C with matrix E: (C:E)_ij = Sum_{k,l} C[[i,j,k,l]] E[[k,l]].";
DoubleContract::usage = "DoubleContract[A,B] computes Sum_{i,j} A[[i,j]] B[[i,j]].";
ElasticBilinear2D::usage = "ElasticBilinear2D[w,u,C,{x,y}] computes eps(w):C:eps(u).";

PDEForm::usage = "PDEForm[expr] returns TraditionalForm[expr] for PDE-like display.";
ToTeXString::usage = "ToTeXString[expr] returns a TeX string for expr.";
ExportExpressionTeX::usage = "ExportExpressionTeX[file,expr] exports TeX for a single expression.";
ExportOperationTeX::usage = "ExportOperationTeX[file,opExpr,operand] exports TeX report for original operator, normalized operator, operand, and application result.";
PDEToOperatorMatrix::usage = "PDEToOperatorMatrix[eqns, unknowns] converts (linear) PDE equations to operator matrix form <|\"Matrix\"->L,\"RHS\"->b,\"Residual\"->r|> with L.u-b=0.";

EnableDerivativeInputReplacement::usage = "EnableDerivativeInputReplacement[] installs pd->partial derivative replacement in notebooks.";
DisableDerivativeInputReplacement::usage = "DisableDerivativeInputReplacement[] removes the pd replacement in notebooks.";

Begin["`Private`"]

$derivativeReplacementBox = TemplateBox[
  {"\"\\[PartialD]\""},
  "Partial",
  DisplayFunction -> (StyleBox[#, ShowStringCharacters -> False] &),
  InterpretationFunction -> (RowBox[{"DerivativeOperator`Op", "[", RowBox[{"DerivativeOperator`dOp", "[", "]"}], "]"}] &),
  Editable -> False,
  Selectable -> False
];

EnableDerivativeInputReplacement[] := Module[{nb, repl},
  If[$FrontEnd === Null, Return[$Failed]];
  nb = EvaluationNotebook[];
  repl = Replace[CurrentValue[nb, InputAutoReplacements], Except[_Association] -> <||>];
  CurrentValue[nb, InputAutoReplacements] = Join[<|"pd" -> $derivativeReplacementBox|>, repl];
  CurrentValue[nb, InputAutoReplacements]
];

DisableDerivativeInputReplacement[] := Module[{nb, repl},
  If[$FrontEnd === Null, Return[$Failed]];
  nb = EvaluationNotebook[];
  repl = Replace[CurrentValue[nb, InputAutoReplacements], Except[_Association] -> <||>];
  CurrentValue[nb, InputAutoReplacements] = KeyDrop[repl, "pd"];
  CurrentValue[nb, InputAutoReplacements]
];

ClearAll[scalarQ, differentialQ];
scalarQ[expr_] := FreeQ[
  HoldComplete[Unevaluated[expr]],
  HoldPattern[dOp[___] | Op[___] | OpArray[___] | CenterDot[__]],
  Infinity
];
differentialQ[expr_] := Not[scalarQ[expr]];

SetAttributes[dOp, Orderless];

dOp[][expr_] := expr;
dOp[vars__][expr_] := D[expr, Sequence @@ {vars}];

dOp /: Power[dOp[vars___], n_Integer?Positive] := Apply[dOp, Flatten @ ConstantArray[{vars}, n]];

dOp /: MakeBoxes[dOp[], form_] := InterpretationBox["\[DoubleStruckOne]", dOp[]];
dOp /: MakeBoxes[dOp[vars__], form_] := With[
  {sub = ToBoxes[Row[{vars}, ","], form]},
  InterpretationBox[
    SubscriptBox["\[PartialD]", sub],
    dOp[vars]
  ]
];

ClearAll[canonVars, derivativeOf, toTerms, fromTerm, fromTerms, composeTerms, applyTerm, applyTerms, parseVars];

parseVars[dOp[]] := {};
parseVars[dOp[vars___]] := {vars};

canonVars[list_List] := Sort[list];

derivativeOf[{}, expr_] := expr;
derivativeOf[list_List, expr_] := D[expr, Sequence @@ list];

toTerms[0] := {};
toTerms[expr_?scalarQ] := {{expr, {}}};
toTerms[dOp[]] := {{1, {}}};
toTerms[dOp[vars___]] := {{1, canonVars[{vars}]}};
toTerms[expr_Plus] := Join @@ (toTerms /@ (List @@ expr));
toTerms[expr_Times] := Module[{factors = List @@ expr, derivs, scalars, vars},
  If[AnyTrue[factors, MatchQ[#, _Plus] &], Return[toTerms[Expand[expr]]]];
  derivs = Cases[factors, _dOp, {1}];
  scalars = DeleteCases[factors, _dOp, {1}];
  If[! And @@ (scalarQ /@ scalars), Return[$Failed]];
  vars = canonVars @ Flatten[parseVars /@ derivs];
  {{If[scalars === {}, 1, Times @@ scalars], vars}}
];
toTerms[_] := $Failed;

fromTerm[{c_, vars_List}] := Which[
  vars === {}, c,
  TrueQ[c === 1], Apply[dOp, vars],
  True, c Apply[dOp, vars]
];

fromTerms[terms_List] := Module[{norm, grouped},
  If[terms === {}, Return[0]];
  norm = Map[
    If[ListQ[#] && Length[#] == 2 && ListQ[#[[2]]],
      {Expand[#[[1]]], canonVars[#[[2]]]},
      Return[$Failed]
    ] &,
    terms
  ];
  If[norm === $Failed, Return[$Failed]];
  norm = Select[norm, ! TrueQ[First[#] === 0] &];
  If[norm === {}, Return[0]];
  grouped = GatherBy[norm, Last];
  Total[fromTerm /@ ({Total[First /@ #], Last[First[#]]} & /@ grouped)]
];

composeTerms[{a_, alpha_List}, {b_, beta_List}] := Module[{n = Length[alpha], idx, sub, comp},
  idx = Range[n];
  Table[
    sub = alpha[[ii]];
    comp = alpha[[Complement[idx, ii]]];
    {Expand[a derivativeOf[sub, b]], canonVars@Join[comp, beta]},
    {ii, Subsets[idx]}
  ]
];

applyTerm[{c_, vars_List}, f_] := c derivativeOf[vars, f];
applyTerms[terms_List, f_] := Total[applyTerm[#, f] & /@ terms];

NormalizeOp::badexpr = "`1` is not a supported scalar operator expression built from Plus/Times/dOp with scalar coefficients.";
NormalizeOp[expr_] := Module[{terms = toTerms[expr]},
  If[terms === $Failed,
    Message[NormalizeOp::badexpr, HoldForm[expr]];
    Return[$Failed]
  ];
  fromTerms[terms]
];

ComposeOp::badexpr = "Cannot compose unsupported operator expression `1` and `2`.";
ComposeOp[a_, b_] := Module[{ta = toTerms[a], tb = toTerms[b], out},
  If[ta === $Failed || tb === $Failed,
    Message[ComposeOp::badexpr, HoldForm[a], HoldForm[b]];
    Return[$Failed]
  ];
  out = Flatten[Outer[composeTerms, ta, tb, 1], 2];
  fromTerms[out]
];
ComposeOp[a_, b_, rest__] := Fold[ComposeOp, ComposeOp[a, b], {rest}];

ApplyOp::badexpr = "Cannot apply unsupported operator expression `1`.";
ApplyOp[expr_, f_] := Module[{terms = toTerms[expr]},
  If[terms === $Failed,
    Message[ApplyOp::badexpr, HoldForm[expr]];
    Return[$Failed]
  ];
  applyTerms[terms, f]
];

SetAttributes[CenterDot, {Flat, OneIdentity}];
CenterDot[a_, b_] := ComposeOp[a, b];
CenterDot[a_, b_, rest__] := ComposeOp[a, b, rest];

Op[expr_][f_] := ApplyOp[expr, f];

Op /: CenterDot[Op[a_], Op[b_]] := Op[ComposeOp[a, b]];
Op /: CenterDot[Op[a_], b_] := Op[ComposeOp[a, b]];
Op /: CenterDot[a_, Op[b_]] := Op[ComposeOp[a, b]];
Op /: Power[Op[a_], n_Integer?Positive] := Op[Fold[ComposeOp, a, ConstantArray[a, n - 1]]];

Op /: MakeBoxes[Op[a_], form_] := StyleBox[MakeBoxes[a, form], Bold];
Op /: Normal[Op[a_]] := a;
Op /: Expand[Op[a_]] := Op[Expand[a]];
Op /: Simplify[Op[a_]] := Op[Simplify[a]];
Op /: Simplify[Op[a_], assum_] := Op[Simplify[a, assum]];
Op /: ReplaceAll[Op[a_], rules_] := Op[a /. rules];

Op /: Part[Op[a_List], x__] := Op[a[[x]]];
Op /: Length[Op[a_List]] := Length[a];
Op /: Dimensions[Op[a_List]] := Dimensions[a];
Op /: Transpose[Op[a_List]] := Op[Transpose[a]];
Op /: Reverse[Op[a_List]] := Op[Reverse[a]];
Op /: Reverse[Op[a_List], n_] := Op[Reverse[a, n]];
Op /: Flatten[Op[a_List]] := Op[Flatten[a]];
Op /: Flatten[Op[a_List], n_] := Op[Flatten[a, n]];
Op /: ArrayReshape[Op[a_List], dims_] := Op[ArrayReshape[a, dims]];
Op /: Partition[Op[a_List], n_] := Op[Partition[a, n]];

ClearAll[DotOp, InnerOp, TensorOp, ContractOp, BilinearOp, composeEntry, applyEntry];

composeEntry[a_, b_] := Module[{c = ComposeOp[a, b]}, If[c === $Failed, a b, c]];
applyEntry[a_, u_] := Module[{v = ApplyOp[a, u]}, If[v === $Failed, a u, v]];

DotOp::dim = "Dimension mismatch in DotOp with dimensions `1` and `2`.";

DotOp[a_List?VectorQ, b_List?VectorQ] := InnerOp[a, b];

DotOp[a_List?MatrixQ, u_List?VectorQ] := Module[{da = Dimensions[a]},
  If[da[[2]] =!= Length[u], Message[DotOp::dim, da, Length[u]]; Return[$Failed]];
  Table[Total[MapThread[applyEntry, {a[[i]], u}]], {i, da[[1]]}]
];

DotOp[a_List?MatrixQ, b_List?MatrixQ] := Module[{da = Dimensions[a], db = Dimensions[b]},
  If[da[[2]] =!= db[[1]], Message[DotOp::dim, da, db]; Return[$Failed]];
  Table[Total@Table[composeEntry[a[[i, k]], b[[k, j]]], {k, da[[2]]}], {i, da[[1]]}, {j, db[[2]]}]
];

DotOp[w_List?VectorQ, a_List?MatrixQ] := Module[{da = Dimensions[a]},
  If[Length[w] =!= da[[1]], Message[DotOp::dim, Length[w], da]; Return[$Failed]];
  Table[Total[MapThread[composeEntry, {w, a[[All, j]]}]], {j, da[[2]]}]
];

DotOp[other___] := Dot[other];

InnerOp::dim = "Dimension mismatch in InnerOp: `1` vs `2`.";
InnerOp[a_List?VectorQ, b_List?VectorQ] := Module[{},
  If[Length[a] =!= Length[b], Message[InnerOp::dim, Length[a], Length[b]]; Return[$Failed]];
  Total[MapThread[Times, {a, b}]]
];

TensorOp[a_List, b_List] := Outer[Times, a, b];

ContractOp[T_, S_, inds_List] := TensorContract[TensorProduct[T, S], inds];

BilinearOp[w_List?VectorQ, L_List?MatrixQ, u_List?VectorQ] := Module[{Lu = DotOp[L, u]},
  If[Lu === $Failed, Return[$Failed]];
  InnerOp[w, Lu]
];
BilinearOp[w_, L_, u_] := w ApplyOp[L, u];

WeakIntegrand[w_, L_, u_] := BilinearOp[w, L, u];
WeakForm[w_, L_, u_, domainSpecs_List, opts : OptionsPattern[Integrate]] :=
  Integrate[WeakIntegrand[w, L, u], Sequence @@ domainSpecs, opts];

SymGrad2D::dim = "SymGrad2D expects two components and two variables.";
SymGrad2D[u_List, vars_List] /; (Length[u] == 2 && Length[vars] == 2) := Module[{u1, u2, x, y},
  {u1, u2} = u;
  {x, y} = vars;
  {
    {D[u1, x], (D[u1, y] + D[u2, x])/2},
    {(D[u1, y] + D[u2, x])/2, D[u2, y]}
  }
];
SymGrad2D[_, _] := (Message[SymGrad2D::dim]; $Failed);

Tensor4Contract::dim = "Tensor4Contract expects a rank-4 tensor and a matrix with matching inner dimensions.";
Tensor4Contract[C_, E_?MatrixQ] := Module[{dims = Dimensions[C], r, c},
  If[Length[dims] =!= 4, Message[Tensor4Contract::dim]; Return[$Failed]];
  {r, c} = Dimensions[E];
  If[dims[[3]] =!= r || dims[[4]] =!= c, Message[Tensor4Contract::dim]; Return[$Failed]];
  Table[
    Sum[C[[i, j, k, l]] E[[k, l]], {k, 1, r}, {l, 1, c}],
    {i, 1, dims[[1]]}, {j, 1, dims[[2]]}
  ]
];

DoubleContract::dim = "DoubleContract expects same-size matrices.";
DoubleContract[A_?MatrixQ, B_?MatrixQ] := Module[{da = Dimensions[A], db = Dimensions[B]},
  If[da =!= db, Message[DoubleContract::dim]; Return[$Failed]];
  Sum[A[[i, j]] B[[i, j]], {i, 1, da[[1]]}, {j, 1, da[[2]]}]
];

ElasticBilinear2D[w_List, u_List, C_, vars_List] := Module[{ew, eu, su},
  ew = SymGrad2D[w, vars];
  eu = SymGrad2D[u, vars];
  If[ew === $Failed || eu === $Failed, Return[$Failed]];
  su = Tensor4Contract[C, eu];
  If[su === $Failed, Return[$Failed]];
  DoubleContract[ew, su]
];

PDEForm[expr_] := TraditionalForm[expr];
ToTeXString[expr_] := ToString[TeXForm[expr], InputForm];

ExportExpressionTeX[file_String, expr_] := Module[{tex},
  tex = StringJoin["\\[\n", ToTeXString[expr], "\n\\]\n"];
  Export[file, tex, "String"];
  file
];

ExportOperationTeX[file_String, opExpr_, operand_] := Module[
  {norm, result, lines},
  norm = NormalizeOp[opExpr];
  result = ApplyOp[opExpr, operand];
  lines = StringRiffle[
    {
      "\\section*{Operator Report}",
      "\\subsection*{Original Operator}",
      "\\[" <> ToTeXString[opExpr] <> "\\]",
      "\\subsection*{Normalized Operator}",
      "\\[" <> ToTeXString[norm] <> "\\]",
      "\\subsection*{Operand}",
      "\\[" <> ToTeXString[operand] <> "\\]",
      "\\subsection*{Result}",
      "\\[" <> ToTeXString[result] <> "\\]"
    },
    "\n"
  ];
  Export[file, lines, "String"];
  file
];

OpArray[arr_][u_List] := DotOp[arr, u];
OpArray /: CenterDot[OpArray[a_], OpArray[b_]] := OpArray[DotOp[a, b]];
OpArray /: Dot[OpArray[a_], u_List] := DotOp[a, u];
OpArray /: Dot[w_List, OpArray[a_]] := DotOp[w, a];
OpArray /: Normal[OpArray[a_]] := a;
OpArray /: Dimensions[OpArray[a_]] := Dimensions[a];
OpArray /: Part[OpArray[a_], x__] := OpArray[a[[x]]];

SetAttributes[PrettyOperator, HoldAllComplete];
SetAttributes[PrettyOperatorArray, HoldAllComplete];

PrettyOperator /: MakeBoxes[PrettyOperator[expr_], form_] :=
  StyleBox[
    MakeBoxes[Defer[expr], form],
    Bold,
    ShowStringCharacters -> False
  ];

PrettyOperatorArray /: MakeBoxes[PrettyOperatorArray[arr_], form_] := With[
  {a = Unevaluated[arr]},
  StyleBox[
    If[MatrixQ[a],
      MakeBoxes[MatrixForm[Map[Defer, a, {2}]], form],
      MakeBoxes[Defer[a], form]
    ],
    Bold,
    ShowStringCharacters -> False
  ]
];

ClearAll[varsFromDerivativeOrders, derivativeUnknownRules];
varsFromDerivativeOrders[vars_List, ords_List] := Flatten@Table[ConstantArray[vars[[i]], ords[[i]]], {i, 1, Length[vars]}];

PDEToOperatorMatrix::nonlinear = "Equation `1` appears nonlinear in unknowns `2`; linear extraction failed.";
PDEToOperatorMatrix::badunk = "Unknown `1` must be an explicit function application, e.g. u[x,y].";
PDEToOperatorMatrix[eqns_List, unknowns_List] := Module[
  {residuals, unkData, n, q, opTag, toResidual, replaceRuleSet, transformedResiduals, matrix, rhs, linParts, nonlinearResidues},
  unkData = Table[
    If[Head[unknowns[[i]]] === Symbol,
      Message[PDEToOperatorMatrix::badunk, HoldForm[unknowns[[i]]]];
      Return[$Failed],
      {Head[unknowns[[i]]], List @@ unknowns[[i]]}
    ],
    {i, 1, Length[unknowns]}
  ];
  n = Length[unknowns];
  q = Array[Unique["u$"], n];
  opTag[v_List] := DerivativeOperator`Private`$opTag[v];

  toResidual[e_] := Which[
    MatchQ[e, _Equal], Expand[e[[1]] - e[[2]]],
    True, Expand[e]
  ];
  residuals = toResidual /@ eqns;

  replaceRuleSet = Flatten@Table[
    With[{head = unkData[[i, 1]], vars = unkData[[i, 2]], qi = q[[i]]},
      {
        HoldPattern[Derivative[ords___][head][args___] /; {args} === vars] :>
          (opTag[varsFromDerivativeOrders[vars, {ords}]] qi),
        HoldPattern[head[args___] /; {args} === vars] :> qi
      }
    ],
    {i, 1, n}
  ];

  transformedResiduals = Expand[(# /. replaceRuleSet) & /@ residuals];
  matrix = Table[
      Coefficient[transformedResiduals[[i]], q[[j]]] /. DerivativeOperator`Private`$opTag[v_List] :> Apply[dOp, v],
      {i, 1, Length[eqns]}, {j, 1, n}
    ];
  rhs = -(transformedResiduals /. Thread[q -> 0] /. DerivativeOperator`Private`$opTag[_List] -> 0);

  linParts = Table[
    Sum[(Coefficient[transformedResiduals[[i]], q[[j]]] q[[j]]), {j, 1, n}] + (transformedResiduals[[i]] /. Thread[q -> 0]),
    {i, 1, Length[eqns]}
  ];
  nonlinearResidues = Expand[transformedResiduals - linParts];
  If[AnyTrue[nonlinearResidues, # =!= 0 &],
    Message[PDEToOperatorMatrix::nonlinear, HoldForm[First@Pick[eqns, (# =!= 0 &) /@ nonlinearResidues]], HoldForm[unknowns]];
    Return[$Failed]
  ];

  <|
    "Matrix" -> matrix,
    "Unknowns" -> unknowns,
    "RHS" -> rhs,
    "Residual" -> residuals
  |>
];

End[]
EndPackage[]
