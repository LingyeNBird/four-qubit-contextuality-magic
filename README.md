# Unconditional Four-Qubit Magic Separation Beyond the MUB Bound and Exact Symplectic Contextuality Degrees of $W(7,2)$ and $\mathcal{Q}^-(7,2)$

Pure-kernel **Lean 4** (`v4.36.0` + Mathlib4) formalization proving:

1. **Unconditional Four-Qubit Strict MUB Separation (`pauliMoment4_four_gt_mub`)**: For **every** normalized 4-qubit pure quantum state $|\psi\rangle \in (\mathbb{C}^2)^{\otimes 4}$,
   $$F_4(|\psi\rangle) = \sum_{P \in \mathcal{P}_4} |\langle\psi|P|\psi\rangle|^4 > \frac{31}{16} = 1.9375,$$
   equivalently $M_2(|\psi\rangle) < \ln(256/31)$ strictly across all of $\mathbb{CP}^{15}$ (strictly refuting Liu–Low–Yin's conjectured $n = 4$ WH-MUB value for arbitrary pure states, not merely Pauli-MUB fiducials).
2. **Exact Four-Qubit Symplectic Contextuality Degrees (`cd_Qminus72_eq_315`, `cd_W72_eq_1575`, `signCubeSum_four_max_eq_6615`)**:
   $$\mathrm{CD}(\mathcal{Q}^-(7,2)) = 315, \qquad \mathrm{CD}(W(7,2)) = 1575, \qquad \max_\sigma \mathrm{signCubeSum}_4(\sigma) = 6615.$$
3. **Universal All-$n \ge 4$ Symplectic Density Lift (`frustPairs_ge_five_seventeenths`, `signCubeSum_le_seven_seventeenths`)**:
   $$\rho_n \ge \frac{5}{17} \qquad (\forall\, n \ge 4).$$
4. **General Pure-State Foundations (`pauliMoment4_gt_welch`, `no_pauli_sic_all`, `pauliMoment4_contextuality_bridge`)**: Universal strict separation above the Welch bound, elementary Pauli-SIC non-existence, and the contextuality-to-magic bridge.
5. **Methodology Calibration Appendix (`pauliMoment4_two_min_eq_seven_fourths`)**: Independent direct degree-8 Hermitian GNW $t = 8$ moment-matrix SOS proof of $F_2^* = 7/4$ on $\mathbb{C}^4$ (independent of the earlier $\mathrm{SO}(6)$ proof in [`two-qubit-maximal-magic`](https://github.com/LingyeNBird/two-qubit-maximal-magic), `PALOMAR-2026-11-27-000019 v1`).

All **28** audited declarations in [`Audit.lean`](Audit.lean) have **zero `sorry`**, **zero `native_decide`**, and depend solely on the three standard Lean axioms `[propext, Classical.choice, Quot.sound]`.

## Safe Low-Memory Verification (15 GB RAM / WSL2)

Do **not** run unbounded parallel `lake build` on memory-constrained machines. Build strictly one module at a time capped to 2 cores and 8 GB RSS:

```bash
python3 idea/safe_build_ordered.py FourQubitMagic.Basic FourQubitMagic.PauliGroup ...
lake env lean -M 8192 -j 1 Audit.lean
```

See [`PAPER_HANDOFF.md`](PAPER_HANDOFF.md) for the complete module inventory, prior-work citation checklist, and manuscript-writing guidelines.
