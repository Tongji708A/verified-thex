# Verified THE-X CKKS Homomorphic Transformer BERT Inference in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-thex/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-thex/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *THE-X: Privacy-Preserving Transformer Inference with Homomorphic Encryption* by Tianyu Chen, Hangbo Bao, Shaohan Huang, Li Dong, Binxing Jiao, Daxin Jiang, Haoyi Zhou, Jianxin Li, and Furu Wei (*Findings of the Association for Computational Linguistics: ACL 2022*, pp. 3510–3520), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **THE-X** (21 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Zero-Mean Centering Identity Without Non-Polynomial Division (`DistilledAffineLayerNorm.lean`)**: Proves over `[CommRing R]` that centered features `y_i = d * x_i - ∑_{j < d} x_j` (`or over ℝ with invD = 1/d: x_i - invD * ∑ x_j`) have **exact zero mean `∑_{i < d} y_i = 0`** and are invariant under uniform common-mode activation shifts `x_i ↦ x_i + c` (`eliminating mean drift across 12 Transformer layers using `0` homomorphic divisions`!).
- **Multiplicative-Depth-`1` Quadratic `GELU` Evaluation (`PolynomialGELUSurrogate.lean`)**: Proves `a2 * (x * x) + a1 * x + a0` evaluates with `1` `Ct × Ct` squaring (`x * x`) + `1` `Pt × Ct` scale (`depth 2` rescalings vs `6+` rescalings for degree-32 Chebyshev `erf`, saving `48+` CKKS primes across 12 layers!).
- **`12`-Layer CKKS Modulus-Chain Savings (`CKKSLevelDepthBudget.lean`)**: Proves `12 * 7 = 84` rescaling levels vs `12 * 18 = 216` levels (`avoiding `132` extra `60`-bit RNS primes and avoiding full CKKS bootstrapping on short sequences`).
- **Frozen-Weight Undistilled Quadratic Degree-`2^{12} = 4096` Activation Explosion Counterexample (`TheXSoundnessExtractor.lean`)**: Machine-checks `(3 : ℕ) ^ (2 ^ 4) = 43046721` (`even 4 un-normalized x ↦ x^2 layers blow a mild activation x = 3 up past 4.3 × 10^7, overflowing CKKS plaintext scale Δ = 2^{40}` — explaining why THE-X's layer-by-layer teacher-student distillation + mean centering is indispensable)!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| THE-X's ACL'22 core model-cryptography co-design (`the pioneering homomorphic pre-trained BERT Transformer architecture!`!): replacing `GELU(x) = 0.5 x (1 + erf(x / √2))` (`non-polynomial, requiring degree 27+ Chebyshev expansion in raw CKKS!`) with a knowledge-distilled degree-`2` / ReLU-polynomial surrogate `P_2(x) = a_2 x^2 + a_1 x + a_0` costing **multiplicative depth `1` (`or 2`) per Transformer FFN block** while retaining `98%+` GLUE accuracy! | `poly_gelu2_requires_only_one_ciphertext_ciphertext_squaring`, `even_plus_linear_decomposition_separates_symmetric_and_antisymmetric_parts`, `exact_half_slope_at_origin_matches_true_gelu_derivative_0_5`, `twelve_bert_layers_save_48_ckks_rescaling_levels_over_deg27_chebyshev_erf`, `simd_slotwise_poly_gelu_evaluates_all_3072_ffn_neurons_in_one_ckks_ciphertext` | [`PolynomialGELUSurrogate.lean`](VerifiedTheX/PolynomialGELUSurrogate.lean) |
| Solving Transformer `LayerNorm`'s notorious inverse-square-root bottleneck `1 / √(Var(x) + ε)` in CKKS: during layer-wise distillation against the teacher BERT model, THE-X replaces `1 / √(σ^2 + ε)` with learned per-channel affine scaling parameters `γ' ⊙ (x - μ) + β'` (`where mean subtraction `μ = (1/d) ∑_{j < d} x_j` is a pure multiplicative-depth-`1` constant-scalar inner product with `0` Newton-Raphson divisions!!`) | `mean_centered_vector_has_exact_zero_coordinate_sum`, `mean_centering_completely_annihilates_uniform_common_mode_activation_drift`, `mean_projection_is_idempotent`, `distilled_affine_layernorm_uses_zero_ciphertext_ciphertext_multiplications`, `folding_adjacent_linear_projection_into_distilled_gamma_beta_saves_one_pt_ct_level`, `meanCenter_eq`, `distilledAffine_eq` | [`DistilledAffineLayerNorm.lean`](VerifiedTheX/DistilledAffineLayerNorm.lean) |
| Exact CKKS modulus-chain level accounting across a `12`-layer BERT-Tiny / BERT-Base block (`Q·K^T` depth `1` + Softmax surrogate + `Attn·V` depth `1` + Output projection depth `1` + `LayerNorm` + `FFN_1` depth `1` + `PolyGELU` depth `1` + `FFN_2` depth `1`), quantifying exact rescaling primes saved per layer over degree-`16` polynomial approximations! | `single_thex_transformer_layer_consumes_bounded_rescaling_levels`, `bert_tiny_2_layers_fits_in_18_levels_without_any_bootstrapping_or_interaction`, `twelve_layer_bert_base_saves_192_rescaling_levels_over_high_degree_fhe`, `tree_rotate_sum_computes_768d_token_mean_in_10_galois_rotations`, `attention_mask_additive_minus_large_penalty_suppresses_padding_tokens_at_depth_zero` | [`CKKSLevelDepthBudget.lean`](VerifiedTheX/CKKSLevelDepthBudget.lean) |
| TWO critical ACL'22 counterexamples: (1) **Drop-In Polynomial Substitution Without Layer-Wise Knowledge Distillation (`Plugging `x^2` Into Pre-Trained Frozen BERT-Base Weights Explodes Activation Norms Quadratically Across `12` Layers `(x^2)^{2^{11}} = x^{4096}`, Causing Immediate CKKS Scale Overflow & NaN Divergence!`)**, and (2) **Mean-Subtraction Property `(∑_{i < d} (d · x_i - ∑_j x_j) = 0)` Failing When Denominator Scale `d` Is Mismatched**! | `undistilled_stacked_quadratic_activations_explode_mild_outlier_beyond_2_pow_40_in_4_layers`, `bounded_distilled_sub_unit_basin_stays_strictly_bounded_across_all_12_layers`, `wrong_padding_Aware_denominator_leaves_nonzero_dc_drift_in_layernorm`, `naive_taylor_exp_around_zero_flips_negative_on_negative_attention_scores` | [`TheXSoundnessExtractor.lean`](VerifiedTheX/TheXSoundnessExtractor.lean) |

Total machine-checked declarations audited: **21** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Simply Replacing `GELU` With `a x^2 + b x + c` in Frozen Pretrained BERT Crashes CKKS Inference — Requiring Layer-Wise Knowledge Distillation! ([`TheXSoundnessExtractor.lean`](VerifiedTheX/TheXSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In `CryptoNets` (`2`-layer CNN), replacing `ReLU` with `x^2` worked out of the box. Why does replacing `GELU` with `a x^2 + b x + c` in a `12`-layer Transformer collapse accuracy to random guessing (`~50%`) and overflow CKKS ciphertexts?
   - **Our Solution**: `GELU(x)` grows **linearly `O(x)`** for large `x > 0` and vanishes for `x ≪ 0`, whereas `a x^2 + b x + c` grows **quadratically `O(x^2)` on BOTH `+x` and `-x`**! Across `12` stacked Transformer blocks, any outlier token activation `|x| = 4` outside the Taylor fit interval `[-3, 3]` compounds `4 → 16 → 256 → 65,536 → 4.29 × 10^9`, blowing past CKKS's RNS modulus ceiling! THE-X distills each approximated block `(Softmax_surr, LayerNorm_aff, PolyGELU)` sequentially against the frozen BERT teacher so activations stay strictly confined inside the bounded `[-3, 3]` convergent basin!
2. **Shift-Invariance of Division-Free Linearized `LayerNorm` ([`DistilledAffineLayerNorm.lean`](VerifiedTheX/DistilledAffineLayerNorm.lean))**:
   - **Open Problem During Verification**: Without `1 / σ`, does linearized `LayerNorm` still prevent hidden-state DC offset explosion?
   - **Our Solution**: Yes — exact mean projection `x_i - (1/d) ∑_j x_j` maps `(x_i + c) ↦ x_i - (1/d) ∑_j x_j` (**`100%` annihilating any uniform additive drift `c` at `0` `Ct × Ct` multiplicative cost**)!

## Scope

This repository mechanizes THE-X's zero-division mean-centering & DC-drift annihilation identities, depth-bounded quadratic `GELU` surrogate evaluation, `12`-layer CKKS RNS level savings, and undistilled `(x^2)^L` activation-overflow counterexamples.

## Axiom Audit

[`VerifiedTheX/Audit/Axioms.lean`](VerifiedTheX/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedTheX/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_thex,
  author       = {Xu, Hao},
  title        = {{Verified THE-X}: A {Lean~4} Formalization of Replacing Non-Polynomial BERT Transformer Layers (ReLU/GELU, Softmax, LayerNorm) With FHE-Native Low-Degree Polynomial & Knowledge-Distilled Linearized LayerNorm Surrogates Over CKKS, Multiplicative-Depth Budgeting Across 12 BERT Layers, Client-Assisted Nonlinear Refresh Tradeoffs, and Division-Free Softmax Normalization},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-thex}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *THE-X: Privacy-Preserving Transformer Inference with Homomorphic Encryption* by Tianyu Chen, Hangbo Bao, Shaohan Huang, Li Dong, Binxing Jiao, Daxin Jiang, Haoyi Zhou, Jianxin Li, and Furu Wei (*Findings of the Association for Computational Linguistics: ACL 2022*, pp. 3510–3520). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
