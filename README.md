# Unconditional Four-Qubit Magic Separation Beyond the MUB Bound and Exact Symplectic Contextuality Degrees of $W(7,2)$ and $\mathcal{Q}^-(7,2)$

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25185609.svg)](https://doi.org/10.5281/zenodo.25185609)
[![Lean 4](https://img.shields.io/badge/Lean%204-v4.36.0%20%2B%20Mathlib4-blue)](lean-toolchain)
[![Axiom Audit](https://img.shields.io/badge/Audit-28%2F28%20Pure%20Kernel%20(0%20sorry)-brightgreen)](Audit.lean)
[![Paper PDF](https://img.shields.io/badge/Paper-main.pdf%20(27%20pp.)-orange)](paper/main.pdf)

Standalone archival manuscript and pure-kernel **Lean 4** (`v4.36.0` + Mathlib4) formalization establishing unconditional strict separation of all four-qubit pure quantum states beyond the mutually unbiased bases (MUB) fourth Pauli-moment bound, the first pure-kernel formalization of the exact four-qubit symplectic contextuality degrees $\mathrm{CD}(\mathcal{Q}^-(7,2)) = 315$ and $\mathrm{CD}(W(7,2)) = 1575$, and a universal all-$n \ge 4$ symplectic frustration density lift $\rho_n \ge 5/17$.

> **Manuscript**: [`paper/main.pdf`](paper/main.pdf) (27 pages, compiled from [`paper/main.tex`](paper/main.tex) and [`paper/references.bib`](paper/references.bib)).

---

## Series Context (Open Quantum Problems E28)

This repository is the **third** installment in a machine-checked research series on [Open Quantum Problems E28](https://openquantumproblems.com/p/E28) (*Maximal stabilizer Rényi entropy without a Weyl–Heisenberg SIC*):

| Paper | Repository / Scope | Zenodo Concept DOI | Palomar Registry |
| :--- | :--- | :--- | :--- |
| **Paper 1** | [`two-qubit-maximal-magic`](https://github.com/LingyeNBird/two-qubit-maximal-magic) — First proof of $F_2^* = 7/4$ via $\mathrm{SO}(6)$ geometry & equivariant SOS | `10.5281/zenodo.24565157` | `PALOMAR-2026-11-27-000019 v1` |
| **Paper 2** | [`multi-qubit-mub-nonexistence`](https://github.com/LingyeNBird/multi-qubit-mub-nonexistence) — Non-existence of Pauli-covariant MUB fiducials & Alltop phase functions on $\mathbb{F}_2^n$ ($n \ge 2$) | `10.5281/zenodo.24566133` | `PALOMAR-2026-11-27-000023 v1` |
| **Paper 3 (this repo)** | [`four-qubit-contextuality-magic`](https://github.com/LingyeNBird/four-qubit-contextuality-magic) — Unconditional $F_4 > 31/16$ on all of $\mathbb{CP}^{15}$, exact $\mathrm{CD}(\mathcal{Q}^-(7,2)) = 315$ & $\mathrm{CD}(W(7,2)) = 1575$, all-$n \ge 4$ lift $\rho_n \ge 5/17$ | `10.5281/zenodo.25185609` | *(pending registration)* |
| **Paper 4** | [`asymptotic-multiqubit-magic`](https://github.com/LingyeNBird/asymptotic-multiqubit-magic) — General-$n$ asymptotic magic, structural barriers, and Pauli-slicing renormalization ($\frac{17}{8} > 2$ gaps) | `10.5281/zenodo.24650668` | *(verification in progress)* |

---

## Main Formalized Results

All **28** top-level declarations in [`Audit.lean`](Audit.lean) compile with **zero `sorry`**, **zero `native_decide`**, and depend solely on Lean's three standard axioms `[propext, Classical.choice, Quot.sound]` (with `TwoQubitExactCert.symIdxTables_valid` depending on zero axioms).

1. **Unconditional Four-Qubit Strict MUB Separation (`pauliMoment4_four_gt_mub`, `pauliMoment4_four_ge_193_100`)**:
   For **every** normalized 4-qubit pure state $|\psi\rangle \in (\mathbb{C}^2)^{\otimes 4}$ (with no Pauli-MUB or symmetry restriction),
   $$F_4(|\psi\rangle) = \sum_{P \in \mathcal{P}_4} |\langle\psi|P|\psi\rangle|^4 > \frac{31}{16} = 1.9375, \qquad M_2(|\psi\rangle) < \ln\!\left(\frac{256}{31}\right),$$
   strictly ruling out the $n = 4$ Weyl–Heisenberg MUB bound of Liu–Low–Yin (2026) across all of $\mathbb{CP}^{15}$. The contextuality-to-magic bridge alone also yields the unconditional explicit lower bound $F_4(|\psi\rangle) \ge \frac{193}{100} = 1.93$.

2. **Exact Four-Qubit Symplectic Contextuality Degrees (`cd_Qminus72_eq_315`, `cd_W72_eq_1575`, `signCubeSum_four_max_eq_6615`)**:
   $$\mathrm{CD}(\mathcal{Q}^-(7,2)) = 315, \qquad \mathrm{CD}(W(7,2)) = 1575, \qquad \max_{\sigma:\,\mathbb{F}_2^8\setminus\{0\}\to\{\pm 1\}} \mathrm{signCubeSum}_4(\sigma) = 6615,$$
   matching the heuristic upper bounds of Muller et al. (*J. Phys. A* **58**, 2025) and providing the first **pure-kernel proof-assistant formalization** of the elliptic quadric and full 4-qubit polar space values (complementing the Lean 4 + SAT/DRAT proof of the *hyperbolic* quadric $\mathrm{CD}(\mathcal{Q}^+(7,2)) = 315$ by Li–Gupta–Ganesh, `arXiv:2610.26465`, and the independent C/Python computer-assisted preprint of Brent W. Jonah, Oct 2026).

3. **Universal All-$n \ge 4$ Symplectic Density Lift (`frustPairs_ge_five_seventeenths`, `signCubeSum_le_seven_seventeenths`)**:
   By exact double counting over all hyperbolic-pair $W(2n-1, 2) \subset W(2n+1, 2)$ symplectic embeddings,
   $$\rho_n := \frac{\mathrm{CD}(W(2n-1, 2))}{L(W(2n-1, 2))} \ge \frac{5}{17} \approx 0.294118 \qquad (\forall\, n \ge 4),$$
   strictly improving the doily-embedding density $1/5$ by a factor of $25/17$ for every $n \ge 4$.

4. **General Pure-State Foundations (`pauliMoment4_gt_welch`, `no_pauli_sic_all`, `pauliMoment4_contextuality_bridge`, `pauliMoment4_spike_eq`)**:
   Universal strict separation above the Welch bound $F_n(|\psi\rangle) > \frac{2d}{d+1}$ and elementary Pauli-SIC non-existence for every $n \in \{2\} \cup \{4, 5, \dots\}$ (excluding the $n = 3$ Hoggar SIC), the general contextuality-to-magic bridge inequality, and the exact $n$-qubit spike-family Pauli fourth moment.

5. **Methodology Calibration Appendix (`pauliMoment4_two_min_eq_seven_fourths`)**:
   Independent direct degree-8 Hermitian Gross–Nezami–Walter (GNW) $t = 8$ moment-matrix SOS certificate for $F_2^* = 7/4$ on $\mathbb{C}^4$ via a 6-block $\mathrm{Diag}_{32} \rtimes S_4$ decomposition (independent of the earlier $\mathrm{SO}(6)$ proof in Paper 1, `10.5281/zenodo.24565157`).

---

## Repository Layout

The Lean library comprises **41 files** (**38,151 lines** total: 39 submodules under `FourQubitMagic/`, the root `FourQubitMagic.lean`, and `Audit.lean`).

| Path | Role |
| :--- | :--- |
| [`paper/main.tex`](paper/main.tex), [`paper/references.bib`](paper/references.bib), [`paper/main.pdf`](paper/main.pdf) | Standalone 27-page academic manuscript with 5 native TikZ/pgfplots figures and 6 tables |
| [`Audit.lean`](Audit.lean) | Axiom audit of all 28 top-level theorems and certified data invariants |
| `FourQubitMagic/Basic.lean`, `PauliGroup.lean`, `SpikeFamily.lean`, `GeneralLowerBound.lean` | Core $n$-qubit Pauli algebra, spike family, universal Welch separation, and contextuality-to-magic bridge |
| `FourQubitMagic/FourQubitContextualityCore.lean`, `FourQubitCDCertEngine.lean`, `FourQubitCDCerts{1..6,}.lean`, `FourQubitSpectralAndTuran.lean`, `FourQubitContextualityMUB.lean` | Canonical $\mathcal{Q}(6,2) \sqcup B_{56}$ split, 42 integer-Cholesky spectral certificates (`sp42Certs`), $K_{19}$ Turán lower bound, and 174-leaf `mainTree` proving $\mathrm{CD}(\mathcal{Q}^-(7,2)) \ge 315$ |
| `FourQubitMagic/FourQubitQminus52.lean`, `FourQubitW52DPLL*.lean`, `FourQubitW52Orbit{0,1,2}*.lean`, `FourQubitUnconditionalMUB.lean` | Quartic polynomial bounds, $\mathrm{Sp}(6,2)$ 3-orbit reduction, bitvector SIMD DPLL proof trees, and the unconditional proof of $F_4 > 31/16$ |
| `FourQubitMagic/FourQubitCDExact.lean`, `GeneralContextualityLift.lean` | Explicit `spikeSign4` attainment of `315` / `1575` / `6615` and the all-$n \ge 4$ hyperbolic-pair lift $\rho_n \ge 5/17$ |
| `FourQubitMagic/TwoQubitExactCert*.lean`, `TwoQubitExactMin.lean` | Methodology Calibration Appendix: direct Hermitian GNW $t = 8$ SOS re-proof of $F_2^* = 7/4$ |
| [`scripts/safe_build_ordered.py`](scripts/safe_build_ordered.py) | Low-memory single-core topological Lean 4 builder & axiom auditor (with `/proc` RSS cap) |
| [`scripts/verify_claims.py`](scripts/verify_claims.py) | Zero-dependency Python 3 consistency verifier (exact arithmetic + Lean hygiene + paper cross-audit) |
| [`scripts/verify_Qminus72_spectral_and_spike.c`](scripts/verify_Qminus72_spectral_and_spike.c) | Independent ANSI C99 numerical verifier for $W(7,2)$, $\mathcal{Q}^-(7,2)$, `spikeSign4`, and Jacobi spectrum $\{+9^{14}, -3^{42}\}$ |

---

## Verification & Reproduction

### 1. Safe Low-Memory Lean 4 Verification (15 GB RAM / WSL2)

Do **not** run unbounded parallel `lake build` on memory-constrained machines (several certificate modules peak near 4–7 GB RSS individually). Use [`scripts/safe_build_ordered.py`](scripts/safe_build_ordered.py) to run strictly one module at a time on a single CPU core with an 8 GB RSS cap:

```bash
# Inspect the verified 40-module topological build order
python3 scripts/safe_build_ordered.py --list

# Run the single-threaded pure-kernel axiom audit (uses cached .olean files)
python3 scripts/safe_build_ordered.py --audit

# Full from-scratch sequential rebuild + axiom audit (single core, 8192 MB RSS cap)
python3 scripts/safe_build_ordered.py --all --audit
```

Or run the axiom audit directly:

```bash
taskset -c 0 lake env lean -M 8192 -j 1 Audit.lean
```

### 2. Independent Arithmetic, Hygiene, and Paper Cross-Audit

```bash
# Exact rational identities, Lean hygiene, 28/28 Audit.lean <-> paper/main.tex cross-check, BibTeX resolution
python3 scripts/verify_claims.py

# Independent C99 combinatorial & spectral check of W(7,2), Q^-(7,2), spikeSign4, and {+9^14, -3^42}
gcc -O3 -Wall -Wextra -o /tmp/verify_Qminus72 scripts/verify_Qminus72_spectral_and_spike.c -lm
/tmp/verify_Qminus72
rm -f /tmp/verify_Qminus72
```

### 3. Recompiling the Manuscript

```bash
cd paper && tectonic -X compile main.tex
```

---

## Author & AI Transparency

**Author**: Zhaoting Ye (Independent Researcher, ORCID [`0009-0006-8457-0482`](https://orcid.org/0009-0006-8457-0482), `lingyenbird@qq.com`).

In the interest of transparency, the mathematical exploration, Lean 4 formalization engineering, certificate search, and manuscript preparation for this work were conducted with substantial assistance from **Gemini 4 Neon** and **Claude Opus 5.5** within **Google Antigravity**. All mathematical claims and theorem statements reported in this repository are independently guaranteed by the **Lean 4** pure kernel (`Audit.lean`, zero `sorry`, zero `native_decide`), not by the AI assistants.
