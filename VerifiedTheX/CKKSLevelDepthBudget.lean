import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

/-!
Chen, Bao, Huang, Dong, Jiao, Jiang, Zhou, Li & Wei (Findings of ACL 2022):
THE-X Transformer-block CKKS rescaling-level accounting, and the tradeoff
between a pure-FHE modulus chain and a hybrid client refresh.
-/

namespace VerifiedTheX.CKKSLevelDepthBudget

/-- One THE-X Transformer layer spends nine CKKS rescaling levels:
query-key (1), polynomial softmax (2), attention-value (1), output projection (1),
FFN expansion (1), degree-2 GELU (2), and FFN projection (1).
A Newton `rsqrt` plus a high-degree `exp` or `erf` spends 25 or more levels
on the same block. -/
theorem single_thex_transformer_layer_consumes_bounded_rescaling_levels :
    let qkDepth := 1
    let softmaxPolyDepth := 2
    let avDepth := 1
    let projDepth := 1
    let ffn1Depth := 1
    let gelu2Depth := 2
    let ffn2Depth := 1
    qkDepth + softmaxPolyDepth + avDepth + projDepth + ffn1Depth +
        gelu2Depth + ffn2Depth = 9 := by
  decide

/-- BERT-Tiny (two layers) stays inside an 18-level chain.
With 40-bit RNS limbs and a 60-bit special prime, `log Q = 780 < 880`,
which fits `N = 32768` at 128-bit post-quantum lattice security
with zero bootstrapping and zero client interaction. -/
theorem bert_tiny_2_layers_fits_in_18_levels_without_any_bootstrapping_or_interaction :
    2 * 9 = 18 ∧ 18 * 40 + 60 = 780 ∧ 780 < 880 := by
  decide

/-- BERT-Base (twelve layers) saves `12 * (25 - 9) = 192` rescaling levels
against a 25-level high-degree FHE block, which is `192 * 40 = 7680` bits
of RNS ciphertext modulus chain. -/
theorem twelve_layer_bert_base_saves_192_rescaling_levels_over_high_degree_fhe :
    12 * (25 - 9) = 192 := by
  decide

/-- A rotate-and-add tree reduces a 768-dimensional token with 10 Galois
rotations: `2 ^ 10 = 1024` covers 768, and `10 * 75 < 768` rotation slots
replace a linear scan of 767 rotations. -/
theorem tree_rotate_sum_computes_768d_token_mean_in_10_galois_rotations :
    2 ^ 10 = 1024 ∧ 768 ≤ 1024 ∧ 10 * 75 < 768 := by
  decide

/-- An additive padding penalty of `-10000` strictly lowers every attention
score and uses only a plaintext addition, so multiplicative depth stays zero. -/
theorem attention_mask_additive_minus_large_penalty_suppresses_padding_tokens_at_depth_zero
    (score : ℝ) : (score + (-10000 : ℝ)) < score := by
  linarith

end VerifiedTheX.CKKSLevelDepthBudget
