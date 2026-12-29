/*
 * Local cortical arteriole thought experiment, independent of cohort outcomes.
 * All wall, tissue, and clearance coefficients are hypotheses. See METHODS.md.
 * Classic script: window.simulateMicro(options). Node: require('./micro.js').
 */
(function (host) {
  'use strict';

  const LUMEN = 18, WALL = 4, WIDTH = 200; // μm
  const FIRST = 52, NEXT = 24;           // weeks
  const MAX_FLUX = 14;                   // μm per week
  const defaults = Object.freeze({
    caa: 0.65, plaque: 80, gapYears: 3, regrowth: 2.4, caaReturn: 0.1,
    repair: true, slow: false, restart: true, radius: LUMEN, pressure: 1, drainage: 1,
    memoryYears: 3, cells: 40, steps: 14
  });

  function validate(o) {
    for (const [k, low, high] of [
      ['caa', 0, 1], ['plaque', 0, 200], ['gapYears', 0, 10],
      ['regrowth', 0, 12], ['caaReturn', 0, 2], ['pressure', 0.25, 2],
      ['drainage', 0.1, 3], ['radius', LUMEN, LUMEN], ['memoryYears', 0.01, 100],
      ['cells', 4, 512], ['steps', 1, 256]
    ]) {
      if (!Number.isFinite(o[k]) || o[k] < low || o[k] > high)
        throw new RangeError(k + ' must be in [' + low + ', ' + high + ']');
    }
    if (!Number.isInteger(o.cells) || !Number.isInteger(o.steps))
      throw new TypeError('cells and steps must be integers');
    if (typeof o.slow !== 'boolean' || typeof o.repair !== 'boolean' || typeof o.restart !== 'boolean')
      throw new TypeError('slow, repair and restart must be boolean');
  }

  // Cylindrical shells, unit vessel length. Cell volume is the cross-section
  // in μm². Face conductances are shared by both shells, preventing mass loss.
  function tissue(n, dt, drain) {
    const a = LUMEN + WALL, dr = WIDTH / n, D = 6000, k = 0.35 * drain;
    const circumference = 2 * Math.PI * a;
    const area = Math.PI * ((a + WIDTH) ** 2 - a ** 2);
    const radii = Object.freeze(Array.from({length: n}, (_, i) => (i + 0.5) * dr));
    const vector = () => new Float64Array(n);
    const e = vector(), vol = vector(), lower = vector(), inv = vector(), upper = vector();
    // Backward Euler with a constant tridiagonal matrix. Store its Thomas
    // factors once. Wall influx is imposed on the RHS, outer face sealed.
    for (let i = 0; i < n; i++) {
      const r = a + i * dr;
      vol[i] = Math.PI * dr * (2 * r + dr);
      lower[i] = i === 0 ? 0 : -dt * 2 * Math.PI * r * D / dr;
      const right = i === n - 1 ? 0 : -dt * 2 * Math.PI * (r + dr) * D / dr;
      const diag = vol[i] * (1 + k * dt) - lower[i] - right;
      inv[i] = 1 / (diag - (i ? lower[i] * upper[i - 1] : 0));
      upper[i] = right * inv[i];
    }
    let stored = 0, entered = 0, drained = 0;
    function advance(flux) {
      const amount = dt * circumference * flux;
      e[0] = (vol[0] * e[0] + amount) * inv[0];
      for (let i = 1; i < n; i++)
        e[i] = (vol[i] * e[i] - lower[i] * e[i - 1]) * inv[i];
      stored = e[n - 1] * vol[n - 1];
      for (let i = n - 2; i >= 0; i--) {
        e[i] -= upper[i] * e[i + 1];
        stored += e[i] * vol[i];
      }
      entered += amount;
      drained += k * dt * stored;
    }
    function snapshot() {
      return {
        edema: 100 * stored / area, profile: Array.from(e, value => 100 * value),
        radii, stored, entered, drained
      };
    }
    return {advance, snapshot};
  }

  // Fixed tube, steady reference flow. m is a pressure multiplier for both
  // the axial gradient and excess filtration drive, a simplifying assumption.
  function hemodynamics(m) {
    const r = LUMEN * 1e-6, mu = 0.0035, gradient = 400000 * m;
    const velocity = r * r * gradient / (8 * mu);
    return {
      speed: velocity * 1000, flow: m, shear: r * gradient / 2,
      volumeFlow: Math.PI * r * r * velocity * 1e12 // nL/s
    };
  }

  // Dimensionless forcing, not drug quantity. Both integrals equal 24 by
  // week 24, then the drives coincide. Treatment boundaries align to dt.
  function drive(phase, t, slow) {
    if (phase === 'pause') return 0;
    if (!slow || t >= 24) return 1;
    return t < 4 ? 0.25 : t < 8 ? 0.50 : t < 12 ? 0.75 : 1.50;
  }

  function simulateMicro(options = {}) {
    const o = {...defaults, ...options};
    validate(o);
    const start = FIRST + Math.round(52 * o.gapYears);
    const stop = start + NEXT;
    const dt = 1 / o.steps;
    const tissueField = tissue(o.cells, dt, o.drainage);
    const lumen = hemodynamics(o.pressure);
    const rows = [];
    let cl = o.plaque, caa = o.caa, protection = 0, stress = 0;
    let plaqueRemoved = 0, caaRemoved = 0, caaAdded = 0, plaqueAdded = 0;
    const damage = () => -Math.expm1(-stress);
    const leak = () => -Math.expm1(-5 * o.pressure * damage() ** 2);
    const decay = Math.exp(-dt / 4);
    const fading = Math.exp(-Math.LN2 * dt / (52 * o.memoryYears));
    const returning = -Math.expm1(-o.caaReturn * dt / 52);

    for (let week = 0; week <= stop; week++) {
      const phase = week < FIRST ? 'initial' : (week < start || !o.restart) ? 'pause' : 'restart';
      const phaseWeek = phase === 'initial' ? week : week - (phase === 'pause' ? FIRST : start);
      const u = drive(phase, phaseWeek, o.slow);
      rows.push({
        week, phase, phaseWeek, cl, caa, plaque: Math.min(1, cl / 120),
        damage: damage(), protection, leak: leak(), flux: MAX_FLUX * leak(),
        plaqueRemoved, plaqueAdded, caaRemoved, caaAdded,
        ...lumen, ...tissueField.snapshot()
      });
      if (week === stop) break;
      const mobilizeP = -Math.expm1(-0.044 * u * dt);
      const mobilizeC = -Math.expm1(-0.035 * u * dt);
      for (let s = 0; s < o.steps; s++) {
        const oldLeak = leak();
        if (phase === 'pause') {
          const dP = o.regrowth * dt / 52;
          const dC = (o.caa - caa) * returning;
          cl += dP;
          caa += dC;
          plaqueAdded += dP;
          caaAdded += dC;
          protection *= fading;
          stress *= decay;
        } else {
          const dP = cl * mobilizeP;
          const dC = caa * mobilizeC;
          cl -= dP;
          caa -= dC;
          plaqueRemoved += dP;
          caaRemoved += dC;
          // Reversible acute stress exists under BOTH hypotheses. Only one
          // stores a resistance to subsequent injury after wall clearance.
          const gain = o.repair ? 1.7 * dC : 0;
          const residual = (1 - protection) * Math.exp(-gain / 2);
          protection += (1 - protection) * -Math.expm1(-gain);
          const source = 7 * (0.75 * dC + 0.25 * dP / 80) * residual / dt;
          stress = stress * decay + 4 * (1 - decay) * source;
        }
        tissueField.advance(MAX_FLUX * (oldLeak + leak()) / 2);
      }
    }
    return rows;
  }

  if (typeof module !== 'undefined' && module.exports)
    module.exports = simulateMicro;
  else
    host.simulateMicro = simulateMicro;
})(typeof window !== 'undefined' ? window : globalThis);
