/*
 * verify_Qminus72_spectral_and_spike.c
 *
 * Self-contained ANSI C99 companion verification script for:
 *   "Unconditional Four-Qubit Magic Separation Beyond the MUB Bound and
 *    Exact Symplectic Contextuality Degrees of W(7,2) and Q^-(7,2)"
 *
 * Independently constructs W(7,2) (255 points, 5355 lines) and all 120
 * elliptic quadrics Q^-(7,2) (119 points, 1071 lines each) from F_2^8
 * symplectic arithmetic, and verifies:
 *   1. Explicit spikeSign4 achieves exact frustration 1575 on W(7,2),
 *      signCubeSum_4 = 6615, and exact frustration 315 simultaneously on
 *      ALL 120 elliptic quadrics Q^-(7,2).
 *   2. Canonical hyperplane-exterior split Q^-(7,2) = Q(6,2) |_| B_56
 *      (63 points / 315 lines in A, 56 points / 756 cross-lines in the
 *      27-regular graph G_B, 2520 triangles = 8 per line of A).
 *   3. All-triangle exact cocycle homomorphism: 2520/2520 triangles in G_B
 *      satisfy gamma(b1,b2)*gamma(b2,b3)*gamma(b1,b3) == gamma(b1+b2,b2+b3).
 *   4. Exact moment identities Tr(M^2) = 1512 and Tr(M^3) = 48*(315 - 2*f_A)
 *      on the spike slice (f_A = 63) and 20 deterministic random slices.
 *   5. Exact strongly regular spectrum {+9^14, -3^42} of M(s_spike) via
 *      Jacobi diagonalization, confirming zero integrality gap:
 *      63 + (756 - 28*9)/2 = 315.000000.
 *
 * Compile: gcc -O3 -Wall -Wextra -o /tmp/verify_Qminus72 verify_Qminus72_spectral_and_spike.c -lm
 */

#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static inline int pop4(int x) {
    int c = 0;
    for (int i = 0; i < 4; i++) c += (x >> i) & 1;
    return c;
}

static inline int dot4(int a, int b) {
    return pop4(a & b) & 1;
}

/* Pack p = (a, b) in F_2^4 x F_2^4 as (a << 4) | b in [0, 255].
 * Operator convention (matching FourQubitMagic/PauliGroup.lean):
 *   P_{(a,b)} = i^{a.b mod 2} Z^b X^a  (so P_{(1,1)} = i Z X = -Y).
 * Relative to the standard tensor-product basis P^{std}_{(a,b)} (Y = i X Z),
 *   P_{(a,b)} = (-1)^{w(w+1)/2} P^{std}_{(a,b)},  w = popcount(a & b),
 * so spike_sign4 translates to (-1)^{w(w+1)/2} * spike_sign4(p) with identical
 * frustration counts (1575 on W(7,2) and 315 on every Q^-(7,2)).
 */
static inline int pa(int p) { return (p >> 4) & 0xF; }
static inline int pb(int p) { return p & 0xF; }

static inline int symp(int p, int q) {
    return dot4(pa(p), pb(q)) ^ dot4(pb(p), pa(q));
}

static inline int quad0(int p) {
    return dot4(pa(p), pb(p));
}

static inline int quadc(int c, int p) {
    return quad0(p) ^ symp(c, p);
}

static inline int gamma_bit(int p, int q) {
    return (quad0(p) & quad0(q)) ^ dot4(pa(p), pb(q));
}

static inline int gamma_sgn(int p, int q) {
    return gamma_bit(p, q) ? -1 : 1;
}

static inline int spike_sign4(int p) {
    if (p == 0) return 0;
    return (pa(p) == 0 || pb(p) == 0) ? 1 : -1;
}

/* Deterministic Jacobi eigensolver for a real symmetric n x n matrix. */
static void jacobi_eigenvalues(int n, double *A, double *eigs) {
    const int max_sweeps = 200;
    for (int sweep = 0; sweep < max_sweeps; sweep++) {
        double max_off = 0.0;
        for (int p = 0; p < n; p++) {
            for (int q = p + 1; q < n; q++) {
                double apq = A[p * n + q];
                double aabs = fabs(apq);
                if (aabs > max_off) max_off = aabs;
                if (aabs < 1e-14) continue;
                double app = A[p * n + p];
                double aqq = A[q * n + q];
                double tau = (aqq - app) / (2.0 * apq);
                double t = (tau >= 0.0) ? (1.0 / (tau + sqrt(1.0 + tau * tau)))
                                        : (-1.0 / (-tau + sqrt(1.0 + tau * tau)));
                double c = 1.0 / sqrt(1.0 + t * t);
                double s = t * c;
                A[p * n + p] = app - t * apq;
                A[q * n + q] = aqq + t * apq;
                A[p * n + q] = 0.0;
                A[q * n + p] = 0.0;
                for (int r = 0; r < n; r++) {
                    if (r == p || r == q) continue;
                    double arp = A[r * n + p];
                    double arq = A[r * n + q];
                    A[r * n + p] = c * arp - s * arq;
                    A[p * n + r] = A[r * n + p];
                    A[r * n + q] = s * arp + c * arq;
                    A[q * n + r] = A[r * n + q];
                }
            }
        }
        if (max_off < 1e-13) break;
    }
    for (int i = 0; i < n; i++) eigs[i] = A[i * n + i];
    /* Sort descending */
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (eigs[j] > eigs[i]) {
                double tmp = eigs[i];
                eigs[i] = eigs[j];
                eigs[j] = tmp;
            }
        }
    }
}

static uint64_t rng_state = 20261128ULL;
static uint64_t next_u64(void) {
    uint64_t x = rng_state;
    x ^= x << 13;
    x ^= x >> 7;
    x ^= x << 17;
    rng_state = x;
    return x;
}

int main(void) {
    /* 1. Count W(7,2) lines and spikeSign4 frustration / signCubeSum_4 */
    int w72_pairs = 0;
    int w72_frust_pairs = 0;
    int sign_cube_twice = 0;
    for (int p = 1; p < 256; p++) {
        for (int q = 1; q < 256; q++) {
            if (p == q || symp(p, q) != 0) continue;
            w72_pairs++;
            int prod = gamma_sgn(p, q) * spike_sign4(p) * spike_sign4(q) * spike_sign4(p ^ q);
            sign_cube_twice += prod;
            if (prod == -1) w72_frust_pairs++;
        }
    }
    int w72_lines = w72_pairs / 6;
    int w72_frust = w72_frust_pairs / 6;
    int sign_cube = sign_cube_twice / 2;
    printf("[1] W(7,2): lines=%d, spikeSign4 frust=%d (pairs=%d), signCubeSum_4=%d\n",
           w72_lines, w72_frust, w72_frust_pairs, sign_cube);
    if (w72_lines != 5355 || w72_frust != 1575 || sign_cube != 6615) {
        fprintf(stderr, "FAIL: W(7,2) mismatch!\n");
        return 1;
    }

    /* 2. Check all 120 elliptic quadrics Q^-(7,2) */
    int n_ell = 0, ell_all_315 = 1;
    for (int c = 0; c < 256; c++) {
        if (quad0(c) != 1) continue;
        n_ell++;
        int pts = 0, pairs = 0, fpairs = 0;
        for (int p = 1; p < 256; p++) {
            if (quadc(c, p) == 0) pts++;
        }
        for (int p = 1; p < 256; p++) {
            if (quadc(c, p) != 0) continue;
            for (int q = 1; q < 256; q++) {
                if (p == q || quadc(c, q) != 0 || symp(p, q) != 0) continue;
                pairs++;
                int prod = gamma_sgn(p, q) * spike_sign4(p) * spike_sign4(q) * spike_sign4(p ^ q);
                if (prod == -1) fpairs++;
            }
        }
        if (pts != 119 || pairs != 1071 * 6 || fpairs != 315 * 6) {
            ell_all_315 = 0;
            fprintf(stderr, "FAIL at elliptic center 0x%02x: pts=%d lines=%d frust=%d\n",
                    c, pts, pairs / 6, fpairs / 6);
            return 1;
        }
    }
    printf("[2] Elliptic quadrics Q^-(7,2): count=%d, all 119 pts / 1071 lines, spikeSign4 frust=315 on ALL %d/120: %s\n",
           n_ell, n_ell, ell_all_315 ? "OK" : "FAIL");
    if (n_ell != 120 || !ell_all_315) return 1;

    /* 3. Canonical hyperplane-exterior split Q^-_{0x88}(7,2) = A (63 pts) |_| B_56 (56 pts) */
    const int c0 = 0x88; /* a = (1,0,0,0), b = (1,0,0,0), quad0 = 1 */
    int A_pts[63], nA = 0;
    int B_pts[56], nB = 0;
    int inA[256] = {0};
    for (int p = 1; p < 256; p++) {
        if (quadc(c0, p) != 0) continue;
        if (symp(c0, p) == 0) {
            A_pts[nA++] = p;
            inA[p] = 1;
        } else {
            B_pts[nB++] = p;
        }
    }
    if (nA != 63 || nB != 56) {
        fprintf(stderr, "FAIL: split sizes nA=%d nB=%d\n", nA, nB);
        return 1;
    }
    /* Verify 27-regularity of G_B and exact triangle-line homomorphism on all 2520 triangles */
    int adjB[56][56];
    int edge_count = 0;
    for (int i = 0; i < 56; i++) {
        int deg = 0;
        for (int j = 0; j < 56; j++) {
            if (i != j && symp(B_pts[i], B_pts[j]) == 0) {
                adjB[i][j] = 1;
                deg++;
                if (i < j) edge_count++;
                if (!inA[B_pts[i] ^ B_pts[j]]) {
                    fprintf(stderr, "FAIL: cross-line sum not in A!\n");
                    return 1;
                }
            } else {
                adjB[i][j] = 0;
            }
        }
        if (deg != 27) {
            fprintf(stderr, "FAIL: G_B vertex %d has deg %d != 27\n", i, deg);
            return 1;
        }
    }
    int tri_total = 0, tri_hom_ok = 0;
    for (int i = 0; i < 56; i++) {
        for (int j = i + 1; j < 56; j++) {
            if (!adjB[i][j]) continue;
            for (int k = j + 1; k < 56; k++) {
                if (!adjB[i][k] || !adjB[j][k]) continue;
                tri_total++;
                int b1 = B_pts[i], b2 = B_pts[j], b3 = B_pts[k];
                int lhs = gamma_sgn(b1, b2) * gamma_sgn(b2, b3) * gamma_sgn(b1, b3);
                int rhs = gamma_sgn(b1 ^ b2, b2 ^ b3);
                if (lhs == rhs) tri_hom_ok++;
            }
        }
    }
    printf("[3] Split Q^-(7,2)=Q(6,2)|_|B_56: |A|=%d, |B|=%d, |E(G_B)|=%d (27-reg), triangles=%d, hom_ok=%d/%d\n",
           nA, nB, edge_count, tri_total, tri_hom_ok, tri_total);
    if (edge_count != 756 || tri_total != 2520 || tri_hom_ok != 2520) return 1;

    /* 4. Moment identities Tr(M^2) = 1512 and Tr(M^3) = 48*(315 - 2*f_A) + spike spectrum */
    for (int trial = 0; trial <= 20; trial++) {
        int sA[256] = {0};
        for (int i = 0; i < 63; i++) {
            int p = A_pts[i];
            sA[p] = (trial == 0) ? spike_sign4(p) : ((next_u64() & 1) ? 1 : -1);
        }
        int fA_pairs = 0;
        for (int i = 0; i < 63; i++) {
            for (int j = 0; j < 63; j++) {
                int p = A_pts[i], q = A_pts[j];
                if (p == q || symp(p, q) != 0) continue;
                if (gamma_sgn(p, q) * sA[p] * sA[q] * sA[p ^ q] == -1) fA_pairs++;
            }
        }
        int fA = fA_pairs / 6;

        int M[56][56];
        for (int i = 0; i < 56; i++) {
            for (int j = 0; j < 56; j++) {
                if (adjB[i][j]) {
                    int a = B_pts[i] ^ B_pts[j];
                    M[i][j] = gamma_sgn(B_pts[i], B_pts[j]) * sA[a];
                } else {
                    M[i][j] = 0;
                }
            }
        }
        long tr2 = 0, tr3 = 0;
        for (int i = 0; i < 56; i++) {
            for (int j = 0; j < 56; j++) {
                tr2 += (long)M[i][j] * M[j][i];
            }
        }
        for (int i = 0; i < 56; i++) {
            for (int j = 0; j < 56; j++) {
                if (M[i][j] == 0) continue;
                for (int k = 0; k < 56; k++) {
                    if (M[j][k] == 0 || M[k][i] == 0) continue;
                    tr3 += (long)M[i][j] * M[j][k] * M[k][i];
                }
            }
        }
        long expected_tr3 = 48L * (315 - 2 * fA);
        if (tr2 != 1512 || tr3 != expected_tr3) {
            fprintf(stderr, "FAIL trial %d: fA=%d tr2=%ld tr3=%ld expected=%ld\n",
                    trial, fA, tr2, tr3, expected_tr3);
            return 1;
        }
        if (trial == 0) {
            double Md[56 * 56], eigs[56];
            for (int i = 0; i < 56; i++)
                for (int j = 0; j < 56; j++)
                    Md[i * 56 + j] = (double)M[i][j];
            jacobi_eigenvalues(56, Md, eigs);
            int cnt9 = 0, cntm3 = 0;
            double max_err = 0.0;
            for (int i = 0; i < 56; i++) {
                if (fabs(eigs[i] - 9.0) < 1e-9) {
                    cnt9++;
                    double e = fabs(eigs[i] - 9.0);
                    if (e > max_err) max_err = e;
                } else if (fabs(eigs[i] + 3.0) < 1e-9) {
                    cntm3++;
                    double e = fabs(eigs[i] + 3.0);
                    if (e > max_err) max_err = e;
                }
            }
            double lb = (double)fA + (756.0 - 28.0 * eigs[0]) / 2.0;
            printf("[4] Spike slice f_A=%d: Tr(M^2)=%ld, Tr(M^3)=%ld, spectrum={+9^%d, -3^%d} (max_err=%.2e), spectral LB=%.6f\n",
                   fA, tr2, tr3, cnt9, cntm3, max_err, lb);
            if (fA != 63 || cnt9 != 14 || cntm3 != 42 || fabs(lb - 315.0) > 1e-9) {
                fprintf(stderr, "FAIL: spike spectrum mismatch!\n");
                return 1;
            }
        }
    }
    printf("[5] Moment identity Tr(M^3) = 48*(315 - 2*f_A) verified across spike + 20 random slices: ALL PASS\n");
    return 0;
}
