# Paper Handoff Dossier — Paper I (Four-Qubit Unconditional MUB Separation & Exact Contextuality Degrees)

> **Purpose:** Clean, self-contained handoff briefing for writing the standalone manuscript (`paper/main.tex` / `paper/main.pdf`) and curated companion verification scripts for this repository (`FourQubitMagic`, 39 Lean submodules + root + `Audit.lean`, 38,151 lines, **28 / 28** audited pure-kernel theorems).

---

## 1. Position in the Author's E28 Quartet (CRITICAL — Avoid Overlap!)

This repository is **Paper 3** in the author's Open Quantum Problem E28 series by **Zhaoting Ye** (Independent Researcher; ORCID `0009-0006-8457-0482`; email `lingyenbird@qq.com`):

1. **Already published — Paper 1 (`two-qubit-maximal-magic`)**:
   - GitHub: `https://github.com/LingyeNBird/two-qubit-maximal-magic`
   - Zenodo Concept DOI: `https://doi.org/10.5281/zenodo.24565157` (`v1.2`: `10.5281/zenodo.24569440`)
   - Palomar Registry: `PALOMAR-2026-11-27-000019 v1` (`https://palomar-registry.org/entry?id=PALOMAR-2026-11-27-000019&version=1`)
   - Open Quantum Problems E28: `https://openquantumproblems.com/p/E28` (merged via Issue `#26`)
   - **Already proved**: Sharp $n = 2$ bound $M_\alpha \le \frac{1}{1-\alpha}\ln((1+3\cdot 4^{1-\alpha})/4)$ ($\forall \alpha \ge 2$, including $F_2^* = 7/4$), all 480 maximizers, single Clifford orbit = 5-MUB fiducials, exact 192 / 288 Wootters concurrence split via $\mathrm{SU}(4) \cong \mathrm{Spin}(6)$ and degree-8 $B_6^+$-equivariant SOS.
2. **Already published — Paper 2 (`multi-qubit-mub-nonexistence`)**:
   - GitHub: `https://github.com/LingyeNBird/multi-qubit-mub-nonexistence`
   - Zenodo Concept DOI: `https://doi.org/10.5281/zenodo.24566133` (`v1.1`: `10.5281/zenodo.24569443`)
   - Palomar Registry: `PALOMAR-2026-11-27-000023 v1` (`https://palomar-registry.org/entry?id=PALOMAR-2026-11-27-000023&version=1`)
   - **Already proved**: Non-existence of Alltop functions & unrestricted $n$-qubit Pauli-covariant MUB fiducials for all $n \ge 3$ (resolving Damski et al. `arXiv:2603.15550` Conjecture 1), phase-state $U^3$ strict bound, strong odd-$n$ two-valued obstruction, and spike+uniform family (`hoggar_sic_three`, `four_qubit_spike_bound`: $F_4 < 2.150521$).
3. **THIS REPOSITORY — Paper 3 (`four-qubit-contextuality-magic`)**:
   - **Main headline breakthroughs** (ALL 100% Lean-verified Tier A!):
     - Unconditional strict MUB separation on ALL of $\mathbb{CP}^{15}$: $\forall |\psi\rangle \in (\mathbb{C}^2)^{\otimes 4},\; F_4(|\psi\rangle) > 31/16$ (`pauliMoment4_four_gt_mub`), plus contextuality bridge bound $F_4 \ge 193/100$ (`pauliMoment4_four_ge_193_100`).
     - Exact 4-qubit symplectic contextuality degrees: $\mathrm{CD}(\mathcal{Q}^-(7,2)) = 315$ (`cd_Qminus72_eq_315`), $\mathrm{CD}(W(7,2)) = 1575$ (`cd_W72_eq_1575`), and $\max_\sigma \mathrm{signCubeSum}_4(\sigma) = 6615$ (`signCubeSum_four_max_eq_6615`).
     - Universal all-$n \ge 4$ symplectic lift: $\rho_n \ge 5/17$ (`frustPairs_ge_five_seventeenths`, `signCubeSum_le_seven_seventeenths`).
     - General pure-state Welch separation (`pauliMoment4_gt_welch`, `no_pauli_sic_all`) & contextuality-to-magic bridge (`pauliMoment4_contextuality_bridge`).
4. **Companion future repository — Paper 4 (`asymptotic-multiqubit-magic`)**:
   - General-$n$ asymptotic scaling $1 - 2\rho_n = \Theta(2^{-n/2})$, twin-star complex/real Pauli-SIC classifications, Clifford-PPT/SDP barriers, and Pauli-slicing renormalization ($\frac{17}{8} > 2$ constant gaps).

---

## 2. Four Mandatory Guardrails for Manuscript Writing

1. **DO NOT put "Exact Two-Qubit Maximal Magic ($F_2^* = 7/4$)" in the paper title!**
   - `TwoQubitExactCert.lean` + `TwoQubitExactMin.lean` prove $F_2^* = 7/4$ by a **completely independent method** (direct Hermitian degree-8 GNW $t=8$ moment-matrix SOS on $\mathbb{C}^4$, without $\mathrm{SO}(6)$ geometry).
   - Frame it strictly as a **Methodology Calibration Appendix / Short Verification Section** explicitly citing Paper 1 (`10.5281/zenodo.24565157` / `PALOMAR-2026-11-27-000019 v1`), NOT as a first proof of the two-qubit conjecture.
   - *(Note: when later preparing Palomar Registry `comparator.json` for this repo, omit `TwoQubitExactMin` from `comparator.json` or handle provenance carefully so `result_origin: original` remains 100% clean.)*
2. **MANDATORY Literature Verification on Contextuality Degrees (`W(7,2)`, `Q^-(7,2)`, `Q^+(7,2)`)!**
   - Before writing a single priority claim about `315` and `1575`, fetch and verify the exact arXiv / published papers by **Axel Muller, Metod Saniga, Alain Giorgetti, Frédéric Holweck, Henri de Boutray** on multi-qubit symplectic polar spaces $W(2N-1,2)$ and quadrics $\mathcal{Q}^\pm(2N-1,2)$ (note especially the distinction between hyperbolic $\mathcal{Q}^+(7,2)$ vs elliptic $\mathcal{Q}^-(7,2)$ vs full space $W(7,2)$, and SAT-solver conjectures/upper bounds vs unconditional formal proofs!).
   - Verify EVERY DOI, arXiv ID, and author full name live via arXiv/Crossref API (remember: Liu–Low–Yin 2026 DOI is `10.1088/2058-9565/ae3028`, Damski et al. `arXiv:2603.15550` third author is `Diego Ponterio`).
3. **Publishing Target & Tone**:
   - The author is **not** targeting traditional journals or arXiv; this work is prepared for **GitHub + Zenodo DOI + Open Quantum Problems E28 + Palomar Registry**.
   - Keep prose sober, rigorous, zero hype, with a transparent **Author & AI Transparency Statement** (credits Zhaoting Ye as author/maintainer; honestly discloses AI assistance with `Gemini 4 Neon` and `Claude Opus 5.5` in `Google Antigravity`; states mathematical validity rests on Lean 4's pure kernel).
   - Recommended Palomar `classification.arxiv`: `["quant-ph", "math.CO", "cs.LO"]`.
4. **Low-Memory Build Safety (15 GB RAM WSL2)**:
   - NEVER run unconstrained parallel `lake build`! Always compile single modules sequentially via `python3 idea/safe_build_ordered.py <Module>` (`taskset -c 0`, 8192 MB PGID RSS cap) and audit via `lake env lean -M 8192 -j 1 Audit.lean`.
   - `FourQubitW52Orbit0` (split into `Orbit0`, `Orbit0Hits1/2/3`, `Orbit0Hits`, `Orbit0K5`) and `TwoQubitExactCert` (split into `Data`, `Phi01/23/45`, `Cert`) are losslessly factored so **every single module compiles strictly below 8 GiB RAM** (maximum peak RSS across all 40 modules: `7,943.5 MB` on `FourQubitW52Orbit1b`).
   - Note: `idea/` is gitignored and holds a complete local copy of all original discovery C/Python scripts and notes; promote any clean standalone verification scripts referenced by the manuscript into a tracked `scripts/` folder.
   - Lean 4.36 `module` migration + Palomar files (`Challenge.lean`, `Solution.lean`, `comparator.json`, `formalization.yaml`) will be performed in a separate dedicated round AFTER the manuscript is finalized.

---

## 3. Machine-Verified Theorem Inventory (28 / 28 in `Audit.lean`)

- **General lower bounds & contextuality bridge (`GeneralLowerBound.lean`)**: `pauliMoment4_ge_welch_add_universal`, `pauliMoment4_gt_welch`, `no_pauli_sic_all`, `pauliMoment4_two_ge`, `pauliMoment4_four_ge_kramers`, `pauliMoment4_contextuality_bridge`, `pauliMoment4_four_of_contextuality_1575`.
- **4-qubit spectral/Turán & unconditional MUB separation (`FourQubitSpectralAndTuran.lean`, `FourQubitContextualityMUB.lean`, `FourQubitUnconditionalMUB.lean`)**: `FourQubitMUB.symp_turan_unified`, `FourQubitMUB.mainTree_valid`, `pauliMoment4_four_gt_mub_of_contextuality_1575`, `signCubeSum_four_le_6615`, `pauliMoment4_four_ge_193_100`, `pauliMoment4_four_gt_mub`.
- **Exact contextuality degrees (`FourQubitCDExact.lean` + `FourQubitContextualityCore`, `FourQubitCDCertEngine`, `FourQubitCDCerts*`, `FourQubitQminus52`, `FourQubitW52*`)**: `frustPairs_Qminus72_ge_315`, `frustPairs_W72_ge_1575`, `frustPairs_Qminus72_spikeSign4`, `cd_Qminus72_eq_315`, `cd_W72_eq_1575`, `signCubeSum_four_max_eq_6615`.
- **All-$n \ge 4$ symplectic lift (`GeneralContextualityLift.lean`)**: `general_n_triangle_line_bit`, `general_n_triangle_line_homomorphism`, `frustPairs_ge_five_seventeenths`, `signCubeSum_le_seven_seventeenths`.
- **Calibration appendix (`TwoQubitExactCert.lean`, `TwoQubitExactMin.lean`)**: `symIdxTables_valid`, `allBlocks_valid`, `cert_matches_target`, `pauliMoment4_two_ge_seven_fourths`, `pauliMoment4_two_min_eq_seven_fourths`.
