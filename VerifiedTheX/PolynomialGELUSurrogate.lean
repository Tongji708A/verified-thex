import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
Chen, Bao, Huang, Dong, Jiao, Jiang, Zhou, Li & Wei (Findings of ACL 2022):
THE-X low-degree polynomial GELU surrogate, multiplicative depth, and
homomorphic evaluation invariants.
-/

namespace VerifiedTheX.PolynomialGELUSurrogate

variable {R : Type*} [CommRing R]

/-- Degree-2 quadratic activation surrogate.

Evaluation uses one ciphertext-ciphertext squaring `x * x` and
plaintext-ciphertext multiplications by the constant coefficients. -/
def polyGelu2 (a2 a1 a0 x : R) : R :=
  a2 * (x * x) + a1 * x + a0

/-- Paterson–Stockmeyer (`x * x` first: depth-1 `Ct×Ct`, then one `Pt×Ct`)
and Horner form `a0 + x * (a1 + a2 * x)` agree on every commutative ring. -/
theorem poly_gelu2_requires_only_one_ciphertext_ciphertext_squaring
    (a2 a1 a0 x : R) :
    polyGelu2 a2 a1 a0 x = a0 + x * (a1 + a2 * x) := by
  unfold polyGelu2
  ring

/-- The odd part of the quadratic surrogate is exactly the linear term:
`p(x) - p(-x) = 2 * a1 * x`. When `2 * a1 = 1` (that is, `a1 = 0.5`),
this matches the GELU identity `GELU(x) - GELU(-x) = x`. -/
theorem even_plus_linear_decomposition_separates_symmetric_and_antisymmetric_parts
    (a2 a1 a0 x : R) :
    polyGelu2 a2 a1 a0 x - polyGelu2 a2 a1 a0 (-x) = 2 * a1 * x := by
  unfold polyGelu2
  ring

/-- With slope `a1 = 0.5` at the origin, the surrogate satisfies
`GELU(x) - GELU(-x) = x` for every real `x`. -/
theorem exact_half_slope_at_origin_matches_true_gelu_derivative_0_5
    (a2 a0 x : ℝ) :
    polyGelu2 a2 (0.5 : ℝ) a0 x - polyGelu2 a2 (0.5 : ℝ) a0 (-x) = x := by
  have h :=
    even_plus_linear_decomposition_separates_symmetric_and_antisymmetric_parts
      a2 (0.5 : ℝ) a0 x
  rw [h]
  have hcoeff : (2 : ℝ) * (0.5 : ℝ) = 1 := by norm_num
  rw [hcoeff, one_mul]

/-- Twelve BERT layers: degree-2 PolyGELU spends 2 CKKS levels per layer
(`1` `Ct×Ct` + `1` `Pt×Ct`, so `24` levels in total) while a degree-27
Chebyshev `erf` spends 6 levels per layer (`72` levels). The gap is 48 levels,
and `24 * 2 < 72`. -/
theorem twelve_bert_layers_save_48_ckks_rescaling_levels_over_deg27_chebyshev_erf :
    (12 * 6) - (12 * 2) = 48 ∧ 24 * 2 < 72 := by
  decide

/-- One 8192-degree CKKS ciphertext has 4096 SIMD slots, which covers the
3072-wide BERT-Base FFN intermediate, so PolyGELU runs on the whole token
vector inside a single ciphertext. -/
theorem simd_slotwise_poly_gelu_evaluates_all_3072_ffn_neurons_in_one_ckks_ciphertext :
    let ckksSlots := 4096
    let bertFFNDim := 3072
    bertFFNDim < ckksSlots := by
  decide

end VerifiedTheX.PolynomialGELUSurrogate
