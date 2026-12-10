#!/usr/bin/env python3
"""Search single-site m6A switches using existing target families and fixed seeds.
Author: Pomirleanu Vlad-Andrei
"""
import argparse
import concurrent.futures
import os
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TARGETS = re.compile(r'^S (\d+) .*? T1 ([.()]+).*?\| T2 ([.()]+)')


def run(job):
    index, (site, first, second), seed, steps = job
    cmd = [str(ROOT / 'tools/mod_explorer'), 'switch', first, second, str(site), 'S', str(steps), str(seed)]
    result = subprocess.run(cmd, env=dict(os.environ, MODROOT=str(ROOT)), check=True,
                            text=True, stdout=subprocess.PIPE).stdout.strip()
    return f'job {index} site {site} seed {seed} iterations {steps}: {result}'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--steps', type=int, default=125_000)
    parser.add_argument('--seeds', type=int, default=4)
    parser.add_argument('--workers', type=int, default=len(os.sched_getaffinity(0)))
    args = parser.parse_args()
    targets = {(6, '....((((((((....))))))))', '((((((....))))))........')}
    for name in ('m2_sweep.txt', 'm2_sweep2.txt'):
        for line in (ROOT / 'data/search' / name).read_text().splitlines():
            match = TARGETS.match(line)
            if match:
                site, a, b = match.groups()
                targets.add((int(site), a, b))
    jobs = [(i, target, 44001 + seed, args.steps)
            for i, (target, seed) in enumerate((t, s) for t in sorted(targets) for s in range(args.seeds))]
    print(f'{len(targets)} site/target triples, {len(jobs)} jobs, {len(jobs) * args.steps} planned iterations', flush=True)
    with concurrent.futures.ThreadPoolExecutor(args.workers) as pool:
        for future in concurrent.futures.as_completed([pool.submit(run, job) for job in jobs]):
            print(future.result(), flush=True)


if __name__ == '__main__':
    main()
