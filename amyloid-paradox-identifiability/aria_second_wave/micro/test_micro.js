'use strict';

const {test} = require('node:test');
const assert = require('node:assert/strict');
const simulate = require('./micro.js');
const {contrast, matchPeaks, convergence} = require('./contrasts.js');

function close(x, y, tolerance = 1e-10) {
  assert.ok(Math.abs(x - y) <= tolerance, x + ' differs from ' + y);
}

test('standalone browser global has the same output as the Node module', () => {
  const box = {window: {}};
  require('node:vm').runInNewContext(require('node:fs').readFileSync(require.resolve('./micro.js'),'utf8'), box);
  close(box.window.simulateMicro()[11].edema, simulate()[11].edema);
});

test('one continuous clock, zero and fractional gap, no duplicated boundaries', () => {
  for (const gapYears of [0, 0.125, 3, 10]) {
    const rows = simulate({gapYears}), restart = 52 + Math.round(52 * gapYears);
    assert.equal(rows.length, restart + 25);
    assert.equal(rows[52].phase, gapYears === 0 ? 'restart' : 'pause');
    assert.equal(rows[restart].phase, 'restart');
    assert.equal(rows[restart].phaseWeek, 0);
    assert.equal(rows.at(-1).phaseWeek, 24);
    assert.ok(rows.every((r,i) => r.week === i));
  }
});

test('closed-form amyloid and adaptation laws across both boundaries', () => {
  const rows = simulate(), stop = rows[52], restart = rows[208];
  close(stop.cl, 80 * Math.exp(-0.044 * 52));
  close(stop.caa, 0.65 * Math.exp(-0.035 * 52));
  close(stop.protection, 1 - Math.exp(-1.7 * (0.65 - stop.caa)));
  close(restart.cl, stop.cl + 3 * 2.4);
  close(restart.caa, 0.65 - (0.65 - stop.caa) * Math.exp(-0.3));
  close(restart.protection, stop.protection / 2);
  close(rows.at(-1).cl, restart.cl * Math.exp(-0.044 * 24));
  close(rows.at(-1).caa, restart.caa * Math.exp(-0.035 * 24));
});

test('nonnegative shell storage, area weighting and cumulative material balance', () => {
  const extreme = {gapYears:10, pressure:2, drainage:0.1, caa:1, plaque:200,
    repair:false, slow:true, caaReturn:2, regrowth:12};
  for (const o of [{plaque:80,caa:0.65}, extreme]) for (const r of simulate(o)) {
    assert.ok(r.profile.every(x => Number.isFinite(x) && x >= 0));
    for (const field of ['leak','damage','protection','plaque','caa'])
      assert.ok(r[field] >= 0 && r[field] <= 1);
    const weighted = r.profile.reduce((s,v,i) => s + v * (22 + r.radii[i]), 0);
    close(r.edema, weighted / (122 * r.profile.length));
    close(r.cl + r.plaqueRemoved - r.plaqueAdded, o.plaque, 1e-8);
    close(r.caa + r.caaRemoved - r.caaAdded, o.caa);
    close(r.stored + r.drained, r.entered, 1e-10 * Math.max(1, r.entered));
  }
});

test('independent discrete integral from endpoint flux and sink', () => {
  const rows = simulate({steps:1, drainage:1.4});
  for (let i=1; i<rows.length; ++i) {
    const p = rows[i-1], q = rows[i];
    const inflow = 2 * Math.PI * 22 * (q.flux + p.flux) / 2;
    const outflow = 0.35 * 1.4 * q.stored;
    close(q.stored - p.stored, inflow - outflow, 1e-7);
  }
});

test('no source leaves the tissue dry, no adaptation still allows washout', () => {
  assert.ok(simulate({plaque:0,caa:0,regrowth:0}).every(r => r.edema === 0 && r.leak === 0));
  const rows = simulate({repair:false});
  assert.ok(rows.every(r => r.protection === 0));
  assert.ok(rows[208].edema < 1e-10);
  assert.ok(rows[220].edema > 0.1);
});

test('equal drive integrals coincide in substrate but permit delayed fluid peaks', () => {
  const flat = simulate(), ramp = simulate({slow:true});
  for (const week of [24,52,208,232]) {
    for (const k of ['cl','caa','protection']) close(flat[week][k], ramp[week][k]);
  }
  const a = contrast({}).initial, b = contrast({slow:true}).initial;
  assert.ok(b.maxMeanFirst12WeeksPct < a.maxMeanFirst12WeeksPct);
  assert.ok(b.peakMeanPct > a.peakMeanPct && b.peakWeek > a.peakWeek);
});

test('fixed-tube pressure scaling and radial profile versus drainage', () => {
  const ref = simulate()[11], high = simulate({pressure:1.5})[11], slow = simulate({drainage:0.5})[11];
  close(high.speed, 1.5 * ref.speed);
  close(high.volumeFlow, 1.5 * ref.volumeFlow);
  close(ref.shear, 3.6);
  assert.ok(high.leak > ref.leak && slow.edema > ref.edema);
  assert.ok(ref.profile[0] > ref.profile.at(-1));
});

test('both mean peaks can be matched without adaptation at fixed CL', () => {
  const a = contrast({}), b = matchPeaks();
  for (const period of ['initial','restart']) {
    close(a[period].peakMeanPct, b[period].peakMeanPct);
    assert.ok(Math.abs(a[period].inner20PctAtPeak - b[period].inner20PctAtPeak) > 0.05);
  }
  close(a.atRestart.cl, b.atRestart.cl);
  assert.ok(a.atRestart.caa > b.atRestart.caa);
  assert.equal(b.atRestart.protection, 0);
});

test('weekly mean and inner 20 μm converge with substeps and shell refinement', () => {
  const runs = convergence();
  const base = runs.find(r => r.stepsPerWeek === 14 && r.cells === 40);
  assert.ok(base.maxMeanErrorPp < 0.007 && base.maxInner20ErrorPp < 0.028);
  const time = runs.filter(r=>r.cells===40).sort((a,b)=>a.stepsPerWeek-b.stepsPerWeek);
  const space = runs.filter(r=>r.stepsPerWeek===14);
  for (const seq of [time,space]) for (let i=1; i<seq.length; i++)
    assert.ok(seq[i].maxInner20ErrorPp < seq[i-1].maxInner20ErrorPp);
});

test('invalid inputs do not produce silent nonphysical trajectories', () => {
  for (const o of [{drainage:-1},{gapYears:Infinity},{caa:1.1},{steps:2.5},{plaque:NaN},{slow:'no'}])
    assert.throws(() => simulate(o));
});

test('continuation may have a residual maximum without a second wave', () => {
  const on = simulate({gapYears:0}), off = simulate({gapYears:0, restart:false});
  assert.equal(off.length, on.length);
  assert.equal(off.at(-1).phase, 'pause');
  close(on[52].edema, off[52].edema);
  assert.ok(on.slice(53).every((r,i) => r.edema < on[52].edema && r.edema > off[i+53].edema));
});
