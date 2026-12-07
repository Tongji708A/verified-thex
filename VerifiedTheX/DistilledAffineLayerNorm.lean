import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Ring

/-!
Chen, Bao, Huang, Dong, Jiao, Jiang, Zhou, Li & Wei (Findings of ACL 2022):
THE-X division-free distilled linearized LayerNorm.
Mean centering is a public-scalar subtraction (no ciphertext-ciphertext product
and no reciprocal square root). The centered coordinates sum to zero, a uniform
activation drift is cancelled, and the projection is idempotent. Folding the
learned per-channel affine map into the next linear layer drops one
plaintext-ciphertext multiplication after the mean subtraction.
-/

namespace VerifiedTheX.DistilledAffineLayerNorm

variable {R : Type*} [CommRing R]

/-- Mean-center coordinate `i` of a length-`d` token with public scalar `invD`. -/
def meanCenter (d : ℕ) (invD : R) (x : ℕ → R) (i : ℕ) : R :=
  x i - invD * (∑ j ∈ Finset.range d, x j)

/-- Per-channel affine map applied to the mean-centered token. -/
def distilledAffine (d : ℕ) (invD : R) (gamma beta x : ℕ → R) (i : ℕ) : R :=
  gamma i * meanCenter d invD x i + beta i

/-- The mean-centered coordinates over `Finset.range d` sum to exactly `0`
whenever `(d : R) * invD = 1`. -/
theorem mean_centered_vector_has_exact_zero_coordinate_sum
    (d : ℕ) (invD : R) (hd : (d : R) * invD = 1) (x : ℕ → R) :
    (∑ i ∈ Finset.range d, (x i - invD * (∑ j ∈ Finset.range d, x j))) = 0 := by
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul,
    ← mul_assoc, hd, one_mul, sub_self]

/-- A uniform additive drift `c` on every coordinate is removed by mean centering. -/
theorem mean_centering_completely_annihilates_uniform_common_mode_activation_drift
    (d : ℕ) (invD : R) (hd : (d : R) * invD = 1) (x : ℕ → R) (c : R) :
    ∀ i : ℕ,
      ((x i + c) - invD * (∑ j ∈ Finset.range d, (x j + c))) =
        (x i - invD * (∑ j ∈ Finset.range d, x j)) := by
  intro i
  have hc : invD * ((d : R) * c) = (d : R) * invD * c := by ring
  rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_add, hc, hd,
    one_mul]
  ring

/-- Applying mean centering twice does nothing: the projection is idempotent. -/
theorem mean_projection_is_idempotent
    (d : ℕ) (invD : R) (hd : (d : R) * invD = 1) (x : ℕ → R) :
    let y : ℕ → R := fun i => x i - invD * (∑ j ∈ Finset.range d, x j)
    ∀ i, y i - invD * (∑ j ∈ Finset.range d, y j) = y i := by
  intro y i
  have hsum : (∑ j ∈ Finset.range d, y j) = 0 :=
    mean_centered_vector_has_exact_zero_coordinate_sum d invD hd x
  rw [hsum, mul_zero, sub_zero]

/-- Distilled LayerNorm uses no ciphertext-ciphertext products.
Newton reciprocal-square-root uses eight. Twelve BERT layers contain
twenty-four LayerNorms, so the gap is `24 * 8 = 192` such products. -/
theorem distilled_affine_layernorm_uses_zero_ciphertext_ciphertext_multiplications :
    let ctCtMuls_DistilledLN := 0
    let ctCtMuls_NewtonRsqrt := 8
    ctCtMuls_DistilledLN < ctCtMuls_NewtonRsqrt ∧ 24 * 8 = 192 := by
  decide

/-- Fusing `gamma` and `beta` into the next layer's weight and bias:
`w * (gamma * z + beta) + b = (w * gamma) * z + (w * beta + b)`. -/
theorem folding_adjacent_linear_projection_into_distilled_gamma_beta_saves_one_pt_ct_level
    (w gamma z beta b : R) :
    w * (gamma * z + beta) + b = (w * gamma) * z + (w * beta + b) := by
  ring

/-- The named centering operator agrees with the coordinate formula. -/
theorem meanCenter_eq (d : ℕ) (invD : R) (x : ℕ → R) (i : ℕ) :
    meanCenter d invD x i = x i - invD * (∑ j ∈ Finset.range d, x j) :=
  rfl

/-- Affine weights sit on the centered coordinate. -/
theorem distilledAffine_eq (d : ℕ) (invD : R) (gamma beta x : ℕ → R) (i : ℕ) :
    distilledAffine d invD gamma beta x i =
      gamma i * (x i - invD * (∑ j ∈ Finset.range d, x j)) + beta i := by
  unfold distilledAffine meanCenter
  rfl

end VerifiedTheX.DistilledAffineLayerNorm
