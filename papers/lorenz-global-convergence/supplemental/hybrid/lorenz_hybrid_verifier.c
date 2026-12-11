/*
 * lorenz_hybrid_verifier.c
 *
 * Zero-dependency C99 rigorous ball-arithmetic Coherent Lohner-QR Taylor-ODE verifier
 * for global convergence of the classical Lorenz-63 system (sigma=10, beta=8/3).
 *
 * Compile with:
 *   clang -O2 -ffp-contract=off -fno-fast-math -Wall -Wextra lorenz_hybrid_verifier.c -lm -lpthread -o lorenz_hybrid_verifier
 *
 * Mathematical guarantees:
 *   - Every Ball {mid, rad} (rad >= 0) rigorously encloses the true real set [mid - rad, mid + rad]
 *     under IEEE-754-2008 round-to-nearest-even (with FMA contraction disabled via -ffp-contract=off).
 *   - Exact rational basin certificate V_+(v) (verified independently with zero Fraction residual &
 *     exact rational LDL^T) is loaded from exact int64 pairs (BASIN_V_NUM, BASIN_V_DEN).
 *   - Tall chimney U_O isolating-block & quadratic Lyapunov Q inequalities are verified in Ball arithmetic.
 *   - Exit face E_+ -> B_+ and half-section Sigma_down (x >= 0) -> B_+ U B_- U U_O are verified by
 *     order-12 Picard-Lindelof + Taylor remainder + coherent parameter-sensitivity Lohner-QR integration
 *     with rigorous 3x3 Ball Cramer inverse and centered-form V_+(v) evaluation in Q-coordinates.
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <math.h>
#include <string.h>
#include <pthread.h>
#include <time.h>

#include "basin_cert.h"

/* Conservative IEEE-754 outward-rounding constants (u = 2^-53 ~= 1.1102230246251565e-16) */
#define U_SAFE   2.5e-16
#define RAD_MUL  1.000000000000002   /* > (1 + 18*u) */
#define RAD_ETA  1.0e-300

typedef struct {
    double mid;
    double rad;
} Ball;

static inline bool b_finite(Ball x) {
    return isfinite(x.mid) && isfinite(x.rad) && x.rad >= 0.0;
}

static inline Ball b_point(double x) {
    Ball b = {x, 0.0};
    return b;
}

static inline Ball b_from_i64(int64_t n) {
    double d = (double)n;
    int64_t ab = (n < 0) ? -n : n;
    double r = (ab <= (1LL << 53)) ? 0.0 : (fabs(d) * U_SAFE + RAD_ETA);
    Ball b = {d, r};
    return b;
}

static inline Ball b_interval(double lo, double hi) {
    if (lo == hi) return b_point(lo);
    double m = 0.5 * (lo + hi);
    double d = fmax(fabs(hi - m), fabs(m - lo));
    double r = (d + 4.0e-16 * (fabs(lo) + fabs(hi))) * RAD_MUL + RAD_ETA;
    Ball b = {m, r};
    return b;
}

static inline Ball b_neg(Ball x) {
    Ball b = {-x.mid, x.rad};
    return b;
}

static inline Ball b_add(Ball x, Ball y) {
    double m = x.mid + y.mid;
    double r = ((x.rad + y.rad) + U_SAFE * fabs(m)) * RAD_MUL + RAD_ETA;
    Ball b = {m, r};
    return b;
}

static inline Ball b_sub(Ball x, Ball y) {
    double m = x.mid - y.mid;
    double r = ((x.rad + y.rad) + U_SAFE * fabs(m)) * RAD_MUL + RAD_ETA;
    Ball b = {m, r};
    return b;
}

static inline Ball b_mul(Ball x, Ball y) {
    double m = x.mid * y.mid;
    double t = (fabs(x.mid) * y.rad + x.rad * fabs(y.mid)) + (x.rad * y.rad + U_SAFE * fabs(m));
    double r = t * RAD_MUL + RAD_ETA;
    Ball b = {m, r};
    return b;
}

static inline Ball b_mul_d(Ball x, double c) {
    double m = x.mid * c;
    double r = (x.rad * fabs(c) + U_SAFE * fabs(m)) * RAD_MUL + RAD_ETA;
    Ball b = {m, r};
    return b;
}

static inline Ball b_inv(Ball y) {
    double am = fabs(y.mid);
    double denom = (am - y.rad) * (1.0 - 1.0e-15);
    if (!b_finite(y) || !(denom > 0.0)) {
        Ball nanb = {NAN, NAN};
        return nanb;
    }
    double m = 1.0 / y.mid;
    double r = (y.rad / (am * denom) + U_SAFE * fabs(m)) * RAD_MUL + RAD_ETA;
    Ball b = {m, r};
    return b;
}

static inline Ball b_div(Ball x, Ball y) {
    return b_mul(x, b_inv(y));
}

static inline Ball b_sqrt(Ball x) {
    double lo = (x.mid - x.rad) * (1.0 - 1.0e-15);
    if (!b_finite(x) || !(lo > 0.0)) {
        Ball nanb = {NAN, NAN};
        return nanb;
    }
    double m = sqrt(x.mid);
    double r = (x.rad / (2.0 * sqrt(lo) * (1.0 - 1.0e-15)) + U_SAFE * m) * RAD_MUL + RAD_ETA;
    Ball b = {m, r};
    return b;
}

static inline Ball b_frac(int64_t p, int64_t q) {
    return b_div(b_from_i64(p), b_from_i64(q));
}

/* Rigorous strict inequality x < y */
static inline bool b_lt(Ball x, Ball y) {
    if (!b_finite(x) || !b_finite(y)) return false;
    Ball d = b_sub(y, x);
    return b_finite(d) && (d.mid > d.rad);
}

/* Rigorous strict inequality |x| < c (for c > 0) */
static inline bool b_abs_lt(Ball x, Ball c) {
    if (!b_finite(x) || !b_finite(c)) return false;
    Ball neg_c = b_neg(c);
    return b_lt(neg_c, x) && b_lt(x, c);
}

/* Rigorous interior containment: rhs subset int(Y) */
static inline bool b_contains_interior(Ball Y, Ball rhs) {
    if (!b_finite(Y) || !b_finite(rhs)) return false;
    Ball d = b_sub(rhs, b_point(Y.mid));
    double max_dist = (fabs(d.mid) + d.rad) * RAD_MUL + RAD_ETA;
    return isfinite(max_dist) && (max_dist < Y.rad);
}

/* Global constants initialized once */
static Ball G_SIGMA, G_BETA, G_A_CHIM, G_B_CHIM, G_DELTA_CHIM, G_INV_DELTA;
static Ball G_C1, G_C2, G_R, G_INV_R;
static Ball G_V_COEFFS[BASIN_N_MONS];
static Ball G_INV_INT[20]; /* 1/1, 1/2, ..., 1/19 */

static Ball G_DXI, G_DETA, G_ZLO, G_ZHI;

static void init_globals(void) {
    G_SIGMA = b_point(10.0);
    G_BETA  = b_frac(8, 3);
    G_A_CHIM = b_frac(171, 100);
    G_B_CHIM = b_frac(81, 100);
    G_DELTA_CHIM = b_add(G_A_CHIM, G_B_CHIM);
    G_INV_DELTA  = b_inv(G_DELTA_CHIM);

    G_C1 = b_frac(BASIN_C1_NUM, BASIN_C1_DEN);
    G_C2 = b_frac(BASIN_C2_NUM, BASIN_C2_DEN);
    G_R  = b_frac(BASIN_R_NUM, BASIN_R_DEN);
    G_INV_R = b_inv(G_R);
    for (int i = 0; i < BASIN_N_MONS; i++) {
        G_V_COEFFS[i] = b_frac(BASIN_V_NUM[i], BASIN_V_DEN[i]);
    }
    for (int k = 1; k < 20; k++) {
        G_INV_INT[k] = b_frac(1, k);
    }
    G_DXI  = b_frac(12, 100);
    G_DETA = b_frac(45, 1000);
    G_ZLO  = b_frac(-1, 1000);
    G_ZHI  = b_frac(10, 1);
}

/* Verify tall chimney U_O algebraically across rho_all */
static bool verify_tall_chimney(Ball rho_all) {
    Ball one = b_point(1.0), zero = b_point(0.0);

    /* Exact outward enclosure of [-G_DXI, G_DXI], [-G_DETA, G_DETA], [G_ZLO, G_ZHI] */
    double xi_rad  = nextafter(G_DXI.mid  + G_DXI.rad,  +INFINITY);
    double eta_rad = nextafter(G_DETA.mid + G_DETA.rad, +INFINITY);
    Ball xi_box  = {0.0, xi_rad};
    Ball eta_box = {0.0, eta_rad};
    Ball z_box   = b_interval(nextafter(G_ZLO.mid - G_ZLO.rad, -INFINITY),
                              nextafter(G_ZHI.mid + G_ZHI.rad, +INFINITY));

    Ball l11 = b_mul(b_add(b_mul(b_mul(G_B_CHIM, G_SIGMA), b_sub(G_A_CHIM, one)), b_sub(rho_all, G_A_CHIM)), G_INV_DELTA);
    Ball l12 = b_mul(b_add(b_mul(b_mul(b_neg(G_B_CHIM), G_SIGMA), b_add(G_B_CHIM, one)), b_add(rho_all, G_B_CHIM)), G_INV_DELTA);
    Ball l21 = b_mul(b_sub(b_mul(b_mul(G_A_CHIM, G_SIGMA), b_sub(G_A_CHIM, one)), b_sub(rho_all, G_A_CHIM)), G_INV_DELTA);
    Ball l22 = b_mul(b_sub(b_mul(b_mul(b_neg(G_A_CHIM), G_SIGMA), b_add(G_B_CHIM, one)), b_add(rho_all, G_B_CHIM)), G_INV_DELTA);

    /* 1) eta = +d_eta inward: deta < 0 */
    Ball deta_pos = b_add(b_add(b_mul(l21, xi_box), b_mul(l22, G_DETA)),
                          b_mul(b_mul(b_add(xi_box, G_DETA), z_box), G_INV_DELTA));
    if (!b_lt(deta_pos, zero)) { fprintf(stderr, "Chimney eta-face failed\n"); return false; }

    /* 2) z = z_hi inward: dz < 0 */
    Ball x_box = b_add(xi_box, eta_box);
    Ball y_box = b_sub(b_mul(G_A_CHIM, xi_box), b_mul(G_B_CHIM, eta_box));
    Ball dz_top = b_sub(b_mul(x_box, y_box), b_mul(G_BETA, G_ZHI));
    if (!b_lt(dz_top, zero)) { fprintf(stderr, "Chimney z_hi-face failed\n"); return false; }

    /* 3) z = z_lo inward: xy_min - beta*z_lo > 0 */
    Ball xy_min = b_mul(b_neg(b_div(b_mul(G_DELTA_CHIM, G_DELTA_CHIM), b_mul(b_point(4.0), G_A_CHIM))),
                        b_mul(G_DETA, G_DETA));
    Ball dz_bot = b_sub(xy_min, b_mul(G_BETA, G_ZLO));
    if (!b_lt(zero, dz_bot)) { fprintf(stderr, "Chimney z_lo-face failed\n"); return false; }

    /* 4) 1/2 dQ/dt positive definite on ALL of U_O for Q = xi^2 - eta^2 - gamma*z^2 */
    Ball gamma = b_frac(1, 1000);
    Ball A_q = b_sub(b_sub(l11, b_mul(G_INV_DELTA, z_box)), b_mul(b_mul(gamma, G_A_CHIM), z_box));
    Ball B_q = b_add(b_sub(b_neg(l22), b_mul(G_INV_DELTA, z_box)), b_mul(b_mul(gamma, G_B_CHIM), z_box));
    Ball C_q = b_sub(b_sub(b_sub(l12, l21), b_mul(b_mul(b_point(2.0), G_INV_DELTA), z_box)),
                     b_mul(b_mul(gamma, b_sub(G_A_CHIM, G_B_CHIM)), z_box));
    Ball disc = b_sub(b_mul(b_mul(b_point(4.0), A_q), B_q), b_mul(C_q, C_q));
    if (!(b_lt(zero, A_q) && b_lt(zero, B_q) && b_lt(zero, disc))) {
        fprintf(stderr, "Chimney Q-form failed\n"); return false;
    }

    /* 5) Verify c(rho_all) strictly inside [G_C1, G_C2] */
    Ball c_all = b_sqrt(b_mul(G_BETA, b_sub(rho_all, one)));
    if (!(b_lt(G_C1, c_all) && b_lt(c_all, G_C2))) {
        fprintf(stderr, "Basin c-range check failed\n"); return false;
    }
    return true;
}

/* Evaluate V_+(v) and its gradient at Ball v[3] */
static Ball eval_V_direct(const Ball v[3]) {
    Ball p0[7], p1[7], p2[7];
    p0[0] = p1[0] = p2[0] = b_point(1.0);
    for (int k = 1; k <= 6; k++) {
        p0[k] = b_mul(p0[k-1], v[0]);
        p1[k] = b_mul(p1[k-1], v[1]);
        p2[k] = b_mul(p2[k-1], v[2]);
    }
    Ball s = b_point(0.0);
    for (int i = 0; i < BASIN_N_MONS; i++) {
        Ball t = b_mul(b_mul(G_V_COEFFS[i], p0[BASIN_MONS[i][0]]),
                       b_mul(p1[BASIN_MONS[i][1]], p2[BASIN_MONS[i][2]]));
        s = b_add(s, t);
    }
    return s;
}

static void eval_grad_V(const Ball v[3], Ball g[3]) {
    Ball p0[7], p1[7], p2[7];
    p0[0] = p1[0] = p2[0] = b_point(1.0);
    for (int k = 1; k <= 6; k++) {
        p0[k] = b_mul(p0[k-1], v[0]);
        p1[k] = b_mul(p1[k-1], v[1]);
        p2[k] = b_mul(p2[k-1], v[2]);
    }
    g[0] = g[1] = g[2] = b_point(0.0);
    for (int i = 0; i < BASIN_N_MONS; i++) {
        int a = BASIN_MONS[i][0], b = BASIN_MONS[i][1], c = BASIN_MONS[i][2];
        Ball cf = G_V_COEFFS[i];
        if (a > 0) g[0] = b_add(g[0], b_mul(b_mul_d(cf, (double)a), b_mul(p0[a-1], b_mul(p1[b], p2[c]))));
        if (b > 0) g[1] = b_add(g[1], b_mul(b_mul_d(cf, (double)b), b_mul(p0[a], b_mul(p1[b-1], p2[c]))));
        if (c > 0) g[2] = b_add(g[2], b_mul(b_mul_d(cf, (double)c), b_mul(p0[a], b_mul(p1[b], p2[c-1]))));
    }
}

/*
 * Check if TRUE DOUBLETON u in u_mid + C*r0 + Q*q + S*drho is strictly inside B_+(sign=+1) or B_-(sign=-1),
 * using rigorous Centered/Mean-Value Form in (C, Q)-coordinates!
 */
static bool in_B_doubleton(int sign, const Ball u_mid[3], const Ball C[3][3], const Ball r0[3],
                           const Ball Q[3][3], const Ball q[3], const Ball S[3],
                           Ball rho_ball, Ball drho, const Ball U_box[3]) {
    Ball one = b_point(1.0);
    Ball c = b_sqrt(b_mul(G_BETA, b_sub(rho_ball, one)));
    Ball c_mid = b_point(c.mid);
    Ball dc = b_sub(c, c_mid);
    Ball rho_m1 = b_sub(rho_ball, one);
    Ball rho_m1_mid = b_point(rho_m1.mid);

    double sg = (double)sign;
    Ball v_box[3];
    v_box[0] = b_mul(b_sub(b_mul_d(U_box[0], sg), c), G_INV_R);
    v_box[1] = b_mul(b_sub(b_mul_d(U_box[1], sg), c), G_INV_R);
    v_box[2] = b_mul(b_sub(U_box[2], rho_m1), G_INV_R);

    Ball r2 = b_add(b_add(b_mul(v_box[0], v_box[0]), b_mul(v_box[1], v_box[1])), b_mul(v_box[2], v_box[2]));
    if (!b_lt(r2, one)) return false;

    Ball v_mid[3];
    v_mid[0] = b_mul(b_sub(b_mul_d(u_mid[0], sg), c_mid), G_INV_R);
    v_mid[1] = b_mul(b_sub(b_mul_d(u_mid[1], sg), c_mid), G_INV_R);
    v_mid[2] = b_mul(b_sub(u_mid[2], rho_m1_mid), G_INV_R);
    Ball V_m = eval_V_direct(v_mid);
    if (!(V_m.mid < 0.9999)) return false;

    Ball g[3];
    eval_grad_V(v_box, g);
    Ball gs[3] = { b_mul_d(g[0], sg), b_mul_d(g[1], sg), g[2] };

    Ball cr_term = b_point(0.0), qr_term = b_point(0.0);
    for (int j = 0; j < 3; j++) {
        Ball gc = b_add(b_add(b_mul(gs[0], C[0][j]), b_mul(gs[1], C[1][j])), b_mul(gs[2], C[2][j]));
        Ball gq = b_add(b_add(b_mul(gs[0], Q[0][j]), b_mul(gs[1], Q[1][j])), b_mul(gs[2], Q[2][j]));
        cr_term = b_add(cr_term, b_mul(gc, r0[j]));
        qr_term = b_add(qr_term, b_mul(gq, q[j]));
    }
    /* rho term: (gs . S - g[2]) * drho - g[2]*e1 - (g[0] + g[1]) * dc
     * where e1 = (rho_mid - 1) - fl(rho_mid - 1) accounts for exact 0.5-ULP rounding of rho_m1_mid! */
    Ball e1 = b_sub(b_sub(b_point(rho_ball.mid), one), rho_m1_mid);
    Ball gS = b_sub(b_add(b_add(b_mul(gs[0], S[0]), b_mul(gs[1], S[1])), b_mul(gs[2], S[2])), g[2]);
    Ball rho_term = b_sub(b_sub(b_mul(gS, drho), b_mul(g[2], e1)), b_mul(b_add(g[0], g[1]), dc));

    Ball V_enc = b_add(V_m, b_mul(G_INV_R, b_add(b_add(cr_term, qr_term), rho_term)));
    return b_lt(V_enc, one);
}

/* Check if TRUE DOUBLETON u in u_mid + C*r0 + Q*q + S*drho is strictly inside tall chimney U_O */
static bool in_UO_doubleton(const Ball u_mid[3], const Ball C[3][3], const Ball r0[3],
                            const Ball Q[3][3], const Ball q[3], const Ball S[3],
                            Ball drho, const Ball U_box[3]) {
    if (!(b_lt(G_ZLO, U_box[2]) && b_lt(U_box[2], G_ZHI))) return false;
    Ball xi_m  = b_mul(b_add(b_mul(G_B_CHIM, u_mid[0]), u_mid[1]), G_INV_DELTA);
    Ball eta_m = b_mul(b_sub(b_mul(G_A_CHIM, u_mid[0]), u_mid[1]), G_INV_DELTA);
    Ball xi_d = b_point(0.0), eta_d = b_point(0.0);
    for (int j = 0; j < 3; j++) {
        Ball cx = b_mul(b_add(b_mul(G_B_CHIM, C[0][j]), C[1][j]), G_INV_DELTA);
        Ball ce = b_mul(b_sub(b_mul(G_A_CHIM, C[0][j]), C[1][j]), G_INV_DELTA);
        xi_d  = b_add(xi_d,  b_mul(cx, r0[j]));
        eta_d = b_add(eta_d, b_mul(ce, r0[j]));
        Ball qx = b_mul(b_add(b_mul(G_B_CHIM, Q[0][j]), Q[1][j]), G_INV_DELTA);
        Ball qe = b_mul(b_sub(b_mul(G_A_CHIM, Q[0][j]), Q[1][j]), G_INV_DELTA);
        xi_d  = b_add(xi_d,  b_mul(qx, q[j]));
        eta_d = b_add(eta_d, b_mul(qe, q[j]));
    }
    Ball xi_s  = b_mul(b_mul(b_add(b_mul(G_B_CHIM, S[0]), S[1]), G_INV_DELTA), drho);
    Ball eta_s = b_mul(b_mul(b_sub(b_mul(G_A_CHIM, S[0]), S[1]), G_INV_DELTA), drho);
    Ball xi  = b_add(b_add(xi_m, xi_d), xi_s);
    Ball eta = b_add(b_add(eta_m, eta_d), eta_s);
    return b_abs_lt(xi, G_DXI) && b_abs_lt(eta, G_DETA);
}

static void lorenz_f(const Ball U[3], Ball rho, Ball out[3]) {
    out[0] = b_mul(G_SIGMA, b_sub(U[1], U[0]));
    out[1] = b_sub(b_sub(b_mul(rho, U[0]), U[1]), b_mul(U[0], U[2]));
    out[2] = b_sub(b_mul(U[0], U[1]), b_mul(G_BETA, U[2]));
}

#define TAYLOR_ORD 12

static void taylor_coeffs(const Ball U[3], Ball rho, int ord, Ball xs[], Ball ys[], Ball zs[]) {
    xs[0] = U[0]; ys[0] = U[1]; zs[0] = U[2];
    for (int j = 0; j < ord; j++) {
        Ball inv = G_INV_INT[j + 1];
        xs[j+1] = b_mul(b_mul(G_SIGMA, b_sub(ys[j], xs[j])), inv);
        Ball xz = b_point(0.0), xy = b_point(0.0);
        for (int m = 0; m <= j; m++) {
            int k = j - m;
            xz = b_add(xz, b_mul(xs[m], zs[k]));
            xy = b_add(xy, b_mul(xs[m], ys[k]));
        }
        ys[j+1] = b_mul(b_sub(b_sub(b_mul(rho, xs[j]), ys[j]), xz), inv);
        zs[j+1] = b_mul(b_sub(xy, b_mul(G_BETA, zs[j])), inv);
    }
}

static void taylor_variational(const Ball U[3], Ball rho, int ord,
                               Ball A_out[3][3], Ball P_out[3], Ball h) {
    Ball xs[TAYLOR_ORD+1], ys[TAYLOR_ORD+1], zs[TAYLOR_ORD+1];
    Ball Jx[TAYLOR_ORD+1][3], Jy[TAYLOR_ORD+1][3], Jz[TAYLOR_ORD+1][3];
    Ball Px[TAYLOR_ORD+1], Py[TAYLOR_ORD+1], Pz[TAYLOR_ORD+1];

    xs[0] = U[0]; ys[0] = U[1]; zs[0] = U[2];
    for (int c = 0; c < 3; c++) {
        Jx[0][c] = b_point(c == 0 ? 1.0 : 0.0);
        Jy[0][c] = b_point(c == 1 ? 1.0 : 0.0);
        Jz[0][c] = b_point(c == 2 ? 1.0 : 0.0);
    }
    Px[0] = Py[0] = Pz[0] = b_point(0.0);

    for (int j = 0; j < ord; j++) {
        Ball inv = G_INV_INT[j + 1];
        xs[j+1] = b_mul(b_mul(G_SIGMA, b_sub(ys[j], xs[j])), inv);
        Ball xz = b_point(0.0), xy = b_point(0.0);
        for (int m = 0; m <= j; m++) {
            int k = j - m;
            xz = b_add(xz, b_mul(xs[m], zs[k]));
            xy = b_add(xy, b_mul(xs[m], ys[k]));
        }
        ys[j+1] = b_mul(b_sub(b_sub(b_mul(rho, xs[j]), ys[j]), xz), inv);
        zs[j+1] = b_mul(b_sub(xy, b_mul(G_BETA, zs[j])), inv);

        for (int c = 0; c < 3; c++) {
            Jx[j+1][c] = b_mul(b_mul(G_SIGMA, b_sub(Jy[j][c], Jx[j][c])), inv);
            Ball dxz = b_point(0.0), dxy = b_point(0.0);
            for (int m = 0; m <= j; m++) {
                int k = j - m;
                dxz = b_add(dxz, b_add(b_mul(xs[m], Jz[k][c]), b_mul(zs[k], Jx[m][c])));
                dxy = b_add(dxy, b_add(b_mul(xs[m], Jy[k][c]), b_mul(ys[k], Jx[m][c])));
            }
            Jy[j+1][c] = b_mul(b_sub(b_sub(b_mul(rho, Jx[j][c]), Jy[j][c]), dxz), inv);
            Jz[j+1][c] = b_mul(b_sub(dxy, b_mul(G_BETA, Jz[j][c])), inv);
        }

        Px[j+1] = b_mul(b_mul(G_SIGMA, b_sub(Py[j], Px[j])), inv);
        Ball pxz = b_point(0.0), pxy = b_point(0.0);
        for (int m = 0; m <= j; m++) {
            int k = j - m;
            pxz = b_add(pxz, b_add(b_mul(xs[m], Pz[k]), b_mul(zs[k], Px[m])));
            pxy = b_add(pxy, b_add(b_mul(xs[m], Py[k]), b_mul(ys[k], Px[m])));
        }
        Py[j+1] = b_mul(b_sub(b_sub(b_add(xs[j], b_mul(rho, Px[j])), Py[j]), pxz), inv);
        Pz[j+1] = b_mul(b_sub(pxy, b_mul(G_BETA, Pz[j])), inv);
    }

    /* Horner evaluation */
    for (int c = 0; c < 3; c++) {
        Ball sx = Jx[ord][c], sy = Jy[ord][c], sz = Jz[ord][c];
        for (int j = ord - 1; j >= 0; j--) {
            sx = b_add(b_mul(sx, h), Jx[j][c]);
            sy = b_add(b_mul(sy, h), Jy[j][c]);
            sz = b_add(b_mul(sz, h), Jz[j][c]);
        }
        A_out[0][c] = sx; A_out[1][c] = sy; A_out[2][c] = sz;
    }
    Ball spx = Px[ord], spy = Py[ord], spz = Pz[ord];
    for (int j = ord - 1; j >= 0; j--) {
        spx = b_add(b_mul(spx, h), Px[j]);
        spy = b_add(b_mul(spy, h), Py[j]);
        spz = b_add(b_mul(spz, h), Pz[j]);
    }
    P_out[0] = spx; P_out[1] = spy; P_out[2] = spz;
}

static inline Ball eval_horner(const Ball c[], int ord, Ball h) {
    Ball s = c[ord];
    for (int j = ord - 1; j >= 0; j--) s = b_add(b_mul(s, h), c[j]);
    return s;
}

static void mat3_mul_vec(const Ball M[3][3], const Ball v[3], Ball out[3]) {
    for (int i = 0; i < 3; i++) {
        out[i] = b_add(b_add(b_mul(M[i][0], v[0]), b_mul(M[i][1], v[1])), b_mul(M[i][2], v[2]));
    }
}

static void mat3_mul_mat(const Ball A[3][3], const Ball B[3][3], Ball C[3][3]) {
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 3; j++)
            C[i][j] = b_add(b_add(b_mul(A[i][0], B[0][j]), b_mul(A[i][1], B[1][j])), b_mul(A[i][2], B[2][j]));
}

/* Rigorous 3x3 Ball inverse via exact Cramer's rule */
static bool mat3_inv(const Ball M[3][3], Ball inv[3][3]) {
    Ball c00 = b_sub(b_mul(M[1][1], M[2][2]), b_mul(M[1][2], M[2][1]));
    Ball c01 = b_sub(b_mul(M[1][2], M[2][0]), b_mul(M[1][0], M[2][2]));
    Ball c02 = b_sub(b_mul(M[1][0], M[2][1]), b_mul(M[1][1], M[2][0]));
    Ball det = b_add(b_add(b_mul(M[0][0], c00), b_mul(M[0][1], c01)), b_mul(M[0][2], c02));
    Ball idet = b_inv(det);
    if (!b_finite(idet)) return false;

    Ball c10 = b_sub(b_mul(M[0][2], M[2][1]), b_mul(M[0][1], M[2][2]));
    Ball c11 = b_sub(b_mul(M[0][0], M[2][2]), b_mul(M[0][2], M[2][0]));
    Ball c12 = b_sub(b_mul(M[0][1], M[2][0]), b_mul(M[0][0], M[2][1]));

    Ball c20 = b_sub(b_mul(M[0][1], M[1][2]), b_mul(M[0][2], M[1][1]));
    Ball c21 = b_sub(b_mul(M[0][2], M[1][0]), b_mul(M[0][0], M[1][2]));
    Ball c22 = b_sub(b_mul(M[0][0], M[1][1]), b_mul(M[0][1], M[1][0]));

    inv[0][0] = b_mul(c00, idet); inv[0][1] = b_mul(c10, idet); inv[0][2] = b_mul(c20, idet);
    inv[1][0] = b_mul(c01, idet); inv[1][1] = b_mul(c11, idet); inv[1][2] = b_mul(c21, idet);
    inv[2][0] = b_mul(c02, idet); inv[2][1] = b_mul(c12, idet); inv[2][2] = b_mul(c22, idet);
    return true;
}

/* Modified Gram-Schmidt QR with Lohner column pivoting (produces exact point matrix Q_next) */
static void qr_reortho(const Ball AQ[3][3], const Ball r_vec[3], Ball Q_next[3][3]) {
    double M[3][3], scores[3];
    int perm[3] = {0, 1, 2};
    for (int j = 0; j < 3; j++) {
        double n2 = 0.0;
        for (int i = 0; i < 3; i++) { M[i][j] = AQ[i][j].mid; n2 += M[i][j]*M[i][j]; }
        scores[j] = sqrt(n2) * fmax(r_vec[j].rad, 1e-18);
    }
    /* Sort perm descending by scores */
    for (int a = 0; a < 2; a++)
        for (int b = a + 1; b < 3; b++)
            if (scores[perm[b]] > scores[perm[a]]) { int tmp = perm[a]; perm[a] = perm[b]; perm[b] = tmp; }

    double Q[3][3];
    for (int k = 0; k < 3; k++) {
        double v[3] = { M[0][perm[k]], M[1][perm[k]], M[2][perm[k]] };
        for (int j = 0; j < k; j++) {
            double dot = v[0]*Q[0][j] + v[1]*Q[1][j] + v[2]*Q[2][j];
            for (int i = 0; i < 3; i++) v[i] -= dot * Q[i][j];
        }
        double nrm = sqrt(v[0]*v[0] + v[1]*v[1] + v[2]*v[2]);
        if (nrm < 1e-14) {
            /* Fallback orthogonal unit vector */
            double best = -1.0; int bi = 0;
            for (int e = 0; e < 3; e++) {
                double u[3] = {e==0, e==1, e==2};
                for (int j = 0; j < k; j++) {
                    double dot = u[0]*Q[0][j] + u[1]*Q[1][j] + u[2]*Q[2][j];
                    for (int i = 0; i < 3; i++) u[i] -= dot * Q[i][j];
                }
                double un = sqrt(u[0]*u[0] + u[1]*u[1] + u[2]*u[2]);
                if (un > best) { best = un; bi = e; v[0]=u[0]; v[1]=u[1]; v[2]=u[2]; }
            }
            (void)bi;
            nrm = best;
        }
        for (int i = 0; i < 3; i++) Q[i][k] = v[i] / nrm;
    }
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 3; j++)
            Q_next[i][j] = b_point(Q[i][j]);
}

/* Target flags */
#define TGT_BP 1
#define TGT_BM 2
#define TGT_UO 4

typedef struct {
    int hit;          /* 0=none, TGT_BP, TGT_BM, TGT_UO */
    double t_hit;
    double sens[3];   /* sensitivity along axis 0, axis 1, rho */
} FlowResult;

static FlowResult flow_coherent(const Ball u0[3], const Ball Q0[3][3], const Ball r0[3],
                                const Ball S0[3], Ball rho_ball, int targets,
                                double t_max, double h_init, double max_rad) {
    /* TRUE DOUBLETON LOHNER-QR: u_k in u_mid + C*r0 + Q*q + S*drho
     *   u_mid exact point (rad == 0), C_0 = Q0 (exact point matrix), r0 fixed forever
     *   (NEVER QR-wrapped!, 0 in r0), Q_0 = I, q_0 absorbs any rounding radius of u0
     *   so 0 in q_k holds identically at every step (guaranteeing u_mid in U for MVT).
     */
    FlowResult res = {0, 0.0, {0.0, 0.0, 0.0}};
    Ball u_mid[3], C[3][3], Q[3][3], q[3], S[3];
    memcpy(C, Q0, sizeof(C));
    for (int i = 0; i < 3; i++) {
        u_mid[i] = b_point(u0[i].mid);
        q[i] = b_sub(u0[i], u_mid[i]); /* mid == 0, absorbs u0[i].rad exactly */
        for (int j = 0; j < 3; j++) Q[i][j] = b_point(i == j ? 1.0 : 0.0);
    }
    memcpy(S, S0, sizeof(S));

    Ball rho_mid = b_point(rho_ball.mid);
    Ball drho = b_sub(rho_ball, rho_mid);

    Ball Cr0[3], Qq[3], U[3];
    mat3_mul_vec(C, r0, Cr0);
    for (int i = 0; i < 3; i++) U[i] = b_add(b_add(u_mid[i], Cr0[i]), b_add(q[i], b_mul(S[i], drho)));

    if ((targets & TGT_BP) && in_B_doubleton(+1, u_mid, C, r0, Q, q, S, rho_ball, drho, U)) { res.hit = TGT_BP; return res; }
    if ((targets & TGT_BM) && in_B_doubleton(-1, u_mid, C, r0, Q, q, S, rho_ball, drho, U)) { res.hit = TGT_BM; return res; }
    if ((targets & TGT_UO) && in_UO_doubleton(u_mid, C, r0, Q, q, S, drho, U)) { res.hit = TGT_UO; return res; }

    double t = 0.0, h = h_init;
    while (t < t_max) {
        Ball h_a = b_point(h);
        Ball h_box = b_interval(0.0, h);

        /* Step A: Picard-Lindelof rough enclosure Y */
        Ball fU[3], Y[3];
        lorenz_f(U, rho_ball, fU);
        for (int i = 0; i < 3; i++) {
            Ball tmp = b_add(U[i], b_mul(h_box, fU[i]));
            Y[i].mid = tmp.mid;
            Y[i].rad = tmp.rad * 1.5 + 1e-7;
        }
        bool enc_ok = false;
        for (int it = 0; it < 4; it++) {
            Ball fY[3], rhs[3];
            lorenz_f(Y, rho_ball, fY);
            bool all_in = true;
            for (int i = 0; i < 3; i++) {
                rhs[i] = b_add(U[i], b_mul(h_box, fY[i]));
                if (!b_contains_interior(Y[i], rhs[i])) all_in = false;
            }
            if (all_in) { enc_ok = true; break; }
            for (int i = 0; i < 3; i++) {
                Y[i].mid = rhs[i].mid;
                Y[i].rad = rhs[i].rad * 1.5 + 1e-7;
            }
        }
        if (!enc_ok) {
            h *= 0.5;
            if (h < 1e-4) break;
            continue;
        }

        /* Step B: Order-(p+1) remainder over Y */
        Ball rx[TAYLOR_ORD+2], ry[TAYLOR_ORD+2], rz[TAYLOR_ORD+2];
        taylor_coeffs(Y, rho_ball, TAYLOR_ORD + 1, rx, ry, rz);
        Ball h_p1 = b_point(1.0);
        for (int k = 0; k < TAYLOR_ORD + 1; k++) h_p1 = b_mul(h_p1, h_a);
        Ball Rem[3] = { b_mul(rx[TAYLOR_ORD+1], h_p1), b_mul(ry[TAYLOR_ORD+1], h_p1), b_mul(rz[TAYLOR_ORD+1], h_p1) };

        /* Center Taylor */
        Ball cx[TAYLOR_ORD+1], cy[TAYLOR_ORD+1], cz[TAYLOR_ORD+1];
        taylor_coeffs(u_mid, rho_mid, TAYLOR_ORD, cx, cy, cz);
        Ball u_nb[3] = { eval_horner(cx, TAYLOR_ORD, h_a), eval_horner(cy, TAYLOR_ORD, h_a), eval_horner(cz, TAYLOR_ORD, h_a) };

        /* Variational Taylor over (U, rho_ball) */
        Ball A_mat[3][3], P_vec[3];
        taylor_variational(U, rho_ball, TAYLOR_ORD, A_mat, P_vec, h_a);

        /* Doubleton linear part: A*C = C_next (point) + EC (tiny defect) */
        Ball AC[3][3], C_next[3][3], EC[3][3], ECr0[3];
        mat3_mul_mat(A_mat, C, AC);
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++) {
                C_next[i][j] = b_point(AC[i][j].mid);
                EC[i][j] = b_sub(AC[i][j], C_next[i][j]);
            }
        }
        mat3_mul_vec(EC, r0, ECr0);

        /* Coherent rho sensitivity: A*S + P = S_next (point) + ES */
        Ball AS[3], S_nb[3], S_next[3], ES[3];
        mat3_mul_vec(A_mat, S, AS);
        for (int i = 0; i < 3; i++) {
            S_nb[i] = b_add(AS[i], P_vec[i]);
            S_next[i] = b_point(S_nb[i].mid);
            ES[i] = b_sub(S_nb[i], S_next[i]);
        }

        /* Step C: Lohner QR on residual term Q*q */
        Ball AQ[3][3], Q_next[3][3], Q_inv[3][3], D_mat[3][3];
        mat3_mul_mat(A_mat, Q, AQ);
        qr_reortho(AQ, q, Q_next);
        if (!mat3_inv(Q_next, Q_inv)) break;

        Ball u_next[3], err[3], Dq[3], Qe[3], q_next[3];
        for (int i = 0; i < 3; i++) {
            u_next[i] = b_point(u_nb[i].mid);
            err[i] = b_add(b_add(b_sub(u_nb[i], u_next[i]), ECr0[i]),
                           b_add(b_mul(ES[i], drho), Rem[i]));
        }
        mat3_mul_mat(Q_inv, AQ, D_mat);
        mat3_mul_vec(D_mat, q, Dq);
        mat3_mul_vec(Q_inv, err, Qe);
        for (int i = 0; i < 3; i++) q_next[i] = b_add(Dq[i], Qe[i]);

        /* Re-center q_next around 0 so 0 in q_next (and u_mid in U) holds identically for MVT */
        Ball q_mid[3], Qqm[3], u_shift[3], u_shift_err[3], Qinv_us[3];
        for (int i = 0; i < 3; i++) {
            q_mid[i] = b_point(q_next[i].mid);
            q_next[i] = b_sub(q_next[i], q_mid[i]);
        }
        mat3_mul_vec(Q_next, q_mid, Qqm);
        for (int i = 0; i < 3; i++) {
            u_shift[i] = b_add(u_next[i], Qqm[i]);
            u_next[i] = b_point(u_shift[i].mid);
            u_shift_err[i] = b_sub(u_shift[i], u_next[i]);
        }
        mat3_mul_vec(Q_inv, u_shift_err, Qinv_us);
        for (int i = 0; i < 3; i++) q_next[i] = b_add(q_next[i], Qinv_us[i]);

        t += h;
        memcpy(u_mid, u_next, sizeof(u_mid));
        memcpy(C, C_next, sizeof(C));
        memcpy(Q, Q_next, sizeof(Q));
        memcpy(q, q_next, sizeof(q));
        memcpy(S, S_next, sizeof(S));

        mat3_mul_vec(C, r0, Cr0);
        mat3_mul_vec(Q, q, Qq);
        double cur_rad = 0.0;
        for (int i = 0; i < 3; i++) {
            U[i] = b_add(b_add(u_mid[i], Cr0[i]), b_add(Qq[i], b_mul(S[i], drho)));
            if (!b_finite(U[i])) { cur_rad = 1e99; break; }
            if (U[i].rad > cur_rad) cur_rad = U[i].rad;
        }

        if ((targets & TGT_BP) && in_B_doubleton(+1, u_mid, C, r0, Q, q, S, rho_ball, drho, U)) { res.hit = TGT_BP; res.t_hit = t; return res; }
        if ((targets & TGT_BM) && in_B_doubleton(-1, u_mid, C, r0, Q, q, S, rho_ball, drho, U)) { res.hit = TGT_BM; res.t_hit = t; return res; }
        if ((targets & TGT_UO) && in_UO_doubleton(u_mid, C, r0, Q, q, S, drho, U)) { res.hit = TGT_UO; res.t_hit = t; return res; }

        if (cur_rad > max_rad) break;
        if (h < h_init) h = fmin(h_init, h * 1.25);
    }

    res.t_hit = t;
    res.sens[0] = sqrt(C[0][0].mid*C[0][0].mid + C[1][0].mid*C[1][0].mid + C[2][0].mid*C[2][0].mid) * r0[0].rad;
    res.sens[1] = sqrt(C[0][1].mid*C[0][1].mid + C[1][1].mid*C[1][1].mid + C[2][1].mid*C[2][1].mid) * r0[1].rad;
    res.sens[2] = sqrt(S[0].mid*S[0].mid + S[1].mid*S[1].mid + S[2].mid*S[2].mid) * drho.rad;
    return res;
}

/* Adaptive stack item */
typedef struct {
    double a0, a1;   /* axis 0: eta (exit) or x (section) */
    double b0, b1;   /* axis 1: z   (exit) or y (section) */
    double r0, r1;   /* rho interval */
    int depth;
} BoxItem;

typedef struct {
    int mode; /* 0 = exit face E_+, 1 = section Sigma_down */
    BoxItem init;
    /* outputs */
    bool ok;
    long n_bp, n_bm, n_uo, n_skip;
    double max_t;
    int max_depth;
} TaskJob;

static TaskJob *g_jobs = NULL;
static int g_njobs = 0;
static int g_next_job = 0;
static pthread_mutex_t g_mtx = PTHREAD_MUTEX_INITIALIZER;

static void run_job(TaskJob *job) {
    int cap = 4096;
    BoxItem *stk = (BoxItem *)malloc(cap * sizeof(BoxItem));
    int sp = 0;
    stk[sp++] = job->init;

    Ball Q0_exit[3][3] = {
        { b_point(1.0), b_point(0.0), b_point(1.0) },
        { b_neg(G_B_CHIM), b_point(0.0), G_A_CHIM },
        { b_point(0.0), b_point(1.0), b_point(0.0) }
    };
    Ball Q0_id[3][3] = {
        { b_point(1.0), b_point(0.0), b_point(0.0) },
        { b_point(0.0), b_point(1.0), b_point(0.0) },
        { b_point(0.0), b_point(0.0), b_point(1.0) }
    };
    Ball S0_zero[3] = { b_point(0.0), b_point(0.0), b_point(0.0) };
    Ball S0_sec[3]  = { b_point(0.0), b_point(0.0), b_point(1.0) };

    job->ok = true;
    job->n_bp = job->n_bm = job->n_uo = job->n_skip = 0;
    job->max_t = 0.0;
    job->max_depth = 0;

    while (sp > 0) {
        BoxItem it = stk[--sp];
        Ball rb = b_interval(it.r0, it.r1);

        if (job->mode == 1) {
            /* Rigorous skip check: if y_lo > 0 and x_lo * y_lo > 8/3*(rho_hi - 1), outside Sigma_down! */
            if (it.b0 > 0.0) {
                Ball prod = b_mul(b_point(it.a0), b_point(it.b0));
                Ball thresh = b_mul(G_BETA, b_sub(b_point(it.r1), b_point(1.0)));
                if (b_lt(thresh, prod)) {
                    job->n_skip++;
                    continue;
                }
            }
        }

        FlowResult fr;
        if (job->mode == 0) {
            Ball eb = b_interval(it.a0, it.a1);
            Ball zb = b_interval(it.b0, it.b1);
            Ball em = b_point(eb.mid), zm = b_point(zb.mid);
            Ball u0[3] = { b_add(G_DXI, em), b_sub(b_mul(G_A_CHIM, G_DXI), b_mul(G_B_CHIM, em)), zm };
            Ball r0[3] = { b_sub(eb, em), b_sub(zb, zm), b_point(0.0) };
            fr = flow_coherent(u0, Q0_exit, r0, S0_zero, rb, TGT_BP, 6.0, 0.03, 5.0);
        } else {
            Ball xb = b_interval(it.a0, it.a1);
            Ball yb = b_interval(it.b0, it.b1);
            Ball xm = b_point(xb.mid), ym = b_point(yb.mid);
            Ball zm = b_sub(b_point(rb.mid), b_point(1.0));
            Ball u0[3] = { xm, ym, zm };
            Ball r0[3] = { b_sub(xb, xm), b_sub(yb, ym), b_point(0.0) };
            fr = flow_coherent(u0, Q0_id, r0, S0_sec, rb, TGT_BP | TGT_BM | TGT_UO, 4.5, 0.03, 5.0);
        }

        if (fr.hit != 0) {
            if (fr.hit == TGT_BP) job->n_bp++;
            else if (fr.hit == TGT_BM) job->n_bm++;
            else if (fr.hit == TGT_UO) job->n_uo++;
            if (fr.t_hit > job->max_t) job->max_t = fr.t_hit;
            if (it.depth > job->max_depth) job->max_depth = it.depth;
            continue;
        }

        if (it.depth >= 26) {
            fprintf(stderr, "FAIL max depth mode=%d a=[%.6g,%.6g] b=[%.6g,%.6g] r=[%.6g,%.6g]\n",
                    job->mode, it.a0, it.a1, it.b0, it.b1, it.r0, it.r1);
            job->ok = false;
            break;
        }

        if (sp + 2 >= cap) {
            cap *= 2;
            stk = (BoxItem *)realloc(stk, cap * sizeof(BoxItem));
        }

        /* Sensitivity-guided split (with safety check that midpoint strictly separates) */
        int axis = 0;
        double s0 = fr.sens[0], s1 = fr.sens[1], s2 = fr.sens[2];
        if (s1 >= s0 && s1 >= s2) axis = 1;
        else if (s2 >= s0 && s2 >= s1) axis = 2;

        /* Fallback to widest nonzero axis if sensitivities all zero/NaN */
        if (!(s0 > 0.0 || s1 > 0.0 || s2 > 0.0)) {
            double w0 = it.a1 - it.a0, w1 = it.b1 - it.b0, w2 = it.r1 - it.r0;
            axis = (w1 >= w0 && w1 >= w2) ? 1 : ((w2 >= w0) ? 2 : 0);
        }

        BoxItem c1 = it, c2 = it;
        c1.depth = c2.depth = it.depth + 1;
        if (axis == 0) {
            double m = 0.5 * (it.a0 + it.a1);
            if (!(it.a0 < m && m < it.a1)) { job->ok = false; break; }
            c1.a1 = m; c2.a0 = m;
        } else if (axis == 1) {
            double m = 0.5 * (it.b0 + it.b1);
            if (!(it.b0 < m && m < it.b1)) { job->ok = false; break; }
            c1.b1 = m; c2.b0 = m;
        } else {
            double m = 0.5 * (it.r0 + it.r1);
            if (!(it.r0 < m && m < it.r1)) { job->ok = false; break; }
            c1.r1 = m; c2.r0 = m;
        }
        stk[sp++] = c1;
        stk[sp++] = c2;
    }
    free(stk);
}

static void *worker_fn(void *arg) {
    (void)arg;
    while (1) {
        pthread_mutex_lock(&g_mtx);
        int idx = g_next_job++;
        pthread_mutex_unlock(&g_mtx);
        if (idx >= g_njobs) break;
        run_job(&g_jobs[idx]);
    }
    return NULL;
}

static double wall_sec(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

typedef struct {
    long e_boxes;
    long s_bp, s_bm, s_uo, s_skip;
    double e_max_t, s_max_t;
    int e_max_d, s_max_d;
    double wall;
} SliceStats;

static bool certify_rho_rational(int64_t p0, int64_t q0, int64_t p1, int64_t q1,
                                 int n_threads, SliceStats *st) {
    /* Exact rational outward-rounded double enclosure of [p0/q0, p1/q1] */
    Ball b0 = b_frac(p0, q0);
    Ball b1 = b_frac(p1, q1);
    double rl = nextafter(b0.mid - b0.rad, -INFINITY);
    double rh = nextafter(b1.mid + b1.rad, +INFINITY);

    /* Absorbing cylinder radius upper bound: R_max^2 > 16/15 * rh^2 + 1 */
    double R_max = ceil(sqrt((16.0 / 15.0) * rh * rh + 1.0) * 10.0) / 10.0;
    Ball R2_chk = b_sub(b_mul(b_point(R_max), b_point(R_max)),
                        b_add(b_mul(b_frac(16, 15), b_mul(b_point(rh), b_point(rh))), b_point(1.0)));
    if (!b_lt(b_point(0.0), R2_chk)) { fprintf(stderr, "R_max bound failed!\n"); return false; }

    /* Exact outward bounds for exit face E_+ */
    double eta_hi = nextafter(G_DETA.mid + G_DETA.rad, +INFINITY);
    double eta_lo = -eta_hi;
    double z_lo = nextafter(G_ZLO.mid - G_ZLO.rad, -INFINITY);
    double z_hi = nextafter(G_ZHI.mid + G_ZHI.rad, +INFINITY);

    double z_breaks[] = { z_lo, 0.002, 0.006, 0.015, 0.04, 0.1, 0.3, 0.8, 2.0, 5.0, z_hi };
    int nz = (int)(sizeof(z_breaks) / sizeof(z_breaks[0])) - 1;
    int neta = 8;
    int nx = 16, ny = 32;

    int total_jobs = nz * neta + nx * ny;
    g_jobs = (TaskJob *)calloc((size_t)total_jobs, sizeof(TaskJob));
    g_njobs = 0;
    g_next_job = 0;

    for (int iz = 0; iz < nz; iz++) {
        for (int ie = 0; ie < neta; ie++) {
            double e0 = eta_lo + (eta_hi - eta_lo) * ie / neta;
            double e1 = (ie == neta - 1) ? eta_hi : eta_lo + (eta_hi - eta_lo) * (ie + 1) / neta;
            g_jobs[g_njobs].mode = 0;
            g_jobs[g_njobs].init = (BoxItem){ e0, e1, z_breaks[iz], z_breaks[iz+1], rl, rh, 0 };
            g_njobs++;
        }
    }
    for (int ix = 0; ix < nx; ix++) {
        double x0 = R_max * ix / nx;
        double x1 = (ix == nx - 1) ? R_max : R_max * (ix + 1) / nx;
        for (int iy = 0; iy < ny; iy++) {
            double y0 = -R_max + 2.0 * R_max * iy / ny;
            double y1 = (iy == ny - 1) ? R_max : -R_max + 2.0 * R_max * (iy + 1) / ny;
            g_jobs[g_njobs].mode = 1;
            g_jobs[g_njobs].init = (BoxItem){ x0, x1, y0, y1, rl, rh, 0 };
            g_njobs++;
        }
    }

    double t0 = wall_sec();
    pthread_t *th = (pthread_t *)malloc((size_t)n_threads * sizeof(pthread_t));
    for (int i = 0; i < n_threads; i++) pthread_create(&th[i], NULL, worker_fn, NULL);
    for (int i = 0; i < n_threads; i++) pthread_join(th[i], NULL);
    free(th);
    double dt = wall_sec() - t0;

    bool all_ok = true;
    memset(st, 0, sizeof(*st));
    st->wall = dt;
    for (int i = 0; i < g_njobs; i++) {
        if (!g_jobs[i].ok) all_ok = false;
        if (g_jobs[i].mode == 0) {
            st->e_boxes += g_jobs[i].n_bp;
            if (g_jobs[i].max_t > st->e_max_t) st->e_max_t = g_jobs[i].max_t;
            if (g_jobs[i].max_depth > st->e_max_d) st->e_max_d = g_jobs[i].max_depth;
        } else {
            st->s_bp += g_jobs[i].n_bp; st->s_bm += g_jobs[i].n_bm;
            st->s_uo += g_jobs[i].n_uo; st->s_skip += g_jobs[i].n_skip;
            if (g_jobs[i].max_t > st->s_max_t) st->s_max_t = g_jobs[i].max_t;
            if (g_jobs[i].max_depth > st->s_max_d) st->s_max_d = g_jobs[i].max_depth;
        }
    }
    free(g_jobs);

    printf("[%8.4f, %8.4f] %s | E+: %6ld (d=%2d, t=%.2fs) | Sec: B+=%5ld B-=%5ld UO=%5ld skip=%3ld (d=%2d, t=%.2fs) | wall=%.2fs\n",
           (double)p0 / (double)q0, (double)p1 / (double)q1, all_ok ? "CERTIFIED" : "FAILED   ",
           st->e_boxes, st->e_max_d, st->e_max_t,
           st->s_bp, st->s_bm, st->s_uo, st->s_skip, st->s_max_d, st->s_max_t, dt);
    fflush(stdout);
    return all_ok;
}

typedef struct {
    int64_t r0_num, r1_num, r_den;
    int n_slices;
    int64_t dxi_n, dxi_d, deta_n, deta_d, zlo_n, zlo_d;
} BandSpec;

static bool run_band(const BandSpec *b, int n_threads, long *tot_e, long *tot_s) {
    G_DXI  = b_frac(b->dxi_n, b->dxi_d);
    G_DETA = b_frac(b->deta_n, b->deta_d);
    G_ZLO  = b_frac(b->zlo_n, b->zlo_d);
    G_ZHI  = b_frac(10, 1);

    Ball b0 = b_frac(b->r0_num, b->r_den);
    Ball b1 = b_frac(b->r1_num, b->r_den);
    Ball rho_all = b_interval(nextafter(b0.mid - b0.rad, -INFINITY),
                              nextafter(b1.mid + b1.rad, +INFINITY));
    if (!verify_tall_chimney(rho_all)) {
        fprintf(stderr, "FATAL: Tall chimney / basin range verification failed for band [%lld/%lld, %lld/%lld]!\n",
                (long long)b->r0_num, (long long)b->r_den, (long long)b->r1_num, (long long)b->r_den);
        return false;
    }
    printf("\n--- Band [%.4f, %.4f] (%d slices) | Chimney (d_xi=%lld/%lld, d_eta=%lld/%lld, z in [%lld/%lld, 10]) CERTIFIED ---\n",
           (double)b->r0_num / (double)b->r_den, (double)b->r1_num / (double)b->r_den, b->n_slices,
           (long long)b->dxi_n, (long long)b->dxi_d, (long long)b->deta_n, (long long)b->deta_d,
           (long long)b->zlo_n, (long long)b->zlo_d);
    fflush(stdout);

    int64_t q_sub = b->r_den * (int64_t)b->n_slices;
    int64_t step  = b->r1_num - b->r0_num;
    for (int s = 0; s < b->n_slices; s++) {
        int64_t p_lo = b->r0_num * (int64_t)b->n_slices + step * (int64_t)s;
        int64_t p_hi = b->r0_num * (int64_t)b->n_slices + step * (int64_t)(s + 1);
        SliceStats st;
        if (!certify_rho_rational(p_lo, q_sub, p_hi, q_sub, n_threads, &st)) return false;
        *tot_e += st.e_boxes;
        *tot_s += (st.s_bp + st.s_bm + st.s_uo);
    }
    return true;
}

int main(int argc, char **argv) {
    init_globals();
    int n_threads = 12;
    if (argc >= 2 && strcmp(argv[1], "--threads") == 0 && argc >= 3) {
        n_threads = atoi(argv[2]);
    } else if (argc >= 2 && strcmp(argv[1], "--full") == 0 && argc >= 3) {
        n_threads = atoi(argv[2]);
    }
    if (n_threads < 1) n_threads = 1;
    if (n_threads > 64) n_threads = 64;

    /* Three contiguous exact-rational bands covering [1352/100, 13922/1000] = [13.52, 13.922] */
    const BandSpec bands[3] = {
        {  1352,  1390,  100, 19,  18,  100,  6,  100, -2,  1000 },
        {  1390,  1392,  100,  2,  12,  100, 45, 1000, -1,  1000 },
        { 13920, 13922, 1000,  2,   8,  100,  3,  100, -5, 10000 },
    };

    /* Exact rational contiguity check across bands */
    if (bands[0].r1_num * bands[1].r_den != bands[1].r0_num * bands[0].r_den ||
        bands[1].r1_num * bands[2].r_den != bands[2].r0_num * bands[1].r_den) {
        fprintf(stderr, "FATAL: Band contiguity check failed!\n");
        return 1;
    }

    printf("Lorenz-63 Hybrid Rigorous Verifier (Tier 3: rho in [13.52, 13.922], %d threads)\n", n_threads);
    printf("Exact rational basin certificate loaded (80 monomials, c in [%lld/%lld, %lld/%lld], R=%lld/%lld).\n",
           (long long)BASIN_C1_NUM, (long long)BASIN_C1_DEN,
           (long long)BASIN_C2_NUM, (long long)BASIN_C2_DEN,
           (long long)BASIN_R_NUM, (long long)BASIN_R_DEN);
    fflush(stdout);

    double t_all = wall_sec();
    long tot_e = 0, tot_s = 0;
    for (int i = 0; i < 3; i++) {
        if (!run_band(&bands[i], n_threads, &tot_e, &tot_s)) {
            fprintf(stderr, "\nVERIFICATION FAILED on band %d!\n", i + 1);
            return 1;
        }
    }

    printf("\n==============================================================================\n");
    printf("ALL 23 CONTIGUOUS SLICES ACROSS rho in [13.52, 13.922] 100%% CERTIFIED!\n");
    printf("Total exit-face boxes: %ld | Total section boxes: %ld | Wall time: %.2fs\n",
           tot_e, tot_s, wall_sec() - t_all);
    printf("==============================================================================\n");
    return 0;
}
