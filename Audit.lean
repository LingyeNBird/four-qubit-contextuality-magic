module

import FourQubitMagic

/-!
# Axiom Audit for Unconditional Four-Qubit Magic Separation & Exact Contextuality Degrees

Verifies that all 28 headline declarations depend ONLY on the three standard Lean 4 / Mathlib
axioms (`propext`, `Classical.choice`, `Quot.sound`) — zero `sorryAx`, zero `Lean.ofReduceBool`.
-/

-- General pure-state lower bounds & contextuality bridge
#print axioms FourQubitMagic.pauliMoment4_ge_welch_add_universal
#print axioms FourQubitMagic.pauliMoment4_gt_welch
#print axioms FourQubitMagic.no_pauli_sic_all
#print axioms FourQubitMagic.pauliMoment4_two_ge
#print axioms FourQubitMagic.pauliMoment4_four_ge_kramers
#print axioms FourQubitMagic.pauliMoment4_contextuality_bridge
#print axioms FourQubitMagic.pauliMoment4_four_of_contextuality_1575

-- Four-qubit spectral / Turan & unconditional strict MUB separation (F_4 > 31/16)
#print axioms FourQubitMagic.FourQubitMUB.symp_turan_unified
#print axioms FourQubitMagic.FourQubitMUB.mainTree_valid
#print axioms FourQubitMagic.pauliMoment4_four_gt_mub_of_contextuality_1575
#print axioms FourQubitMagic.signCubeSum_four_le_6615
#print axioms FourQubitMagic.pauliMoment4_four_ge_193_100
#print axioms FourQubitMagic.pauliMoment4_four_gt_mub

-- Exact contextuality degrees CD(Q^-(7,2)) = 315 & CD(W(7,2)) = 1575
#print axioms FourQubitMagic.frustPairs_Qminus72_ge_315
#print axioms FourQubitMagic.frustPairs_W72_ge_1575
#print axioms FourQubitMagic.frustPairs_Qminus72_spikeSign4
#print axioms FourQubitMagic.cd_Qminus72_eq_315
#print axioms FourQubitMagic.cd_W72_eq_1575
#print axioms FourQubitMagic.signCubeSum_four_max_eq_6615

-- Universal all-n >= 4 symplectic lift (rho_n >= 5/17)
#print axioms FourQubitMagic.GeneralContextualityLift.general_n_triangle_line_bit
#print axioms FourQubitMagic.GeneralContextualityLift.general_n_triangle_line_homomorphism
#print axioms FourQubitMagic.frustPairs_ge_five_seventeenths
#print axioms FourQubitMagic.signCubeSum_le_seven_seventeenths

-- Methodology calibration appendix: direct GNW t=8 Hermitian-SOS proof of F_2^* = 7/4
#print axioms FourQubitMagic.TwoQubitExactCert.symIdxTables_valid
#print axioms FourQubitMagic.TwoQubitExactCert.allBlocks_valid
#print axioms FourQubitMagic.TwoQubitExactCert.cert_matches_target
#print axioms FourQubitMagic.pauliMoment4_two_ge_seven_fourths
#print axioms FourQubitMagic.pauliMoment4_two_min_eq_seven_fourths
