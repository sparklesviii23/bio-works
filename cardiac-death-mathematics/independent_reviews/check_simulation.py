"""Read-only, independent audit of the synthetic study. No simulation modules imported."""
import hashlib
import json
import math
import os
from pathlib import Path
import subprocess
import tempfile

import numpy as np
from scipy.integrate import solve_ivp
from scipy.special import ndtr

ROOT = Path(__file__).resolve().parents[1]
HERE = Path(__file__).resolve().parent
SEED = 20261227
close = np.testing.assert_allclose


def load(name):
    file = ROOT / 'results' / (name + '.json')
    data = file.read_bytes()
    print(name, hashlib.sha256(data).hexdigest())
    return json.loads(data)


def recovery(rep):
    # Generate the same random inputs, then calculate likelihoods as products
    # of densities (rescaled per person) without softmax or logsumexp.
    labels = np.repeat(np.arange(5), 1000)
    rng = np.random.default_rng(SEED)
    ids = np.repeat(labels[:, None], 8, axis=1)
    ids[-1000:] = rng.integers(2, size=(1000, 8))
    noise = rng.normal(size=(5000, 8, 3))
    mask = rng.random(noise.shape) < .5
    homogeneous = np.ptp(ids[-1000:], axis=1) == 0
    print('homogeneous M groups', np.bincount(ids[-1000:][homogeneous, 0]))
    for key, result in rep['trials'].items():
        sd = {'low_noise': 2, 'high_noise': 10}.get(key, 4)
        train = np.array(rep['templates'])
        test = np.array(rep['weak' if key == 'strength' else 'validation'])
        if key in ('transit', 'paired'):
            design = np.array([[1, 1, 0], [0, 0, 1]])[:1 if key == 'transit' else 2]
            train, test = train @ design.T, test @ design.T
        d = train.shape[1]
        y = test[ids] + sd*noise[:, :, :d] + 6*(key == 'offset')
        if key == 'missing':
            y[mask] = np.nan
        dist = np.stack([np.nansum(((y-m)/sd)**2, axis=-1) for m in train], axis=2)
        densities = np.exp(-.5*(dist-dist.min(axis=2, keepdims=True)).astype(np.longdouble))
        weight = np.column_stack((densities.prod(axis=1), densities[:, :, :2].mean(axis=2).prod(axis=1)))
        if key == 'prior':
            weight[:, 3] *= 8
        prob = weight/weight.sum(axis=1, keepdims=True)
        chosen = prob.argmax(axis=1)
        correct = labels == chosen
        cm = np.zeros((5, 5), dtype=int)
        np.add.at(cm, (labels, chosen), 1)
        np.testing.assert_array_equal(cm, result['matrix'])
        top = prob.max(axis=1)
        confident = top >= .95
        wrong = confident & ~correct
        truth = np.eye(5)[labels]
        loss = -np.log(prob[truth.astype(bool)]).mean()
        rank = np.sort(prob, axis=1)[:, ::-1]
        cutoff = (np.cumsum(rank, axis=1) < .95).sum(axis=1)
        covered = prob[truth.astype(bool)] >= rank[np.arange(len(labels)), cutoff]
        rate = cm.diagonal()/1000
        ece = sum(abs((correct[b] - top[b]).sum()) for b in
                  (np.minimum(9, np.floor(top*10)) == i for i in range(10)))/5000
        metrics = dict(accuracy=correct.mean(), mcse=np.sqrt(sum(rate*(1-rate))/999)/5,
                       log_loss=loss, score_vs_uniform=math.log(5)-loss,
                       brier=np.sum((truth-prob)**2)/5000, mean_confidence=top.mean(),
                       calibration_error=ece, decisive=confident.mean(), wrong_confident=wrong.mean(),
                       coverage95=covered.mean(), coverage_by_class=covered.reshape(5, 1000).mean(axis=1))
        for name, value in metrics.items():
            close(value, result[name], atol=2e-12, rtol=0, err_msg=key+' '+name)
        print(key, 'correct, confident, wrong confident, by family, covered',
              correct.sum(), confident.sum(), wrong.sum(), wrong.reshape(5, -1).sum(axis=1), covered.sum())
        if key == 'local':
            np.testing.assert_array_equal(~correct[-1000:], homogeneous)
        if key == 'strength':
            print('weak R squared distance to templates (ms²)', ((test[1]-train)**2).sum(axis=1))
    for n, delta, theory, empirical in rep['analytic']:
        p = .5*math.erfc(delta*math.sqrt(n/8))
        close(p, theory)
        assert abs(empirical-p) < 4*math.sqrt(p*(1-p)/20000)
    for delta, profile in rep['profiles'].items():
        close(profile, [-8*(float(delta)*(i/100-.5))**2 for i in range(101)], atol=1e-14)


def adaptive(family):
    # Method of lines with a conservative flux difference and dense event times.
    n = 150
    x = (np.arange(n)+.5)/5
    conductance = np.full(n-1, .05 if family == 'D' else .1)
    if family == 'S':
        conductance[79:119] = .0325
    def rhs(t, state):
        v, h = state[:n], state[n:]
        flux = np.pad(conductance*np.diff(v), 1)
        return np.concatenate((25*np.diff(flux) + v*(h*v*(1-v)/.3-1/6),
                               np.where(v >= .13, -h/150, (1-h)/120)))
    def event(i):
        return lambda t, state: state[i-1]+state[i]-1
    solution = solve_ivp(rhs, (0, 420), np.r_[np.clip(2-x/1.5, 0, 1), np.ones(n)],
                         method='DOP853', max_step=.2, atol=1e-9, rtol=1e-7,
                         events=[event(i) for i in [25, 75, 125]])
    assert solution.success and all(len(ts) == 2 for ts in solution.t_events)
    times = np.stack(solution.t_events)
    return np.r_[np.diff(times[:, 0]), times[-1, 1]-times[-1, 0]]


def cable(rep, log, challenge, exe):
    def run(*args, expected=0):
        proc = subprocess.run([exe, *map(str, args)], capture_output=True, text=True)
        assert proc.returncode == expected, (args, proc.returncode, proc.stderr)
        return np.array([float(i) for i in proc.stdout.split()])
    assert len(log) == 36 and all(z['exit'] == 0 and z['reason'] == 'ok' for z in log)
    outputs = {}
    for item in log:
        y = run(*item['inputs'])
        close(y, item['output'], atol=1e-9, rtol=0)
        n, dt, method, f, s, L = item['inputs']
        outputs[f, int(n), float(dt), method, float(s), int(L)] = y
    heat = np.stack([outputs['heat', n, .01, 'mid', .5, 30] for n in (150, 300, 600)])
    print('heat error ratios, max absolute mass', heat[:-1, 0]/heat[1:, 0], max(abs(heat[:, 1])))
    for i, f in enumerate('DRSC'):
        def get(n=300, dt=.01, method='mid', s=.5, L=30):
            return outputs[f, n, dt, method, s, L]
        baseline = get()
        fine = get(600, .005, 'heun')
        weak = get(600, .005, 'heun', .35)
        for key, arr in [('templates', baseline), ('validation', fine), ('weak', weak)]:
            close(arr, rep[key][i], atol=1e-9, rtol=0)
        def gap(a, b=baseline):
            return max(abs(a-b))
        for key, arr in dict(mesh_coarse=get(150), mesh_fine=get(600), time=get(300, .005),
                             integrator=get(300, .01, 'heun'), train_test=fine,
                             extended_boundary=get(400, L=40)).items():
            close(gap(arr), rep['errors'][f][key], atol=1e-9)
        finer = run(1200, .0025, 'heun', f, .5, 30)
        finer_weak = run(1200, .0025, 'heun', f, .35, 30)
        print(f, 'total train-test gap, max 600-1200 gaps (.5, .35)',
              sum((baseline-fine)[:2]), gap(fine, finer), gap(weak, finer_weak))
        if f == 'S':
            focal = finer
        if f in 'DS':
            other = adaptive(f)
            print(f, 'adaptive minus fixed', other-get(150))
            assert gap(other, get(150)) < .05
    close(outputs['equalS', 300, .01, 'mid', .5, 30], rep['templates'][0])
    for f, s, n, code in challenge['runs']:
        assert code == 0
        obs = run(n, .005 if n == 600 else .01, 'heun' if n == 600 else 'mid', f, s, 30)
        if n == 150:
            close(obs, challenge['fixed'])
            close(gap(obs, np.array(challenge['adaptive'])), challenge['max_deviation_ms'])
        if n == 300 and f == 'D' and s == challenge['fitted_D_strength']:
            distributed = obs
        if n == 600:
            close(obs, challenge['heldout_'+f])
    means = np.stack([distributed[:2], np.array(rep['templates'][2][:2])])
    close(np.diff(means.sum(axis=1)), -challenge['training_gap_ms'], atol=1e-10)
    fine = np.array([challenge['heldout_'+f][:2] for f in 'DS'])
    finer = run(1200, .0025, 'heun', 'D', challenge['fitted_D_strength'], 30)
    print('1200 signed D-S total, segment distance', sum((finer-focal)[:2]), np.linalg.norm((finer-focal)[:2]))
    for key, transform in [('total', np.ones((2, 1))), ('local', np.eye(2))]:
        a, b = means @ transform, fine @ transform
        dist = np.linalg.norm(b[1]-b[0])
        close(dist, challenge[key]['distance_ms'])
        close(ndtr(-dist/8), challenge[key]['oracle_error'])
        y = np.repeat(b, 10000, axis=0) + 4*np.random.default_rng(SEED).normal(size=(20000, b.shape[1]))
        pred = ((y-a.mean(axis=0)) @ (a[1]-a[0])) > 0
        close((pred != np.repeat([0, 1], 10000)).mean(), challenge[key]['coarse_rule_error'])
        print(key, 'predicted S counts by truth', pred.reshape(2, -1).sum(axis=1))
    # Independent timestamp errors scaled to 4 ms SD for each difference.
    delta = fine[1]-fine[0]
    cov = np.array([[16., -8.], [-8., 16.]])
    print('shared timestamp oracle error', ndtr(-.5*np.sqrt(delta @ np.linalg.solve(cov, delta))))
    run(600, .02, 'mid', 'D', .5, 30, expected=3)
    run(300, .01, 'mid', 'D', 1, 30, expected=5)
    for method, family, strength in [('typo', 'D', .5), ('mid', 'typo', .5), ('mid', 'S', .8)]:
        probe = subprocess.run([exe, '300', '.01', method, family, str(strength), '30'], capture_output=True)
        print('domain probe', method, family, strength, 'exit', probe.returncode)


if __name__ == '__main__':
    report, logs, challenge = map(load, ['simulation', 'cable_runs', 'challenge'])
    recovery(report)
    with tempfile.TemporaryDirectory(dir=HERE) as tmp:
        exe = Path(tmp)/'audit'
        subprocess.run([os.environ.get('CXX', 'c++'), '-O3', '-std=c++17',
                        ROOT/'simulations/cable.cpp', '-o', exe], check=True)
        cable(report, logs, challenge, exe)
