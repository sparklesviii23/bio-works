"""Additional archived public BBJ summary statistics using the same build and coordinate window."""

from regional import bbj

TRAITS = "RBC MCV MCH MCHC PLT WBC Alb TP".split()


def get(t):
    try:
        return (t, bbj(t))
    except Exception as e:
        return (t, repr(e))


if __name__ == "__main__":
    from concurrent.futures import ThreadPoolExecutor, as_completed
    from pathlib import Path

    with ThreadPoolExecutor(2) as pool:
        out = [pool.submit(get, k) for k in TRAITS]
        for j in as_completed(out):
            print(*j.result(), flush=True)
    assert all(isinstance(j.result()[1], Path) for j in out)
