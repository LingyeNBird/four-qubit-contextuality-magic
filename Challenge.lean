module

public import Mathlib.Data.ZMod.Basic
public import Mathlib.Basic.Complex.Basic
public import Mathlib.Analysis.Real.Sqrt

/-!
# Challenge: Unconditional Four-Qubit Magic Separation Beyond the MUB Bound and Exact Symplectic Contextuality Degrees of `W(7,2)` and `Q⁻(7,2)`

This trusted statement file defines all mathematical objects for `n`-qubit pure states
`|ψ⟩ ∈ (ℂ²)^⊗n` and binary symplectic polar spaces `W(2n-1, 2)` using Mathlib alone, and states
the **18 zero-redundancy headline original theorems** of Paper 3 in the Open Quantum Problem E28
series (paired with all 28 / 28 declarations audited in `Audit.lean`):

1. **Unconditional Four-Qubit Strict MUB Separation & Symplectic Turán Theory (5 theorems)**:
   - `pauliMoment4_four_gt_mub`: unconditional strict separation `31 / 16 < F₄(|ψ⟩)` across all
     of `ℂP¹⁵` (equivalently `M₂(|ψ⟩) < ln(256 / 31)` for every four-qubit pure state).
   - `pauliMoment4_four_ge_193_100`: unconditional contextuality-bridge bound `193 / 100 ≤ F₄(|ψ⟩)`.
   - `pauliMoment4_four_gt_mub_of_contextuality_1575`: modular analytic/Turán reduction from
     `signCubeSum 4 σ ≤ 6615` to `31 / 16 < F₄(|ψ⟩)`.
   - `pauliMoment4_four_of_contextuality_1575`: modular contextuality-bridge reduction from
     `signCubeSum 4 σ ≤ 6615` to `193 / 100 ≤ F₄(|ψ⟩)`.
   - `symp_turan_unified`: unified symplectic Turán thresholds on `𝔽₂⁸` (`|Z| = 14..18`).
2. **Exact Four-Qubit Symplectic Contextuality Degrees (4 theorems)**:
   - `cd_Qminus72_eq_315`: exact `CD(Q⁻(7,2)) = 315` for every one of the 120 elliptic quadrics.
   - `cd_W72_eq_1575`: exact `CD(W(7,2)) = 1575` on the full four-qubit symplectic polar space.
   - `signCubeSum_four_max_eq_6615`: exact `max_σ signCubeSum 4 σ = 6615`.
   - `frustPairs_Qminus72_spikeSign4`: simultaneous exact attainment `315 × 6` on ALL 120
     elliptic quadrics `Q⁻(7,2)` by the single explicit spike assignment `spikeSign4`.
3. **Universal All-`n ≥ 4` Symplectic Density Lift & Cocycle Homomorphism (4 theorems)**:
   - `frustPairs_ge_five_seventeenths`: universal frustration density `ρₙ ≥ 5 / 17` for all `n ≥ 4`.
   - `signCubeSum_le_seven_seventeenths`: universal sign-cube ceiling `(7 / 17) · 3 Lₙ` (`n ≥ 4`).
   - `general_n_triangle_line_bit`, `general_n_triangle_line_homomorphism`: all-`n` exact
     triangle-line cocycle identity (`ZMod 2` bit form and `±1` sign form).
4. **General Pure-State Welch Separation, Kramers Stability & Contextuality Bridge (5 theorems)**:
   - `pauliMoment4_ge_welch_add_universal`, `pauliMoment4_gt_welch`, `no_pauli_sic_all`:
     quantitative strict separation above the Welch bound `2 d / (d + 1)` and elementary
     non-existence of Pauli-covariant SIC-POVMs for all `n ∈ {2} ∪ {4, 5, ...}`.
   - `pauliMoment4_four_ge_kramers`: Kramers elliptic-quadric stability bound
     `32 / 17 + 33 / 10000 ≤ F₄(|ψ⟩)`.
   - `pauliMoment4_contextuality_bridge`: universal all-`n ≥ 2` contextuality-to-magic bridge.

*Originality scope note:* Appendix A's independent direct GNW `t = 8` Hermitian-SOS re-proof of
`F₂* = 7 / 4` (`TwoQubitExactCert*` / `TwoQubitExactMin`) and the weaker `n = 2` demonstration
bound `pauliMoment4_two_ge` are deliberately omitted from `Challenge.lean` and `comparator.json`
to preserve strict separation from Paper 1 (`PALOMAR-2026-11-27-000019 v1`), while remaining
verified in `Audit.lean` (28 / 28).
-/

@[expose] public section

namespace FourQubitMagic.Challenge

open scoped Classical

/-! ### Section 1: Binary Vector Space `𝔽₂ⁿ` and `n`-Qubit Pauli Group -/

/-- Binary vector space `𝔽₂ⁿ = Fin n → ZMod 2`. -/
abbrev F2 (n : ℕ) := Fin n → ZMod 2

/-- Standard bilinear dot product on `𝔽₂ⁿ`. -/
def dot {n : ℕ} (x y : F2 n) : ZMod 2 := ∑ i : Fin n, x i * y i

/-- Integer sign character `(-1)^(x · y) ∈ {-1, 1}`. -/
def chi {n : ℕ} (x y : F2 n) : ℤ := if dot x y = 0 then 1 else -1

/-- `n`-qubit pure state vector `|ψ⟩ ∈ (ℂ²)^⊗n`, represented as `F2 n → ℂ`. -/
abbrev QState (n : ℕ) := F2 n → ℂ

/-- Hermitian inner product `⟨ψ | φ⟩ = ∑_x conj(ψ x) * φ x`. -/
def innerProd {n : ℕ} (ψ φ : QState n) : ℂ :=
  ∑ x : F2 n, star (ψ x) * φ x

/-- Unit-norm state condition `⟨ψ | ψ⟩ = 1`. -/
def IsUnitState {n : ℕ} (ψ : QState n) : Prop :=
  innerProd ψ ψ = 1

/-- Phase-space index `(a, b) ∈ 𝔽₂ⁿ × 𝔽₂ⁿ` labeling the Hermitian Pauli `P_{(a,b)} = i^(a·b) Z^b X^a`. -/
abbrev PauliIdx (n : ℕ) := F2 n × F2 n

/-- Symplectic inner product `ω((a, b), (a', b')) = a · b' + b · a' ∈ 𝔽₂`. -/
def symp {n : ℕ} (p q : PauliIdx n) : ZMod 2 :=
  dot p.1 q.2 + dot p.2 q.1

/-- Phase factor `i^{a·b}` ensuring `P_{(a,b)} = i^{a·b} Z^b X^a` is Hermitian and involutive. -/
def pauliPh {n : ℕ} (p : PauliIdx n) : ℂ :=
  if dot p.1 p.2 = 0 then 1 else Complex.I

/-- Action of the Hermitian involutive Pauli operator `P_{(a,b)}` on `ψ : QState n`. -/
def pauliApply {n : ℕ} (p : PauliIdx n) (ψ : QState n) : QState n :=
  fun x => pauliPh p * (chi p.2 x : ℂ) * ψ (x + p.1)

/-- Pauli composition phase `γ(p, q) ∈ {±1, ±i}` satisfying `P_p P_q = γ(p, q) P_{p+q}`. -/
def pauliPhase {n : ℕ} (p q : PauliIdx n) : ℂ :=
  pauliPh p * pauliPh q * (chi q.2 p.1 : ℂ) * star (pauliPh (p + q))

/-- Pauli 4th moment `F_n(ψ) = ∑_{p ∈ 𝔽₂²ⁿ} |⟨ψ | P_p | ψ⟩|⁴` of an `n`-qubit state `ψ`. -/
noncomputable def pauliMoment4 (n : ℕ) (ψ : QState n) : ℝ :=
  ∑ p : PauliIdx n, (Complex.normSq (innerProd ψ (pauliApply p ψ))) ^ 2

/-! ### Section 2: Symplectic Polar Spaces `W(2n-1, 2)`, Elliptic Quadrics, and Turán Primitives -/

/-- Sign-cube sum `S(σ) = ∑_{q ≠ 0} σ_q * (1/2 * ∑_{p ≠ 0, q} Re(γ(q, p)) σ_p σ_{q+p})`. -/
noncomputable def signCubeSum (n : ℕ) (σ : PauliIdx n → ℝ) : ℝ :=
  ∑ q ∈ Finset.univ.erase (0 : PauliIdx n),
    σ q * ((1 / 2 : ℝ) * ∑ p ∈ (Finset.univ.erase (0 : PauliIdx n)).erase q,
      (pauliPhase q p).re * σ p * σ (q + p))

/-- Canonical quadratic form `Q₀(a, b) = a · b` (`0` on real-symmetric Paulis, `1` on antisymmetric). -/
def quadForm0 {n : ℕ} (p : PauliIdx n) : ZMod 2 := dot p.1 p.2

/-- Shifted quadratic form `Q_c(p) = Q₀(p) + ω(c, p)`. -/
def quadForm {n : ℕ} (c p : PauliIdx n) : ZMod 2 := quadForm0 p + symp c p

/-- Commuting Pauli product phase bit `γ(p, q) = Q₀(p) Q₀(q) + p.1 · q.2 ∈ 𝔽₂`. -/
def gammaBit {n : ℕ} (p q : PauliIdx n) : ZMod 2 :=
  quadForm0 p * quadForm0 q + dot p.1 q.2

/-- Commuting Pauli product sign `(-1)^{γ(p, q)} ∈ {-1, 1}`. -/
def gammaSgn {n : ℕ} (p q : PauliIdx n) : ℤ :=
  if gammaBit p q = 0 then 1 else -1

/-- Valid `±1` sign assignment on `𝔽₂²ⁿ \ {0}` (with `s 0 = 0`). -/
def IsSignAssign {n : ℕ} (s : PauliIdx n → ℤ) : Prop :=
  s 0 = 0 ∧ ∀ p : PauliIdx n, p ≠ 0 → s p = 1 ∨ s p = -1

/-- Number of ordered commuting distinct pairs `(p, q)` in `S` frustrated by `s`. -/
def frustPairs {n : ℕ} (S : Finset (PauliIdx n)) (s : PauliIdx n → ℤ) : ℕ :=
  ((S ×ˢ S).filter fun pq =>
    pq.1 ≠ pq.2 ∧ symp pq.1 pq.2 = 0 ∧
    gammaSgn pq.1 pq.2 * s pq.1 * s pq.2 * s (pq.1 + pq.2) = -1).card

/-- Centers `c ∈ 𝔽₂²ⁿ` with `Q₀(c) = 1` indexing the elliptic quadrics `Q⁻(2n-1, 2)`. -/
def ellCenters (n : ℕ) : Finset (PauliIdx n) :=
  Finset.univ.filter fun c => quadForm0 c = 1

/-- Nonzero points of `𝔽₂²ⁿ \ {0}`. -/
def nzPts (n : ℕ) : Finset (PauliIdx n) :=
  Finset.univ.erase 0

/-- Elliptic quadric `Q_c⁻ = {p ≠ 0 | Q_c(p) = 0}`. -/
def Qminus {n : ℕ} (c : PauliIdx n) : Finset (PauliIdx n) :=
  (nzPts n).filter fun p => quadForm c p = 0

/-- Explicit 4-qubit spike sign assignment (`+1` on `{X^a}` and `{Z^b}`, `-1` elsewhere). -/
def spikeSign4 (p : PauliIdx 4) : ℤ :=
  if p = 0 then 0 else if p.1 = 0 ∨ p.2 = 0 then 1 else -1

/-- `r`-dimensional isotropic subspace `R ⊆ 𝔽₂⁸` (represented as a `Finset (PauliIdx 4)`). -/
def IsIsoSub (r : ℕ) (R : Finset (PauliIdx 4)) : Prop :=
  (0 : PauliIdx 4) ∈ R ∧ R.card = 2 ^ r ∧
  (∀ x ∈ R, ∀ y ∈ R, x + y ∈ R) ∧ (∀ x ∈ R, ∀ y ∈ R, symp x y = 0)

/-- Lagrangian (`4`-dimensional maximal isotropic subspace of `𝔽₂⁸`, cardinality `16`). -/
abbrev IsLagrangian (L : Finset (PauliIdx 4)) : Prop := IsIsoSub 4 L

/-- Ordered anticommuting pair count `A(Z) = ∑_{p ∈ Z} |{q ∈ Z : ω(p, q) = 1}|`. -/
def antiCount (Z : Finset (PauliIdx 4)) : ℕ :=
  ∑ p ∈ Z, (Z.filter fun q => symp p q = 1).card

/-! ============================================================================
### Pillar 1: Unconditional Four-Qubit Strict MUB Separation & Symplectic Turán
    (Theorem 1, Proposition 5.2 — 5 theorems)
============================================================================ -/

/-- [1] Main Unconditional Four-Qubit Strict MUB Separation Theorem:
    for EVERY normalized 4-qubit pure quantum state `|ψ⟩ ∈ (ℂ²)^⊗4`,
    `31 / 16 < pauliMoment4 4 ψ` (equivalently `M₂(|ψ⟩) < ln(256 / 31)`). -/
theorem pauliMoment4_four_gt_mub {ψ : QState 4} (hunit : IsUnitState ψ) :
    (31 / 16 : ℝ) < pauliMoment4 4 ψ := by
  sorry

/-- [2] Unconditional 4-qubit contextuality-bridge lower bound `193 / 100 ≤ pauliMoment4 4 ψ`. -/
theorem pauliMoment4_four_ge_193_100 {ψ : QState 4} (hunit : IsUnitState ψ) :
    (193 / 100 : ℝ) ≤ pauliMoment4 4 ψ := by
  sorry

/-- [3] Modular analytic + symplectic Turán reduction:
    `CD(W(7,2)) ≥ 1575` (`signCubeSum 4 σ ≤ 6615`) implies `31 / 16 < pauliMoment4 4 ψ`. -/
theorem pauliMoment4_four_gt_mub_of_contextuality_1575
    (hCD : ∀ σ : PauliIdx 4 → ℝ, σ 0 = 0 →
      (∀ p : PauliIdx 4, p ≠ 0 → σ p = 1 ∨ σ p = -1) → signCubeSum 4 σ ≤ 6615)
    {ψ : QState 4} (hunit : IsUnitState ψ) :
    (31 / 16 : ℝ) < pauliMoment4 4 ψ := by
  sorry

/-- [4] Modular contextuality-bridge reduction:
    `signCubeSum 4 σ ≤ 6615` implies `193 / 100 ≤ pauliMoment4 4 ψ`. -/
theorem pauliMoment4_four_of_contextuality_1575
    (hCD : ∀ σ : PauliIdx 4 → ℝ, σ 0 = 0 →
      (∀ p : PauliIdx 4, p ≠ 0 → σ p = 1 ∨ σ p = -1) → signCubeSum 4 σ ≤ 6615)
    {ψ : QState 4} (hunit : IsUnitState ψ) :
    (193 / 100 : ℝ) ≤ pauliMoment4 4 ψ := by
  sorry

/-- [5] Unified symplectic Turán thresholds on `𝔽₂⁸` (Proposition 5.2, `|Z| = 14..18`). -/
theorem symp_turan_unified (Z : Finset (PauliIdx 4)) :
    (Z.card = 14 → antiCount Z < 16 → ∃ L, IsLagrangian L ∧ 13 ≤ (Z ∩ L).card) ∧
    (Z.card = 15 → antiCount Z < 20 → ∃ L, IsLagrangian L ∧ 14 ≤ (Z ∩ L).card) ∧
    (Z.card = 16 → antiCount Z < 24 → ∃ L, IsLagrangian L ∧ 15 ≤ (Z ∩ L).card) ∧
    (Z.card = 17 → antiCount Z < 28 → ∃ L, IsLagrangian L ∧ 16 ≤ (Z ∩ L).card) ∧
    (Z.card = 18 → antiCount Z < 32 → False) := by
  sorry

/-! ============================================================================
### Pillar 2: Exact Four-Qubit Symplectic Contextuality Degrees
    (Theorem 2 — 4 theorems)
============================================================================ -/

/-- [6] Exact contextuality degree `CD(Q⁻(7,2)) = 315` for EVERY elliptic quadric (`c ∈ ellCenters 4`). -/
theorem cd_Qminus72_eq_315 {c : PauliIdx 4} (hc : c ∈ ellCenters 4) :
    (∀ s : PauliIdx 4 → ℤ, IsSignAssign s → 315 * 6 ≤ frustPairs (Qminus c) s) ∧
    (∃ s : PauliIdx 4 → ℤ, IsSignAssign s ∧ frustPairs (Qminus c) s = 315 * 6) := by
  sorry

/-- [7] Exact contextuality degree `CD(W(7,2)) = 1575` on the full 4-qubit symplectic polar space. -/
theorem cd_W72_eq_1575 :
    (∀ s : PauliIdx 4 → ℤ, IsSignAssign s → 1575 * 6 ≤ frustPairs (nzPts 4) s) ∧
    (∃ s : PauliIdx 4 → ℤ, IsSignAssign s ∧ frustPairs (nzPts 4) s = 1575 * 6) := by
  sorry

/-- [8] Exact 4-qubit sign-cube maximum `max_σ signCubeSum 4 σ = 6615`. -/
theorem signCubeSum_four_max_eq_6615 :
    (∀ σ : PauliIdx 4 → ℝ, σ 0 = 0 →
      (∀ p : PauliIdx 4, p ≠ 0 → σ p = 1 ∨ σ p = -1) → signCubeSum 4 σ ≤ 6615) ∧
    (∃ σ : PauliIdx 4 → ℝ, σ 0 = 0 ∧
      (∀ p : PauliIdx 4, p ≠ 0 → σ p = 1 ∨ σ p = -1) ∧ signCubeSum 4 σ = 6615) := by
  sorry

/-- [9] Simultaneous exact attainment on ALL 120 elliptic quadrics `Q⁻(7,2)` by `spikeSign4`. -/
theorem frustPairs_Qminus72_spikeSign4 {c : PauliIdx 4} (hc : c ∈ ellCenters 4) :
    frustPairs (Qminus c) spikeSign4 = 315 * 6 := by
  sorry

/-! ============================================================================
### Pillar 3: Universal All-`n ≥ 4` Symplectic Density Lift & Cocycle Homomorphism
    (Corollary 1, Lemma 6.1 — 4 theorems)
============================================================================ -/

/-- [10] Universal all-`n ≥ 4` symplectic frustration density lower bound `ρₙ ≥ 5 / 17`. -/
theorem frustPairs_ge_five_seventeenths {n : ℕ} (hn : 4 ≤ n)
    {s : PauliIdx n → ℤ} (hs : IsSignAssign s) :
    5 * ((2 ^ (2 * n) - 1) * (2 ^ (2 * n - 1) - 2)) ≤ 17 * frustPairs (nzPts n) s := by
  sorry

/-- [11] Universal all-`n ≥ 4` sign-cube ceiling `signCubeSum n σ ≤ (7 / 17) · 3 Lₙ`. -/
theorem signCubeSum_le_seven_seventeenths {n : ℕ} (hn : 4 ≤ n)
    (σ : PauliIdx n → ℝ) (h0 : σ 0 = 0)
    (hpm : ∀ p : PauliIdx n, p ≠ 0 → σ p = 1 ∨ σ p = -1) :
    signCubeSum n σ ≤
      (7 / 17 : ℝ) * (((2 : ℝ) ^ (2 * n) - 1) * ((2 : ℝ) ^ (2 * n - 1) - 2) / 2) := by
  sorry

/-- [12] All-`n` exact triangle-line cocycle identity (`ZMod 2` bit form, Lemma 6.1). -/
theorem general_n_triangle_line_bit {n : ℕ} (b₁ b₂ b₃ : PauliIdx n)
    (h12 : symp b₁ b₂ = 0) (h23 : symp b₂ b₃ = 0) (_h13 : symp b₁ b₃ = 0) :
    gammaBit b₁ b₂ + gammaBit b₂ b₃ + gammaBit b₁ b₃ = gammaBit (b₁ + b₂) (b₂ + b₃) := by
  sorry

/-- [13] All-`n` exact triangle-line cocycle identity (`±1` sign form, Lemma 6.1). -/
theorem general_n_triangle_line_homomorphism {n : ℕ} (b₁ b₂ b₃ : PauliIdx n)
    (h12 : symp b₁ b₂ = 0) (h23 : symp b₂ b₃ = 0) (h13 : symp b₁ b₃ = 0) :
    gammaSgn b₁ b₂ * gammaSgn b₂ b₃ * gammaSgn b₁ b₃ = gammaSgn (b₁ + b₂) (b₂ + b₃) := by
  sorry

/-! ============================================================================
### Pillar 4: General Pure-State Welch Separation, Kramers Stability & Bridge
    (Theorem 3 — 5 theorems)
============================================================================ -/

/-- [14] Universal quantitative Welch separation `Fₙ ≥ 2d/(d+1) + 16(d-1)/(d⁴(d+1)³)` (`n = 2` or `n ≥ 4`). -/
theorem pauliMoment4_ge_welch_add_universal {n : ℕ} (hn : n = 2 ∨ 4 ≤ n)
    {ψ : QState n} (hunit : IsUnitState ψ) :
    let d : ℝ := (2 : ℝ) ^ n
    pauliMoment4 n ψ ≥ 2 * d / (d + 1) + 16 * (d - 1) / (d ^ 4 * (d + 1) ^ 3) := by
  sorry

/-- [15] Strict Welch separation `2 d / (d + 1) < pauliMoment4 n ψ` for all `n = 2` or `n ≥ 4`. -/
theorem pauliMoment4_gt_welch {n : ℕ} (hn : n = 2 ∨ 4 ≤ n)
    {ψ : QState n} (hunit : IsUnitState ψ) :
    2 * (2 : ℝ) ^ n / ((2 : ℝ) ^ n + 1) < pauliMoment4 n ψ := by
  sorry

/-- [16] Non-existence of `n`-qubit Pauli-covariant SIC-POVM fiducial states for all `n = 2` or `n ≥ 4`. -/
theorem no_pauli_sic_all {n : ℕ} (hn : n = 2 ∨ 4 ≤ n)
    {ψ : QState n} (hunit : IsUnitState ψ) :
    ¬ (∀ p : PauliIdx n, p ≠ 0 →
        Complex.normSq (innerProd ψ (pauliApply p ψ)) = 1 / ((2 : ℝ) ^ n + 1)) := by
  sorry

/-- [17] Kramers elliptic-quadric stability bound `32 / 17 + 33 / 10000 ≤ pauliMoment4 4 ψ`. -/
theorem pauliMoment4_four_ge_kramers {ψ : QState 4} (hunit : IsUnitState ψ) :
    (32 / 17 : ℝ) + 33 / 10000 ≤ pauliMoment4 4 ψ := by
  sorry

/-- [18] General-`n ≥ 2` contextuality-to-magic bridge inequality (Theorem 3(iii)). -/
theorem pauliMoment4_contextuality_bridge {n : ℕ} (hn : 2 ≤ n)
    {Smax y0 : ℝ}
    (hCD : ∀ σ : PauliIdx n → ℝ, σ 0 = 0 →
      (∀ p : PauliIdx n, p ≠ 0 → σ p = 1 ∨ σ p = -1) → signCubeSum n σ ≤ Smax)
    (hy0_nn : 0 ≤ y0) (hy0_le_d : y0 ≤ (2 : ℝ) ^ n)
    (hgap : let d : ℝ := (2 : ℝ) ^ n
      ((d + 1) * Real.sqrt (d + 1) / (2 * d)) *
        ((3 / 2 : ℝ) * d * y0 ^ 2 + y0 ^ 3 - (3 / (4 * d)) * y0 ^ 4) ≤
      (d ^ 2 - 1) * ((d / 2 - 1) * Real.sqrt (d + 1)) - Smax)
    (hD2_lt : y0 ^ 2 / (2 : ℝ) ^ n < 2 * ((2 : ℝ) ^ n - 1))
    {ψ : QState n} (hunit : IsUnitState ψ) :
    let d : ℝ := (2 : ℝ) ^ n
    let L : ℝ := (d - 1) * Real.sqrt (d + 1) - (Real.sqrt (d + 1) / 2) * (y0 ^ 2 / d)
    1 + (d - 1) ^ 3 / L ^ 2 ≤ pauliMoment4 n ψ := by
  sorry

end FourQubitMagic.Challenge
