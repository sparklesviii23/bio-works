// solver-worker.js — runs the exact solver off the main thread so drawing never stalls.
// Messages in:  { id, op: 'analyze' | 'design' | 'exhaust', db, word?, model, seed?, budget? }
// Messages out: { id, ok: true, result } | { id, ok: false, error } | { id, progress }
import {
  analyze, designFor, encodeWord, exhaustive, modelOf, parseStructure, classify,
} from './rna-core.js';

self.onmessage = (ev) => {
  const { id, op } = ev.data;
  const t0 = performance.now();
  try {
    let result;
    if (op === 'analyze') {
      const S = parseStructure(ev.data.db);
      result = { analysis: analyze(S, encodeWord(ev.data.word), modelOf(ev.data.model)), cls: classify(S) };
    } else if (op === 'design') {
      result = designFor(ev.data.db, ev.data.model, {
        seed: ev.data.seed ?? 1,
        onProgress: (iter, a) => self.postMessage({ id, progress: { iter, best: a.best, count: a.count, verdict: a.verdict } }),
      });
    } else if (op === 'exhaust') {
      const S = parseStructure(ev.data.db);
      const model = modelOf(ev.data.model);
      result = { exhaustive: exhaustive(S, model, { budget: ev.data.budget ?? 2e7 }), cls: classify(S) };
      if (result.exhaustive.word) result.analysis = analyze(S, encodeWord(result.exhaustive.word), model);
    } else throw new Error(`unknown op ${op}`);
    result.ms = performance.now() - t0;
    self.postMessage({ id, ok: true, result });
  } catch (err) {
    self.postMessage({ id, ok: false, error: String(err.message || err) });
  }
};
