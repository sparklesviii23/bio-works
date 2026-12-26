// app.js — Designability: a nocturnal RNA folding puzzle.
// Three tabs share one silverpoint canvas:
//   Play         six hand-made levels: paint A C G U so only the silver arches form;
//   Discoveries  the six research plates with their k sliders;
//   Sandbox      dot-bracket editing, model picker and the full certificate inspector.
// Pomirleanu Vlad-Andrei · student research companion · no build step, no dependencies.
import {
  MODELS, THEOREMS, analyze, classify, designFor, encodeWord, exhaustive, modelOf,
  pairsToDb, parseStructure, g1Caterpillar, nativeHost, repeatFamily, runJob,
} from './rna-core.js';
import { Engraving, atmosphere, drawThumb } from './canvas-engraving.js';
import { PLATES, STARTERS } from './presets.js';
import { LEVELS } from './levels.js';
import { WITNESSES } from './data/witnesses.js';

// Optional: your GitHub blob root (e.g. 'https://github.com/USER/REPO/blob/main/'),
// so theorem paths become links. Paths are relative to the rna-designability folder.
const REPO_BASE = 'https://github.com/sparklesviii23/bio-works/blob/main/studies/molecular-biology/rna-design/rna-designability/';
const STORE = 'designability.progress.v1';

const $ = (id) => document.getElementById(id);
const el = (tag, attrs = {}, ...kids) => {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (k === 'class') e.className = v;
    else if (k === 'text') e.textContent = v;
    else if (k === 'html') e.innerHTML = v;
    else if (k.startsWith('on')) e.addEventListener(k.slice(2), v);
    else if (v !== undefined && v !== null && v !== false) e.setAttribute(k, v === true ? '' : v);
  }
  for (const kid of kids.flat()) if (kid != null && kid !== false) e.append(kid);
  return e;
};
const fmt = (x) => Number(x).toLocaleString('en-US');
const reduced = () => matchMedia('(prefers-reduced-motion: reduce)').matches;

// ------------------------------------------------------------------ solver

/**
 * One worker for the big structures; a new job cancels the previous one.
 * Pages opened straight from disk (file://) cannot start workers, so there the
 * same jobs run on the page itself, a moment after the UI has drawn.
 */
class Solver {
  constructor() { this.seq = 0; this.spawn(); }
  spawn() {
    this.pending = null;
    this.worker = null;
    if (location.protocol === 'file:') return;
    try {
      this.worker = new Worker('solver-worker.js', { type: 'module' });
    } catch {
      this.worker = null;
      return;
    }
    this.worker.onmessage = (ev) => {
      const m = ev.data;
      if (!this.pending || m.id !== this.pending.id) return;
      if (m.progress) { this.pending.onProgress?.(m.progress); return; }
      const p = this.pending;
      this.pending = null;
      m.ok ? p.resolve(m.result) : p.reject(new Error(m.error));
    };
    this.worker.onerror = (e) => {
      // a worker that cannot load falls back to the page for good
      const p = this.pending;
      this.worker = null;
      this.pending = null;
      if (p) this.inline(p);
      else if (e && e.preventDefault) e.preventDefault();
    };
  }
  run(msg, onProgress) {
    this.cancel();
    const id = ++this.seq;
    return new Promise((resolve, reject) => {
      this.pending = { id, msg, resolve, reject, onProgress };
      if (this.worker) this.worker.postMessage({ ...msg, id });
      else this.inline(this.pending);
    });
  }
  inline(p) {
    this.pending = p;
    setTimeout(() => {
      if (this.pending !== p) return; // cancelled meanwhile
      try {
        const result = runJob(p.msg);
        if (this.pending !== p) return;
        this.pending = null;
        p.resolve(result);
      } catch (err) {
        this.pending = null;
        p.reject(err);
      }
    }, 30);
  }
  cancel() {
    if (!this.pending) return;
    const p = this.pending;
    this.pending = null;
    if (this.worker) { this.worker.terminate(); this.spawn(); }
    p.reject(Object.assign(new Error('cancelled'), { cancelled: true }));
  }
}

// ------------------------------------------------------------------- state

const blank = () => ({
  db: '', word: '', model: 'iso', S: null, cls: null, error: null,
  analysis: null, result: null, exhaustive: null, lean: null,
  caption: '', highlight: null, busy: null, ms: 0, selected: -1,
});
const ws = { play: blank(), discoveries: blank(), sandbox: blank() };
let tab = 'play';
let viewPref = 'arch';
const cur = () => ws[tab];

const solver = new Solver();
let engraving;
let witnesses = null;

const game = { level: 0, brush: 'cycle', solution: null, won: false, proved: null, hint: '', progress: loadProgress() };
const disc = { plate: null, st: {}, thumbs: false };

function loadProgress() {
  try { return { solved: {}, level: 0, words: {}, ...JSON.parse(localStorage.getItem(STORE) || '{}') }; }
  catch { return { solved: {}, level: 0, words: {} }; }
}
function saveProgress() {
  try { localStorage.setItem(STORE, JSON.stringify(game.progress)); } catch { /* private mode */ }
}

function parse(w) {
  try {
    w.S = w.db.trim() ? parseStructure(w.db) : null;
    w.cls = w.S ? classify(w.S) : null;
    w.error = null;
  } catch (err) {
    w.S = null; w.cls = null; w.error = err.message;
  }
}

const cleanWord = (w) => w.word.replace(/\s+/g, '').toUpperCase();
const wobbleFamily = (model) => (model === 'wob' || model === 'wobw' ? ['wob', 'wobw'] : [model]);

/** Load a target into a workspace (Discoveries and Sandbox). */
function loadInto(w, { db, model, word = '', lean = null, caption = '', highlight = null, auto = null }) {
  solver.cancel();
  Object.assign(w, blank(), { db, model: model ?? w.model, word, caption, highlight });
  w.lean = lean ? { ...lean, db, models: wobbleFamily(w.model) } : null;
  parse(w);
  render({ resetView: true });
  if (auto === 'design') runDesign(w);
  else if (auto === 'analyze') runVerify(w);
  else if (auto === 'exhaust') runDecide(w);
}

// ---------------------------------------------------------- worker actions

async function job(w, kind, msg, after) {
  if (!w.S) return;
  w.busy = { kind, iter: 0 };
  render();
  try {
    const r = await solver.run(msg, (p) => { w.busy = { kind, ...p }; if (w === cur()) renderStatus(); });
    w.busy = null;
    w.ms = r.ms;
    after(r);
  } catch (err) {
    w.busy = null;
    if (!err.cancelled) w.error = err.message;
  }
  if (w === cur()) render();
}

function runDesign(w) {
  w.analysis = w.result = w.exhaustive = null;
  return job(w, 'design', { op: 'design', db: w.db, model: w.model, seed: 1 }, (r) => {
    w.result = r;
    if (r.status === 'undesignable') w.exhaustive = { status: 'undesignable', nodes: r.nodes };
    if (r.word) w.word = r.word;
    w.analysis = r.analysis || null;
  });
}

function runVerify(w) {
  const word = cleanWord(w);
  if (!w.S || word.length !== w.S.n) return;
  w.result = w.exhaustive = null;
  return job(w, 'verify', { op: 'analyze', db: w.db, word, model: w.model }, (r) => { w.analysis = r.analysis; });
}

function runDecide(w) {
  w.analysis = w.result = w.exhaustive = null;
  return job(w, 'exhaust', { op: 'exhaust', db: w.db, model: w.model, budget: 2e7 }, (r) => {
    w.exhaustive = r.exhaustive;
    if (r.exhaustive.word) { w.word = r.exhaustive.word; w.analysis = r.analysis; }
  });
}

// ===================================================================== PLAY

const level = () => LEVELS[game.level];

function loadLevel(i) {
  game.level = i;
  game.progress.level = i;
  saveProgress();
  const L = level();
  const w = ws.play;
  Object.assign(w, blank(), { db: L.db, model: L.model, word: game.progress.words[L.id] || L.start });
  parse(w);
  game.solution = L.impossible ? null : designFor(L.db, L.model, { seed: 1 }).word;
  game.proved = null;
  game.hint = '';
  analyzePlay();
  game.won = !!(w.analysis && w.analysis.designs);
  render({ resetView: true });
}

function analyzePlay() {
  const w = ws.play;
  const t0 = performance.now();
  w.analysis = analyze(w.S, encodeWord(w.word), modelOf(w.model));
  w.ms = performance.now() - t0;
}

function setWord(word) {
  const L = level();
  ws.play.word = word;
  game.progress.words[L.id] = word;
  saveProgress();
  analyzePlay();
  const designs = ws.play.analysis.designs;
  if (designs && !game.won) {
    game.won = true;
    game.progress.solved[L.id] = true;
    saveProgress();
    engraving.celebrate();
  } else if (!designs) game.won = false;
  render();
}

function paint(i, forced) {
  const w = ws.play;
  if (i < 0 || i >= w.S.n) return;
  const letters = w.word.split('');
  letters[i] = forced || (game.brush === 'cycle' ? 'ACGU'[('ACGU'.indexOf(letters[i]) + 1) % 4] : game.brush);
  game.hint = '';
  setWord(letters.join(''));
}

/** Sites where target and rival disagree, or where a target pair cannot close. */
function troubleSites(w) {
  const a = w.analysis, S = w.S, out = new Set();
  if (!a) return out;
  for (const [i, j] of a.badPairs) { out.add(i); out.add(j); }
  if (a.rival) {
    const key = ([i, j]) => i * 100003 + j;
    const T = new Set(S.pairs.map(key)), R = new Set(a.rival.map(key));
    for (const p of a.rival) if (!T.has(key(p))) { out.add(p[0]); out.add(p[1]); }
    for (const p of S.pairs) if (!R.has(key(p))) { out.add(p[0]); out.add(p[1]); }
  }
  return out;
}

function hint() {
  const L = level();
  if (L.impossible) { game.hint = 'No hint can help: this shape has no solution at all. Try “Prove it’s impossible”.'; render(); return; }
  const w = ws.play, answer = game.solution;
  if (!answer) return;
  const wrong = [];
  for (let i = 0; i < answer.length; i++) if (w.word[i] !== answer[i]) wrong.push(i);
  if (!wrong.length) return;
  const trouble = troubleSites(w);
  const i = wrong.find((k) => trouble.has(k)) ?? wrong[0];
  paint(i, answer[i]);
  if (!game.won) { game.hint = `Hint: bead ${i + 1} wants ${answer[i]}.`; render(); }
}

function autoSolve() { if (game.solution) { game.hint = ''; setWord(game.solution); } }

function resetLevel() {
  game.won = false; game.proved = null; game.hint = '';
  setWord(level().start);
}

function prove() {
  const w = ws.play;
  const t0 = performance.now();
  const ex = exhaustive(w.S, modelOf(w.model), { budget: 5e6 });
  if (ex.status !== 'undesignable') return;
  game.proved = { nodes: ex.nodes, ms: performance.now() - t0 };
  game.progress.solved[level().id] = true;
  saveProgress();
  engraving.celebrate();
  render();
}

function playBanner() {
  const L = level(), w = ws.play, a = w.analysis;
  const lastLevel = game.level === LEVELS.length - 1;
  const allDone = LEVELS.every((l) => game.progress.solved[l.id]);
  if (game.proved) {
    return { cls: 'proof', text: `✦ PROVED IMPOSSIBLE · all ${fmt(4 ** w.S.n)} sequences fail, settled by a pruned search of ${fmt(game.proved.nodes)} steps in ${game.proved.ms.toFixed(0)} ms`, next: !lastLevel };
  }
  if (game.won) return { cls: 'win', text: lastLevel && allDone ? '✦ LOCKED — UNIQUE FOLD! · ALL SIX LEVELS SOLVED' : '✦ LOCKED — UNIQUE FOLD!', next: !lastLevel };
  if (game.hint) return { cls: '', text: game.hint };
  if (!a) return { cls: '', text: '' };
  if (a.verdict === 'incompatible') {
    const k = a.badPairs.length;
    return { cls: 'rust', text: `${k} arch${k > 1 ? 'es' : ''} can’t close yet: partners must be A–U or G–C${w.model === 'wob' || w.model === 'wobw' ? ', or G–U' : ''}.` };
  }
  if (a.verdict === 'beaten') return { cls: 'rust', text: 'A rival fold beats your shape. The rust arches show where the beads would rather pair.' };
  if (a.verdict === 'tie') return { cls: 'rust', text: `${a.saturated ? 'Countless' : fmt(a.count)} competing folds: rust arches show a rival stealing your shape.` };
  if (L.balanced && !a.balancedOK) return { cls: 'rust', text: 'The fold is locked, but the recipe isn’t balanced yet: keep GC between 40% and 60% and runs ≤ 3.' };
  return { cls: '', text: '' };
}

function renderPlay() {
  const L = level(), w = ws.play, a = w.analysis;
  // heading: level number, name, stars
  const stars = el('span', { class: 'stars', 'aria-label': 'Levels' }, LEVELS.map((l, i) => el('button', {
    class: `${game.progress.solved[l.id] ? 'solved' : ''} ${i === game.level ? 'current' : ''}`,
    title: `Level ${i + 1} · ${l.name}${game.progress.solved[l.id] ? ' · solved' : ''}`,
    'aria-label': `Level ${i + 1}, ${l.name}${game.progress.solved[l.id] ? ', solved' : ''}`,
    text: game.progress.solved[l.id] ? '✦' : '○',
    onclick: () => loadLevel(i),
  })));
  $('heading').replaceChildren(el('span', { class: 'lvl', text: `Level ${game.level + 1}` }), el('span', { class: 'name', text: L.name }), stars);
  $('tip').textContent = L.tip;

  const b = playBanner();
  setBanner(b.cls, b.text, b.next);

  // cue
  const wob = L.model === 'wob' || L.model === 'wobw';
  $('cue').innerHTML = `Pairs: <b>A–U</b> · <b>G–C</b>${wob ? ' · <b>G–U</b>' : ''}`;

  // balance meters
  const meters = $('meters');
  meters.hidden = !L.balanced;
  if (L.balanced && a) {
    const gcOK = a.gcPct >= 40 - 1e-9 && a.gcPct <= 60 + 1e-9 && a.gc >= Math.ceil((2 * a.n) / 5) && a.gc <= Math.floor((3 * a.n) / 5);
    const runOK = a.maxRun <= 3;
    meters.replaceChildren(
      el('span', { class: 'meter' }, 'GC', el('span', { class: 'bar' }, el('span', { class: 'zone', style: 'left:40%;width:20%' }), el('i', { style: `left:${Math.min(100, a.gcPct).toFixed(1)}%` })),
        `${a.gcPct.toFixed(0)}%`, el('span', { class: gcOK ? 'ok' : 'no', text: gcOK ? '✓' : '✗' })),
      el('span', { class: 'meter' }, `Run ${a.maxRun}/3`, el('span', { class: runOK ? 'ok' : 'no', text: runOK ? '✓' : '✗' })));
  }

  // brushes
  for (const btn of document.querySelectorAll('.brush')) {
    const on = btn.dataset.brush === game.brush;
    btn.classList.toggle('on', on);
    btn.setAttribute('aria-checked', String(on));
  }

  // bead tiles
  const trouble = troubleSites(w);
  const bad = new Set(a ? a.badPairs.flat() : []);
  $('beads').replaceChildren(...w.word.split('').map((ch, i) => {
    const j = w.S.partner[i];
    const gu = j !== -1 && ((ch === 'G' && w.word[j] === 'U') || (ch === 'U' && w.word[j] === 'G'));
    const cls = ['tile', j === -1 ? 'unpaired' : '', gu ? 'gu' : '', bad.has(i) ? 'bad' : '', trouble.has(i) && !bad.has(i) ? 'rival' : ''].join(' ');
    return el('button', { class: cls, 'aria-label': `Bead ${i + 1}: ${ch}${j === -1 ? ', unpaired' : `, pairs with bead ${j + 1}`}`, onclick: () => paint(i) },
      ch, el('small', { text: w.db[i] }));
  }));

  // helpers
  $('hint').disabled = false;
  $('solve').hidden = !!L.impossible;
  $('solve').disabled = game.won;
  $('prove').hidden = !L.impossible;
  $('prove').disabled = !!game.proved;

  // math drawer
  const box = $('play-math');
  box.replaceChildren(el('p', { text: L.math }));
  if (L.theorem) box.append(theoremBlock(L.theorem, { kind: L.impossible ? 'obstruction' : 'lean', heading: L.impossible ? 'The exact criterion, proved in Lean 4' : 'Certified by Lean theorem' }));
  if (game.proved) {
    box.append(el('section', { class: 'cert obstruction' },
      el('h3', {}, el('b', { text: 'No design · proved by exhaustion' })),
      el('p', { text: 'The search assigns letters from right to left, filling one row of the exact DP per bead, and abandons a branch as soon as any self-contained stretch of the shape stops being its own unique optimum. Fixing the first letter by symmetry, it closes every branch.' }),
      figures([['sequences', fmt(4 ** w.S.n)], ['search steps', fmt(game.proved.nodes)], ['time', `${game.proved.ms.toFixed(1)} ms`]])));
  } else if (a) box.append(dpBlock(w, a));
}

// ============================================================== DISCOVERIES

function openPlate(id) {
  const plate = PLATES.find((p) => p.id === id);
  disc.plate = plate;
  disc.st = { mode: plate.modes ? plate.modes[0].key : null };
  for (const s of plate.sliders || []) disc.st[s.key] = s.value;
  for (const b of document.querySelectorAll('.plate')) b.classList.toggle('on', b.dataset.id === id);
  renderPlateControls();
  applyPlate();
}

let plateTimer = 0;
function applyPlate(delay = 0) {
  clearTimeout(plateTimer);
  plateTimer = setTimeout(() => loadInto(ws.discoveries, disc.plate.build(disc.st, witnesses)), delay);
}

function renderPlateControls() {
  const plate = disc.plate, st = disc.st;
  const box = $('plate-controls');
  box.replaceChildren(el('p', { class: 'lead', text: plate.lead }));
  if (plate.modes) {
    box.append(el('div', { class: 'modes' }, plate.modes.map((m) => el('button', {
      class: st.mode === m.key ? 'on' : '', text: m.label,
      onclick: () => { st.mode = m.key; renderPlateControls(); applyPlate(); },
    }))));
  }
  for (const s of plate.sliders || []) {
    if (s.modes && !s.modes.includes(st.mode)) continue;
    const out = el('output', { text: String(st[s.key]) });
    box.append(el('div', { class: 'control' },
      el('label', {}, el('span', { text: s.label }), out),
      el('input', {
        type: 'range', min: s.min, max: s.max, step: 1, value: st[s.key], 'aria-label': s.label,
        oninput: (e) => { st[s.key] = Number(e.target.value); out.textContent = e.target.value; applyPlate(120); },
      })));
  }
  if (plate.actions) {
    box.append(el('div', { class: 'plate-actions' }, plate.actions.map((a) => el('button', {
      text: a.label, onclick: () => loadInto(ws.discoveries, a.load(witnesses)),
    }))));
  }
}

function renderPlates() {
  const box = $('plates');
  box.replaceChildren(...PLATES.map((plate) => el('button', {
    class: `plate ${disc.plate === plate ? 'on' : ''}`, 'data-id': plate.id,
    onclick: () => { openPlate(plate.id); window.scrollTo({ top: 0, behavior: reduced() ? 'auto' : 'smooth' }); },
  }, el('canvas', { 'aria-hidden': 'true' }), el('span', { class: 'num', text: `PLATE ${plate.numeral}` }), el('span', { class: 't', text: plate.title }))));
}

function drawThumbs() {
  if (disc.thumbs) return;
  disc.thumbs = true;
  const canvases = document.querySelectorAll('.plate canvas');
  PLATES.forEach((plate, k) => {
    const t = thumbFor(plate);
    drawThumb(canvases[k], parseStructure(t.db), { highlight: t.highlight });
  });
}

function thumbFor(plate) {
  const W = witnesses;
  switch (plate.id) {
    case 'cliff-branches': return { db: g1Caterpillar(3) };
    case 'cliff-arms': return { db: W.y15.target };
    case 'seam12': return { db: W.seam12.source, highlight: [[W.seam12.inserted[0] - 1, W.seam12.inserted[1] - 1]] };
    case 'antichain': return { db: repeatFamily(2) };
    case 'no-finite-motifs': return { db: nativeHost(2) };
    default: return { db: W.gap49.target };
  }
}

function renderDiscoveries() {
  const plate = disc.plate, w = ws.discoveries;
  if (!plate) return;
  $('heading').replaceChildren(el('span', { class: 'lvl', text: `Plate ${plate.numeral}` }), el('span', { class: 'name', text: plate.title }));
  $('tip').textContent = w.caption;
  const s = statusLine(w);
  setBanner(s.cls, s.text, false);
  const box = $('disc-math');
  box.replaceChildren(el('p', { class: 'note', text: plate.queue }));
  if (plate.allK) {
    box.append(el('div', { class: 'allk' },
      el('h4', { text: plate.allK.title }),
      el('code', { class: 'stmt', text: plate.allK.statement }),
      el('p', { text: plate.allK.gloss })));
  }
  const certs = el('div', { class: 'inspector' });
  renderInspector(w, certs);
  box.append(certs);
  if (plate.stats) {
    const dl = el('dl', { class: 'stats' });
    for (const [k, v] of plate.stats) dl.append(el('dt', { text: k }), el('dd', { text: v }));
    box.append(dl);
  }
  box.append(el('ul', { class: 'citations' }, plate.theorems.map((key) => {
    const t = THEOREMS[key];
    return el('li', {}, el('span', { class: 'thm', text: t.name }), el('span', { class: 'says', text: t.says }), pathNode(t.path));
  })));
}

// ================================================================== SANDBOX

function renderSandbox() {
  const w = ws.sandbox;
  $('heading').replaceChildren(el('span', { class: 'lvl', text: 'Sandbox' }), el('span', { class: 'name', text: MODELS[w.model].label }));
  $('tip').textContent = w.caption;
  const s = statusLine(w);
  setBanner(s.cls, s.text, false);
  if ($('db').value.replace(/\s+/g, '') !== w.db) $('db').value = w.db;
  if ($('word').value.replace(/\s+/g, '').toUpperCase() !== cleanWord(w)) $('word').value = w.word;
  $('model').value = w.model;
  const busy = !!w.busy;
  $('stop').hidden = !busy;
  $('design').disabled = $('decide').disabled = busy || !w.S;
  $('verify').disabled = busy || !w.S || cleanWord(w).length !== w.S.n;
  renderShape(w);
  renderInspector(w, $('inspector'));
}

function renderShape(w) {
  const dl = $('shape');
  dl.replaceChildren();
  if (!w.cls) { dl.hidden = true; return; }
  dl.hidden = false;
  const c = w.cls;
  for (const [k, v] of [
    ['sites', `${fmt(c.n)} · ${fmt(c.pairs)} pairs · ${fmt(c.dots)} unpaired`],
    ['faces', `max paired degree ${c.maxDegree} · branching ${c.branchCount}`],
    ['helices', `${fmt(c.helixCount)} · isolated pairs ${fmt(c.isolatedPairs)}`],
    ['class', [c.motifFree ? 'motif-free' : 'has motifs', c.g1 ? 'G1' : 'not G1', c.admissible ? 'admissible (R1/R2)' : null].filter(Boolean).join(' · ')],
  ]) dl.append(el('dt', { text: k }), el('dd', { text: v }));
}

function sandboxSite(i, ev) {
  const w = ws.sandbox;
  if (!w.S) return;
  if (i < 0) { w.selected = -1; engraving.setSelected(-1); return; }
  const S = w.S, word = cleanWord(w);
  if (ev.shiftKey && word.length === S.n) {
    w.word = word.slice(0, i) + 'ACGU'[('ACGU'.indexOf(word[i]) + 1) % 4] + word.slice(i + 1);
    w.analysis = w.result = w.exhaustive = null;
    runVerify(w);
    return;
  }
  const chars = S.db.split('');
  if (S.partner[i] !== -1) {
    chars[i] = chars[S.partner[i]] = '.';
    w.selected = -1;
    editSandbox(chars.join(''));
    return;
  }
  if (w.selected < 0 || w.selected === i) {
    w.selected = w.selected === i ? -1 : i;
    engraving.setSelected(w.selected);
    return;
  }
  const lo = Math.min(w.selected, i), hi = Math.max(w.selected, i);
  for (let k = lo + 1; k < hi; k++) {
    const p = S.partner[k];
    if (p !== -1 && (p < lo || p > hi)) { w.caption = 'That pair would cross an existing pair.'; render(); return; }
  }
  if (chars[lo] === 'x' || chars[hi] === 'x') { w.caption = 'Blocked sites cannot pair.'; render(); return; }
  chars[lo] = '('; chars[hi] = ')';
  w.selected = -1;
  editSandbox(chars.join(''));
}

function editSandbox(db) {
  const w = ws.sandbox;
  solver.cancel();
  Object.assign(w, { db, analysis: null, result: null, exhaustive: null, caption: '', highlight: null, lean: null, busy: null });
  parse(w);
  render({ resetView: true });
  if (w.S && cleanWord(w).length === w.S.n) runVerify(w);
}

// =========================================================== shared output

function setBanner(cls, text, next) {
  $('banner').className = `banner ${cls || ''}`;
  $('banner-text').textContent = text || '';
  $('next').hidden = !next;
}

/** One plain-English line for Discoveries and Sandbox. */
function statusLine(w) {
  if (w.error) return { cls: 'rust', text: w.error };
  if (!w.S) return { cls: '', text: 'Type a dot-bracket structure to engrave it.' };
  if (w.busy) {
    const b = w.busy;
    return { cls: '', text: b.kind === 'design' ? `Searching for a sequence…${b.iter ? ` step ${fmt(b.iter)}` : ''}` : b.kind === 'exhaust' ? 'Trying every sequence…' : 'Checking every fold…' };
  }
  const lean = activeLean(w);
  const a = w.analysis, ex = w.exhaustive;
  if (w.result && w.result.status === 'infeasible') return { cls: 'rust', text: 'Some arch is too tight for this model’s minimum loop.' };
  if (ex && ex.status === 'undesignable') return { cls: 'proof', text: '✕ No sequence can lock this shape · proved by trying them all' };
  if (a && a.designs) return { cls: 'win', text: '✦ UNIQUE FOLD · verified live by exact DP' };
  if (lean && lean.kind === 'obstruction' && !a) return { cls: 'proof', text: '✕ No sequence can lock this shape · proved in Lean 4' };
  if (a) {
    if (a.verdict === 'unique' && !a.balancedOK) return { cls: 'rust', text: 'Unique fold, but the recipe isn’t balanced (40–60% GC, runs ≤ 3).' };
    return { cls: 'rust', text: rivalSentence(a) };
  }
  if (lean && lean.kind === 'design') return { cls: '', text: '✦ A design exists · proved in Lean 4' };
  return { cls: '', text: 'Press Design to search for a sequence, or Decide exactly for a small shape.' };
}

function activeLean(w) {
  return w.lean && w.lean.db === w.db && w.lean.models.includes(w.model) ? w.lean : null;
}

function rivalSentence(a) {
  if (a.verdict === 'incompatible') {
    const k = a.badPairs.length;
    return `${k} arch${k > 1 ? 'es' : ''} can’t close with these letters; the rust arches show the fold they prefer.`;
  }
  if (a.verdict === 'beaten') return `A rival fold scores ${a.best}, beating the target’s ${a.targetScore}.`;
  if (a.verdict === 'tie') return `${a.saturated ? 'Countless' : fmt(a.count)} competing folds tie at score ${a.best}; rust arches show a rival.`;
  return '';
}

function pathNode(path) {
  return REPO_BASE
    ? el('a', { class: 'path', href: REPO_BASE + path, target: '_blank', rel: 'noopener', text: path })
    : el('span', { class: 'path', title: 'path in the rna-designability package', text: path });
}

function theoremBlock(key, { kind = 'lean', heading, extra = null } = {}) {
  const t = THEOREMS[key];
  if (!t) return null;
  return el('section', { class: `cert ${kind}` },
    el('h3', {}, el('b', { text: heading })),
    el('span', { class: 'thm', text: t.name }),
    pathNode(t.path),
    el('p', { text: t.says }),
    extra ? el('p', { class: 'note', text: extra }) : null);
}

function figures(rows) {
  const dl = el('dl', { class: 'figures' });
  for (const [k, v] of rows) dl.append(el('dt', { text: k }), el('dd', { text: v }));
  return dl;
}

function dpBlock(w, a) {
  const model = MODELS[w.model];
  if (a.designs) {
    return el('section', { class: 'cert dp' },
      el('h3', {}, el('b', { text: 'Verified by exact DP in browser' })),
      el('p', { text: 'The target is the only structure of maximum score: a certified unique optimum.' }),
      figures([['model', model.label], ['score', `${a.best}`], ['optimal folds', '1'], ['GC', `${a.gcPct.toFixed(1)}% (${a.gc}/${a.n})`], ['max run', `${a.maxRun}`], ['time', `${w.ms.toFixed(1)} ms`]]));
  }
  const balancedMiss = model.balanced && a.verdict === 'unique' && !a.balancedOK;
  return el('section', { class: 'cert obstruction' },
    el('h3', {}, el('b', { text: balancedMiss ? 'Unique, but not balanced' : 'Obstruction · rival fold found' })),
    el('p', { text: balancedMiss ? `The fold is unique, but the word has ${a.gcPct.toFixed(1)}% GC and a run of ${a.maxRun}.` : rivalSentence(a) }),
    a.rival ? el('span', { class: 'rival', text: pairsToDb(a.n, a.rival) }) : null,
    figures([['model', model.label], ['best score', `${a.best}`], ['target score', a.targetScore === null ? '—' : `${a.targetScore}`], ['optimal folds', a.saturated ? '≥ 4.5·10¹⁵' : fmt(a.count)], ['GC · run', `${a.gcPct.toFixed(1)}% · ${a.maxRun}`]]));
}

/** The full certificate inspector (Sandbox, and inside the Discoveries drawer). */
function renderInspector(w, box) {
  box.replaceChildren();
  if (w.error) { box.append(el('section', { class: 'cert obstruction' }, el('h3', {}, el('b', { text: 'Cannot read this' })), el('p', { text: w.error }))); return; }
  if (!w.S) return;
  const lean = activeLean(w);
  if (lean) {
    const obstruction = lean.kind === 'obstruction';
    box.append(theoremBlock(lean.theorem, { kind: obstruction ? 'obstruction' : 'lean', heading: obstruction ? 'Obstruction · certified by Lean theorem' : 'Certified by Lean theorem', extra: lean.text || null }));
    if (lean.also) box.append(theoremBlock(lean.also, { kind: 'obstruction', heading: 'Same target, weighted model' }));
  }
  if (w.busy) {
    box.append(el('section', { class: 'cert pending' }, el('h3', {}, el('span', { class: 'spinner' }), el('b', { text: 'Working' })), el('p', { text: statusLine(w).text })));
    return;
  }
  const r = w.result, a = w.analysis;
  if (r && r.status === 'infeasible') {
    box.append(el('section', { class: 'cert obstruction' }, el('h3', {}, el('b', { text: 'Infeasible in this model' })), el('p', { text: `${r.notes[0]}.` })));
    return;
  }
  if (r && r.theorem && a && a.designs && !(lean && lean.theorem === r.theorem)) {
    const extra = r.theorem === 'nine'
      ? 'The theorem guarantees an all-C design exists; the word shown was found in that shape and verified by the exact DP.'
      : `Hypotheses checked on this target; the word is ${r.method === 'exhaustive search' ? 'the first one exhaustive search found' : 'the theorem’s own construction'}.`;
    box.append(theoremBlock(r.theorem, { kind: 'lean', heading: 'Certified by Lean theorem', extra }));
  }
  if (a) {
    box.append(dpBlock(w, a));
    if (r && r.status === 'unknown') box.append(el('p', { class: 'note', text: `The search stopped after ${fmt(r.iterations ?? 0)} steps without a design. That is not a proof of impossibility.` }));
  }
  const ex = w.exhaustive;
  if (ex && ex.status === 'undesignable') {
    box.append(el('section', { class: 'cert obstruction' },
      el('h3', {}, el('b', { text: 'No design · proved by exhaustion' })),
      el('p', { text: 'Every word fails. The search fills one DP row per site from right to left and stops a branch as soon as a target-closed interval loses its unique optimum.' }),
      figures([['model', MODELS[w.model].label], ['nodes', fmt(ex.nodes)], ['time', `${w.ms.toFixed(0)} ms`]])));
    if (['iso', 'wc1', 'wc2'].includes(w.model)) box.append(theoremBlock('exchange', { kind: 'lean', heading: 'The general criterion behind it' }));
  } else if (ex && ex.status === 'budget') {
    box.append(el('section', { class: 'cert pending' }, el('h3', {}, el('b', { text: 'Too large to decide here' })), el('p', { text: `Exhaustive search stopped at ${fmt(ex.nodes)} nodes; exact decisions are practical up to about 30 sites.` })));
  }
  if (!a && !ex && !lean) box.append(el('section', { class: 'cert pending' }, el('h3', {}, el('b', { text: 'Awaiting a question' })), el('p', { text: 'Design looks for a word with this target as its only optimum. Verify checks your own letters. Decide exactly settles small targets either way.' })));
  for (const note of (r && r.notes) || []) box.append(el('p', { class: 'note', text: note }));
}

// ================================================================== render

function render({ resetView = false } = {}) {
  document.body.dataset.tab = tab;
  for (const b of document.querySelectorAll('.tabs button')) b.setAttribute('aria-selected', String(b.dataset.tab === tab));
  for (const p of document.querySelectorAll('.panel')) p.hidden = p.dataset.panel !== tab;
  const w = cur();
  const rival = w.analysis && w.analysis.rival ? w.analysis.rival : null;
  engraving.setScene(w.S ? {
    S: w.S, word: cleanWord(w), rival, highlight: w.highlight,
    searching: !!w.busy, resetView, play: tab === 'play',
  } : null);
  engraving.setSelected(tab === 'sandbox' ? w.selected : -1);
  if (tab === 'play') renderPlay();
  else if (tab === 'discoveries') renderDiscoveries();
  else renderSandbox();
}

/** Cheap refresh for worker progress: banner and inspector only. */
function renderStatus() {
  if (tab === 'play') return;
  const s = statusLine(cur());
  setBanner(s.cls, s.text, false);
  if (tab === 'sandbox') renderInspector(ws.sandbox, $('inspector'));
}

function setTab(t) {
  if (t === tab && document.body.dataset.tab === t) return;
  solver.cancel();
  for (const w of Object.values(ws)) w.busy = null;
  tab = t;
  if (history.replaceState) history.replaceState(null, '', `#${t}`);
  const mode = t === 'play' ? 'arch' : viewPref;
  if (engraving.mode !== mode) engraving.setMode(mode);
  document.body.classList.toggle('planar', mode === 'planar');
  for (const v of document.querySelectorAll('.view')) { const on = v.dataset.view === mode; v.classList.toggle('on', on); v.setAttribute('aria-selected', String(on)); }
  if (t === 'discoveries' && !disc.plate) { render(); openPlate(PLATES[0].id); }
  else if (t === 'sandbox' && !ws.sandbox.db) { render(); loadInto(ws.sandbox, { db: STARTERS[2].db, model: 'iso', auto: 'design', caption: 'A Y-junction under strict Watson–Crick pairing.' }); }
  else render({ resetView: true });
  if (t === 'discoveries') requestAnimationFrame(drawThumbs);
}

// -------------------------------------------------------------------- boot

async function boot() {
  atmosphere($('atmosphere'));
  engraving = new Engraving($('stage'), {
    onSite: (i, ev) => {
      if (tab === 'play') { if (i >= 0) paint(i); }
      else if (tab === 'sandbox') sandboxSite(i, ev);
    },
  });

  for (const b of document.querySelectorAll('.tabs button')) b.addEventListener('click', () => setTab(b.dataset.tab));
  document.querySelector('.brand').addEventListener('click', (e) => { e.preventDefault(); setTab('play'); });
  for (const v of document.querySelectorAll('.view')) {
    v.addEventListener('click', () => {
      viewPref = v.dataset.view;
      for (const o of document.querySelectorAll('.view')) { const on = o === v; o.classList.toggle('on', on); o.setAttribute('aria-selected', String(on)); }
      document.body.classList.toggle('planar', viewPref === 'planar');
      engraving.setMode(viewPref);
    });
  }

  // play controls
  for (const b of document.querySelectorAll('.brush')) b.addEventListener('click', () => { game.brush = b.dataset.brush; renderPlay(); });
  $('hint').addEventListener('click', hint);
  $('solve').addEventListener('click', autoSolve);
  $('reset').addEventListener('click', resetLevel);
  $('prove').addEventListener('click', prove);
  $('next').addEventListener('click', () => { if (tab === 'play' && game.level < LEVELS.length - 1) loadLevel(game.level + 1); });
  document.addEventListener('keydown', (e) => {
    if (tab !== 'play' || e.metaKey || e.ctrlKey || e.altKey || /^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement?.tagName)) return;
    const k = e.key.toUpperCase();
    if ('ACGU'.includes(k) && k.length === 1) { game.brush = k; renderPlay(); }
    else if (k === ' ' && document.activeElement === document.body) { e.preventDefault(); game.brush = 'cycle'; renderPlay(); }
  });

  // sandbox controls
  const sel = $('model');
  for (const m of Object.values(MODELS)) sel.append(el('option', { value: m.key, text: m.label }));
  sel.addEventListener('change', () => {
    const w = ws.sandbox;
    w.model = sel.value;
    w.analysis = w.result = w.exhaustive = null;
    render();
    if (w.S && cleanWord(w).length === w.S.n) runVerify(w);
  });
  let dbTimer = 0;
  $('db').addEventListener('input', (e) => {
    clearTimeout(dbTimer);
    dbTimer = setTimeout(() => { const db = e.target.value.replace(/\s+/g, ''); if (db !== ws.sandbox.db) editSandbox(db); }, 220);
  });
  $('word').addEventListener('input', (e) => {
    const w = ws.sandbox;
    w.word = e.target.value.replace(/\s+/g, '').toUpperCase();
    w.analysis = w.result = w.exhaustive = null;
    render();
  });
  $('word').addEventListener('change', () => { const w = ws.sandbox; if (w.S && cleanWord(w).length === w.S.n) runVerify(w); });
  $('design').addEventListener('click', () => runDesign(ws.sandbox));
  $('verify').addEventListener('click', () => runVerify(ws.sandbox));
  $('decide').addEventListener('click', () => runDecide(ws.sandbox));
  $('stop').addEventListener('click', () => { solver.cancel(); ws.sandbox.busy = null; render(); });
  $('starters').append(...STARTERS.map((s) => el('button', { text: s.label, onclick: () => loadInto(ws.sandbox, { db: s.db, model: ws.sandbox.model, auto: 'design' }) })));

  witnesses = WITNESSES;
  renderPlates();
  loadLevel(Math.min(LEVELS.length - 1, Math.max(0, game.progress.level | 0)));
  const start = location.hash.slice(1);
  if (start === 'discoveries' || start === 'sandbox') setTab(start);
  if (document.fonts) document.fonts.ready.then(() => { engraving.dirty = true; });
}

boot();
