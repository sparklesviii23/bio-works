// canvas-engraving.js — the nocturnal silverpoint renderer.
//
// A structure is drawn twice over: a static plate of stipple grains (mezzotint dust,
// accumulated with additive "lighter" blending so overlapping grains glow like
// silverpoint on obsidian), then crisp vector hairlines on top. A small subset of the
// grains is kept alive and breathes slowly each frame. With prefers-reduced-motion the
// plate is drawn once and holds still.
//
// Two views: 'arch' (pairs as aqueduct arches over a baseline, rival fold mirrored
// below in rust) and 'planar' (loops as regular polygons, a radial botanical diagram,
// with zoom and pan).

const INK = [237, 234, 226];
const SILVER = [184, 180, 168];
const ASH = [110, 107, 99];
const GOLD = [201, 164, 107];
const OCHRE = [143, 112, 66];
const RUST = [196, 99, 82];
const PALETTE = [INK, SILVER, ASH, GOLD, OCHRE, RUST];
const C_INK = 0, C_SILVER = 1, C_ASH = 2, C_GOLD = 3, C_OCHRE = 4, C_RUST = 5;
const BUCKETS = 8;

const rgba = (c, a) => `rgba(${c[0]},${c[1]},${c[2]},${a})`;
const reducedMotion = () => typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches;

/** Small deterministic generator so an engraving never flickers between redraws. */
function lcg(seed) {
  let s = seed >>> 0 || 1;
  const next = () => ((s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296);
  const gauss = () => {
    const u = next() || 1e-9, v = next();
    return Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v);
  };
  return { next, gauss };
}

/** Grain accumulator: grains are bucketed by colour and opacity, then flushed in a few batches. */
class Grains {
  constructor(seed = 7) {
    this.b = Array.from({ length: PALETTE.length * BUCKETS }, () => []);
    this.r = lcg(seed);
    this.live = [];
    this.liveChance = 0.02;
    this.count = 0;
  }
  add(x, y, c, a) {
    if (a <= 0.004) return;
    const k = Math.min(BUCKETS - 1, Math.floor(a * BUCKETS));
    this.b[c * BUCKETS + k].push(x, y);
    this.count++;
    if (this.r.next() < this.liveChance) this.live.push(x, y, c, a, this.r.next() * Math.PI * 2);
  }
  flush(ctx, size) {
    ctx.save();
    ctx.globalCompositeOperation = 'lighter';
    for (let c = 0; c < PALETTE.length; c++) {
      for (let k = 0; k < BUCKETS; k++) {
        const pts = this.b[c * BUCKETS + k];
        if (!pts.length) continue;
        ctx.fillStyle = rgba(PALETTE[c], ((k + 0.6) / BUCKETS).toFixed(3));
        for (let i = 0; i < pts.length; i += 2) ctx.fillRect(pts[i], pts[i + 1], size, size);
      }
    }
    ctx.restore();
  }
}

/** Dust along a sampled polyline: grains scattered across the stroke with a soft falloff. */
function stipplePath(G, pts, c, { density = 1.2, spread = 1.4, alpha = 0.5, side = 0 } = {}) {
  const r = G.r;
  for (let i = 0; i + 3 < pts.length; i += 2) {
    const x0 = pts[i], y0 = pts[i + 1], x1 = pts[i + 2], y1 = pts[i + 3];
    const dx = x1 - x0, dy = y1 - y0, len = Math.hypot(dx, dy);
    if (len < 1e-6) continue;
    const nx = -dy / len, ny = dx / len;
    let k = len * density;
    while (k > 0) {
      if (k < 1 && r.next() > k) break;
      k -= 1;
      const t = r.next();
      let off = r.gauss() * spread;
      if (side) off = Math.abs(off) * side;
      const fall = Math.exp(-(off * off) / (2 * spread * spread + 1e-9));
      G.add(x0 + dx * t + nx * off, y0 + dy * t + ny * off, c, alpha * (0.3 + 0.7 * r.next()) * fall);
    }
  }
}

/** A mezzotint haze: grains in a gaussian cloud, brighter near the centre. */
function cloud(G, x, y, radius, n, c, alpha) {
  for (let i = 0; i < n; i++) {
    const rr = Math.abs(G.r.gauss()) * radius, th = G.r.next() * Math.PI * 2;
    G.add(x + Math.cos(th) * rr, y + Math.sin(th) * rr, c, alpha * Math.exp(-rr / radius) * (0.4 + 0.6 * G.r.next()));
  }
}

/** Starburst node: hairline rays of uneven length around a dust core. */
function starburst(ctx, G, x, y, radius, { rays = 28, color = GOLD, seed = 1, rotate = 0, alpha = 0.55 } = {}) {
  const r = lcg(seed);
  ctx.save();
  ctx.lineWidth = 0.6;
  for (let i = 0; i < rays; i++) {
    const th = rotate + (i / rays) * Math.PI * 2 + r.next() * 0.12;
    const len = radius * (0.35 + 0.9 * r.next() ** 1.6);
    const inner = radius * 0.12;
    ctx.strokeStyle = rgba(color, (alpha * (0.35 + 0.65 * r.next())).toFixed(3));
    ctx.beginPath();
    ctx.moveTo(x + Math.cos(th) * inner, y + Math.sin(th) * inner);
    ctx.lineTo(x + Math.cos(th) * len, y + Math.sin(th) * len);
    ctx.stroke();
  }
  ctx.restore();
  if (G) cloud(G, x, y, radius * 0.22, Math.round(radius * 9), C_GOLD, 0.9);
}

function ellipsePoints(cx, cy, rx, ry, sign, steps) {
  const pts = [];
  for (let s = 0; s <= steps; s++) {
    const th = Math.PI - (s / steps) * Math.PI;
    pts.push(cx + rx * Math.cos(th), cy - sign * ry * Math.sin(th));
  }
  return pts;
}

function strokePoints(ctx, pts, color, alpha, width = 0.7) {
  ctx.strokeStyle = rgba(color, alpha);
  ctx.lineWidth = width;
  ctx.beginPath();
  ctx.moveTo(pts[0], pts[1]);
  for (let i = 2; i < pts.length; i += 2) ctx.lineTo(pts[i], pts[i + 1]);
  ctx.stroke();
}

// ------------------------------------------------------------ planar layout

/**
 * Loops as regular polygons with unit edges (backbone steps and pair chords alike).
 * Each top-level stem is laid out on its own, then the stems are set side by side.
 */
export function planarLayout(S) {
  const n = S.n, P = S.partner;
  const X = new Float64Array(n), Y = new Float64Array(n);
  const loops = []; // { cx, cy, r, i, branching }
  const placeLoop = (i, j, nx, ny, ox, oy, depth) => {
    // vertices of the face inside (i, j), in order from i to j
    const verts = [i];
    const kids = [];
    for (let k = i + 1; k < j; k++) {
      verts.push(k);
      if (P[k] > k) { kids.push(k); verts.push(P[k]); k = P[k]; }
    }
    verts.push(j);
    const m = verts.length;
    if (m <= 2) return;
    const R = 1 / (2 * Math.sin(Math.PI / m));
    const ap = R * Math.cos(Math.PI / m);
    const mx = (X[i] + X[j]) / 2, my = (Y[i] + Y[j]) / 2;
    const cx = mx + nx * ap, cy = my + ny * ap;
    const ti = Math.atan2(Y[i] - cy, X[i] - cx);
    const tj = Math.atan2(Y[j] - cy, X[j] - cx);
    let diff = ti - tj;
    while (diff > Math.PI) diff -= 2 * Math.PI;
    while (diff < -Math.PI) diff += 2 * Math.PI;
    const d = diff >= 0 ? 1 : -1;
    const step = (2 * Math.PI) / m;
    for (let s = 1; s < m - 1; s++) {
      const th = ti + d * step * s;
      X[verts[s]] = cx + R * Math.cos(th);
      Y[verts[s]] = cy + R * Math.sin(th);
    }
    loops.push({ cx, cy, r: R, i, branching: kids.length >= 2, hairpin: kids.length === 0 });
    if (depth > 4000) return;
    for (const k of kids) {
      const l = P[k];
      const kx = (X[k] + X[l]) / 2 - cx, ky = (Y[k] + Y[l]) / 2 - cy;
      const kl = Math.hypot(kx, ky) || 1;
      stack.push([k, l, kx / kl, ky / kl, depth + 1]);
    }
  };
  const stack = [];
  let cursor = 0;
  for (let i = 0; i < n; i++) {
    if (P[i] > i) {
      const j = P[i];
      // lay out this stem locally, then shift it into place
      X[i] = 0; Y[i] = 0; X[j] = 1; Y[j] = 0;
      stack.push([i, j, 0, -1, 0]);
      const before = loops.length;
      while (stack.length) {
        const [a, b, nx, ny, depth] = stack.pop();
        placeLoop(a, b, nx, ny, 0, 0, depth);
      }
      let minX = 0, maxX = 1;
      for (let k = i; k <= j; k++) { minX = Math.min(minX, X[k]); maxX = Math.max(maxX, X[k]); }
      const shift = cursor - minX + (i > 0 ? 0.6 : 0);
      for (let k = i; k <= j; k++) X[k] += shift;
      for (let q = before; q < loops.length; q++) loops[q].cx += shift;
      cursor = maxX + shift + 1;
      i = j;
    } else {
      X[i] = cursor; Y[i] = 0;
      cursor += 1;
    }
  }
  let minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity;
  for (let k = 0; k < n; k++) {
    minX = Math.min(minX, X[k]); maxX = Math.max(maxX, X[k]);
    minY = Math.min(minY, Y[k]); maxY = Math.max(maxY, Y[k]);
  }
  return { X, Y, loops, box: { minX, maxX, minY, maxY } };
}

// ---------------------------------------------------------------- renderer

export class Engraving {
  constructor(canvas, { onSite, onHover } = {}) {
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    this.plate = document.createElement('canvas');
    this.onSite = onSite;
    this.onHover = onHover;
    this.scene = null;
    this.mode = 'arch';
    this.view = { zoom: 1, panX: 0, panY: 0 };
    this.dirty = true;
    this.hover = -1;
    this.selected = -1;
    this.t0 = performance.now();
    this.still = reducedMotion();
    this.resizeObserver = new ResizeObserver(() => this.resize());
    this.resizeObserver.observe(canvas);
    this.bindPointer();
    this.resize();
    this.frame = this.frame.bind(this);
    requestAnimationFrame(this.frame);
  }

  setScene(scene) {
    this.scene = scene;
    this.layout = null;
    this.dirty = true;
    if (scene && scene.resetView) this.view = { zoom: 1, panX: 0, panY: 0 };
  }

  setMode(mode) {
    this.mode = mode;
    this.view = { zoom: 1, panX: 0, panY: 0 };
    this.dirty = true;
  }

  setSelected(i) { this.selected = i; this.touched = true; }

  /** A quiet golden shimmer for a solved puzzle: rays bloom from the apex and fade. */
  celebrate() {
    this.celebration = performance.now();
    this.touched = true;
    if (this.still) setTimeout(() => { this.celebration = 0; this.touched = true; }, 1800);
  }

  drawCelebration(ctx, now) {
    if (!this.celebration || !this.geo || !this.scene) return;
    const dur = 2600;
    const t = this.still ? 0.5 : (now - this.celebration) / dur;
    if (t >= 1) { this.celebration = 0; return; }
    const { px, base } = this.geo;
    const S = this.scene.S;
    // apex of the tallest target arch, or the middle of the row
    let cx = (px[0] + px[px.length - 1]) / 2, cy = base - 60;
    let span = 0;
    for (const [i, j] of S.pairs) if (px[j] - px[i] > span) { span = px[j] - px[i]; cx = (px[i] + px[j]) / 2; }
    if (span) cy = base - Math.min(span / 2, base - 34);
    const ease = 1 - (1 - t) ** 3;
    const fade = t < 0.15 ? t / 0.15 : 1 - (t - 0.15) / 0.85;
    ctx.save();
    ctx.globalCompositeOperation = 'lighter';
    starburst(ctx, null, cx, cy, 40 + 170 * ease, { rays: 52, seed: 31, alpha: 0.75 * fade, rotate: t * 0.4 });
    const r = lcg(77);
    for (let k = 0; k < 260; k++) {
      const th = r.next() * Math.PI * 2, d = (20 + 180 * r.next()) * ease;
      ctx.fillStyle = rgba(GOLD, (0.8 * fade * r.next()).toFixed(3));
      ctx.fillRect(cx + Math.cos(th) * d, cy + Math.sin(th) * d * 0.7, 1.4, 1.4);
    }
    for (let i = 0; i < px.length; i++) {
      ctx.strokeStyle = rgba(GOLD, (0.5 * fade).toFixed(3));
      ctx.lineWidth = 0.8;
      ctx.beginPath(); ctx.arc(px[i], base, (this.geo.beadR || 4) * (1.1 + 0.5 * ease) + 3, 0, Math.PI * 2); ctx.stroke();
    }
    ctx.restore();
  }

  resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const w = Math.max(1, this.canvas.clientWidth), h = Math.max(1, this.canvas.clientHeight);
    this.dpr = dpr; this.w = w; this.h = h;
    this.canvas.width = Math.round(w * dpr);
    this.canvas.height = Math.round(h * dpr);
    this.plate.width = this.canvas.width;
    this.plate.height = this.canvas.height;
    this.dirty = true;
  }

  // ------------------------------------------------------------ interaction
  bindPointer() {
    const c = this.canvas;
    let drag = null;
    c.addEventListener('pointerdown', (e) => {
      const p = this.local(e);
      drag = { x: p.x, y: p.y, panX: this.view.panX, panY: this.view.panY, moved: false };
      c.setPointerCapture(e.pointerId);
    });
    c.addEventListener('pointermove', (e) => {
      const p = this.local(e);
      if (drag && this.mode === 'planar') {
        const dx = p.x - drag.x, dy = p.y - drag.y;
        if (Math.abs(dx) + Math.abs(dy) > 3) drag.moved = true;
        if (drag.moved) { this.view.panX = drag.panX + dx; this.view.panY = drag.panY + dy; this.dirty = true; }
        return;
      }
      const i = this.siteAt(p.x, p.y);
      if (i !== this.hover) { this.hover = i; this.touched = true; if (this.onHover) this.onHover(i); }
    });
    c.addEventListener('pointerup', (e) => {
      const p = this.local(e);
      if (drag && !drag.moved) {
        const i = this.siteAt(p.x, p.y);
        if (this.onSite) this.onSite(i, e);
      }
      drag = null;
    });
    c.addEventListener('pointerleave', () => { if (this.hover !== -1) { this.hover = -1; this.touched = true; if (this.onHover) this.onHover(-1); } });
    c.addEventListener('wheel', (e) => {
      if (this.mode !== 'planar') return;
      e.preventDefault();
      const p = this.local(e);
      const f = Math.exp(-e.deltaY * 0.0015);
      const z = Math.min(40, Math.max(0.3, this.view.zoom * f));
      const k = z / this.view.zoom;
      this.view.panX = p.x - (p.x - this.view.panX - this.w / 2) * k - this.w / 2;
      this.view.panY = p.y - (p.y - this.view.panY - this.h / 2) * k - this.h / 2;
      this.view.zoom = z;
      this.dirty = true;
    }, { passive: false });
  }

  local(e) {
    const r = this.canvas.getBoundingClientRect();
    return { x: e.clientX - r.left, y: e.clientY - r.top };
  }

  siteAt(x, y) {
    if (!this.scene || !this.geo) return -1;
    const { px, py } = this.geo;
    const n = px.length;
    if (this.mode === 'arch') {
      const play = this.geo.play;
      if (Math.abs(y - this.geo.base) > (play ? 70 : 40)) return -1;
      if (play) {
        let best = -1, bd = Infinity;
        for (let i = 0; i < n; i++) { const d = Math.abs(px[i] - x); if (d < bd) { bd = d; best = i; } }
        return bd <= Math.max(16, this.geo.dx / 2 + 1) ? best : -1;
      }
      let best = -1, bd = Infinity;
      for (let i = 0; i < n; i++) { const d = Math.abs(px[i] - x); if (d < bd) { bd = d; best = i; } }
      return bd <= Math.max(6, this.geo.dx) ? best : -1;
    }
    let best = -1, bd = 14 * 14;
    for (let i = 0; i < n; i++) {
      const d = (px[i] - x) ** 2 + (py[i] - y) ** 2;
      if (d < bd) { bd = d; best = i; }
    }
    return best;
  }

  // -------------------------------------------------------------- drawing
  frame(now) {
    if (this.dirty) { this.buildPlate(); this.dirty = false; this.drawFrame(now); }
    else if (!this.still || this.touched) this.drawFrame(now);
    this.touched = false;
    requestAnimationFrame(this.frame);
  }

  drawFrame(now) {
    const { ctx, dpr } = this;
    ctx.setTransform(1, 0, 0, 1, 0, 0);
    ctx.clearRect(0, 0, this.canvas.width, this.canvas.height);
    ctx.drawImage(this.plate, 0, 0);
    if (!this.live) this.live = [];
    // breathing grains: a slow shimmer over the plate
    const t = (now - this.t0) / 1000;
    const L = this.live;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.globalCompositeOperation = 'lighter';
    const speed = this.scene && this.scene.searching ? 3.2 : 0.55;
    for (let i = 0; i < L.length; i += 5) {
      const c = PALETTE[L[i + 2]];
      const a = this.still ? 0 : L[i + 3] * 0.9 * Math.max(0, Math.sin(t * speed + L[i + 4]));
      if (a < 0.02) continue;
      ctx.fillStyle = rgba(c, a.toFixed(3));
      ctx.fillRect(L[i], L[i + 1], 1.3, 1.3);
    }
    ctx.globalCompositeOperation = 'source-over';
    // hover mark
    if (this.hover >= 0 && this.geo && this.hover < this.geo.px.length) {
      const x = this.geo.px[this.hover], y = this.geo.py[this.hover];
      ctx.strokeStyle = rgba(GOLD, 0.8); ctx.lineWidth = 0.8;
      ctx.beginPath();
      if (this.mode === 'arch' && this.geo.play) {
        const r = this.geo.beadR;
        ctx.arc(x, y, r + 4, 0, Math.PI * 2);
        ctx.stroke();
        ctx.strokeStyle = rgba(GOLD, 0.22); ctx.lineWidth = 3;
        ctx.beginPath(); ctx.arc(x, y, r * 1.3 + 6, 0, Math.PI * 2); ctx.stroke();
      } else if (this.mode === 'arch') { ctx.moveTo(x, y - 18); ctx.lineTo(x, y + 4); } else ctx.arc(x, y, 7, 0, Math.PI * 2);
      ctx.stroke();
    }
    this.drawCelebration(ctx, now);
    // the selected site wears a slowly turning starburst
    if (this.selected >= 0 && this.geo && this.selected < this.geo.px.length) {
      starburst(ctx, null, this.geo.px[this.selected], this.geo.py[this.selected], 22,
        { rays: 22, rotate: this.still ? 0 : t * 0.15, seed: 99, alpha: 0.8 });
    }
  }

  buildPlate() {
    const p = this.plate.getContext('2d');
    const { dpr, w, h } = this;
    p.setTransform(1, 0, 0, 1, 0, 0);
    p.clearRect(0, 0, this.plate.width, this.plate.height); // transparent: the page's dust shows through
    p.setTransform(dpr, 0, 0, dpr, 0, 0);
    const G = new Grains(11);
    // mezzotint ground: a faint, uneven grain over the whole plate
    const ground = Math.round((w * h) / 90);
    for (let i = 0; i < ground; i++) {
      const x = G.r.next() * w, y = G.r.next() * h;
      G.add(x, y, G.r.next() < 0.18 ? C_OCHRE : C_ASH, 0.05 + 0.12 * G.r.next() ** 3);
    }
    this.geo = null;
    this.live = null;
    if (this.scene && this.scene.S && this.scene.S.n) {
      if (this.mode === 'arch') this.drawArch(p, G);
      else this.drawPlanar(p, G);
    } else this.drawEmpty(p, G);
    G.flush(p, 1.05);
    this.drawVectors(p);
    this.live = G.live;
  }

  drawEmpty(p, G) {
    const { w, h } = this;
    starburst(p, G, w * 0.5, h * 0.42, 60, { rays: 40, seed: 3 });
    p.fillStyle = rgba(SILVER, 0.55);
    p.font = 'italic 17px "Cormorant Garamond", "EB Garamond", Georgia, serif';
    p.textAlign = 'center';
    p.fillText('Type a dot-bracket structure to engrave it.', w * 0.5, h * 0.42 + 96);
    this.vectors = [];
  }

  /** Colour of a target pair under the current word: gold for GU wobble pairs. */
  pairColor(i, j) {
    const w = this.scene.word;
    if (w && w.length === this.scene.S.n) {
      const a = w[i], b = w[j];
      if ((a === 'G' && b === 'U') || (a === 'U' && b === 'G')) return 'gu';
      const ok = (a === 'A' && b === 'U') || (a === 'U' && b === 'A') || (a === 'G' && b === 'C') || (a === 'C' && b === 'G');
      if (!ok) return 'bad';
    }
    return 'wc';
  }

  drawArch(p, G) {
    const { w, h } = this;
    const sc = this.scene, S = sc.S, n = S.n;
    const rival = sc.rival || null;
    const play = !!sc.play;
    let padX = Math.min(48, w * 0.05);
    let dx = n > 1 ? (w - 2 * padX) / (n - 1) : 0;
    // Play: a row of beads scaled to the canvas, centred, at most 132 px apart
    if (play && n > 1) {
      padX = Math.max(40, w * 0.06);
      dx = Math.min((w - 2 * padX) / (n - 1), 132);
      padX = (w - dx * (n - 1)) / 2;
    }
    const beadR = play ? Math.max(11, Math.min(30, dx * 0.3)) : 0;
    const letters = !play && dx >= 9 && sc.word && sc.word.length === n;
    const base = play ? h * 0.6 : rival ? h * 0.56 : h * 0.8; // play keeps the bead row still
    const px = new Float64Array(n), py = new Float64Array(n);
    for (let i = 0; i < n; i++) { px[i] = n > 1 ? padX + i * dx : w / 2; py[i] = base; }
    this.geo = { px, py, base, dx, beadR, play };
    const vec = (this.vectors = []);
    const maxUp = base - 34, maxDown = h - base - (play ? beadR + 34 : letters ? 38 : 22);
    // arches above and the rival below are scaled on their own, so a long rival never flattens the target
    let upRx = 1, downRx = 1;
    for (const [i, j] of S.pairs) upRx = Math.max(upRx, (px[j] - px[i]) / 2);
    if (rival) for (const [i, j] of rival) downRx = Math.max(downRx, (px[j] - px[i]) / 2);
    const kUp = Math.min(1, maxUp / upRx), kDown = Math.min(1, maxDown / downRx);
    const budget = 260000;
    let arcLen = 0;
    for (const [i, j] of S.pairs) arcLen += (px[j] - px[i]) * 1.6;
    if (rival) for (const [i, j] of rival) arcLen += (px[j] - px[i]) * 1.6;
    const dens = Math.max(0.12, Math.min(1.4, budget / Math.max(1, arcLen)));
    G.liveChance = Math.min(0.05, 2500 / Math.max(1, arcLen * dens));

    // vanishing sun and faint perspective guides to the outermost arches
    const vpX = w * 0.075, vpY = Math.max(40, base * 0.16);
    const tops = [];
    const target = new Set(S.pairs.map(([i, j]) => i * 1e6 + j));
    for (const [i, j] of S.pairs) {
      const rx = (px[j] - px[i]) / 2, ry = rx * kUp;
      const top = !S.pairs.some(([a, b]) => a < i && b > j);
      if (top && rx > 6) tops.push([(px[i] + px[j]) / 2, base - ry]);
    }
    if (!sc.thumb) {
      starburst(p, G, vpX, vpY, 34, { rays: 34, seed: 5, alpha: 0.5 });
      for (const [x, y] of tops.slice(0, 28)) vec.push({ kind: 'line', pts: [vpX, vpY, x, y], color: SILVER, alpha: 0.06, width: 0.5 });
    }

    // baseline: a dusty ground line with a crisp hairline on top
    stipplePath(G, [padX - 10, base, w - padX + 10, base], C_SILVER, { density: 1.6, spread: 1.1, alpha: 0.35 });
    vec.push({ kind: 'line', pts: [padX - 10, base, w - padX + 10, base], color: INK, alpha: 0.28, width: 0.6 });

    // arches of the target
    const hl = new Set((sc.highlight || []).map(([i, j]) => i * 1e6 + j));
    for (const [i, j] of S.pairs) {
      const rx = (px[j] - px[i]) / 2, ry = rx * kUp, cx = (px[i] + px[j]) / 2;
      const steps = Math.max(6, Math.min(90, Math.round(rx / 2)));
      const pts = ellipsePoints(cx, base, rx, ry, 1, steps);
      const kind = this.pairColor(i, j);
      const lit = hl.has(i * 1e6 + j);
      const col = lit || kind === 'gu' ? C_GOLD : kind === 'bad' ? C_RUST : C_INK;
      stipplePath(G, pts, col, { density: play ? dens * 1.6 : dens, spread: play ? 2.2 : 1.3, alpha: 0.55 });
      // mezzotint shading under the vault, fading downward like the aqueduct's soffit
      if (rx > 8 && n < 900) stipplePath(G, pts, col === C_INK ? C_ASH : C_OCHRE, { density: dens * 0.5, spread: Math.min(9, rx * 0.18), alpha: 0.22, side: 1 });
      vec.push({ kind: 'poly', pts, color: PALETTE[col], alpha: lit ? 0.95 : play ? 0.78 : 0.62, width: play ? 1.1 : 0.65 });
      if (rx > 14 && n < 400) vec.push({ kind: 'poly', pts: ellipsePoints(cx, base, rx + 2.2, ry + 2.2, 1, steps), color: SILVER, alpha: 0.1, width: 0.5 });
      if (lit) vec.push({ kind: 'burst', x: cx, y: base - ry, r: 26, seed: i + 3 });
    }

    // branching faces wear a starburst under their vault
    if (!sc.thumb) {
      for (const f of branchingFaces(S)) {
        if (f < 0) continue;
        const j = S.partner[f];
        const rx = (px[j] - px[f]) / 2, ry = rx * kUp;
        const x = (px[f] + px[j]) / 2, y = base - ry * 0.42;
        vec.push({ kind: 'burst', x, y, r: Math.max(8, Math.min(26, ry * 0.3)), seed: f + 11, alpha: 0.42 });
      }
    }

    // the rival fold, mirrored below in rust
    if (rival) {
      const lb = base + (play ? beadR + 10 : letters ? 22 : 8);
      for (const [i, j] of rival) {
        const rx = (px[j] - px[i]) / 2, ry = rx * kDown, cx = (px[i] + px[j]) / 2;
        const steps = Math.max(6, Math.min(90, Math.round(rx / 2)));
        const pts = ellipsePoints(cx, lb, rx, ry, -1, steps);
        const shared = target.has(i * 1e6 + j);
        if (shared) {
          stipplePath(G, pts, C_ASH, { density: dens * 0.4, spread: 1.0, alpha: 0.35 });
          vec.push({ kind: 'poly', pts, color: ASH, alpha: 0.28, width: 0.5 });
        } else {
          stipplePath(G, pts, C_RUST, { density: dens * (play ? 1.8 : 1.2), spread: play ? 2.2 : 1.4, alpha: 0.7 });
          vec.push({ kind: 'poly', pts, color: RUST, alpha: 0.85, width: play ? 1.1 : 0.75 });
        }
      }
      stipplePath(G, [padX - 10, lb, w - padX + 10, lb], C_RUST, { density: 0.6, spread: 0.8, alpha: 0.18 });
    }

    // sites and letters
    const blocked = new Set(S.blocked || []);
    for (let i = 0; i < n; i++) {
      const paired = S.partner[i] !== -1;
      if (play) {
        const ch = sc.word && sc.word.length === n ? sc.word[i] : '';
        const j = S.partner[i];
        let col = j === -1 ? SILVER : INK;
        if (ch && j !== -1) {
          const kind = this.pairColor(Math.min(i, j), Math.max(i, j));
          col = kind === 'gu' ? GOLD : kind === 'bad' ? RUST : INK;
        }
        cloud(G, px[i], base, beadR * 0.9, Math.round(beadR * 4), col === RUST ? C_RUST : col === GOLD ? C_GOLD : C_SILVER, 0.35);
        vec.push({ kind: 'bead', x: px[i], y: base, r: beadR, s: ch, color: col });
        continue;
      }
      if (blocked.has(i)) vec.push({ kind: 'cross', x: px[i], y: base, color: GOLD });
      else if (n <= 600) cloud(G, px[i], base, 1.2, paired ? 10 : 5, paired ? C_INK : C_SILVER, paired ? 0.8 : 0.45);
      if (letters) vec.push({ kind: 'text', x: px[i], y: base + 15, s: sc.word[i], color: lettersColor(sc.word, S, i) });
    }
  }

  drawPlanar(p, G) {
    const { w, h } = this;
    const sc = this.scene, S = sc.S, n = S.n;
    if (!this.layout) this.layout = planarLayout(S);
    const { X, Y, loops, box } = this.layout;
    const bw = Math.max(1, box.maxX - box.minX), bh = Math.max(1, box.maxY - box.minY);
    const fit = Math.min((w - 80) / bw, (h - 80) / bh, 26);
    const s = fit * this.view.zoom;
    const ox = w / 2 - ((box.minX + box.maxX) / 2) * s + this.view.panX;
    const oy = h / 2 - ((box.minY + box.maxY) / 2) * s + this.view.panY;
    const px = new Float64Array(n), py = new Float64Array(n);
    for (let i = 0; i < n; i++) { px[i] = X[i] * s + ox; py[i] = Y[i] * s + oy; }
    this.geo = { px, py, base: 0, dx: s };
    const vec = (this.vectors = []);
    const onScreen = (x, y) => x > -40 && x < w + 40 && y > -40 && y < h + 40;
    const dens = Math.max(0.25, Math.min(1.6, 220000 / Math.max(1, n * s * 1.8)));
    G.liveChance = Math.min(0.05, 2200 / Math.max(1, n * s * dens * 1.5));

    // loops: faint orbits; branching loops get a starburst at their centre
    for (const L of loops) {
      const cx = L.cx * s + ox, cy = L.cy * s + oy, r = L.r * s;
      if (!onScreen(cx, cy) || r < 2) continue;
      if (L.branching) {
        cloud(G, cx, cy, r * 0.35, Math.round(Math.min(220, r * 6)), C_OCHRE, 0.5);
        vec.push({ kind: 'burst', x: cx, y: cy, r: Math.min(30, r * 0.75), seed: L.i + 17, alpha: 0.45 });
      } else if (L.hairpin && r > 6) vec.push({ kind: 'circle', x: cx, y: cy, r, color: SILVER, alpha: 0.07 });
    }
    // backbone
    for (let i = 0; i + 1 < n; i++) {
      if (!onScreen(px[i], py[i]) && !onScreen(px[i + 1], py[i + 1])) continue;
      const seg = [px[i], py[i], px[i + 1], py[i + 1]];
      stipplePath(G, seg, C_SILVER, { density: dens, spread: 1.1, alpha: 0.45 });
      vec.push({ kind: 'line', pts: seg, color: SILVER, alpha: 0.4, width: 0.6 });
    }
    // target pairs
    const hl = new Set((sc.highlight || []).map(([i, j]) => i * 1e6 + j));
    for (const [i, j] of S.pairs) {
      const seg = [px[i], py[i], px[j], py[j]];
      const kind = this.pairColor(i, j);
      const lit = hl.has(i * 1e6 + j);
      const col = lit || kind === 'gu' ? C_GOLD : kind === 'bad' ? C_RUST : C_INK;
      stipplePath(G, seg, col, { density: dens * 1.4, spread: 1.2, alpha: 0.6 });
      vec.push({ kind: 'line', pts: seg, color: PALETTE[col], alpha: 0.75, width: 0.7 });
      if (lit) vec.push({ kind: 'burst', x: (px[i] + px[j]) / 2, y: (py[i] + py[j]) / 2, r: 30, seed: i + 5 });
    }
    // rival-only pairs: rust chords etched across the drawing
    if (sc.rival) {
      const target = new Set(S.pairs.map(([i, j]) => i * 1e6 + j));
      for (const [i, j] of sc.rival) {
        if (target.has(i * 1e6 + j)) continue;
        const seg = [px[i], py[i], px[j], py[j]];
        stipplePath(G, seg, C_RUST, { density: dens * 1.2, spread: 1.5, alpha: 0.7 });
        vec.push({ kind: 'line', pts: seg, color: RUST, alpha: 0.8, width: 0.8, dash: [3, 3] });
      }
    }
    // sites and letters
    const letters = s >= 11 && sc.word && sc.word.length === n;
    const blocked = new Set(S.blocked || []);
    for (let i = 0; i < n; i++) {
      if (!onScreen(px[i], py[i])) continue;
      if (blocked.has(i)) { vec.push({ kind: 'cross', x: px[i], y: py[i], color: GOLD }); continue; }
      cloud(G, px[i], py[i], Math.max(0.8, s * 0.06), S.partner[i] === -1 ? 6 : 10, S.partner[i] === -1 ? C_SILVER : C_INK, 0.7);
      if (letters) {
        const L = nearestLoopDir(this.layout, i);
        vec.push({ kind: 'text', x: px[i] + L[0] * s * 0.42, y: py[i] + L[1] * s * 0.42 + 4, s: sc.word[i], color: lettersColor(sc.word, S, i), small: s < 16 });
      }
    }
    if (n > 1) {
      vec.push({ kind: 'label', x: px[0], y: py[0] - 10, s: "5′" });
      vec.push({ kind: 'label', x: px[n - 1], y: py[n - 1] - 10, s: "3′" });
    }
  }

  drawVectors(p) {
    p.save();
    p.lineCap = 'round';
    const list = (this.vectors || []).filter((v) => v.kind !== 'bead').concat((this.vectors || []).filter((v) => v.kind === 'bead'));
    for (const v of list) {
      if (v.kind === 'line' || v.kind === 'poly') {
        if (v.dash) p.setLineDash(v.dash);
        strokePoints(p, v.pts, v.color, v.alpha, v.width);
        if (v.dash) p.setLineDash([]);
      } else if (v.kind === 'burst') {
        starburst(p, null, v.x, v.y, v.r, { seed: v.seed, alpha: v.alpha ?? 0.6, rays: 24 });
      } else if (v.kind === 'circle') {
        p.strokeStyle = rgba(v.color, v.alpha); p.lineWidth = 0.5;
        p.beginPath(); p.arc(v.x, v.y, v.r, 0, Math.PI * 2); p.stroke();
      } else if (v.kind === 'ring') {
        p.strokeStyle = rgba(GOLD, 0.8); p.lineWidth = 0.8;
        p.beginPath(); p.arc(v.x, v.y, v.r, 0, Math.PI * 2); p.stroke();
      } else if (v.kind === 'cross') {
        p.strokeStyle = rgba(v.color, 0.75); p.lineWidth = 0.7;
        p.beginPath(); p.moveTo(v.x - 3, v.y - 3); p.lineTo(v.x + 3, v.y + 3); p.moveTo(v.x + 3, v.y - 3); p.lineTo(v.x - 3, v.y + 3); p.stroke();
      } else if (v.kind === 'text') {
        p.fillStyle = rgba(v.color, 0.92);
        p.font = `${v.small ? 9 : 11}px "JetBrains Mono", "IBM Plex Mono", ui-monospace, Menlo, monospace`;
        p.textAlign = 'center';
        p.fillText(v.s, v.x, v.y);
      } else if (v.kind === 'bead') {
        p.fillStyle = 'rgba(6,6,7,0.94)';
        p.beginPath(); p.arc(v.x, v.y, v.r, 0, Math.PI * 2); p.fill();
        p.strokeStyle = rgba(v.color, 0.7); p.lineWidth = v.r > 18 ? 1.2 : 0.8;
        p.stroke();
        p.strokeStyle = rgba(v.color, 0.14); p.lineWidth = 0.7;
        p.beginPath(); p.arc(v.x, v.y, v.r + v.r * 0.22 + 2, 0, Math.PI * 2); p.stroke();
        if (v.s) {
          p.fillStyle = rgba(v.color, 0.96);
          p.font = `500 ${Math.round(v.r * 0.88)}px "JetBrains Mono", "IBM Plex Mono", ui-monospace, Menlo, monospace`;
          p.textAlign = 'center';
          p.textBaseline = 'middle';
          p.fillText(v.s, v.x, v.y + 0.5);
          p.textBaseline = 'alphabetic';
        }
      } else if (v.kind === 'label') {
        p.fillStyle = rgba(ASH, 0.9);
        p.font = 'italic 12px "Cormorant Garamond", Georgia, serif';
        p.textAlign = 'center';
        p.fillText(v.s, v.x, v.y);
      }
    }
    p.restore();
  }
}

function lettersColor(word, S, i) {
  const j = S.partner[i];
  if (j === -1) return SILVER;
  const a = word[i], b = word[j];
  if ((a === 'G' && b === 'U') || (a === 'U' && b === 'G')) return GOLD;
  return INK;
}

function branchingFaces(S) {
  const out = [];
  const P = S.partner;
  for (const [i, j] of S.pairs) {
    let kids = 0;
    for (let k = i + 1; k < j; k++) if (P[k] > k) { kids++; k = P[k]; }
    if (kids >= 2) out.push(i);
  }
  return out;
}

function nearestLoopDir(layout, i) {
  // letters sit outside their loop: push them away from the nearest loop centre
  const { X, Y, loops } = layout;
  let best = null, bd = Infinity;
  for (const L of loops) {
    const d = (L.cx - X[i]) ** 2 + (L.cy - Y[i]) ** 2 - L.r * L.r;
    if (Math.abs(d) < bd) { bd = Math.abs(d); best = L; }
  }
  if (!best) return [0, 1];
  const vx = X[i] - best.cx, vy = Y[i] - best.cy, l = Math.hypot(vx, vy) || 1;
  return [vx / l, vy / l];
}

// --------------------------------------------------------------- thumbnails

/** A small static arch engraving for a gallery plate. */
export function drawThumb(canvas, S, { rival = null, highlight = null, word = null } = {}) {
  const fake = Object.create(Engraving.prototype);
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  const w = canvas.clientWidth || 240, h = canvas.clientHeight || 120;
  canvas.width = Math.round(w * dpr); canvas.height = Math.round(h * dpr);
  Object.assign(fake, { w, h, dpr, hover: -1, scene: { S, rival, highlight, word, thumb: true } });
  const p = canvas.getContext('2d');
  p.fillStyle = '#060607';
  p.fillRect(0, 0, canvas.width, canvas.height);
  p.setTransform(dpr, 0, 0, dpr, 0, 0);
  const G = new Grains(5);
  for (let i = 0; i < (w * h) / 70; i++) G.add(G.r.next() * w, G.r.next() * h, C_ASH, 0.06 + 0.1 * G.r.next() ** 3);
  fake.drawArch(p, G);
  G.flush(p, 1);
  fake.drawVectors(p);
}

// --------------------------------------------------------- page atmosphere

/**
 * The fixed background: a field of silverpoint dust behind the whole page.
 * It answers the cursor like dust stirred by a lantern: grains part around the
 * pointer and spring back, the nearest ones warm to gold and are joined by faint
 * constellation hairlines, a small starburst follows the pointer, every press
 * sends out a slow ring of gold dust, and the field shifts with a little parallax.
 * With prefers-reduced-motion the field is drawn once and holds still.
 */
export function atmosphere(canvas) {
  const ctx = canvas.getContext('2d');
  const still = reducedMotion();
  let w = 0, h = 0, dpr = 1, N = 0;
  let hx, hy, x, y, vx, vy, depth, base, phase, gold;
  const mouse = { x: -9999, y: -9999, sx: -9999, sy: -9999, seen: 0, active: false };
  const ripples = [];
  const R = 150, GLOW = 230;
  const A_BUCKETS = 10;
  const buckets = [Array.from({ length: A_BUCKETS }, () => []), Array.from({ length: A_BUCKETS }, () => [])];

  const build = () => {
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    w = window.innerWidth; h = window.innerHeight;
    canvas.width = Math.round(w * dpr); canvas.height = Math.round(h * dpr);
    const r = lcg(42);
    const field = Math.round((w * h) / 300);
    const halo = 700;
    N = field + halo;
    hx = new Float32Array(N); hy = new Float32Array(N); x = new Float32Array(N); y = new Float32Array(N);
    vx = new Float32Array(N); vy = new Float32Array(N); depth = new Float32Array(N);
    base = new Float32Array(N); phase = new Float32Array(N); gold = new Uint8Array(N);
    for (let i = 0; i < field; i++) {
      hx[i] = r.next() * w; hy[i] = r.next() * h;
      depth[i] = 0.25 + 0.75 * r.next();
      base[i] = (0.035 + 0.17 * r.next() ** 2.4) * (0.6 + 0.4 * depth[i]);
      gold[i] = r.next() < 0.2 ? 1 : 0;
      phase[i] = r.next() * 6.283;
    }
    // a halo of gold dust around a distant sun, top right
    const sx = w * 0.86, sy = h * 0.13;
    for (let i = field; i < N; i++) {
      const rr = Math.abs(r.gauss()) * 34, th = r.next() * 6.283;
      hx[i] = sx + Math.cos(th) * rr; hy[i] = sy + Math.sin(th) * rr;
      depth[i] = 0.2; base[i] = 0.5 * Math.exp(-rr / 34); gold[i] = 1; phase[i] = r.next() * 6.283;
    }
    x.set(hx); y.set(hy);
    draw(performance.now());
  };

  const draw = (now) => {
    const t = now / 1000;
    // the lantern trails the pointer a little
    if (mouse.active) {
      if (mouse.sx < -999) { mouse.sx = mouse.x; mouse.sy = mouse.y; }
      mouse.sx += (mouse.x - mouse.sx) * 0.18;
      mouse.sy += (mouse.y - mouse.sy) * 0.18;
    }
    const mx = mouse.sx, my = mouse.sy;
    const live = mouse.active && !still;
    const parX = live ? (mx / w - 0.5) * -14 : 0, parY = live ? (my / h - 0.5) * -10 : 0;
    // ripple state: radius grows, strength fades
    for (let k = ripples.length - 1; k >= 0; k--) {
      const rp = ripples[k];
      rp.r = (now - rp.t0) * 0.42;
      if (rp.r > rp.max) ripples.splice(k, 1);
    }
    for (const b of buckets) for (const a of b) a.length = 0;
    const near = [];
    for (let i = 0; i < N; i++) {
      const tx = hx[i] + parX * depth[i], ty = hy[i] + parY * depth[i];
      let ax = (tx - x[i]) * 0.022, ay = (ty - y[i]) * 0.022;
      let glow = 0;
      if (live) {
        const dx = x[i] - mx, dy = y[i] - my, d2 = dx * dx + dy * dy;
        if (d2 < GLOW * GLOW) {
          const d = Math.sqrt(d2) || 1;
          if (d < R) {
            const f = (1 - d / R) ** 2 * 1.5 * depth[i];
            ax += (dx / d) * f; ay += (dy / d) * f;
          }
          glow = (1 - d / GLOW) ** 2;
          if (d < 160 && near.length < 130 && i % 2 === 0) near.push(i);
        }
      }
      for (const rp of ripples) {
        const dx = x[i] - rp.x, dy = y[i] - rp.y, d = Math.sqrt(dx * dx + dy * dy) || 1;
        const band = Math.abs(d - rp.r);
        if (band < 26) {
          const s = (1 - band / 26) * (1 - rp.r / rp.max);
          ax += (dx / d) * s * 1.1; ay += (dy / d) * s * 1.1;
          glow = Math.max(glow, s * 0.9);
        }
      }
      if (!still) {
        vx[i] = (vx[i] + ax) * 0.86; vy[i] = (vy[i] + ay) * 0.86;
        x[i] += vx[i]; y[i] += vy[i];
      }
      const breathe = still ? 0.85 : 0.62 + 0.38 * Math.sin(t * 0.35 + phase[i]);
      const a = Math.min(1, base[i] * breathe + glow * 0.95 * depth[i]);
      if (a < 0.012) continue;
      const c = gold[i] || glow > 0.25 ? 1 : 0;
      buckets[c][Math.min(A_BUCKETS - 1, Math.floor(a * A_BUCKETS))].push(i);
    }
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, w, h);
    for (let c = 0; c < 2; c++) {
      for (let k = 0; k < A_BUCKETS; k++) {
        const list = buckets[c][k];
        if (!list.length) continue;
        const a = ((k + 0.5) / A_BUCKETS) * (c ? 1 : 0.75);
        ctx.fillStyle = c ? `rgba(201,164,107,${a.toFixed(3)})` : `rgba(237,234,226,${a.toFixed(3)})`;
        for (const i of list) ctx.fillRect(x[i], y[i], depth[i] > 0.8 ? 1.4 : 1, depth[i] > 0.8 ? 1.4 : 1);
      }
    }
    // constellation hairlines between grains near the lantern
    if (live && near.length > 1) {
      ctx.lineWidth = 0.5;
      let lines = 0;
      for (let p = 0; p < near.length && lines < 110; p++) {
        for (let q = p + 1; q < near.length && lines < 110; q++) {
          const i = near[p], j = near[q];
          const d = Math.hypot(x[i] - x[j], y[i] - y[j]);
          if (d > 58) continue;
          const fall = 1 - Math.hypot((x[i] + x[j]) / 2 - mx, (y[i] + y[j]) / 2 - my) / 160;
          if (fall <= 0) continue;
          ctx.strokeStyle = `rgba(201,164,107,${(0.4 * fall * (1 - d / 58)).toFixed(3)})`;
          ctx.beginPath(); ctx.moveTo(x[i], y[i]); ctx.lineTo(x[j], y[j]); ctx.stroke();
          lines++;
        }
      }
      starburst(ctx, null, mx, my, 26, { rays: 22, seed: 13, alpha: 0.5, rotate: t * 0.25 });
    }
    // rings of gold dust from each press
    for (const rp of ripples) {
      const fade = 1 - rp.r / rp.max;
      const steps = Math.max(24, Math.round(rp.r * 0.9));
      const rr = lcg(rp.seed);
      for (let k = 0; k < steps; k++) {
        const th = (k / steps) * 6.283 + rr.next() * 0.05;
        const off = rr.gauss() * 2.2;
        ctx.fillStyle = `rgba(201,164,107,${(0.75 * fade * (0.4 + 0.6 * rr.next())).toFixed(3)})`;
        ctx.fillRect(rp.x + Math.cos(th) * (rp.r + off), rp.y + Math.sin(th) * (rp.r + off), 1.3, 1.3);
      }
    }
    // the distant sun brightens as the lantern comes near
    const sunX = w * 0.86, sunY = h * 0.13;
    const prox = live ? Math.max(0, 1 - Math.hypot(mx - sunX, my - sunY) / 420) : 0;
    starburst(ctx, null, sunX + parX * 0.2, sunY + parY * 0.2, 70 + 26 * prox, { rays: 44, seed: 8, alpha: 0.32 + 0.4 * prox, rotate: still ? 0 : t * 0.01 + prox * 0.2 });
  };

  let last = 0;
  const loop = (now) => {
    // full rate while the pointer moves or ripples spread; a slow breath otherwise
    const busy = ripples.length || (mouse.active && now - mouse.seen < 2500);
    if (busy || now - last > 60) { draw(now); last = now; }
    requestAnimationFrame(loop);
  };
  window.addEventListener('resize', build);
  if (!still) {
    window.addEventListener('pointermove', (e) => {
      mouse.x = e.clientX; mouse.y = e.clientY; mouse.seen = performance.now(); mouse.active = true;
    }, { passive: true });
    document.addEventListener('pointerleave', () => { mouse.active = false; mouse.sx = mouse.sy = -9999; });
    window.addEventListener('pointerdown', (e) => {
      if (e.target.closest && e.target.closest('textarea, select, input')) return;
      ripples.push({ x: e.clientX, y: e.clientY, t0: performance.now(), max: 260 + Math.random() * 120, seed: (Math.random() * 1e9) | 0 });
      if (ripples.length > 6) ripples.shift();
    }, { passive: true });
  }
  build();
  if (!still) requestAnimationFrame(loop);
}
