"""Grid certificates for the exact early limit, with psi(t,f) = e^t E|X_t| = 2 e^t E|Y-f|.
Proved allowances: |d psi/dt| <= 2(1-f)e^t and |d psi/df| <= 4e^t.
Part 1: psi < 1 for t in [ln(27/16), t*] and f in [0.15, 1-a0] outside the window (a1+a3+a4+..., a1+a2).
Part 2: psi < max_f G(t,f) for t in [t*, 0.69] and f in [0.15, 1/2] outside the window."""
import numpy as np, sys
from math import factorial
n = 13; b = ((np.arange(2**n)[:, None]>>np.arange(n))&1).astype(float); o = b.sum(1).astype(int)
def G(t, f): return 4*f*(1-f)*(1+f*(t+t*t/2)-f*f*(1+t+t*t/2))
def part(t0, t1, dt, df, second):
    worst = -9; L_t = 2*.85*np.exp(t1); L_f = 4*np.exp(t1)
    for t in np.arange(t0+dt/2, t1+dt/2, dt):
        a = np.array([np.exp(-t)*t**k/factorial(k) for k in range(n)]); y = b@a; tail = 1-a.sum(); pad = 2*dt
        lo, hi = a[1]+1-a[0]-a[1]-a[2]+pad, a[1]+a[2]-pad; top = .5 if second else min(.5, 1-a[0]+pad)
        f = np.r_[np.arange(.15, lo+df, df), np.arange(hi, top+df, df)]
        v = 2*np.exp(t)*(np.exp(o[None]*np.log(f)[:, None]+(n-o)[None]*np.log(1-f)[:, None])*abs(y[None]-f[:, None])).sum(1)
        ref = G(t-dt/2, np.linspace(.36, .5, 2001)).max() if second else 1.
        if second: v = np.where(f > 1-a[0]+pad+df, -9, v)   # there psi = 4f(1-f) <= 1 <= max G
        worst = max(worst, v.max()+4*tail-ref)
    m = worst+L_t*dt/2+L_f*df/2
    print('t in [%.4f, %.4f]: largest excess %.6f, with allowance %.6f: %s' % (t0, t1, worst, m, 'PASS' if m < 0 else 'FAIL'), flush=True)
c = np.linspace(np.log(27/16), .632065587, 5)
if sys.argv[1] == '5': part(.632065586, .69, .0003, .0003, True)
else: i = int(sys.argv[1]); part(c[i-1], c[i], .0003, .0003, False)
