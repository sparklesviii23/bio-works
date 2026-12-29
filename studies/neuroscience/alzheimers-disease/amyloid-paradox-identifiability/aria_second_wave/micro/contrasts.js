'use strict';

const simulate = require('./micro.js');

function peak(rows, field = 'edema') {
  return rows.reduce((a, b) => a[field] >= b[field] ? a : b);
}

// An area mean over the SAME physical interval across all mesh refinements.
function innerMean(row) {
  const bins = row.radii.length / 10;
  if (!Number.isInteger(bins)) throw new Error('need the 20 μm boundary on a face');
  let integral = 0, area = 0;
  for (let i = 0; i < bins; i++) {
    const weight = 22 + row.radii[i];
    integral += weight * row.profile[i];
    area += weight;
  }
  return integral / area;
}

function phaseStats(rows) {
  const maximum = peak(rows);
  return {
    peakMeanPct: maximum.edema,
    peakWeek: maximum.phaseWeek,
    inner20PctAtPeak: innerMean(maximum),
    peakLeak: peak(rows, 'leak').leak,
    leakPeakWeek: peak(rows, 'leak').phaseWeek,
    maxMeanFirst12WeeksPct: peak(rows.slice(0, 13)).edema
  };
}

// The post-gap absolute maximum includes fluid remaining at restart. Pair
// against the same history with exposure left off for the next 24 weeks.
function additionalFluid(options) {
  const on = simulate(options);
  const off = simulate({...options, restart:false});
  const excess = on.map((r,i) => r.edema - off[i].edema).slice(-25);
  const delta = Math.max(...excess);
  return {peakAboveOffPp:delta, peakAboveOffWeek:excess.indexOf(delta)};
}

function contrast(options) {
  const rows = simulate(options);
  const restart = rows.find(row => row.phase === 'restart');
  return {
    options,
    initial: phaseStats(rows.slice(0, 53)),
    atRestart: {cl: restart.cl, caa: restart.caa, protection: restart.protection},
    restart: phaseStats(rows.slice(restart.week)),
    maxRelativeBalanceError: Math.max(...rows.map(x =>
      Math.abs(x.stored - x.entered + x.drained) / Math.max(1, x.entered)))
  };
}

// A numerical counterexample. Fit two summary values using two unknowns.
// Bracket sign changes, with either orientation of the objective.
function bisect(f, left, right) {
  let sign = Math.sign(f(left));
  if (sign * Math.sign(f(right)) !== -1) throw new Error('unbracketed counterexample');
  for (let i = 0; i < 40; ++i) {
    const mid = (left + right) / 2;
    if (Math.sign(f(mid)) === sign) left = mid;
    else right = mid;
  }
  return (left + right) / 2;
}

function matchPeaks() {
  const target = contrast({});
  const drainage = bisect(d => contrast({repair: false, drainage: d}).initial.peakMeanPct
    - target.initial.peakMeanPct, 1, 3);
  const caaReturn = bisect(c => contrast({repair: false, drainage, caaReturn: c}).restart.peakMeanPct
    - target.restart.peakMeanPct, 0, 0.1);
  return contrast({repair: false, drainage, caaReturn});
}

function convergence() {
  const reference = simulate({steps: 112, cells: 160});
  return [[10,14],[20,14],[40,14],[80,14],[160,14],
          [40,7],[40,28],[40,56],[40,112],[160,112]].map(([cells, steps]) => {
    const rows = simulate({steps, cells});
    return {
      cells, stepsPerWeek: steps, meanAtWeek11Pct: rows[11].edema,
      inner20AtWeek11Pct: innerMean(rows[11]),
      maxMeanErrorPp: Math.max(...rows.map((r, i) => Math.abs(r.edema - reference[i].edema))),
      maxInner20ErrorPp: Math.max(...rows.map((r, i) => Math.abs(innerMean(r) - innerMean(reference[i]))))
    };
  });
}

function results() {
  return {
    scope: 'Synthetic local excess fluid as % of reference tissue volume. No event probabilities.',
    defaults: contrast({}),
    noAdaptation: contrast({repair: false}),
    noAdaptationMatchedPeaks: matchPeaks(),
    rampAndCatchUp: contrast({slow: true}),
    fixedWallOff: contrast({caaReturn: 0}),
    fasterWallReturn: contrast({caaReturn: 0.5}),
    slowerDrainage: contrast({drainage: 0.5}),
    higherPressure: contrast({pressure: 1.5}),
    gapYears: [0, 1, 3, 5, 10].flatMap(gapYears =>
      [true, false].map(repair => ({...contrast({gapYears, repair}), ...additionalFluid({gapYears, repair})}))),
    convergence: convergence()
  };
}

module.exports = {contrast, matchPeaks, convergence};
if (require.main === module) console.log(JSON.stringify(results(), null, 2));
