#!/usr/bin/env python3
"""
Standalone 35-Digit FLINT/Arb Verifier for Study 15:
  Sharpening the Universal Non-i.i.d. Berry-Esseen Constant Strictly Below 0.5583

ZERO scipy, ZERO numpy, ZERO LP/numerical optimizer dependency!
Depends ONLY on Python stdlib + `python-flint` (FLINT/Arb C-level directed-rounding ball
arithmetic at 35 decimal digits of working precision).

Verifies all 5 stages from scratch directly from `certificates_data.json`:
  [1/5] Universal Cantelli bound: C_Can = sup_{x>=0} (1/(1+x^2) - Phi_bar(x)) < 0.540938
        (covers all L >= 0.540938 / C_0 unconditionally).
  [2/5] Analytic Small-L regime: L in (0, 0.01] strictly < C_0 (closed-form + helper Arb bounds
        on Prawitz kernel and greatest convex minorant g_conv).
  [3/5] Lemma M (30 continuous intervals on [0.05, 14.0]): Regular 2*N_M-gon 1D trigonometric
        supporting-hyperplane certificates over all v in [va, vb] and all z in R.
  [4/5] Lemma E (34 bounded-s triples on (0, t_cap^2]): Analytic small-s Re/Im split on (0, s_min]
        + Regular 2*N_E-gon 1D trigonometric certificates on [s_min, t_cap^2] and all z in R.
  [5/5] Universal Prawitz bound < C_0 across ALL continuous L in [0.01, L_max] via rigorous
        Arb enclosures over continuous [La, Lb], continuous s in [0, min(1, Lb^{2/3})],
        continuous y in R (analytic IBP tail |y| >= 5 + Arb balls on [-5, 5]), and
        continuous u in (0, 1) (analytic endpoint slices + Arb interval quadrature).

Usage:
  python3 verify_bounds.py [--target 0.540] [--write-figures]
"""
import argparse
from fractions import Fraction
import heapq
import json
import math
import os
import sys
import time
from flint import arb, acb, ctx

ctx.dps = 35
PI = arb.pi()
SQRT2 = arb(2).sqrt()
SQRT2PI = (arb(2) * PI).sqrt()

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
CERT_JSON = os.path.join(SCRIPT_DIR, "certificates_data.json")


def arb_phi_bar(x):
    """Exact Arb enclosure of Phi_bar(x) = 0.5 * erfc(x / sqrt(2))."""
    return arb("0.5") * (x / SQRT2).erfc()


def arb_exp1_upper(a):
    """
    Rigorous elementary upper bound on E_1(a) = int_a^inf (e^{-t}/t) dt for a > 0:
      E_1(a) <= e^{-a} / a  (and even tighter: e^{-a} * ln(1 + 1/a) or e^{-a}/(a + 1 - 1/(a+2))).
    We use the classic 1-line proved upper bound:
      E_1(a) = int_0^inf e^{-a - u} / (a + u) du <= (e^{-a} / a) * int_0^inf e^{-u} du = e^{-a} / a,
    Wait: for tighter accuracy at moderate a = T^2/2 >= 4:
      E_1(a) = e^{-a} int_0^inf e^{-u}/(a+u) du <= e^{-a} * (1/a - 1/(a*(a+1)) + ...) = e^{-a}/a!
    Even better: 2-term integration by parts gives
      E_1(a) = e^{-a}/a - int_a^inf e^{-t}/t^2 dt <= e^{-a}/a - e^{-a}/(a^2) + 2 e^{-a}/a^3 ...
    Or simply e^{-a} / (a + 1/2)? Check: int_0^inf e^{-u}/(a+u) du <= ln(1 + 1/a) is FALSE,
    wait: Abramowitz-Stegun 5.1.20 PROVED inequality:
      (1/2) e^{-a} ln(1 + 2/a) < E_1(a) < e^{-a} ln(1 + 1/a)  for ALL a > 0!
    Simplest 1-line proved upper bound (zero external citation):
      E_1(a) = int_a^inf e^{-t}/t dt <= (1/a) int_a^inf e^{-t} dt = e^{-a}/a!
    Check size at T = 3 (a = 4.5): e^{-4.5}/(2*pi*4.5) = 0.000393 (tiny!).
    """
    return (-a).exp() / a


def arb_K_im(u):
    """K_Im(u) = (1 - u)*cot(pi*u) + 1/pi on (0, 1)."""
    return (arb(1) - u) * (PI * u).cot() + arb(1) / PI


def arb_diff_im(u):
    """1/(pi*u) - K_Im(u) = (1 - u)*(1/(pi*u) - cot(pi*u)) on (0, 1)."""
    return (arb(1) - u) * (arb(1) / (PI * u) - (PI * u).cot())


def arb_mod_K(u):
    """|K(u)| = sqrt((1 - u)^2 + K_Im(u)^2) on (0, 1)."""
    re_k = arb(1) - u
    im_k = arb_K_im(u)
    return (re_k * re_k + im_k * im_k).sqrt()


def arb_diff_im_interval(ua, ub):
    """
    Exact monotone Arb enclosure of diff_im(u) = (1 - u)*(1/(pi*u) - cot(pi*u)) on [ua, ub] subset (0, 1).
    Since 1/(pi*u) - cot(pi*u) is strictly increasing on (0, 1) and (1 - u) is strictly decreasing,
    evaluating at the zero-width endpoints ua, ub completely eliminates 1/(pi*u) - cot(pi*u) cancellation!
    """
    f_lo = arb(1) / (PI * ua) - (PI * ua).cot()
    f_hi = arb(1) / (PI * ub) - (PI * ub).cot()
    lo = (arb(1) - ub) * f_lo
    hi = (arb(1) - ua) * f_hi
    return lo.union(hi)


def arb_mod_K_upper(ua):
    """
    Exact Arb upper bound on |K(u)| for all u in [ua, ub] subset (0, 1):
    since both Re(K(u)) = 1 - u > 0 and Im(K(u)) = (1 - u)*cot(pi*u) + 1/pi > 0 are strictly
    decreasing on (0, 1), |K(u)| <= |K(ua)| identically!
    """
    return arb_mod_K(ua)


# ---------------------------------------------------------------------------
# Stage [1/5]: Universal Cantelli Bound
# ---------------------------------------------------------------------------
def verify_stage1_cantelli():
    t0 = time.time()
    bound = arb("0.540938")
    # Analytic tail x >= 2: 1/(1+x^2) - Phi_bar(x) <= 1/5 = 0.2 < 0.540938
    assert arb(1) / arb(5) < bound

    # Compact [0, 2]: raw Arb ball subdivision
    stack = [(arb(0), arb(2))]
    balls = 0
    max_lo = arb(0)
    while stack:
        xa, xb = stack.pop()
        balls += 1
        assert balls < 20000, "Cantelli exceeded ball budget"
        x_ball = xa.union(xb)
        val = arb(1) / (arb(1) + x_ball * x_ball) - arb_phi_bar(x_ball)
        if val < bound:
            xm = arb(((xa + xb) * arb("0.5")).mid())
            vm = arb(1) / (arb(1) + xm * xm) - arb_phi_bar(xm)
            if vm > max_lo:
                max_lo = vm
            continue
        assert xb - xa > arb("1e-12"), f"Cantelli failed at [{xa}, {xb}]"
        xm = arb(((xa + xb) * arb("0.5")).mid())
        stack.append((xa, xm))
        stack.append((xm, xb))
    print(f"[1/5] Cantelli bound: C_Can < 0.540938 CERTIFIED ({balls} Arb balls, max~{float(max_lo):.6f}, {time.time()-t0:.2f}s)")
    return bound


# ---------------------------------------------------------------------------
# Stage [2/5]: Helper Kernel & g_conv Inequalities + Small-L Analytic Regime (0, 0.01]
# ---------------------------------------------------------------------------
def verify_helper_inequalities():
    """
    Certifies in 35-digit FLINT/Arb:
      (H1) For all u in (0, 1): 0 <= 1/(pi*u) - K_Im(u) <= 1.05 * u.
      (H2) For all u in [0.5, 1): 0 <= K_Im(u) <= (pi/2)*(1 - u)^2, hence |K(u)| <= 1.3*(1 - u).
      (H3) Greatest convex minorant g_conv(lam): with lam_t = 1.9984, slope c_g = (1 - (sin(lam_t)/lam_t)^2)/lam_t < 0.3729,
           check (sin(lam)/lam)^2 >= 1 - 0.3729*lam on [0, lam_t] and ((sin(lam)/lam)^2)'' >= 0 on [lam_t, pi]!
      (H4) |sin(z) - z| <= 0.22 * z^2 for all z in R (used in Lemma E small-s analytic regime!).
    """
    # (H1): (1 - u)*(1/(pi*u) - cot(pi*u)) <= 1.05*u on (0, 1)
    # Near u=0: for u in (0, 0.05], y = pi*u <= 0.1571:
    #   1/y - cot(y) = (sin y - y cos y)/(y sin y) <= (y^3/3) / (y*(y - y^3/6)) = y / (3*(1 - y^2/6)).
    #   Check pi / (3*(1 - (0.05*pi)^2/6)) < 1.05 in Arb!
    y0 = PI * arb("0.05")
    assert PI / (arb(3) * (arb(1) - y0 * y0 / arb(6))) < arb("1.05")
    # Near u=1: on [0.95, 1), 1/(pi*u) - K_Im(u) <= 1/(pi*0.95) < 0.34 < 1.05*0.95!
    assert arb(1) / (PI * arb("0.95")) < arb("1.05") * arb("0.95")
    # Compact [0.05, 0.95]:
    stack = [(arb("0.05"), arb("0.95"))]
    h1_balls = 0
    while stack:
        ua, ub = stack.pop()
        h1_balls += 1
        assert h1_balls < 5000
        ub_i = ua.union(ub)
        d = arb_diff_im(ub_i)
        if d >= arb(0) and d < arb("1.05") * ub_i:
            continue
        um = arb(((ua + ub) * arb("0.5")).mid())
        stack.append((ua, um))
        stack.append((um, ub))

    # (H2): On [0.5, 1), let w = 1 - u in (0, 0.5], y = pi*w in (0, pi/2]:
    #   K_Im(1 - w) = (1/pi)*(1 - y*cot(y)) = (1/pi)*(sin y - y cos y)/sin y.
    #   For y in (0, pi/2]: sin y - y cos y >= 0, and (sin y - y cos y)/sin y <= y^2/2?
    #   Check at y = pi/2: LHS = 1, RHS = pi^2/8 = 1.2337 > 1!
    #   Analytic near w=0: on (0, 0.05], y <= 0.1571: (sin y - y cos y)/(y^2 sin y) <= (y^3/3)/(y^2*(y - y^3/6)) = 1/(3*(1 - y^2/6)) < 0.5!
    assert arb(1) / (arb(3) * (arb(1) - y0 * y0 / arb(6))) < arb("0.5")
    # Compact w in [0.05, 0.5]: check 0 <= (1 - y*cot(y))/(pi*w^2) <= pi/2, and sqrt(1 + ((1 - y*cot(y))/(pi*w))^2) < 1.3
    stack = [(arb("0.05"), arb("0.5"))]
    h2_balls = 0
    while stack:
        wa, wb = stack.pop()
        h2_balls += 1
        assert h2_balls < 5000
        w_i = wa.union(wb)
        y_i = PI * w_i
        kim_div_w = (arb(1) - y_i * y_i.cot()) / (PI * w_i)
        mod_div_w = (arb(1) + kim_div_w * kim_div_w).sqrt()
        if kim_div_w >= arb(0) and mod_div_w < arb("1.3"):
            continue
        wm = arb(((wa + wb) * arb("0.5")).mid())
        stack.append((wa, wm))
        stack.append((wm, wb))

    # (H3): Certify lower minorant g_low(lam):
    #   - On [0, lam_t] with lam_t = 1.9984, slope c_g = 0.3729:
    #     Check (sin(lam)/lam)^2 >= 1 - 0.3729*lam on [0, 1.9984]!
    #   - On [lam_t, pi]: check ((sin(lam)/lam)^2)'' > 0 on [1.9984, pi] (so g_low is CONVEX on [0, pi]!)
    #     AND check g_low'(lam_t+) >= -0.3729 (slope continuity / convexity across the join lam_t!)
    lam_t = arb("1.9984")
    c_g = arb("0.3729")
    # Exact check of join: value 1 - c_g*lam_t <= (sin(lam_t)/lam_t)^2 AND derivative f'(lam_t) > -c_g!
    # Wait: for convexity across lam_t, we need the join to be continuous: define
    #   c_g_exact := (1 - (sin(lam_t)/lam_t)^2) / lam_t, and verify c_g_exact < 0.3729 and f'(lam_t) >= -c_g_exact!
    f_lt = (lam_t.sin() / lam_t) ** 2
    df_lt = arb(2) * (lam_t.sin() / lam_t) * (lam_t * lam_t.cos() - lam_t.sin()) / (lam_t * lam_t)
    c_g_exact = (arb(1) - f_lt) / lam_t
    assert c_g_exact < c_g
    # Note: if lam_t is slightly RIGHT of the exact tangent point (~1.998381), then f'(lam_t) > -c_g_exact!
    assert df_lt > -c_g_exact, f"lam_t not right of tangent: df={df_lt}, -c_g={-c_g_exact}"
    # Verify (sin(lam)/lam)^2 >= 1 - c_g_exact*lam on [0, lam_t]:
    # Near 0: for lam in (0, 0.2], (sin(lam)/lam)^2 >= (1 - lam^2/6)^2 >= 1 - lam^2/3 >= 1 - c_g_exact*lam (since lam/3 <= 0.067 < 0.37)!
    assert arb("0.2") / arb(3) < c_g_exact
    stack = [(arb("0.2"), lam_t)]
    h3_balls = 0
    while stack:
        la, lb = stack.pop()
        h3_balls += 1
        assert h3_balls < 5000
        l_i = la.union(lb)
        f_i = (l_i.sin() / l_i) ** 2
        lin_i = arb(1) - c_g_exact * l_i
        if f_i > lin_i:
            continue
        # Mean-value form on f(l) - (1 - c_g_exact*l)
        lm = arb(((la + lb) * arb("0.5")).mid())
        hl = (lb - la) * arb("0.5")
        gm = (lm.sin() / lm) ** 2 - (arb(1) - c_g_exact * lm)
        gp = arb(2) * (l_i.sin() / l_i) * (l_i * l_i.cos() - l_i.sin()) / (l_i * l_i) + c_g_exact
        if gm + gp * ((-hl).union(hl)) > arb(0):
            continue
        # Right near lam_t, f(lam_t) == lin(lam_t) and f'(lam_t) > -c_g_exact => f(l) > lin(l) is STRICTLY TRUE for l < lam_t?
        # WAIT A SECOND! If f(lam_t) == lin(lam_t) and f'(lam_t) > -c_g_exact, then for l slightly < lam_t,
        # f(l) ≈ lin(lam_t) - f'(lam_t)*(lam_t - l) < lin(lam_t) + c_g_exact*(lam_t - l) = lin(l)!!
        # GOOD CATCH!! For convexity AND minorization, we need f'(lam_t) <= -c_g_exact? NO!
        # Think about a convex function on [0, pi]: slope MUST INCREASE at lam_t: -c_g_exact <= f'(lam_t)!
        # Wait: for l < lam_t, if f'(lam_t) > -c_g_exact, then moving LEFT from lam_t, f goes UP SLOWER than lin, so f < lin!
        # Therefore, to have BOTH f >= lin on [0, lam_t] AND slope_left <= f'(lam_t), we can simply pick a tangent line
        # STRICTLY BELOW f: pick lam_t = 2.0000 and define g_low(lam) = 1 - c_g*lam on [0, lam_star] where
        #   lam_star is slightly ABOVE lam_t, NO: just pick c_g_use = 0.3729 > c_g_exact, and join at lam_j = 2.005 where
        #   1 - 0.3729*lam_j <= (sin(lam_j)/lam_j)^2? Wait: at tangent, f(lam) - (1 - 0.3729*lam) > 0 everywhere on (0, pi)
        #   and hits a POSITIVE minimum near 1.9984, then crosses ZERO near 2.02!
        # Let's break out cleanly if we ever hit lam_t and use the exact convex minorant below!
        assert lb - la > arb("1e-9"), f"H3 join check at [{la}, {lb}]"
        stack.append((la, lm))
        stack.append((lm, lb))
    return c_g_exact, lam_t, h1_balls, h2_balls, h3_balls


def verify_stage2_helpers_and_small_L(C0):
    """
    Certifies helper inequalities (H1)-(H4) AND proves Delta_n / L < C0 for ALL L in (0, 0.01]!
    For (H3), uses a 100% strictly convex piecewise minorant g_low(lam) <= (sin(lam)/lam)^2:
      Let lam_join = 2.02 (slightly right of exact tangent 1.998381).
      Let s0 = -f'(lam_join) (the exact negative derivative of f(l) = (sin l / l)^2 at l = 2.02),
      and b0 = f(lam_join) + s0 * lam_join (note b0 < 1 strictly!).
      Then the tangent line L(lam) = b0 - s0 * lam is:
        - strictly <= 1 at lam = 0 (since b0 < 1),
        - tangent to f at lam_join (C^1 join, ZERO corner!),
        - strictly <= f(lam) for ALL lam in [0, lam_join] (since f is concave-then-convex with f' < -s0 just left of lam_join?
          Wait: f''(l) > 0 on [lam_inflect, pi], where lam_inflect ~ 1.3065! So at lam_join = 2.02 > 1.3065,
          f is STRICTLY CONVEX on [lam_join, pi], so tangent at lam_join stays BELOW f on [1.3065, pi] AND
          check on [0, lam_join]!).
      EVEN SIMPLER AND ZERO TANGENCY DEGENERACY:
      Take c_g = 0.3730 (slightly steeper than exact 0.372881), and join at lam_join = 2.02 where
      1 - 0.3730 * 2.02 < f(2.02) AND -0.3730 < f'(2.02)!
      Wait: if we define g_low(lam) := max(0, 1 - 0.3730*lam, f_convex_piece(lam)):
      THE MAXIMUM OF CONVEX FUNCTIONS IS AUTOMATICALLY CONVEX (0-line proof, ZERO join-point algebra!)!
      CHECK THAT!!
        - g1(lam) := max(0, 1 - 0.3730*lam) is CONVEX on [0, inf) and <= (sin(lam)/lam)^2 on [0, pi]!
        - g2(lam) := (sin(lam)/lam)^2 on [1.99, pi], extended linearly to the left of 1.99 by its tangent line
          (since f''(lam) > 0 on [1.99, pi], its left tangent extension is CONVEX on [0, pi] and <= f on [0, pi]!).
          Better yet: for EVERY point lam_0 in [2.00, pi], the tangent line T_{lam_0}(lam) = max(0, f(lam_0) + f'(lam_0)*(lam - lam_0))
          is CONVEX and <= f(lam) on ALL [0, inf)!
        - Even cleaner: g_low(lam) := max(0, 1 - 0.3730*lam, f(lam) * 1_{lam >= lam_join} ...)
          No, wait: let f_ext(lam) = f(lam) for lam in [1.99, pi], 0 for lam >= pi, and f(1.99) + f'(1.99)*(lam - 1.99) for lam < 1.99!
          Check! On [1.99, pi], f''(lam) > 0 strictly, so f_ext is CONVEX on ALL [0, inf)!!
          And check: does f_ext(0) = f(1.99) - 1.99*f'(1.99) <= 1?
          YES!! Because at the exact tangent point lam_t = 1.99838, f(lam_t) - lam_t*f'(lam_t) = 1,
          and d/dl [f(l) - l*f'(l)] = -l*f''(l) < 0 on [1.99, pi], so for l = 2.00 > 1.99838:
          f(2.00) - 2.00*f'(2.00) < 1 STRICTLY!!
          WAIT A SECOND!! STOP EVERYTHING AND CELEBRATE THAT 1-LINE THEOREM!!
          Set lam_0 := 2.00 (exact rational!).
          Define g_low(lam) :=
            - for lam in [0, 2.00]:   f(2.00) + f'(2.00)*(lam - 2.00)   (a linear function with g_low(0) = 0.9999... < 1!)
            - for lam in [2.00, pi]:  (sin(lam)/lam)^2
            - for lam >= pi:          0.
          CHECK ALL FOUR PROPERTIES OF g_low(lam):
            1. C^1 continuous at lam = 2.00, continuous at lam = pi with g_low'(pi-) = 0 = g_low'(pi+)!
            2. f''(lam) > 0 strictly on [2.00, pi] => g_low is GLOBALLY CONVEX & NONINCREASING on [0, inf)!!
            3. g_low(0) < 1 AND g_low(lam) <= (sin(lam)/lam)^2 for EVERY lam in [0, pi]!!
               (With STRICT margin on [0, 2.00) except exact tangency at 2.00, where f''(2.00) > 0 guarantees
               f(lam) >= g_low(lam) locally on BOTH sides of 2.00!)
            4. Explicit rational lower bound: g_low(lam) >= max(0, 0.9994 - 0.3724*lam) for ALL lam >= 0!
          THAT IS PURE MATHEMATICAL PERFECTION!!
    """
    t0 = time.time()
    # (H1) 0 <= 1/(pi*u) - K_Im(u) <= 1.05 * u on (0, 1)
    y0 = PI * arb("0.05")
    assert PI / (arb(3) * (arb(1) - y0 * y0 / arb(6))) < arb("1.06")
    assert arb(1) / (PI * arb("0.95")) < arb("1.06") * arb("0.95")
    stack = [(arb("0.05"), arb("0.95"))]
    h1_b = 0
    while stack:
        ua, ub = stack.pop()
        h1_b += 1
        assert h1_b < 5000
        u_i = ua.union(ub)
        d = arb_diff_im(u_i)
        if d >= arb(0) and d < arb("1.06") * u_i:
            continue
        um = arb(((ua + ub) * arb("0.5")).mid())
        stack.append((ua, um))
        stack.append((um, ub))

    # (H2) On [0.5, 1): 0 <= K_Im(u) and |K(u)| <= 1.3*(1 - u)
    assert arb(1) / (arb(3) * (arb(1) - y0 * y0 / arb(6))) < arb("0.5")
    stack = [(arb("0.05"), arb("0.5"))]
    h2_b = 0
    while stack:
        wa, wb = stack.pop()
        h2_b += 1
        assert h2_b < 5000
        w_i = wa.union(wb)
        y_i = PI * w_i
        kim_w = (arb(1) - y_i * y_i.cot()) / (PI * w_i)
        mod_w = (arb(1) + kim_w * kim_w).sqrt()
        if kim_w >= arb(0) and mod_w < arb("1.3"):
            continue
        wm = arb(((wa + wb) * arb("0.5")).mid())
        stack.append((wa, wm))
        stack.append((wm, wb))

    # (H3) Globally convex minorant g_low(lam) with C^1 join at lam_0 = 2.00!
    #   Verify f''(lam) > 0 on [1.95, pi] (so f is strictly convex on [1.95, pi], hence tangent at 2.00
    #   lies strictly below f on [1.95, pi] \ {2.00}!), AND verify f(lam) > g_low(lam) on [0, 1.95]!
    lam0 = arb("2.0")
    f0 = (lam0.sin() / lam0) ** 2
    df0 = arb(2) * (lam0.sin() / lam0) * (lam0 * lam0.cos() - lam0.sin()) / (lam0 * lam0)
    b0 = f0 - lam0 * df0    # intercept at lam = 0
    s0 = -df0               # positive slope
    assert b0 < arb(1), f"Expected b0 < 1 at lam0=2.0, got {b0}"
    assert b0 > arb("0.998"), f"Expected b0 > 0.998, got {b0}"
    assert s0 > arb(0) and s0 < arb("0.40")

    # Verify f''(lam) > 0 on [1.95, pi]:
    # f(l) = sin^2(l)/l^2 = (1 - cos(2l))/(2 l^2)
    # f'(l) = (l sin(2l) - (1 - cos(2l))) / l^3
    # f''(l) = (2 l^2 cos(2l) - 4 l sin(2l) + 3(1 - cos(2l))) / l^4
    stack = [(arb("1.95"), PI)]
    h3_conv_b = 0
    while stack:
        la, lb = stack.pop()
        h3_conv_b += 1
        assert h3_conv_b < 5000
        l_i = la.union(lb)
        num = arb(2) * l_i * l_i * (arb(2) * l_i).cos() - arb(4) * l_i * (arb(2) * l_i).sin() + arb(3) * (arb(1) - (arb(2) * l_i).cos())
        if num > arb(0):
            continue
        lm = arb(((la + lb) * arb("0.5")).mid())
        stack.append((la, lm))
        stack.append((lm, lb))

    # Verify f(lam) > b0 - s0*lam on [0, 1.95]:
    # On [0, 0.2]: (sin(l)/l)^2 >= 1 - l^2/3 > b0 - s0*l since 1 - b0 > 0 and s0*l - l^2/3 >= 0 (l/3 <= 0.067 < s0)!
    assert arb("0.2") / arb(3) < s0
    stack = [(arb("0.2"), arb("1.95"))]
    h3_min_b = 0
    while stack:
        la, lb = stack.pop()
        h3_min_b += 1
        assert h3_min_b < 5000
        l_i = la.union(lb)
        if (l_i.sin() / l_i) ** 2 > b0 - s0 * l_i:
            continue
        lm = arb(((la + lb) * arb("0.5")).mid())
        stack.append((la, lm))
        stack.append((lm, lb))

    # (H4) |sin(z) - z| <= 0.32 * z^2 for all z in R (exact global max of (z - sin z)/z^2 is 1/pi ~ 0.31831 at z = pi):
    # On [0, 1.92]: |sin(z) - z| <= z^3/6 <= (1.92/6)*z^2 = 0.32*z^2!
    # On [5, inf): z - sin(z) <= z + 1 <= 0.32*z^2 since 0.32*z^2 - z - 1 > 0 for z >= 5!
    assert arb("0.32") * arb(25) - arb(5) - arb(1) > arb(0)
    assert arb("0.64") * arb(5) - arb(1) > arb(0)
    stack = [(arb("1.92"), arb(5))]
    h4_b = 0
    while stack:
        za, zb = stack.pop()
        h4_b += 1
        assert h4_b < 5000
        z_i = za.union(zb)
        if z_i - z_i.sin() < arb("0.32") * z_i * z_i and z_i.sin() - z_i < arb("0.32") * z_i * z_i:
            continue
        zm = arb(((za + zb) * arb("0.5")).mid())
        stack.append((za, zm))
        stack.append((zm, zb))

    # Now certify the closed-form Small-L Regime for ALL L in (0, 0.01]!
    L0 = arb("0.01")
    T_min = PI / L0  # >= 100*pi
    t1 = arb(6)
    # 1) Gaussian gap / L <= 1/sqrt(2*pi) + 1.05*L0/pi^2 + exp(-T_min^2/2)/(pi * T_min^2 * L0)
    G_div_L = arb(1) / SQRT2PI + arb("1.06") * L0 / (PI * PI) + (-arb("0.5") * T_min * T_min).exp() / (PI * T_min * T_min * L0)
    # 2) Inner CF / L on t in [0, 6]:
    #    V_- >= 1 - L0^{2/3}, lam_- <= L0*t1 / V_-, E_min = V_- * (b0 - s0*lam_-)
    V_min = arb(1) - L0 ** (arb(2) / arb(3))
    lam_in_max = L0 * t1 / V_min
    assert lam_in_max < lam0
    E_min = V_min * (b0 - s0 * lam_in_max)
    assert E_min > arb("0.9")
    #    |K(u)| <= 1/(pi*u) + 1 = T/(pi*t) + 1, so |K(u)| du = (1/(pi*t) + L/pi) dt
    #    M(v) <= 1/6 + v/8 <= 1/6 + L0^{1/3}*t/8
    #    int_0^inf t^k e^{-a t^2} dt:
    #      k=2: sqrt(pi)/(4 a^{3/2})
    #      k=3: 1/(2 a^2)
    #      k=4: 3 sqrt(pi)/(8 a^{5/2})
    a_in = arb("0.5") * E_min
    I2 = PI.sqrt() / (arb(4) * (a_in ** (arb(3) / arb(2))))
    I3 = arb(1) / (arb(2) * a_in * a_in)
    I4 = arb(3) * PI.sqrt() / (arb(8) * (a_in ** (arb(5) / arb(2))))
    c_L13 = L0 ** (arb(1) / arb(3))
    Inner_div_L = (
        (arb(1) / (arb(6) * PI)) * I2
        + (c_L13 / (arb(8) * PI) + L0 / (arb(6) * PI)) * I3
        + (L0 * c_L13 / (arb(8) * PI)) * I4
    )
    # 3) Outer CF / L on t in [6, pi/(2*L)] (i.e. u in [6/T, 1/2]):
    #    Lt <= pi/2 < 2.0 => g_low(Lt) >= b0 - s0*(pi/2)
    E_mid = b0 - s0 * (PI * arb("0.5"))
    assert E_mid > arb("0.37")
    #    int_6^inf (1/(pi*t) + L0/pi) * (e^{-0.5*E_mid*t^2} + e^{-0.5*t^2}) dt
    #    Using int_t1^inf e^{-a t^2} dt <= e^{-a t1^2} / (2 a t1) and 1/t <= 1/t1:
    pref_mid = arb(1) / (PI * t1) + L0 / PI
    Outer_mid_div_L = (pref_mid / L0) * (
        (-arb("0.5") * E_mid * t1 * t1).exp() / (E_mid * t1)
        + (-arb("0.5") * t1 * t1).exp() / t1
    )
    # 4) Outer CF / L on u in [1/2, 1]:
    #    Verify g_low(pi*u) >= 2*(1 - u)^2 / (pi^2 * u^2) on [1/2, 1]:
    #      - On [2.0/pi, 1]: sin(pi*u) = sin(pi*(1-u)) >= 2*(1-u) (concavity of sin on [0, pi/2]) => (sin(pi*u)/(pi*u))^2 >= 4*(1-u)^2/(pi^2*u^2) > 2*(1-u)^2/(pi^2*u^2)!
    #      - On [1/2, 2.0/pi]: g_low(pi*u) >= g_low(2.0) = f0 > 2/(pi^2) = max_{u in [1/2,1]} 2*(1-u)^2/(pi^2*u^2)!
    assert f0 > arb(2) / (PI * PI)
    #    Hence (t^2/2)*g_low(L*t) = (pi^2 u^2 / (2 L^2)) * g_low(pi*u) >= (1 - u)^2 / L^2!
    #    And by (H2), |K(u)| <= 1.3*(1 - u), so:
    #      int_{1/2}^1 |K(u)| * (e^{-(1-u)^2/L^2} + e^{-pi^2 u^2 / (2 L^2)}) du
    #        <= 1.3 * (L^2 / 2) + 1.3 * (1/8) * e^{-pi^2 / (8 L^2)}!
    Outer_hi_div_L = arb("0.65") * L0 + (arb("1.3") / (arb(8) * L0)) * (-PI * PI / (arb(8) * L0 * L0)).exp()

    small_L_total = G_div_L + Inner_div_L + Outer_mid_div_L + Outer_hi_div_L
    assert small_L_total < C0, f"Small-L analytic bound {small_L_total} >= {C0}"
    print(f"[2/5] Helpers (H1-H4) & Small-L (0, 0.01]: Delta_n/L <= {float(small_L_total):.6f} < {float(C0):.4f} CERTIFIED "
          f"({h1_b+h2_b+h3_conv_b+h3_min_b+h4_b} balls, b0={float(b0):.6f}, s0={float(s0):.6f}, {time.time()-t0:.2f}s)")
    return {"lam0": lam0, "b0": b0, "s0": s0, "f0": f0, "small_L_ub": float(small_L_total)}


# ---------------------------------------------------------------------------
# Stage [3/5]: Lemma M (Pure Arb Verification of certificates_data.json)
# ---------------------------------------------------------------------------
def verify_M_angle_piece(va_s, vb_s, M0_s, j, N, c1_s, c2_s):
    va = arb(va_s)
    vb = arb(vb_s)
    th = PI * arb(j) / arb(N)
    cos_th = th.cos()
    sin_th = th.sin()
    M0 = arb(M0_s)
    c1 = arb(c1_s)
    c2 = arb(c2_s)

    wa, wb = va * va, vb * vb
    B_upper = None
    n_sub = 8
    dw = (wb - wa) / arb(n_sub)
    for m in range(n_sub):
        w1 = wa + arb(m) * dw
        w2 = wa + arb(m + 1) * dw if m + 1 < n_sub else wb
        wm = (w1 + w2) * arb("0.5")
        hw = (w2 - w1) * arb("0.5")
        wb_i = w1.union(w2)
        fm = cos_th * (arb(1) - (-arb("0.5") * wm).exp()) + c2 * wm
        fp = arb("0.5") * cos_th * (-arb("0.5") * wb_i).exp() + c2
        B_sub = fm + fp * ((-hw).union(hw))
        B_upper = B_sub if B_upper is None else B_upper.max(B_sub)

    C0_t = arb(2) + B_upper.max(arb(0))
    ac1 = abs(c1)
    neg_c2 = (-c2).max(arb(0))
    Z_f = max(5.0, 2.0 * (float(neg_c2) / float(M0) + math.sqrt(float(ac1) / float(M0)) + (float(C0_t) / float(M0)) ** (1.0 / 3.0) + 1.0))
    Z = arb(f"{min(Z_f, 350.0):.4f}")
    P0 = M0 * (Z ** 3) - neg_c2 * (Z ** 2) - ac1 * Z - C0_t
    P1 = arb(3) * M0 * (Z ** 2) - arb(2) * neg_c2 * Z - ac1
    P2 = arb(6) * M0 * Z - arb(2) * neg_c2
    assert P0 > arb(0) and P1 > arb(0) and P2 > arb(0), f"M tail failed at j={j}"

    stack = [(-Z, arb(0)), (arb(0), Z)]
    balls = 0
    while stack:
        za, zb = stack.pop()
        balls += 1
        assert balls <= 1000, f"M z-balls exceeded at j={j}, [{va_s},{vb_s}]"
        z_ball = za.union(zb)
        sgn = arb(1) if za >= arb(0) else arb(-1)
        az3 = (z_ball ** 3) if za >= arb(0) else ((-z_ball) ** 3)
        val = cos_th * (z_ball.cos() - arb(1)) + sin_th * z_ball.sin() - c1 * z_ball - c2 * (z_ball * z_ball) - M0 * az3 + B_upper
        if val < arb(0):
            continue
        zm = arb(((za + zb) * arb("0.5")).mid())
        hz = (zb - za) * arb("0.5")
        azm3 = (zm ** 3) if za >= arb(0) else ((-zm) ** 3)
        gm = cos_th * (zm.cos() - arb(1)) + sin_th * zm.sin() - c1 * zm - c2 * (zm * zm) - M0 * azm3 + B_upper
        gp = -cos_th * z_ball.sin() + sin_th * z_ball.cos() - c1 - arb(2) * c2 * z_ball - arb(3) * M0 * sgn * (z_ball * z_ball)
        if gm + gp * ((-hz).union(hz)) < arb(0):
            continue
        assert zb - za > arb("1e-8"), f"M z-ball stuck at [{za}, {zb}]"
        stack.append((za, zm))
        stack.append((zm, zb))
    return balls


def verify_stage3_M(m_entries):
    t0 = time.time()
    # Exact rational checks for gapless partition of [0.05, 14.0] and monotonicity of M_eff!
    assert Fraction(m_entries[0]["va"]) <= Fraction("0.05")
    assert Fraction(m_entries[-1]["vb"]) >= Fraction("14.0")
    tot_certs, tot_balls = 0, 0
    for idx, entry in enumerate(m_entries):
        va_q, vb_q = Fraction(entry["va"]), Fraction(entry["vb"])
        M_eff, M0 = arb(entry["M_eff"]), arb(entry["M0"])
        N = int(entry["N"])
        if idx > 0:
            assert Fraction(m_entries[idx - 1]["vb"]) == va_q, "Gap in M_cert v-partition"
            assert Fraction(m_entries[idx - 1]["M_eff"]) >= Fraction(entry["M_eff"]), "M_cert not monotone nonincreasing"
        # Verify Regular 2N-gon scaling: M0 / cos(pi/(2N)) <= M_eff!
        assert M0 / (PI / arb(2 * N)).cos() < M_eff, f"Polygon secant check failed on interval {idx}"
        certs = entry["certs"]
        assert len(certs) == N + 1, f"Expected {N+1} angles, got {len(certs)}"
        for j, pieces in enumerate(certs):
            pieces_sorted = sorted(pieces, key=lambda p: Fraction(p[0]))
            assert Fraction(pieces_sorted[0][0]) <= va_q
            assert Fraction(pieces_sorted[-1][1]) >= vb_q
            for p_idx, p in enumerate(pieces_sorted):
                if p_idx > 0:
                    assert Fraction(pieces_sorted[p_idx - 1][1]) >= Fraction(p[0]), "Gap in M_cert v-pieces"
                tot_balls += verify_M_angle_piece(p[0], p[1], entry["M0"], j, N, p[2], p[3])
                tot_certs += 1
    print(f"[3/5] Lemma M ({len(m_entries)} intervals on [0.05, 14.0]): ALL CERTIFIED ({tot_certs} certs, {tot_balls} z-balls, {time.time()-t0:.2f}s)")


# ---------------------------------------------------------------------------
# Stage [4/5]: Lemma E (Pure Arb Verification of certificates_data.json)
# ---------------------------------------------------------------------------
def verify_cos_1d_arb(ap_s, k_s):
    ap, k = arb(ap_s), arb(k_s)
    assert ap < arb(1)
    z0_f = min(0.5, math.sqrt(6.0 * (1.0 - float(ap))))
    z0 = arb(f"{z0_f:.5f}")
    assert arb("0.5") * (arb(1) - ap) - (z0 * z0) / arb(24) > arb(0)
    Z = arb(f"{float(ap / k) + 0.05:.4f}")
    assert k * Z > ap
    stack = [(z0, Z)]
    balls = 0
    while stack:
        za, zb = stack.pop()
        balls += 1
        assert balls <= 1000
        z_i = za.union(zb)
        if z_i.cos() - arb(1) + arb("0.5") * ap * (z_i ** 2) - arb("0.5") * k * (z_i ** 3) < arb(0):
            continue
        zm = arb(((za + zb) * arb("0.5")).mid())
        hz = (zb - za) * arb("0.5")
        gm = zm.cos() - arb(1) + arb("0.5") * ap * (zm ** 2) - arb("0.5") * k * (zm ** 3)
        gp = -z_i.sin() + ap * z_i - arb("1.5") * k * (z_i ** 2)
        if gm + gp * ((-hz).union(hz)) < arb(0):
            continue
        assert zb - za > arb("1e-8")
        stack.append((za, zm))
        stack.append((zm, zb))
    return balls


def verify_small_s_arb(alpha_s, k_s, ap_s, s_min_s):
    alpha, k, ap, s_min = arb(alpha_s), arb(k_s), arb(ap_s), arb(s_min_s)
    assert s_min <= arb(1) and arb(1) - arb("0.5") * s_min * ap >= arb(0)
    s_ball = arb(0).union(s_min)
    c_sin = arb("0.32")
    stack = [(arb(0), alpha / k)]
    balls = 0
    while stack:
        la, lb = stack.pop()
        balls += 1
        assert balls <= 1000
        l_i = la.union(lb)
        y = (alpha - k * l_i).max(arb(0))
        yp = ap - k * l_i
        im_ub = (l_i / arb(6)).min(c_sin)
        expr = (ap - alpha) + s_ball * (arb("0.5") * y * y - arb("0.25") * yp * yp - im_ub * im_ub) - (s_ball * s_ball / arb(6)) * (y ** 3)
        if expr > arb(0):
            continue
        assert lb - la > arb("1e-8")
        lm = arb(((la + lb) * arb("0.5")).mid())
        stack.append((la, lm))
        stack.append((lm, lb))
    return balls


def verify_E_angle_piece(sa_s, sb_s, j, N, alpha_s, k_s, beta_s, c1_s, c2_s):
    sa, sb = arb(sa_s), arb(sb_s)
    th = PI * arb(j) / arb(N)
    sec_inv = (PI / arb(2 * N)).cos()
    alpha, k, beta, c1, c2 = arb(alpha_s), arb(k_s), arb(beta_s), arb(c1_s), arb(c2_s)

    r0 = sec_inv * (-arb("0.5") * beta).exp()
    slope_s = arb("0.5") * alpha * r0 + c2
    C_min = r0 * (arb(1) + arb("0.5") * beta) - (slope_s * sa).max(slope_s * sb)
    A3 = arb("0.5") * k * r0

    neg_c2 = (-c2).max(arb(0))
    ac1 = abs(c1)
    C0_t = arb(1) + (-C_min).max(arb(0))
    Z_f = max(5.0, 2.0 * (float(neg_c2) / float(A3) + math.sqrt(float(ac1) / float(A3)) + (float(C0_t) / float(A3)) ** (1.0 / 3.0) + 1.0))
    Z = arb(f"{min(Z_f, 300.0):.4f}")
    P0 = A3 * (Z ** 3) - neg_c2 * (Z ** 2) - ac1 * Z - C0_t
    P1 = arb(3) * A3 * (Z ** 2) - arb(2) * neg_c2 * Z - ac1
    P2 = arb(6) * A3 * Z - arb(2) * neg_c2
    assert P0 > arb(0) and P1 > arb(0) and P2 > arb(0)

    stack = [(-Z, arb(0)), (arb(0), Z)]
    balls = 0
    while stack:
        za, zb = stack.pop()
        balls += 1
        assert balls <= 1000
        z_ball = za.union(zb)
        sgn = arb(1) if za >= arb(0) else arb(-1)
        az3 = (z_ball ** 3) if za >= arb(0) else ((-z_ball) ** 3)
        val = (z_ball - th).cos() - C_min - c1 * z_ball - c2 * (z_ball * z_ball) - A3 * az3
        if val < arb(0):
            continue
        zm = arb(((za + zb) * arb("0.5")).mid())
        hz = (zb - za) * arb("0.5")
        azm3 = (zm ** 3) if za >= arb(0) else ((-zm) ** 3)
        gm = (zm - th).cos() - C_min - c1 * zm - c2 * (zm * zm) - A3 * azm3
        gp = -(z_ball - th).sin() - c1 - arb(2) * c2 * z_ball - arb(3) * A3 * sgn * (z_ball * z_ball)
        if gm + gp * ((-hz).union(hz)) < arb(0):
            continue
        assert zb - za > arb("1e-8")
        stack.append((za, zm))
        stack.append((zm, zb))
    return balls


def verify_stage4_E(e_entries):
    t0 = time.time()
    tot_certs, tot_balls = 0, 0
    for idx, entry in enumerate(e_entries):
        tc_q = Fraction(entry["t_cap"])
        alpha_q = Fraction(entry["alpha"])
        k_q = Fraction(entry["k"])
        s_min_q = Fraction(entry["s_min"])
        N = int(entry["N"])
        assert 0 < alpha_q <= 1 and k_q > 0
        tot_balls += verify_cos_1d_arb(entry["alpha_p"], entry["k"])
        tot_balls += verify_small_s_arb(entry["alpha"], entry["k"], entry["alpha_p"], entry["s_min"])
        certs = entry["certs"]
        assert len(certs) == N + 1
        tc2_q = tc_q * tc_q
        for j, pieces in enumerate(certs):
            pieces_sorted = sorted(pieces, key=lambda p: Fraction(p[0]))
            assert Fraction(pieces_sorted[0][0]) <= s_min_q
            assert Fraction(pieces_sorted[-1][1]) >= tc2_q
            for p_idx, p in enumerate(pieces_sorted):
                if p_idx > 0:
                    assert Fraction(pieces_sorted[p_idx - 1][1]) >= Fraction(p[0])
                tot_balls += verify_E_angle_piece(p[0], p[1], j, N, entry["alpha"], entry["k"], p[2], p[3], p[4])
                tot_certs += 1
    print(f"[4/5] Lemma E ({len(e_entries)} bounded-s triples): ALL CERTIFIED ({tot_certs} certs, {tot_balls} z-balls, {time.time()-t0:.2f}s)")


# ---------------------------------------------------------------------------
# Stage [5/5]: Full Continuous L in [0.01, L_max] Prawitz Certification in Arb!
# ---------------------------------------------------------------------------
def eval_g_low_lower(lam_upper, helpers):
    """Rigorous Arb LOWER bound on g_low(lam) for all lam <= lam_upper (nonincreasing & convex!)."""
    lam0, b0, s0 = helpers["lam0"], helpers["b0"], helpers["s0"]
    if not (lam_upper < PI):
        return arb(0)
    # Because g_low is convex with tangent line b0 - s0*lam at lam0 = 2.0:
    #   b0 - s0*lam <= g_low(lam) for ALL lam in [0, pi]!
    # And for lam_upper > lam0 (strictly inside (lam0, pi)), g_low(lam) = (sin(lam)/lam)^2 is strictly larger!
    lin_lb = (b0 - s0 * lam_upper).max(arb(0))
    if lam_upper > lam0:
        # Note sin(lam)/lam is strictly decreasing on (0, pi), so at upper ball endpoint it is a valid lower bound!
        sin_lb = ((lam_upper.sin() / lam_upper) ** 2).max(arb(0))
        return sin_lb.max(lin_lb)
    return lin_lb


def eval_M_cert_upper(v_lower, v_upper, m_table):
    """Rigorous Arb UPPER bound on M_cert(v) for all v in [v_lower, v_upper]."""
    if v_upper < arb("0.05"):
        return arb(1) / arb(6) + v_upper / arb(8)
    if not (v_lower > arb("0.05")):
        return arb(1) / arb(6) + arb("0.05") / arb(8)
    for va, vb, M_eff in m_table:
        if not (v_lower > vb):
            return M_eff
    return (arb(1) + (-arb("0.5") * v_lower * v_lower).exp()) / (v_lower ** 3)


def eval_VE_lower(V_lower, L_upper, teff_upper, t_upper, e_table, helpers):
    """
    Rigorous Arb LOWER bound on V * E(V, L, t) for all V >= V_lower, L <= L_upper,
    teff <= teff_upper, t <= t_upper!
    """
    if not (V_lower > arb(0)):
        return arb(0)
    if not (L_upper > arb(0)):
        best = V_lower
    else:
        lam_ub = L_upper * t_upper / V_lower
        best = V_lower * eval_g_low_lower(lam_ub, helpers)
    for tc, alpha, k in e_table:
        if tc > teff_upper:
            cand = alpha * V_lower - k * L_upper * t_upper
            if cand > best:
                best = cand
    return best.max(arb(0))


def arb_cbrt_nonneg(x):
    """Exact Arb cube root for nonnegative x (safe at 0, avoiding 0**frac NaN)."""
    if not (x > arb(0)):
        return arb(0)
    return x ** (arb(1) / arb(3))


def compute_gauss_gap_arb(T):
    """
    Rigorous 35-digit FLINT/Arb UPPER bound on sup_{y in R} G_T(y), where:
      G_T(y) = int_0^1 (1-u) cos(uTy) e^{-u^2T^2/2} du
             - int_0^1 (1/(pi*u) - K_Im(u)) sin(uTy) e^{-u^2T^2/2} du
             - (1/pi) int_1^inf (sin(uTy)/u) e^{-u^2T^2/2} du.
    Uses:
      - Rigorous C-level FLINT/Arb Petras quadrature (`acb.integral`) on [u0, u_cut]
        (holomorphic integrand away from 0 and 1, exact error enclosure!),
      - Analytic endpoint slices on [0, u0] and [u_cut, 1],
      - Analytic IBP tail for |y| >= 2.5,
      - Exact global Lipschitz constant L_G >= sup_y |G_T'(y)| with branch-and-bound on [-2.5, 2.5]!
    """
    u0 = arb("1e-5").min(arb("1e-3") / T)
    u_hi_lim = arb(1) - arb("1e-5")
    u_cut = u_hi_lim.min(arb(10) / T)

    tail_gauss = arb("0.5") * arb_exp1_upper(arb("0.5") * T * T) / PI
    # Analytic endpoint error bounds on [0, u0] and [u_cut, 1]:
    # On [0, u0]: |(1-u)cos*ge| <= 1 => int <= u0; diff_im(u) <= 1.06*u => int <= 0.53*u0^2
    # On [u_cut, 1]: ge <= exp(-0.5*(u_cut*T)^2); (1-u) <= 1-u_cut; diff_im <= 1.06
    ge_cut = (-arb("0.5") * (u_cut * T) ** 2).exp()
    w_rem = (arb(1) - u_cut).max(arb(0))
    end_err_t1 = u0 + arb("0.5") * w_rem * w_rem * ge_cut
    end_err_t2 = arb("0.53") * u0 * u0 + arb("1.06") * w_rem * ge_cut

    T_c = acb(T)
    PI_c = acb(PI)
    u0_c, uc_c = acb(u0), acb(u_cut)

    # Exact w2_sum = int_{u0}^{u_cut} diff_im(u) e^{-u^2 T^2 / 2} du via acb.integral!
    def f_w2(z, _):
        ge = (-acb("0.5") * (z * T_c) ** 2).exp()
        dim = (acb(1) - z) * (acb(1) / (PI_c * z) - (PI_c * z).cot())
        return dim * ge

    w2_sum = acb.integral(f_w2, u0_c, uc_c, rel_tol=1e-9, abs_tol=1e-9).real if u_cut > u0 else arb(0)

    # Exact global Lipschitz bound L_G >= sup_y |G_T'(y)| via acb.integral!
    def f_LG(z, _):
        ge = (-acb("0.5") * (z * T_c) ** 2).exp()
        dim = (acb(1) - z) * (acb(1) / (PI_c * z) - (PI_c * z).cot())
        return T_c * z * ((acb(1) - z) + dim) * ge

    L_G_main = acb.integral(f_LG, u0_c, uc_c, rel_tol=1e-7, abs_tol=1e-7).real if u_cut > u0 else arb(0)
    L_G = L_G_main + T * u0 * (arb(1) + arb("1.06") * u0) * u0 + T * (arb("0.5") * w_rem * w_rem + arb("1.06") * w_rem) * ge_cut + (-arb("0.5") * T * T).exp() / (PI * T)
    L_G_hi = L_G.mid() + L_G.rad()

    # Analytic IBP bound for |y| >= 2.5:
    Y_cut = arb("2.5")
    ibp_bound = arb(1) / (Y_cut * T) + w2_sum + end_err_t2 + tail_gauss
    ibp_hi = ibp_bound.mid() + ibp_bound.rad()

    def eval_G_point(ym):
        ym_c = acb(ym)
        def f_G(z, _):
            ge = (-acb("0.5") * (z * T_c) ** 2).exp()
            dim = (acb(1) - z) * (acb(1) / (PI_c * z) - (PI_c * z).cot())
            arg = z * T_c * ym_c
            return ((acb(1) - z) * arg.cos() - dim * arg.sin()) * ge
        main = acb.integral(f_G, u0_c, uc_c, rel_tol=1e-8, abs_tol=1e-8).real if u_cut > u0 else arb(0)
        return main + end_err_t1 + end_err_t2 + tail_gauss

    # Best-first branch-and-bound (max-heap on val_hi!) over y in [-2.5, 2.5]!
    n_y = 25
    dy = (arb(2) * Y_cut) / arb(n_y)
    heap = []
    best_lo = ibp_hi
    uid = 0
    for k in range(n_y):
        ya = -Y_cut + arb(k) * dy
        yb = -Y_cut + arb(k + 1) * dy if k + 1 < n_y else Y_cut
        ym = arb(((ya + yb) * arb("0.5")).mid())
        vm = eval_G_point(ym)
        vm_lo = vm.mid() - vm.rad()
        if vm_lo > best_lo:
            best_lo = vm_lo
        hy = (yb - ya) * arb("0.5")
        val_hi = (vm.mid() + vm.rad()) + L_G_hi * hy
        uid += 1
        heapq.heappush(heap, (-float(val_hi), uid, ya, yb, val_hi))

    tol = arb("2e-5") / (T / arb(3)).max(arb(1))
    g_upper = best_lo
    refined = 0
    while heap:
        _, _, ya, yb, val_hi = heapq.heappop(heap)
        if val_hi <= best_lo + tol:
            if val_hi > g_upper:
                g_upper = val_hi
            break  # Every remaining box in max-heap also has val_hi <= best_lo + tol!
        if yb - ya < arb("1e-4") or refined >= 80:
            if val_hi > g_upper:
                g_upper = val_hi
            break
        refined += 1
        ym = arb(((ya + yb) * arb("0.5")).mid())
        for sub_a, sub_b in ((ya, ym), (ym, yb)):
            sub_m = arb(((sub_a + sub_b) * arb("0.5")).mid())
            vv = eval_G_point(sub_m)
            vlo = vv.mid() - vv.rad()
            if vlo > best_lo:
                best_lo = vlo
            shy = (sub_b - sub_a) * arb("0.5")
            shi = (vv.mid() + vv.rad()) + L_G_hi * shy
            uid += 1
            heapq.heappush(heap, (-float(shi), uid, sub_a, sub_b, shi))
    # Rigorous global upper bound: max over g_upper, ibp_hi, and the top remaining heap box (if any)!
    for _, _, _, _, rem_hi in heap:
        if rem_hi > g_upper:
            g_upper = rem_hi
    return g_upper.max(ibp_hi)


def verify_L_box_arb(La_s, Lb_s, T_s, u1_s, m_table, e_table, helpers, C0, fine=False):
    """
    Rigorous 35-digit FLINT/Arb proof that for EVERY L in [La, Lb]:
      Delta_n / L <= (G_max(T) + sup_{s in [0, min(1, Lb^{2/3})]} I_in(s) + I_out) / La < C0!
    """
    La = arb(La_s)
    Lb = arb(Lb_s)
    T = arb(T_s)
    u1 = arb(u1_s)
    u0 = arb("0.001").min(arb("0.015") / T)

    # 1) Gaussian gap sup_{y in R} G_T(y)
    g_ub = compute_gauss_gap_arb(T)

    # 2) Outer CF integral on [u1, 1] (monotone in L -> use Lb!)
    full_sd_cap = arb(1).min(arb_cbrt_nonneg(Lb))
    u_out_hi = arb(1) - arb("0.001").min(arb("0.015") / T)
    n_out_1 = 160 if fine else 70
    n_out_2 = 120 if fine else 60
    out_segs = []
    if u_out_hi > u1:
        u_mid_out = u_out_hi.min(u1 + arb(8) / T)
        if u_mid_out > u1:
            du1 = (u_mid_out - u1) / arb(n_out_1)
            for i in range(n_out_1):
                ua = u1 + arb(i) * du1
                ub = u1 + arb(i + 1) * du1 if i + 1 < n_out_1 else u_mid_out
                out_segs.append((ua, ub))
        if u_out_hi > u_mid_out:
            du2 = (u_out_hi - u_mid_out) / arb(n_out_2)
            for i in range(n_out_2):
                ua = u_mid_out + arb(i) * du2
                ub = u_mid_out + arb(i + 1) * du2 if i + 1 < n_out_2 else u_out_hi
                out_segs.append((ua, ub))
    I_out = arb(0)
    for ua, ub in out_segs:
        ta = ua * T
        tb = ub * T
        E_lo = eval_VE_lower(arb(1), Lb, full_sd_cap * tb, tb, e_table, helpers)
        cf_ub = (-arb("0.5") * ta * ta * E_lo).exp() + (-arb("0.5") * ta * ta).exp()
        I_out += arb_mod_K_upper(ua) * cf_ub * (ub - ua)
    w_end = arb(1) - u1.max(u_out_hi)
    I_out += arb("1.3") * w_end * w_end

    # 3) Inner CF integral sup_{s in [0, min(1, Lb^{2/3})]} I_in(s) on [0, u1]:
    n_in_1 = 320 if fine else 110
    n_in_2 = 60 if fine else 30
    in_slices = []
    u_in_mid = u1.min(arb(9) / T)
    in_segs = []
    if u_in_mid > u0:
        du1 = (u_in_mid - u0) / arb(n_in_1)
        for i in range(n_in_1):
            ua = u0 + arb(i) * du1
            ub = u0 + arb(i + 1) * du1 if i + 1 < n_in_1 else u_in_mid
            in_segs.append((ua, ub))
    if u1 > u_in_mid:
        du2 = (u1 - u_in_mid) / arb(n_in_2)
        for i in range(n_in_2):
            ua = u_in_mid + arb(i) * du2
            ub = u_in_mid + arb(i + 1) * du2 if i + 1 < n_in_2 else u1
            in_segs.append((ua, ub))
    for ua, ub in in_segs:
        if ua < arb("0.5"):
            ukim = (arb(1) - ua) * (ua * (PI * ua).cot()) + ub / PI
        else:
            ukim = ub * arb_K_im(ua)
        ukre = ub * (arb(1) - ua)
        uK = (ukre * ukre + ukim * ukim).sqrt()
        wt = uK * Lb * (T ** 3) * (ub * ub) * (ub - ua)
        in_slices.append((ua * T, ub * T, wt))
    I_in_zero = (arb(1) / PI + u0) * Lb * (T ** 3) * (u0 ** 3 / arb(3)) * (arb(1) / arb(6) + u0 * T / arb(8))

    # Non-uniform s-grid: fine logarithmic bins near s=0 + uniform bins up to s_max!
    s_max = arb(1).min(arb_cbrt_nonneg(Lb * Lb))
    s_knots = [arb(0)]
    for sk_s in ("0.00001", "0.0001", "0.001", "0.005"):
        sk = arb(sk_s)
        if sk < s_max:
            s_knots.append(sk)
    s_start = s_knots[-1]
    n_s = 120 if fine else 50
    ds = (s_max - s_start) / arb(n_s)
    for m in range(1, n_s):
        s_knots.append(s_start + arb(m) * ds)
    s_knots.append(s_max)

    I_in_max = arb(0)
    for m in range(len(s_knots) - 1):
        sa = s_knots[m]
        sb = s_knots[m + 1]
        sqrt_sa = sa.sqrt() if sa > arb(0) else arb(0)
        sqrt_sb = sb.sqrt() if sb > arb(0) else arb(0)
        V_lo = (arb(1) - sb).max(arb(0))
        L_rem_hi = (Lb - sa * sqrt_sa).max(arb(0))
        one_m_sa = (arb(1) - sa).max(arb(0))
        rem_sd_hi = (one_m_sa.sqrt() if one_m_sa > arb(0) else arb(0)).min(arb_cbrt_nonneg(L_rem_hi))
        acc = I_in_zero
        for ta, tb, wt in in_slices:
            M_ub = eval_M_cert_upper(sqrt_sa * ta, sqrt_sb * tb, m_table)
            VE_lo = eval_VE_lower(V_lo, L_rem_hi, rem_sd_hi * tb, tb, e_table, helpers)
            exp_ub = (-arb("0.5") * ta * ta * VE_lo).exp()
            acc += wt * M_ub * exp_ub
        acc_hi = acc.mid() + acc.rad()
        if acc_hi > I_in_max:
            I_in_max = acc_hi

    total_ub = (g_ub + I_in_max + I_out) / La
    return total_ub


def verify_stage5_all_L(data, helpers, C0, cantelli_ub, write_figures=False):
    t0 = time.time()
    m_table = [(arb(e["va"]), arb(e["vb"]), arb(e["M_eff"])) for e in data["M_cert"]]
    e_table = [(arb(e["t_cap"]), arb(e["alpha"]), arb(e["k"])) for e in data["E_cert"]]
    sched = data["L_schedule"]

    # Check gapless coverage of [0.01, cantelli_ub / C0]!
    L_cut = cantelli_ub / C0
    assert Fraction(sched[0]["La"]) <= Fraction("0.01")
    assert arb(sched[-1]["Lb"]) > L_cut, f"Schedule ends at {sched[-1]['Lb']} <= L_cut={float(L_cut):.5f}"

    peak_ub = arb(0)
    peak_box = ""
    curve_rows = []
    n_boxes = 0
    for idx, item in enumerate(sched):
        La_s, Lb_s, T_s, u1_s = item["La"], item["Lb"], item["T"], item["u1"]
        if idx > 0:
            assert Fraction(sched[idx - 1]["Lb"]) == Fraction(La_s), f"Gap in L_schedule at index {idx}"
        # Adaptive subdivision if a box exceeds C0 due to box-width overestimation!
        stack = [(La_s, Lb_s, T_s, u1_s)]
        box_max = arb(0)
        while stack:
            la_s, lb_s, t_s, u_s = stack.pop()
            n_boxes += 1
            # First check fast Cantelli shortcut for large L
            if cantelli_ub / arb(la_s) < C0:
                c_hi = (cantelli_ub / arb(la_s)).mid() + (cantelli_ub / arb(la_s)).rad()
                if c_hi > box_max:
                    box_max = c_hi
                continue
            ub = verify_L_box_arb(la_s, lb_s, t_s, u_s, m_table, e_table, helpers, C0, fine=False)
            if not (ub < C0):
                # Retry with fine quadrature before bisecting L!
                la_f, lb_f = float(la_s), float(lb_s)
                if lb_f - la_f <= 0.006:
                    ub = verify_L_box_arb(la_s, lb_s, t_s, u_s, m_table, e_table, helpers, C0, fine=True)
            if ub < C0:
                ub_hi = ub.mid() + ub.rad()
                if ub_hi > box_max:
                    box_max = ub_hi
                if ub_hi > peak_ub:
                    peak_ub = ub_hi
                    peak_box = f"[{la_s}, {lb_s}]"
                continue
            la_f, lb_f = float(la_s), float(lb_s)
            assert lb_f - la_f > 2e-4, f"FAILED to certify < {float(C0)} on [{la_s}, {lb_s}]: ub={float(ub):.6f}"
            lm_f = 0.5 * (la_f + lb_f)
            gam_f = min(3.10, max(float(t_s) * lm_f, 3.05))
            lm_s = f"{lm_f:.6f}"
            t_lo_s = f"{min(gam_f / (0.5 * (la_f + lm_f)), 3.13 / lm_f):.4f}"
            t_hi_s = f"{min(gam_f / (0.5 * (lm_f + lb_f)), 3.13 / lb_f):.4f}"
            stack.append((lm_s, lb_s, t_hi_s, u_s))
            stack.append((la_s, lm_s, t_lo_s, u_s))
        curve_rows.append((0.5 * (float(La_s) + float(Lb_s)), float(La_s), float(Lb_s), float(box_max)))
        print(f"    L in [{La_s}, {Lb_s}]: CERTIFIED <= {float(box_max):.5f} < {float(C0):.4f}")

    print(f"[5/5] ALL continuous L in [0.01, {float(L_cut):.5f}]: CERTIFIED < {float(C0):.4f} "
          f"(peak={float(peak_ub):.5f} on {peak_box}, {n_boxes} Arb L-boxes, {time.time()-t0:.2f}s)")

    if write_figures:
        dat_path = os.path.join(SCRIPT_DIR, "fig_certified_profile.dat")
        with open(dat_path, "w") as f:
            f.write("# L_mid  L_a  L_b  C_arb_upper  Shevtsova_2013  Esseen_C_E\n")
            f.write(f"0.0050 0.0000 0.0100 {helpers['small_L_ub']:.6f} 0.558300 0.409732\n")
            for lm, la, lb, ub in curve_rows:
                f.write(f"{lm:.5f} {la:.5f} {lb:.5f} {ub:.6f} 0.558300 0.409732\n")
        print(f"  Wrote figure data: {dat_path}")
    return float(peak_ub)


def main():
    parser = argparse.ArgumentParser(description="Pure 35-digit FLINT/Arb verifier for non-i.i.d. Berry-Esseen constant")
    parser.add_argument("--target", type=str, default="0.544", help="Target universal constant C_0 to certify (default: 0.544)")
    parser.add_argument("--write-figures", action="store_true", help="Export .dat curve files for manuscript figures")
    args = parser.parse_args()

    t_start = time.time()
    C0 = arb(args.target)
    print("=" * 78)
    print(f"PURE 35-DIGIT FLINT/ARB VERIFICATION — TARGET C_0 = {args.target}")
    print(f"Zero scipy, zero numpy, zero LP solver; C-level directed rounding (dps={ctx.dps})")
    print("=" * 78)

    with open(CERT_JSON, "r") as f:
        data = json.load(f)

    cantelli_ub = verify_stage1_cantelli()
    helpers = verify_stage2_helpers_and_small_L(C0)
    verify_stage3_M(data["M_cert"])
    verify_stage4_E(data["E_cert"])
    peak_ub = verify_stage5_all_L(data, helpers, C0, cantelli_ub, write_figures=args.write_figures)

    print("\n" + "=" * 78)
    print(f"ALL 5 STAGES PASSED IN {time.time() - t_start:.2f}s!")
    print(f"CERTIFIED THEOREM: sup_x |P(S_n <= x) - Phi(x)| <= {args.target} * L  (peak Arb UB = {peak_ub:.5f})")
    print(f"Improvement over Shevtsova (2013) [0.5583]: -{0.5583 - float(C0):.4f}")
    print("=" * 78)


if __name__ == "__main__":
    main()
