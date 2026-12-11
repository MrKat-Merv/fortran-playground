"""Same simulation in Python, for comparison.

    python3 scripts/heat.py              # pure Python loops (slow!)
    python3 scripts/heat.py --numpy      # NumPy whole-array version

Compare the Mcell-updates/s figure with the Fortran build
(make MODE=fast && ./build/heat2d). NumPy is fast because its inner
loops are compiled C - and much of SciPy still wraps Fortran (LAPACK,
MINPACK, QUADPACK, ...).
"""
import sys
import time

NX = NY = 200
STEPS = 200 if "--numpy" not in sys.argv else 4000
ALPHA = 1.0e-4
DX = DY = 1.0 / NX
DT = 0.9 * 0.5 / (ALPHA * (1 / DX**2 + 1 / DY**2))
CX, CY = ALPHA * DT / DX**2, ALPHA * DT / DY**2


def init():
    u = [[0.0] * (NY + 2) for _ in range(NX + 2)]
    for i in range(1, NX + 1):
        x = (i - 0.5) * DX
        for j in range(1, NY + 1):
            y = (j - 0.5) * DY
            if (x - 0.3) ** 2 + (y - 0.6) ** 2 < 0.12**2:
                u[i][j] = 1.0
            if abs(y - 0.25) < 0.03 and 0.45 < x < 0.85:
                u[i][j] = 0.8
    return u


def run_pure():
    u = init()
    new = [row[:] for row in u]
    for _ in range(STEPS):
        for i in range(1, NX + 1):
            for j in range(1, NY + 1):
                new[i][j] = (u[i][j]
                             + CX * (u[i + 1][j] - 2 * u[i][j] + u[i - 1][j])
                             + CY * (u[i][j + 1] - 2 * u[i][j] + u[i][j - 1]))
        u, new = new, u
    return sum(map(sum, u)) * DX * DY


def run_numpy():
    import numpy as np
    u = np.array(init())
    for _ in range(STEPS):
        c = u[1:-1, 1:-1]
        u[1:-1, 1:-1] = (c + CX * (u[2:, 1:-1] - 2 * c + u[:-2, 1:-1])
                         + CY * (u[1:-1, 2:] - 2 * c + u[1:-1, :-2]))
    return u[1:-1, 1:-1].sum() * DX * DY


t0 = time.perf_counter()
q = run_numpy() if "--numpy" in sys.argv else run_pure()
t = time.perf_counter() - t0
print(f"steps={STEPS}  time={t:.3f}s  Mcell-updates/s={NX*NY*STEPS/t/1e6:.2f}  heat={q:.5e}")
