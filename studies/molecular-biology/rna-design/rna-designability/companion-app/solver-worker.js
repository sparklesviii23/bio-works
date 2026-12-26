// solver-worker.js — runs the exact solver off the main thread so drawing never stalls.
// Messages in:  { id, op: 'analyze' | 'design' | 'exhaust', db, word?, model, seed?, budget? }
// Messages out: { id, ok: true, result } | { id, ok: false, error } | { id, progress }
import { runJob } from './rna-core.js';

self.onmessage = (ev) => {
  const { id } = ev.data;
  try {
    const result = runJob(ev.data, (progress) => self.postMessage({ id, progress }));
    self.postMessage({ id, ok: true, result });
  } catch (err) {
    self.postMessage({ id, ok: false, error: String(err.message || err) });
  }
};
