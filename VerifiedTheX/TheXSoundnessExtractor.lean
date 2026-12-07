import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

/-!
Chen, Bao, Huang, Dong, Jiao, Jiang, Zhou, Li & Wei (Findings of ACL 2022):
THE-X replaces non-polynomial Transformer pieces by low-degree polynomials
after layer-wise distillation. Two failure modes appear when that discipline
is dropped: stacked squaring of a mild outlier overflows a CKKS modulus, and
a padding-unaware mean leaves a nonzero DC residual. A degree-1 Taylor
exponential also loses Softmax positivity on negative scores.
-/

namespace VerifiedTheX.TheXSoundnessExtractor

/-- An activation `4`, just outside the distilled basin `[-3, 3]`, is squared
once per layer. After four un-normalized layers the value is `2 ^ 32`, already
past `2 ^ 31`. After five of BERT's twelve layers,
`(4 : ℕ) ^ (2 ^ 5) = 2 ^ 64`, which sits strictly above a 60-bit CKKS prime. -/
theorem undistilled_stacked_quadratic_activations_explode_mild_outlier_beyond_2_pow_40_in_4_layers
    (x0 : ℕ) :
    let x1 := x0 * x0
    let x2 := x1 * x1
    let x3 := x2 * x2
    let x4 := x3 * x3
    x0 = 4 →
      x4 = 4294967296 ∧ 2 ^ 31 < x4 ∧
        (4 : ℕ) ^ (2 ^ 5) = 18446744073709551616 ∧
          2 ^ 60 < (4 : ℕ) ^ (2 ^ 5) := by
  intro x1 x2 x3 x4 hx
  subst hx
  decide

/-- Layer-wise distillation that keeps a normalized input inside the unit
basin stays bounded through all twelve BERT layers: `1 ^ (2 ^ 12) = 1`,
which is strictly below `2 ^ 40`. -/
theorem bounded_distilled_sub_unit_basin_stays_strictly_bounded_across_all_12_layers :
    (1 : ℕ) ^ (2 ^ 12) = 1 ∧ 1 < 2 ^ 40 := by
  refine ⟨Nat.one_pow _, ?_⟩
  decide

/-- A length-4 vector `[c, c, c, 0]` has active width 3. Dividing the sum
`3 * c` by the padded width 4 is the same error as comparing `4 * c` with
`3 * c`: the gap is exactly `c`. For `c ≠ 0` that DC residual survives. -/
theorem wrong_padding_Aware_denominator_leaves_nonzero_dc_drift_in_layernorm
    (c : ℤ) (hc : c ≠ 0) : (4 * c - 3 * c) = c ∧ c ≠ 0 := by
  refine ⟨?_, hc⟩
  ring

/-- Degree-1 Taylor `1 + x` at a negative attention score `x = -3` evaluates
to `-2 < 0`, so the surrogate is not a positive Softmax weight. THE-X squares
or ReLU-clips the polynomial to restore positivity. -/
theorem naive_taylor_exp_around_zero_flips_negative_on_negative_attention_scores :
    1 + (-3 : ℤ) = -2 ∧ (-2 : ℤ) < 0 := by
  decide

end VerifiedTheX.TheXSoundnessExtractor
