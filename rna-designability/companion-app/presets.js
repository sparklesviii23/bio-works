// presets.js — the Gallery of Discoveries: six plates one for each model of the paper.
// Every number, structure and theorem name below was read from the formal
// development and the witness files (see README.md, "Provenance"). Witness strings live in data/witnesses.json.
import {
  g1Caterpillar, nativeHost, repeatFamily, stackWord, hairpinWord, sibWord,
} from './rna-core.js';

const sup = (k) => String(k).replace(/\d/g, (d) => '⁰¹²³⁴⁵⁶⁷⁸⁹'[d]);
const stem = (p, m) => '('.repeat(p) + '.'.repeat(m) + ')'.repeat(p);

/** Example structures for the playground's quick-start chips. */
export const STARTERS = [
  { label: 'hairpin', db: '((((((...))))))' },
  { label: 'two stems', db: '((((...))))..((((...))))' },
  { label: 'Y-junction', db: '((((((...))((((...))))((((...))))))))' },
  { label: 'isolated pairs', db: '(..)(((.)))(..)(.)' },
  { label: 'multiloop', db: '(((.((((...)))).((((...)))).((((...)))).)))' },
];

/**
 * A plate: { id, numeral, queue, title, lead, sliders?, modes?, build(state, W) → load,
 *            allK?, stats?, actions?, theorems }
 * `load` = { db, model, word?, lean?, auto?, highlight?, caption }
 *   lean: { kind: 'design' | 'obstruction', theorem, text } — a Lean fact about this exact target
 *   auto: 'design' | 'analyze' | 'exhaust' — what the app runs on load
 */
export const PLATES = [
  {
    id: 'cliff-branches',
    numeral: 'I',
    queue: 'Section 5 · Wobble GU, both models',
    title: 'The 9 vs. 10 Branch Cliff',
    lead: 'Up to nine branching faces, every G1 target is designable in both wobble models by one word whose unpaired sites are all C and whose pairs are all Watson–Crick. At ten the guarantee ends: a 1,684-site Y with ten branching faces has no design in either model.',
    sliders: [{ key: 'k', label: 'branching faces k', min: 0, max: 10, value: 9 }],
    build: ({ k }) => ({
      db: g1Caterpillar(k),
      model: 'wob',
      auto: 'design',
      caption: k <= 9
        ? `A G1 caterpillar with ${k} branching face${k === 1 ? '' : 's'}: inside nine_allC, so an all-C design must exist. The search below finds one.`
        : 'Ten branching faces: outside nine_allC. This caterpillar may still be designable. The cliff means some ten-branch G1 targets fail, such as the 1,684-site Y below.',
      lean: k <= 9 ? { kind: 'design', theorem: 'nine', text: `G1 holds and branchCount = ${k} ≤ 9.` } : null,
    }),
    allK: {
      title: 'Proved for every k ≤ 9 in Lean 4',
      statement: '∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T',
      gloss: 'G1: every face has paired degree ≤ 4, and no face holding an unpaired site equals or touches a face of paired degree ≥ 3. AllCDesign: one C-dot, Watson–Crick-normal word is the unique optimum in the unit six-pair and in the weighted WC=2/GU=1 model.',
      theorem: 'nine',
    },
    stats: [
      ['10-branch witness', '1,684 sites · 445 pairs · 794 dots'],
      ['unit model', '180,460 clauses · 498,188 LRAT actions'],
      ['weighted model', '91,901 clauses · 1,956,430 LRAT actions'],
      ['trust', 'kernel-checked semantics + runtime evaluation of the Boolean premises'],
    ],
    actions: [
      { label: 'Load the 1,684-site 10-branch obstruction', load: (W) => ({
        db: W.y10.target, model: 'wob', auto: null,
        caption: 'g1-y-compact-witness: ten branching faces, no designing word in either wobble model.',
        lean: { kind: 'obstruction', theorem: 'tenUnit', also: 'tenWeighted', text: 'LRAT refutation of every word, checked against the chart semantics.' },
      }) },
    ],
    theorems: ['nine', 'tenUnit', 'tenWeighted'],
  },
  {
    id: 'cliff-arms',
    numeral: 'II',
    queue: 'Section 5 · Wobble GU, both models',
    title: 'The 15 vs. 16 Y-Junction Cliff',
    lead: 'Take the uniform ten-junction Y with spokes 4, 7 and 10, and grow its terminal arms. Arm length 15 still has a unique design in both models. Arm length 16 has none. Restricting a word to a shorter arm turns any shorter rival into a longer one, so designability only decreases: the first failure is exactly 16.',
    modes: [{ key: 'r15', label: 'arm 15 · 1,332 sites' }, { key: 'r16', label: 'arm 16 · 1,420 sites' }],
    build: ({ mode }, W) => mode === 'r16'
      ? {
          db: W.y16.target, model: 'wob', auto: null,
          caption: 'Arm length 16: no word has this Y as its unique optimum, in either model.',
          lean: { kind: 'obstruction', theorem: 'shortRun', text: 'Joined certificate: source LRAT core + 684 residual clauses, 102,991 checked reasons.' },
        }
      : {
          db: W.y15.target, word: W.y15.word, model: 'wob', auto: 'analyze',
          caption: 'Arm length 15 with its recorded designer: exact DP in your browser, unit score 357 and weighted score 714, each with exactly one optimum.',
        },
    stats: [
      ['arm 15', 'unit 357 · weighted 714 · one optimum each'],
      ['arm 16', 'unit LRAT: 179,962 clauses checked in 488,294 actions'],
      ['scope note', 'the arm-16 certificate settles the threshold at 16 in both models'],
    ],
    theorems: ['shortRun'],
  },
  {
    id: 'seam12',
    numeral: 'III',
    queue: 'Section 5 · Wobble GU, both models',
    title: 'Forward Stack Insertion Fails at Seam 12',
    lead: 'Can adding one stacked pair ever destroy designability, even when every site may be redesigned? Yes. The 1,418-site source is designable in both models. Insert the pair at seam 12 (sites 516 and 574, counting from one). The result is the 1,420-site length-16 Y, and it has no design at all.',
    modes: [{ key: 'source', label: 'source · 1,418 sites' }, { key: 'inserted', label: '+1 pair · 1,420 sites' }],
    build: ({ mode }, W) => {
      const [a, b] = W.seam12.inserted;
      if (mode === 'inserted') {
        return {
          db: W.y16.target, model: 'wob', auto: null, highlight: [[a, b]],
          caption: 'The inserted pair (gold) stacks directly inside the chord joining sites 515 and 575. The expanded target is the length-16 Y, and no word designs it.',
          lean: { kind: 'obstruction', theorem: 'shortRun', text: 'The expansion is byte-identical to the archived length-16 target (SHA-256 430f2a1f…).' },
        };
      }
      return {
        db: W.seam12.source, word: W.seam12.word, model: 'wob', auto: 'analyze', highlight: [[a - 1, b - 1]],
        caption: 'Source word, verified live: unit optimum 378 and weighted optimum 756, each unique. The gold mark is the outer pair of the seam.',
        lean: { kind: 'design', theorem: 'seam12', text: 'Interval-table certificate: every chord costs 1,419, so any distinct rival with ≥ 378 arcs exceeds 536,382.' },
      };
    },
    stats: [
      ['source', '1,418 sites · 378 arcs · 662 dots'],
      ['expansion', '1,420 sites · 379 arcs · same 662 dots'],
      ['inserted pair', '(515, 573), zero-based; outer chord (514, 574)'],
    ],
    theorems: ['seam12', 'shortRun'],
  },
  {
    id: 'antichain',
    numeral: 'IV',
    queue: 'Section 3 · Isolated pairs, strict WC',
    title: 'The Isolated-Pair Obstruction Antichain',
    lead: 'With isolated pairs allowed, no finite list of forbidden patterns decides designability. The repeat family T(r) is undesignable for every r ≥ 2. Its minimal sub-obstructions grow without bound and are pairwise incomparable: an infinite antichain.',
    sliders: [{ key: 'r', label: 'repeat count r', min: 2, max: 10, value: 2 }],
    build: ({ r }) => ({
      db: repeatFamily(r), model: 'iso', auto: null,
      caption: `T(${r}) = L·G(F${sup(r)}(H))·L, ${18 + 8 * r} sites. Head families must differ at the prefix window, stay linked through every middle window, and agree at the suffix window: a contradiction for every r.`,
      lean: { kind: 'obstruction', theorem: 'repeatWindows', text: `r = ${r} ≥ 2.` },
    }),
    allK: {
      title: 'Proved for ALL r ≥ 2 in Lean 4',
      statement: '∀ r ≥ 2, ¬ Designable (T r)  ·  no bounded / finite forbidden-pattern catalogue',
      gloss: 'L = (.), H = (..), F(X) = (((.)X).), G(X) = (.((.)X)). Strict Watson–Crick, adjacent pairs allowed, all words and all noncrossing rivals. The T(r) themselves are not claimed minimal; their minimal sub-obstructions form the antichain.',
      theorem: 'repeatWindows',
    },
    actions: [
      { label: 'Decide (..)(..)(..) exactly', load: () => ({ db: '(..)(..)(..)', model: 'iso', auto: 'exhaust', caption: 'The smallest motif-free negative with an isolated pair (length 12). Exhaustive search proves it here, in milliseconds.' }) },
      { label: 'Pump boundary · designable side', load: () => ({ db: '(..)(((.)))(..)(.)', model: 'iso', auto: 'exhaust', caption: 'A three-pair stem: designable.', lean: { kind: 'design', theorem: 'pump', text: 'positive side of the boundary' } }) },
      { label: 'Pump boundary · one pair fewer', load: () => ({ db: '(..)((.))(..)(.)', model: 'iso', auto: 'exhaust', caption: 'Delete one pair from that stem: nothing designs it any more.', lean: { kind: 'obstruction', theorem: 'pump', text: 'negative side of the boundary' } }) },
      { label: 'The 26-site triple witness', load: () => ({ db: '(.)(((.)(.((.)(.)))).)(..)', model: 'iso', auto: 'exhaust', caption: 'Undesignable, though every proper cyclic gap restriction is designable.', lean: { kind: 'obstruction', theorem: 'triple', text: '' } }) },
    ],
    theorems: ['repeatWindows', 'noBounded', 'noFinite', 'antichain', 'exchange', 'pump'],
  },
  {
    id: 'no-finite-motifs',
    numeral: 'V',
    queue: 'Section 4 · Minimum hairpin θ ≥ 2',
    title: 'No Finite Forbidden Motifs (θ ≥ 2)',
    lead: 'Demand that every pair spans more than θ sites. For θ ≥ 2 the native host chain grows one window per step. Every host with at least two middle layers is bad, yet each shallow piece of it is fine. A finite motif list can never see the obstruction.',
    sliders: [{ key: 'k', label: 'middle layers k', min: 0, max: 9, value: 2 }],
    build: ({ k }) => ({
      db: nativeHost(k), model: 'wc2', auto: null,
      caption: k >= 2
        ? `Native host with ${k} middle layers (${nativeHost(k).length} sites, θ = 2). × marks a blocked site; scoring it as an ordinary dot only adds rivals, so the plain target is bad too.`
        : `k = ${k}: below the chain's reach. bad_host needs at least two middle layers.`,
      lean: k >= 2 ? { kind: 'obstruction', theorem: 'badHost', text: `k = ${k} = ${k - 2} + 2.` } : null,
    }),
    allK: {
      title: 'Proved for ALL k and every θ ≥ 2 in Lean 4',
      statement: '∀ k, Bad 2 (host (k+2))  ·  ∀ q ≥ 2, ∀ finite F of bad motifs, ∃ plain bad f reaching none of F',
      gloss: 'Strict Watson–Crick pairs, noncrossing, span j − i > θ, score = number of arcs. Minimal bad cores reach unbounded nesting depth, so no finite basis exists. A separate proof covers θ = 1 as well.',
      theorem: 'noPlainCover',
    },
    stats: [
      ['window crops (q = 2)', 'top 31 · middle 29 · bottom 33 sites'],
      ['fixed-word controls', 'lengths 44 and 66: score 9 with 8 optima'],
      ['axiom check', '3,345 constants, axioms propext · Classical.choice · Quot.sound'],
    ],
    theorems: ['badHost', 'noPlainCover', 'unboundedCores', 'plainAll'],
  },
  {
    id: 'balanced',
    numeral: 'VI',
    queue: 'Section 6 · Balanced GC, run ≤ 3',
    title: 'Balanced Hairpins, Two Siblings & gap49',
    lead: 'Ask for more than uniqueness: 40–60% GC and no run longer than three. Explicit Lean words do it for stems, hairpins and two sibling hairpins. Local reasoning, however, can be fooled: on the 49-site target, two GC counts pass every face test, yet no unique design has either.',
    modes: [{ key: 'hairpin', label: 'hairpin' }, { key: 'sibling', label: 'two siblings' }, { key: 'gap49', label: 'gap49' }],
    sliders: [
      { key: 'p', label: 'stem p', min: 2, max: 14, value: 6, modes: ['hairpin', 'sibling'] },
      { key: 'm', label: 'loop m', min: 0, max: 3, value: 3, modes: ['hairpin'] },
      { key: 'q', label: 'second stem q', min: 2, max: 14, value: 4, modes: ['sibling'] },
      { key: 'gc', label: 'GC count', min: 22, max: 27, value: 24, modes: ['gap49'] },
    ],
    build: ({ mode, p, m, q, gc }, W) => {
      if (mode === 'gap49') {
        return {
          db: W.gap49.target, word: W.gap49.words[String(gc)], model: 'iso', auto: 'analyze',
          caption: `Witness with GC = ${gc}: verified unique below. The unique-design GC spectrum is exactly {22, …, 27}; the local relaxation also allows 21 and 28.`,
          lean: { kind: 'obstruction', theorem: 'gap49', text: 'GC 21 and GC 28: locally allowed, globally impossible.' },
        };
      }
      if (mode === 'sibling') {
        const mm = Math.min(3, Math.max(1, Math.floor(p / 2))), kk = Math.min(3, Math.max(1, Math.floor(q / 2)));
        const db = stem(p, mm) + stem(q, kk);
        return {
          db, model: 'bal', auto: 'design',
          caption: `Two sibling hairpins: stems ${p} and ${q}, loops ${mm} and ${kk}. sibWord ${p} ${mm} ${q} ${kk} = ${sibWord(p, mm, q, kk)}`,
        };
      }
      const db = stem(p, m);
      const word = m === 0 ? stackWord(p) : hairpinWord(p, m);
      return {
        db, model: 'bal', auto: 'design',
        caption: m === 0 ? `A bare stack of ${p} pairs. stackWord ${p} = ${word}` : `Hairpin: stem ${p}, loop ${m}. hairpinWord ${p} ${m} = ${word}`,
      };
    },
    allK: {
      title: 'Proved for every stem and loop size in Lean 4',
      statement: '1 ≤ m ≤ 3 ∧ 2m ≤ p ⇒ UniqueDesigns (hairpinWord p m) ∧ balanced ∧ run ≤ 3  (likewise sibWord)',
      gloss: 'opening(i) = A for even i, C for odd i; the closing side carries complements. The two-sibling theorem holds for all p, q ≥ 1; balance needs loops ≥ 1 and 2·loop ≤ stem.',
      theorem: 'hairpin',
    },
    stats: [
      ['gap49 target', '49 sites · 14 pairs · seven 3-dot faces'],
      ['finite replay', '2 × 122,880 words, 245,760 rivals checked'],
      ['optimizer', 'compressed FPT-in-p optimizer refined to the reference optimum'],
    ],
    theorems: ['stack', 'hairpin', 'sibling', 'gap49', 'optimizer'],
  },
];
