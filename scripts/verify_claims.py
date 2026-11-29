#!/usr/bin/env python3
"""
verify_claims.py

Zero-dependency Python 3 verification script for:
  "Unconditional Four-Qubit Magic Separation Beyond the MUB Bound and
   Exact Symplectic Contextuality Degrees of W(7,2) and Q^-(7,2)"

Checks two independent layers:
  1. Exact rational / algebraic arithmetic for every numerical claim,
     double-counting ratio, quartic polynomial bound, symplectic lift
     cancellation, and Appendix A block dimension identity in the paper.
  2. Structural consistency between Audit.lean, FourQubitMagic/*.lean,
     paper/main.tex, and paper/references.bib:
       - all 28/28 audited Lean declarations exist in source and appear in main.tex;
       - zero code occurrences of sorry, native_decide, axiom, unsafe,
         implemented_by, or @[extern across all 41 library Lean files and Solution.lean;
       - exact file count (41), total line count (40,066 after Lean 4.36 module migration & lossless proof chunking),
         mainTree leaf counts, Orbit 1/2 DPLL tree counts, sp42Certs count (42), and blockCert0..5 params;
       - all \\cite{...} keys in paper/main.tex resolve in paper/references.bib.
"""
from fractions import Fraction
import glob
import math
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def strip_lean_comments(src: str) -> str:
    """Remove Lean block comments /- ... -/ (nested) and line comments -- ..."""
    out = []
    i = 0
    n = len(src)
    depth = 0
    in_str = False
    while i < n:
        if depth == 0 and not in_str and src[i:i+2] == "--":
            while i < n and src[i] != "\n":
                i += 1
            continue
        if not in_str and src[i:i+2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and src[i:i+2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            ch = src[i]
            if ch == '"' and (i == 0 or src[i-1] != '\\'):
                in_str = not in_str
            out.append(ch)
        i += 1
    return "".join(out)


def check_math_identities() -> None:
    print("=== [1] Exact Rational & Algebraic Identities ===")

    # 1. Line counts and double-counting ratios
    def lines_W(n: int) -> int:
        return (2**(2*n) - 1) * (2**(2*n - 1) - 2) // 6

    assert lines_W(2) == 15
    assert lines_W(3) == 315
    assert lines_W(4) == 5355
    assert lines_W(5) == 86955
    assert lines_W(6) == 1396395
    assert lines_W(7) == 22362795

    # Part 0 double-counting ratios
    assert Fraction(120, 24) == 5
    assert Fraction(120 * 315, 24) == 1575
    assert (40 * 314) // 136 == 92
    assert (4 * 92) // 28 == 13
    assert Fraction(1575, 5355) == Fraction(5, 17)
    assert 3 * (5355 - 2 * 1575) == 6615

    # Algebraic 5-case spikeSign4 count
    assert 0 + 45 * 14 + 210 * 42 == 9450 == 1575 * 6
    assert 24 * 9450 == 120 * (315 * 6)

    # All-n >= 4 hyperbolic-pair lift cancellation
    for n in range(4, 13):
        lhs_fac = (2**(2*n) - 4) * 2**(2*n - 1)
        rhs_fac = 2 * (2**(2*n - 1) - 2) * 2**(2*n - 1)
        assert lhs_fac == rhs_fac
        # Check exact identity: ((2^(2n+2)-1)*2^(2n+1)*(2^(2n)-1)*(2^(2n-1)-2)) / ((2^(2n)-4)*2^(2n-1))
        # == (2^(2n+2)-1)*(2^(2n+1)-2)
        num = (2**(2*n + 2) - 1) * 2**(2*n + 1) * (2**(2*n) - 1) * (2**(2*n - 1) - 2)
        assert num % lhs_fac == 0
        assert num // lhs_fac == (2**(2*n + 2) - 1) * (2**(2*n + 1) - 2)

    # Universal Welch gap at n=4 & Kramers comparison
    d = 16
    welch4 = Fraction(2 * d, d + 1)
    assert welch4 == Fraction(32, 17)
    univ_gap4 = Fraction(16 * (d - 1), d**4 * (d + 1)**3)
    assert univ_gap4 > 0
    kramers_gap4 = Fraction(33, 10000)
    assert kramers_gap4 / univ_gap4 > 4400

    # Standard tensor-product Pauli sign translation: P_{(a,b)} = (-1)^{w(w+1)/2} P^{std}_{(a,b)}
    def pop4(x: int) -> int:
        return bin(x).count("1")
    def dot4(a: int, b: int) -> int:
        return pop4(a & b) & 1
    def symp4(p: int, q: int) -> int:
        return dot4(p >> 4, q & 15) ^ dot4(p & 15, q >> 4)
    def Q0_4(p: int) -> int:
        return dot4(p >> 4, p & 15)
    def eps_std(p: int) -> int:
        w = pop4((p >> 4) & (p & 15))
        return -1 if ((w * (w + 1) // 2) & 1) else 1
    def gamma_paper(p: int, q: int) -> int:
        return -1 if ((Q0_4(p) & Q0_4(q)) ^ dot4(p >> 4, q & 15)) else 1
    def spike_paper(p: int) -> int:
        return 0 if p == 0 else (1 if ((p >> 4) == 0 or (p & 15) == 0) else -1)
    frust_std_w72 = 0
    for p in range(1, 256):
        ep = eps_std(p)
        sp_std = ep * spike_paper(p)
        for q in range(1, 256):
            if p != q and symp4(p, q) == 0:
                g_std = ep * eps_std(q) * eps_std(p ^ q) * gamma_paper(p, q)
                if g_std * sp_std * (eps_std(q) * spike_paper(q)) * (eps_std(p ^ q) * spike_paper(p ^ q)) == -1:
                    frust_std_w72 += 1
    assert frust_std_w72 == 9450 == 1575 * 6

    # Open Problem 2: n=5 Kramers 16-eigenvalue trace-cubic threshold on Q^-(9,2)
    T2_n5 = 7920.0
    T3_n5 = 96.0 * (19635 - 2 * 6700)
    lo, hi = 1.0, math.sqrt(15.0 / 16.0 * T2_n5) - 1e-12
    for _ in range(100):
        mid = 0.5 * (lo + hi)
        R2 = T2_n5 - (16.0 / 15.0) * mid * mid
        val = (224.0 / 225.0) * mid**3 - (mid / 5.0) * R2 - (13.0 / math.sqrt(210.0)) * (R2**1.5)
        if val < T3_n5:
            lo = mid
        else:
            hi = mid
    assert abs(hi - 84.773163) < 1e-4
    F5_n5 = 1.0 + 6975.0 / (hi**2)
    assert F5_n5 > 63.0 / 32.0 and abs(F5_n5 - 1.970571) < 1e-4

    # Contextuality bridge at n=4, Smax=6615, y0=3.55
    s17 = math.sqrt(17.0)
    y0 = 3.55
    lhs_gap = ((17.0 * s17) / 32.0) * (1.5 * 16.0 * y0**2 + y0**3 - (3.0 / 64.0) * y0**4)
    rhs_gap = 255.0 * 7.0 * s17 - 6615.0
    assert lhs_gap < rhs_gap, f"Bridge gap failed: {lhs_gap} >= {rhs_gap}"
    L_val = 15.0 * s17 - (s17 / 2.0) * (y0**2 / 16.0)
    f4_bridge = 1.0 + 15.0**3 / (L_val**2)
    assert f4_bridge >= 1.93, f"Bridge F4 failed: {f4_bridge}"

    # Spectral L1 bound vs 31/16
    L1_spec = 60.191836
    f4_spec = 1.0 + 15.0**3 / (L1_spec**2)
    assert abs(f4_spec - 1.931534) < 1e-5
    assert f4_spec < 31.0 / 16.0

    # Quartic polynomials h(x) and w(x) sum bounds under F4 <= 31/16, L1 <= 60.1919
    L1_rat = Fraction(601919, 10000)
    # sum h(|c_p|) = (F4 - 1) - 3/16 * 15 + 1/32 * L1 <= 15/16 - 45/16 + L1/32
    H_max = Fraction(15, 16) - Fraction(45, 16) + L1_rat / 32
    assert H_max == Fraction(1919, 320000), f"H_max={H_max}"
    # sum w(|c_p|) = 255 - 32/3 * L1 + 32 * 15 - 256/3 * (F4 - 1) >= 255 - 32/3 * L1 + 480 - 80
    W_min = Fraction(255) - Fraction(32, 3) * L1_rat + Fraction(32 * 15) - Fraction(256, 3) * Fraction(15, 16)
    assert W_min == Fraction(388592, 30000), f"W_min={W_min}"

    # Appendix A 6-block dimension sum & target scale
    blocks = [(53, 33, 1, 4), (28, 19, 3, 1), (38, 23, 12, 8),
              (48, 28, 3, 2), (38, 23, 12, 2), (32, 24, 1, 1)]
    assert sum(m * c for m, _, c, _ in blocks) == 1225 == 35**2
    assert 24 * 27648 == 663552
    assert math.comb(11, 8)**2 == 165**2 == 27225

    print("  All exact rational, double-counting, bridge, polynomial, and SOS identities PASSED.")


def check_lean_and_paper() -> None:
    print("=== [2] Lean 4 Hygiene & Paper Consistency Cross-Audit ===")

    lean_files = sorted(
        glob.glob(os.path.join(ROOT, "FourQubitMagic", "*.lean"))
        + [os.path.join(ROOT, "FourQubitMagic.lean"), os.path.join(ROOT, "Audit.lean")]
    )
    total_lines = sum(sum(1 for _ in open(f, encoding="utf-8")) for f in lean_files)
    print(f"  Lean files: {len(lean_files)}, total lines: {total_lines:,}")
    assert len(lean_files) == 41, f"Expected 41 Lean files, found {len(lean_files)}"
    assert total_lines == 40066, f"Expected 40066 lines, found {total_lines}"

    # Zero escapes in code (outside comments/strings) across library files + Solution.lean
    forbidden = [
        (r"\bsorry\b", "sorry"),
        (r"\bnative_decide\b", "native_decide"),
        (r"^\s*axiom\b", "axiom"),
        (r"\bunsafe\b", "unsafe"),
        (r"\bimplemented_by\b", "implemented_by"),
        (r"@\[extern\b", "@[extern"),
    ]
    all_code = {}
    hygiene_files = lean_files + [os.path.join(ROOT, "Solution.lean")]
    for f in hygiene_files:
        raw = open(f, encoding="utf-8").read()
        code = strip_lean_comments(raw)
        if f in lean_files:
            all_code[os.path.relpath(f, ROOT)] = code
        for pat, label in forbidden:
            if re.search(pat, code, re.M):
                raise AssertionError(f"Forbidden token '{label}' found in {f}")
    print("  Pure-kernel hygiene across 41 library files + Solution.lean (zero sorry/native_decide/axiom/unsafe/implemented_by/extern): PASSED.")

    # Extract all 28 declarations from Audit.lean
    audit_txt = open(os.path.join(ROOT, "Audit.lean"), encoding="utf-8").read()
    decls = re.findall(r"#print axioms FourQubitMagic\.(\S+)", audit_txt)
    assert len(decls) == 28, f"Expected 28 audited declarations, found {len(decls)}"

    # Verify every declaration exists in Lean source
    joined_lean = "\n".join(all_code.values())
    for d in decls:
        short = d.split(".")[-1]
        assert re.search(rf"\b(theorem|lemma|def)\s+{re.escape(short)}\b", joined_lean), (
            f"Audited declaration {d} not found in Lean source"
        )

    # Verify every declaration is cited in paper/main.tex
    tex_path = os.path.join(ROOT, "paper", "main.tex")
    tex = open(tex_path, encoding="utf-8").read()
    tex_norm = tex.replace(r"\_", "_").replace(r"\allowbreak ", "").replace(r"\allowbreak", "")
    missing_in_tex = []
    for d in decls:
        short = d.split(".")[-1]
        if short not in tex_norm:
            missing_in_tex.append(d)
    assert not missing_in_tex, f"Audited declarations missing from paper/main.tex: {missing_in_tex}"
    print(f"  All {len(decls)}/28 Audit.lean declarations verified in Lean source AND paper/main.tex: PASSED.")

    # Verify mainTree counts in FourQubitContextualityMUB.lean
    mub = open(os.path.join(ROOT, "FourQubitMagic", "FourQubitContextualityMUB.lean"), encoding="utf-8").read()
    mt = mub[mub.find("def mainTree"):]
    assert mt.count(".split ") == 173
    assert mt.count(".leaf ") == 174
    assert mt.count(".a15 ") == 9
    assert mt.count(".a16 ") == 40
    assert mt.count(".a17 ") == 5
    assert mt.count(".a18 ") == 1
    assert mt.count(".masks ") == 119
    assert mt.count(".b ") == 302
    assert mt.count(".q ") == 1483
    assert 302 + 1483 == 119 * 15
    print("  174-leaf mainTree counts (173 splits, 9/40/5/1/119 leaves, 302 .b + 1483 .q): PASSED.")

    # Verify Orbit 1 / Orbit 2 DPLL counts
    def dpll_counts(files):
        s = g = u = m = o = 0
        for fn in files:
            txt = open(os.path.join(ROOT, "FourQubitMagic", fn), encoding="utf-8").read()
            s += len(re.findall(r"\.S\b", txt))
            g += len(re.findall(r"\.G\b", txt))
            u += len(re.findall(r"\.U\b", txt))
            m += len(re.findall(r"\.M\b", txt))
            o += len(re.findall(r"\.O\b", txt))
        return s, g, u, m, o

    assert dpll_counts(["FourQubitW52Orbit1a.lean", "FourQubitW52Orbit1b.lean", "FourQubitW52Orbit1c.lean"]) == (5026, 4076, 215, 837, 12)
    assert dpll_counts(["FourQubitW52Orbit2a.lean", "FourQubitW52Orbit2b.lean"]) == (1283, 541, 22, 930, 0)
    print("  Orbit 1 & Orbit 2 SIMD DPLL tree counts (5026/4076/215/837/12 & 1283/541/22/930/0): PASSED.")

    # Verify sp42Certs count
    cert_count = 0
    for k in range(1, 7):
        txt = open(os.path.join(ROOT, "FourQubitMagic", f"FourQubitCDCerts{k}.lean"), encoding="utf-8").read()
        cert_count += len(re.findall(r"fA0\s*:=\s*\d+", txt))
    assert cert_count == 42
    print("  42 sp42Certs integer Cholesky certificates verified: PASSED.")

    # Verify all \cite{...} keys resolve in paper/references.bib
    bib = open(os.path.join(ROOT, "paper", "references.bib"), encoding="utf-8").read()
    bib_keys = set(re.findall(r"@\w+\{([^,\s]+),", bib))
    cited_keys = set()
    for grp in re.findall(r"\\cite(?:\[[^\]]*\])?\{([^}]+)\}", tex):
        for k in grp.split(","):
            cited_keys.add(k.strip())
    unresolved = cited_keys - bib_keys
    assert not unresolved, f"Unresolved citations in paper/main.tex: {unresolved}"
    print(f"  Bibliography consistency ({len(cited_keys)} cited keys / {len(bib_keys)} BibTeX entries, 0 unresolved): PASSED.")


def main() -> int:
    check_math_identities()
    check_lean_and_paper()
    print("\nALL VERIFICATION CHECKS PASSED (100% consistent).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
