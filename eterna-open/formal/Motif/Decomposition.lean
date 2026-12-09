/-
Motifs of a target in the Full Turner 2004 model (-d2), and the decomposition of the energy at their boundary.

A motif is a connected set of loops.  It is written as a structure `M` in which every inner boundary pair is closed, i.e. its
two sites are neighbours (`arc nil _`, a *leaf pair*; real pairs enclose at least three sites, so there is no confusion).
`plug fl 0 M` puts the structures `fl i` back into the leaf pairs (`i` = left site of the leaf pair in `M`).  If the motif does not
contain the exterior loop, its outermost pair stands somewhere in a larger structure, the context `C`.

* `phi` translates sites of the motif into sites of the full word.
* `energy_plug_root`, `energy_plug_inner`: if two motifs share their boundary, the energy difference of the two full structures is the
  difference of the local terms of the motifs; dangling ends at the boundary belong to loops of the motif and are part of these terms.
* `evalF_map`: a local term only reads letters of the motif.
* `cap`: the limit of RNAfold, at most 30 unpaired sites in a bulge or internal loop.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Refute
namespace Motif
open Turner (Base SS site legalGU Item)
open FullTurner

/-! ## The limit of 30 unpaired sites -/

/-- Number of unpaired sites outside all pairs. -/
def unp : SS → Nat
  | .nil => 0
  | .dot r => unp r + 1
  | .arc _ r => unp r

/-- Number of outermost pairs. -/
def deg : SS → Nat
  | .nil => 0
  | .dot r => deg r
  | .arc _ r => deg r + 1

/-- The loop with content `x` is not a bulge or internal loop, or it has at most 30 unpaired sites. -/
def capLoop (x : SS) : Bool := Nat.ble (unp x) 30 || !Nat.beq (deg x) 1

/-- All bulges and internal loops have at most 30 unpaired sites. -/
def cap : SS → Bool
  | .nil => true
  | .dot r => cap r
  | .arc x r => capLoop x && cap x && cap r

/-! ## Contexts -/

/-- A structure with one marked pair; the content of the marked pair is open. -/
inductive Ctx where
  /-- the marked pair, followed by `r` -/
  | hole (r : SS)
  | dot (c : Ctx)
  | inL (c : Ctx) (r : SS)
  | inR (x : SS) (c : Ctx)

namespace Ctx
def fill : Ctx → SS → SS
  | hole r, x => .arc x r
  | dot c, x => .dot (c.fill x)
  | inL c r, x => .arc (c.fill x) r
  | inR y c, x => .arc y (c.fill x)

/-- Site of the marked pair (left end). -/
def pos : Ctx → Nat
  | hole _ => 0
  | dot c => c.pos + 1
  | inL c _ => c.pos + 1
  | inR y c => y.size + 2 + c.pos
end Ctx

/-- Same outermost pairs and unpaired sites; the contents of the pairs may differ. -/
def Sim : SS → SS → Prop
  | .nil, .nil => True
  | .dot r, .dot r' => Sim r r'
  | .arc x r, .arc x' r' => x.size = x'.size ∧ Sim r r'
  | _, _ => False

theorem Sim.refl : ∀ S : SS, Sim S S
  | .nil => trivial
  | .dot r => Sim.refl r
  | .arc _ r => ⟨rfl, Sim.refl r⟩

theorem Sim.size : ∀ {S S' : SS}, Sim S S' → S.size = S'.size
  | .nil, .nil, _ => rfl
  | .dot r, .dot r', h => by simp only [SS.size, Sim.size (S := r) (S' := r') h]
  | .arc _ _, .arc _ _, h => by simp only [SS.size, h.1, Sim.size h.2]
  | .nil, .dot _, h | .nil, .arc _ _, h | .dot _, .nil, h | .dot _, .arc _ _, h | .arc _ _, .nil, h | .arc _ _, .dot _, h => h.elim

theorem Sim.unp : ∀ {S S' : SS}, Sim S S' → unp S = unp S'
  | .nil, .nil, _ => rfl
  | .dot r, .dot r', h => by simp only [Motif.unp, Sim.unp (S := r) (S' := r') h]
  | .arc _ _, .arc _ _, h => by simp only [Motif.unp, Sim.unp h.2]
  | .nil, .dot _, h | .nil, .arc _ _, h | .dot _, .nil, h | .dot _, .arc _ _, h | .arc _ _, .nil, h | .arc _ _, .dot _, h => h.elim

theorem Sim.deg : ∀ {S S' : SS}, Sim S S' → deg S = deg S'
  | .nil, .nil, _ => rfl
  | .dot r, .dot r', h => by simp only [Motif.deg, Sim.deg (S := r) (S' := r') h]
  | .arc _ _, .arc _ _, h => by simp only [Motif.deg, Sim.deg h.2]
  | .nil, .dot _, h | .nil, .arc _ _, h | .dot _, .nil, h | .dot _, .arc _ _, h | .arc _ _, .nil, h | .arc _ _, .dot _, h => h.elim

section
variable (L : Loops)

theorem Sim.ext : ∀ {S S' : SS}, Sim S S' → ∀ i, L.extLoop i S = L.extLoop i S'
  | .nil, .nil, _, _ => rfl
  | .dot r, .dot r', h, i => Sim.ext (S := r) (S' := r') h (i + 1)
  | .arc _ _, .arc _ _, h, i => by simp only [Loops.extLoop, h.1, Sim.ext h.2]
  | .nil, .dot _, h, _ | .nil, .arc _ _, h, _ | .dot _, .nil, h, _ | .dot _, .arc _ _, h, _ | .arc _ _, .nil, h, _ | .arc _ _, .dot _, h, _ => h.elim

theorem Sim.ml : ∀ {S S' : SS}, Sim S S' → ∀ i, L.mlLoop i S = L.mlLoop i S'
  | .nil, .nil, _, _ => rfl
  | .dot r, .dot r', h, i => by simp only [Loops.mlLoop, Sim.ml (S := r) (S' := r') h (i + 1)]
  | .arc _ _, .arc _ _, h, i => by simp only [Loops.mlLoop, h.1, Sim.ml h.2]
  | .nil, .dot _, h, _ | .nil, .arc _ _, h, _ | .dot _, .nil, h, _ | .dot _, .arc _ _, h, _ | .arc _ _, .nil, h, _ | .arc _ _, .dot _, h, _ => h.elim

theorem Sim.tops : ∀ {S S' : SS}, Sim S S' → ∀ i,
    (S.tops i).map (fun p => (p.1, p.2.size)) = (S'.tops i).map (fun p => (p.1, p.2.size))
  | .nil, .nil, _, _ => rfl
  | .dot r, .dot r', h, i => Sim.tops (S := r) (S' := r') h (i + 1)
  | .arc _ _, .arc _ _, h, i => by simp only [SS.tops, List.map_cons, h.1, Sim.tops h.2]
  | .nil, .dot _, h, _ | .nil, .arc _ _, h, _ | .dot _, .nil, h, _ | .dot _, .arc _ _, h, _ | .arc _ _, .nil, h, _ | .arc _ _, .dot _, h, _ => h.elim

theorem Sim.loop {S S' : SS} (h : Sim S S') (i : Nat) : L.loop i S = L.loop i S' := by
  have ht := h.tops (i + 1)
  have hs := h.size
  have hm := h.ml L (i + 1)
  unfold Loops.loop
  match h1 : S.tops (i + 1), h2 : S'.tops (i + 1) with
  | [], [] => simp only [hs]
  | [(k, y)], [(k', y')] =>
    rw [h1, h2] at ht
    simp only [List.map_cons, List.map_nil, List.cons.injEq, Prod.mk.injEq, and_true] at ht
    simp only [ht.1, ht.2, hs]
  | _ :: _ :: _, _ :: _ :: _ => simp only [hs, hm]
  | [], _ :: _ => rw [h1, h2] at ht; simp at ht
  | _ :: _, [] => rw [h1, h2] at ht; simp at ht
  | [_], _ :: _ :: _ => rw [h1, h2] at ht; simp at ht
  | _ :: _ :: _, [_] => rw [h1, h2] at ht; simp at ht

end

namespace Ctx

theorem sim : ∀ (c : Ctx) {x x' : SS}, x.size = x'.size → Sim (c.fill x) (c.fill x')
  | hole r, _, _, h => ⟨h, Sim.refl r⟩
  | dot c, _, _, h => sim c h
  | inL c r, _, _, h => ⟨(sim c h).size, Sim.refl r⟩
  | inR _ c, _, _, h => ⟨rfl, sim c h⟩

theorem inj : ∀ (c : Ctx) {x x' : SS}, c.fill x = c.fill x' → x = x'
  | hole _, _, _, h => (SS.arc.inj h).1
  | dot c, _, _, h => inj c (SS.dot.inj h)
  | inL c _, _, _, h => inj c (SS.arc.inj h).1
  | inR _ c, _, _, h => inj c (SS.arc.inj h).2

/-- Replacing the content of the marked pair changes the energy only in the loops from this pair on inwards. -/
theorem loops_fill (L : Loops) : ∀ (c : Ctx) {x x' : SS}, x.size = x'.size → ∀ i,
    L.loops i (c.fill x') + (L.loop (i + c.pos) x + L.loops (i + c.pos + 1) x) =
      L.loops i (c.fill x) + (L.loop (i + c.pos) x' + L.loops (i + c.pos + 1) x')
  | hole r, x, x', h, i => by simp only [fill, pos, Loops.loops, Nat.add_zero, h]; omega
  | dot c, x, x', h, i => by
    have := loops_fill L c h (i + 1)
    simp only [fill, pos, Loops.loops]
    rw [show i + (c.pos + 1) = i + 1 + c.pos by omega]; exact this
  | inL c r, x, x', h, i => by
    have := loops_fill L c h (i + 1)
    have hs := (sim c h).size
    have hl := (sim c h).loop L i
    simp only [fill, pos, Loops.loops]
    rw [show i + (c.pos + 1) = i + 1 + c.pos by omega, hl, hs]; omega
  | inR y c, x, x', h, i => by
    have := loops_fill L c h (i + y.size + 2)
    simp only [fill, pos, Loops.loops]
    rw [show i + (y.size + 2 + c.pos) = i + y.size + 2 + c.pos by omega]; omega

theorem ok_fill (L : Loops) : ∀ (c : Ctx) {x : SS}, ∀ i, L.ok i (c.fill x) = true →
    (L.pair (i + c.pos) (i + c.pos + x.size + 1) = true ∧ L.ok (i + c.pos + 1) x = true) ∧
    ∀ x' : SS, x.size = x'.size → L.ok (i + c.pos + 1) x' = true → L.ok i (c.fill x') = true
  | hole r, x, i, h => by
    simp only [fill, pos, Loops.ok, Bool.and_eq_true, Nat.add_zero] at h ⊢
    exact ⟨h.1, fun x' hs h' => ⟨⟨by rw [← hs]; exact h.1.1, h'⟩, by rw [← hs]; exact h.2⟩⟩
  | dot c, x, i, h => by
    have := ok_fill L c (i + 1) h
    simp only [fill, pos, Loops.ok] at h ⊢
    rw [show i + (c.pos + 1) = i + 1 + c.pos by omega]; exact this
  | inL c r, x, i, h => by
    simp only [fill, pos, Loops.ok, Bool.and_eq_true] at h ⊢
    have := ok_fill L c (i + 1) h.1.2
    rw [show i + (c.pos + 1) = i + 1 + c.pos by omega]
    refine ⟨this.1, fun x' hs h' => ?_⟩
    have e := (sim c hs).size
    exact ⟨⟨by rw [← e]; exact h.1.1, this.2 x' hs h'⟩, by rw [← e]; exact h.2⟩
  | inR y c, x, i, h => by
    simp only [fill, pos, Loops.ok, Bool.and_eq_true] at h ⊢
    have := ok_fill L c (i + y.size + 2) h.2
    rw [show i + (y.size + 2 + c.pos) = i + y.size + 2 + c.pos by omega]
    exact ⟨this.1, fun x' hs h' => ⟨h.1, this.2 x' hs h'⟩⟩

theorem cap_fill : ∀ (c : Ctx) {x : SS}, cap (c.fill x) = true → (capLoop x = true ∧ cap x = true) ∧
    ∀ x' : SS, x.size = x'.size → capLoop x' = true → cap x' = true → cap (c.fill x') = true
  | hole r, x, h => by
    simp only [fill, cap, Bool.and_eq_true] at h ⊢
    exact ⟨h.1, fun _ _ h1 h2 => ⟨⟨h1, h2⟩, h.2⟩⟩
  | dot c, x, h => cap_fill c h
  | inL c r, x, h => by
    simp only [fill, cap, Bool.and_eq_true] at h ⊢
    have := cap_fill c h.1.2
    refine ⟨this.1, fun x' hs h1 h2 => ⟨⟨?_, this.2 x' hs h1 h2⟩, h.2⟩⟩
    have e := sim c hs
    unfold capLoop at h ⊢
    rw [← e.unp, ← e.deg]; exact h.1.1
  | inR y c, x, h => by
    simp only [fill, cap, Bool.and_eq_true] at h ⊢
    have := cap_fill c h.2
    exact ⟨this.1, fun x' hs h1 h2 => ⟨h.1, this.2 x' hs h1 h2⟩⟩

end Ctx

/-! ## Leaf pairs and their contents -/

def isNil : SS → Bool
  | .nil => true
  | _ => false

theorem eq_nil : ∀ {x : SS}, isNil x = true → x = .nil
  | .nil, _ => rfl

/-- Put `fl i` into the leaf pair at site `i`. -/
def plug (fl : Nat → SS) : Nat → SS → SS
  | _, .nil => .nil
  | i, .dot r => .dot (plug fl (i + 1) r)
  | i, .arc x r => .arc (bif isNil x then fl i else plug fl (i + 1) x) (plug fl (i + x.size + 2) r)

/-- Content of the pair at site `i` after plugging. -/
def inner (fl : Nat → SS) (i : Nat) (x : SS) : SS := bif isNil x then fl i else plug fl (i + 1) x

/-- Left sites of the leaf pairs. -/
def leaves : Nat → SS → List Nat
  | _, .nil => []
  | i, .dot r => leaves (i + 1) r
  | i, .arc x r => (bif isNil x then [i] else leaves (i + 1) x) ++ leaves (i + x.size + 2) r

/-- The list `ls` contains exactly the left sites of the leaf pairs among the sites of the structure. -/
def wf (ls : List Nat) : Nat → SS → Bool
  | _, .nil => true
  | i, .dot r => !ls.contains i && wf ls (i + 1) r
  | i, .arc x r =>
    (bif isNil x then ls.contains i && !ls.contains (i + 1)
      else !ls.contains i && (wf ls (i + 1) x && !ls.contains (i + x.size + 1))) && wf ls (i + x.size + 2) r

/-- The site of the full word that belongs to a site of the motif; the motif starts at site `b`. -/
def phi (ls : List Nat) (fl : Nat → SS) (b : Nat) : Nat → Nat
  | 0 => b
  | i + 1 => phi ls fl b i + 1 + bif ls.contains i then (fl i).size else 0

section
variable {ls : List Nat} {fl : Nat → SS} {b : Nat}

theorem phi_leaf {i : Nat} (h : ls.contains i = true) : phi ls fl b (i + 1) = phi ls fl b i + (fl i).size + 1 := by
  simp only [phi, h, Bool.cond_true]; omega

theorem phi_succ {i : Nat} (h : ls.contains i = false) : phi ls fl b (i + 1) = phi ls fl b i + 1 := by
  simp only [phi, h, Bool.cond_false, Nat.add_zero]

theorem phi_add (i : Nat) : ∀ d, phi ls fl b i + d ≤ phi ls fl b (i + d)
  | 0 => by simp
  | d + 1 => by
    have := phi_add i d
    have h : phi ls fl b (i + d) + 1 ≤ phi ls fl b (i + d + 1) := by simp only [phi]; omega
    rw [show i + (d + 1) = i + d + 1 by omega]; omega

theorem phi_mono {i j : Nat} (h : i ≤ j) : phi ls fl b i + (j - i) ≤ phi ls fl b j := by
  have := phi_add (ls := ls) (fl := fl) (b := b) i (j - i)
  rwa [show i + (j - i) = j by omega] at this

/-- Sites and sizes: the end of a structure, and the two ends of a pair. -/
theorem phi_size : ∀ (S : SS) (i : Nat), wf ls i S = true → phi ls fl b (i + S.size) = phi ls fl b i + (plug fl i S).size
  | .nil, i, _ => by simp [SS.size, plug]
  | .dot r, i, h => by
    simp only [wf, Bool.and_eq_true, Bool.not_eq_true'] at h
    have := phi_size r (i + 1) h.2
    simp only [SS.size, plug]
    rw [show i + (r.size + 1) = i + 1 + r.size by omega, this, phi_succ h.1]; omega
  | .arc x r, i, h => by
    simp only [wf, Bool.and_eq_true] at h
    have hr := phi_size r (i + x.size + 2) h.2
    simp only [SS.size, plug]
    rw [show i + (x.size + r.size + 2) = i + x.size + 2 + r.size by omega, hr]
    cases hx : isNil x with
    | true =>
      rw [hx] at h
      simp only [Bool.cond_true, Bool.and_eq_true, Bool.not_eq_true'] at h ⊢
      have e := eq_nil hx
      subst e
      simp only [SS.size, Nat.add_zero]
      rw [show i + 2 = i + 1 + 1 by omega, phi_succ h.1.2, phi_leaf h.1.1]; omega
    | false =>
      rw [hx] at h
      simp only [Bool.cond_false, Bool.and_eq_true, Bool.not_eq_true'] at h ⊢
      have h1 := phi_size x (i + 1) h.1.2.1
      rw [show i + x.size + 2 = i + x.size + 1 + 1 by omega, phi_succ h.1.2.2, show i + x.size + 1 = i + 1 + x.size by omega, h1,
        phi_succ h.1.1]; omega

/-- The right end of a pair, and the site after it. -/
theorem phi_arc {x r : SS} {i : Nat} (h : wf ls i (.arc x r) = true) :
    phi ls fl b (i + x.size + 1) = phi ls fl b i + (inner fl i x).size + 1 ∧
    phi ls fl b (i + x.size + 2) = phi ls fl b i + (inner fl i x).size + 2 := by
  simp only [wf, Bool.and_eq_true] at h
  unfold inner
  cases hx : isNil x with
  | true =>
    rw [hx] at h
    simp only [Bool.cond_true, Bool.and_eq_true, Bool.not_eq_true'] at h ⊢
    have e := eq_nil hx
    subst e
    simp only [SS.size, Nat.add_zero]
    rw [show i + 2 = i + 1 + 1 by omega, phi_succ h.1.2, phi_leaf h.1.1]; omega
  | false =>
    rw [hx] at h
    simp only [Bool.cond_false, Bool.and_eq_true, Bool.not_eq_true'] at h ⊢
    have h1 := phi_size (ls := ls) (fl := fl) (b := b) x (i + 1) h.1.2.1
    rw [show i + x.size + 2 = i + x.size + 1 + 1 by omega, phi_succ h.1.2.2, show i + x.size + 1 = i + 1 + x.size by omega, h1, phi_succ h.1.1]
    omega

theorem plug_arc (x r : SS) (i : Nat) : plug fl i (.arc x r) = .arc (inner fl i x) (plug fl (i + x.size + 2) r) := rfl

theorem tops_plug : ∀ (S : SS) (i : Nat), wf ls i S = true →
    (plug fl i S).tops (phi ls fl b i) = (S.tops i).map fun p => (phi ls fl b p.1, inner fl p.1 p.2)
  | .nil, _, _ => rfl
  | .dot r, i, h => by
    simp only [wf, Bool.and_eq_true, Bool.not_eq_true'] at h
    have := tops_plug r (i + 1) h.2
    rw [phi_succ h.1] at this
    exact this
  | .arc x r, i, h => by
    have ha := (phi_arc (fl := fl) (b := b) h).2
    have := tops_plug r (i + x.size + 2) (by simp only [wf, Bool.and_eq_true] at h; exact h.2)
    rw [ha] at this
    simp only [plug_arc, SS.tops, List.map_cons, this]

theorem unp_plug : ∀ (S : SS) (i : Nat), unp (plug fl i S) = unp S
  | .nil, _ => rfl
  | .dot r, i => by simp only [plug, unp, unp_plug r]
  | .arc x r, i => by simp only [plug, unp, unp_plug r]

theorem deg_plug : ∀ (S : SS) (i : Nat), deg (plug fl i S) = deg S
  | .nil, _ => rfl
  | .dot r, i => by simp only [plug, deg, deg_plug r]
  | .arc x r, i => by simp only [plug, deg, deg_plug r]

theorem capLoop_plug (S : SS) (i : Nat) : capLoop (plug fl i S) = capLoop S := by simp only [capLoop, unp_plug, deg_plug]

/-- The limit of 30 for the plugged structure: for the motif, and for the contents of the leaf pairs. -/
theorem cap_plug : ∀ (S : SS) (i : Nat), cap (plug fl i S) = true ↔
    cap S = true ∧ ∀ l ∈ leaves i S, capLoop (fl l) = true ∧ cap (fl l) = true
  | .nil, _ => by simp [plug, cap, leaves]
  | .dot r, i => by simpa only [plug, cap, leaves] using cap_plug r (i + 1)
  | .arc x r, i => by
    have hr := cap_plug r (i + x.size + 2)
    cases hx : isNil x with
    | true =>
      have e := eq_nil hx
      subst e
      simp only [plug, cap, leaves, hx, Bool.cond_true, Bool.and_eq_true, hr, List.mem_append, List.mem_singleton]
      constructor
      · rintro ⟨⟨h1, h2⟩, h3, h4⟩
        exact ⟨⟨⟨rfl, trivial⟩, h3⟩, fun l hl => by rcases hl with rfl | hl <;> first | exact ⟨h1, h2⟩ | exact h4 l hl⟩
      · rintro ⟨⟨_, h3⟩, h4⟩
        exact ⟨h4 i (Or.inl rfl), h3, fun l hl => h4 l (Or.inr hl)⟩
    | false =>
      have h1 := cap_plug x (i + 1)
      simp only [plug, cap, leaves, hx, Bool.cond_false, Bool.and_eq_true, hr, h1, capLoop_plug, List.mem_append]
      constructor
      · rintro ⟨⟨h1, h2, h3⟩, h4, h5⟩
        exact ⟨⟨⟨h1, h2⟩, h4⟩, fun l hl => by rcases hl with hl | hl <;> first | exact h3 l hl | exact h5 l hl⟩
      · rintro ⟨⟨⟨h1, h2⟩, h4⟩, h5⟩
        exact ⟨⟨h1, h2, fun l hl => h5 l (Or.inl hl)⟩, h4, fun l hl => h5 l (Or.inr hl)⟩

/-- Different motifs with the same leaf pairs give different structures. -/
theorem plug_inj : ∀ (S S' : SS) (i : Nat), wf ls i S = true → wf ls i S' = true → plug fl i S = plug fl i S' → S = S'
  | .nil, .nil, _, _, _, _ => rfl
  | .dot r, .dot r', i, h, h', e => by
    simp only [wf, Bool.and_eq_true] at h h'
    rw [plug_inj r r' (i + 1) h.2 h'.2 (SS.dot.inj e)]
  | .arc x r, .arc x' r', i, h, h', e => by
    have e1 := (SS.arc.inj e).1
    have e2 := (SS.arc.inj e).2
    simp only [wf, Bool.and_eq_true] at h h'
    have hx : x = x' := by
      cases hx : isNil x <;> cases hx' : isNil x' <;> rw [hx] at h e1 <;> rw [hx'] at h' e1 <;>
        simp only [Bool.cond_true, Bool.cond_false, Bool.and_eq_true, Bool.not_eq_true'] at h h' e1
      · exact plug_inj x x' (i + 1) h.1.2.1 h'.1.2.1 e1
      · have a := h.1.1; have c := h'.1.1; rw [a] at c; cases c
      · have a := h.1.1; have c := h'.1.1; rw [c] at a; cases a
      · rw [eq_nil hx, eq_nil hx']
    subst hx
    rw [plug_inj r r' (i + x.size + 2) h.2 h'.2 e2]
  | .nil, .dot _, _, _, _, e | .nil, .arc _ _, _, _, _, e | .dot _, .nil, _, _, _, e | .dot _, .arc _ _, _, _, _, e
  | .arc _ _, .nil, _, _, _, e | .arc _ _, .dot _, _, _, _, e => by simp [plug] at e

/-! ## The energy as a sum of local terms -/

/-- Sum over a list of terms. -/
def sumv (f : Item → Int) : List Item → Int
  | [] => 0
  | t :: ts => f t + sumv f ts

theorem sumv_append (f : Item → Int) (a c : List Item) : sumv f (a ++ c) = sumv f a + sumv f c := by
  induction a with
  | nil => simp [sumv]
  | cons t ts ih => simp only [List.cons_append, sumv, ih]; omega

theorem sumv_perm {f : Item → Int} {a c : List Item} (h : a.Perm c) : sumv f a = sumv f c := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp only [sumv, ih]
  | swap x y l => simp only [sumv]; omega
  | trans _ _ h1 h2 => exact h1.trans h2

/-- Translate the sites of a term. -/
def mapI (f : Nat → Nat) : Item → Item
  | .ext i j => .ext (f i) (f j)
  | .hairpin i j => .hairpin (f i) (f j)
  | .interior i j k l => .interior (f i) (f j) (f k) (f l)
  | .mlClose i j => .mlClose (f i) (f j)
  | .mlBranch i j => .mlBranch (f i) (f j)
  | .mlUnp => .mlUnp

/-- Value of a term of the motif on the full word.  The formal hairpin term of a leaf pair stands for everything inside the pair. -/
def val (w : List Base) (ls : List Nat) (fl : Nat → SS) (b : Nat) (t : Item) : Int :=
  match t with
  | .hairpin i j =>
    bif ls.contains i then (full w).loop (phi ls fl b i) (fl i) + (full w).loops (phi ls fl b i + 1) (fl i)
    else evalF true w.length (site w) (.hairpin (phi ls fl b i) (phi ls fl b j))
  | t => evalF true w.length (site w) (mapI (phi ls fl b) t)

variable (w : List Base)

theorem sumv_ext : ∀ (S : SS) (i : Nat), wf ls i S = true →
    sumv (val w ls fl b) (S.extItems i) = (full w).extLoop (phi ls fl b i) (plug fl i S)
  | .nil, _, _ => rfl
  | .dot r, i, h => by
    simp only [wf, Bool.and_eq_true, Bool.not_eq_true'] at h
    have := sumv_ext r (i + 1) h.2
    rw [phi_succ h.1] at this
    exact this
  | .arc x r, i, h => by
    have ha := phi_arc (fl := fl) (b := b) h
    have := sumv_ext r (i + x.size + 2) (by simp only [wf, Bool.and_eq_true] at h; exact h.2)
    rw [ha.2] at this
    simp only [SS.extItems, sumv, this, plug_arc, Loops.extLoop, val, mapI, ha.1]
    rfl

theorem sumv_ml : ∀ (S : SS) (i : Nat), wf ls i S = true →
    sumv (val w ls fl b) (S.mlItems i) = (full w).mlLoop (phi ls fl b i) (plug fl i S)
  | .nil, _, _ => rfl
  | .dot r, i, h => by
    simp only [wf, Bool.and_eq_true, Bool.not_eq_true'] at h
    have := sumv_ml r (i + 1) h.2
    rw [phi_succ h.1] at this
    simp only [SS.mlItems, sumv, this, plug, Loops.mlLoop, val, mapI]
    rfl
  | .arc x r, i, h => by
    have ha := phi_arc (fl := fl) (b := b) h
    have := sumv_ml r (i + x.size + 2) (by simp only [wf, Bool.and_eq_true] at h; exact h.2)
    rw [ha.2] at this
    simp only [SS.mlItems, sumv, this, plug_arc, Loops.mlLoop, val, mapI, ha.1]
    rfl

/-- The loop closed by a pair that is not a leaf pair. -/
theorem sumv_loop {x r : SS} {i : Nat} (h : wf ls i (.arc x r) = true) (hx : isNil x = false) :
    sumv (val w ls fl b) (SS.loopItems i x) = (full w).loop (phi ls fl b i) (inner fl i x) := by
  have ha := (phi_arc (fl := fl) (b := b) h).1
  simp only [wf, hx, Bool.cond_false, Bool.and_eq_true, Bool.not_eq_true'] at h
  have ht := tops_plug (fl := fl) (b := b) x (i + 1) h.1.2.1
  have hm := sumv_ml (fl := fl) (b := b) w x (i + 1) h.1.2.1
  rw [phi_succ h.1.1] at ht hm
  have hi : inner fl i x = plug fl (i + 1) x := by simp only [inner, hx, Bool.cond_false]
  rw [← hi] at ht hm
  unfold SS.loopItems Loops.loop
  match h1 : x.tops (i + 1) with
  | [] =>
    rw [h1] at ht; rw [ht]
    simp only [List.map_nil, sumv, val, h.1.1, Bool.cond_false, ha, Int.add_zero]; rfl
  | [(k, y)] =>
    rw [h1] at ht; rw [ht]
    have hk := tops_wf (ls := ls) x (i + 1) h.1.2.1 (k, y) (by rw [h1]; exact List.mem_cons_self ..)
    simp only [List.map_cons, List.map_nil, sumv, val, mapI, ha, Int.add_zero, (phi_arc (fl := fl) (b := b) hk).1]; rfl
  | _ :: _ :: _ =>
    rw [h1] at ht; rw [ht]
    simp only [List.map_cons, sumv, hm, val, mapI, ha]; rfl
where
  /-- outermost pairs of a well-formed motif are well-formed -/
  tops_wf {ls : List Nat} : ∀ (S : SS) (i : Nat), wf ls i S = true → ∀ p ∈ S.tops i, wf ls p.1 (.arc p.2 .nil) = true
    | .nil, _, _, _, hp => by simp [SS.tops] at hp
    | .dot r, i, h, p, hp => by
      simp only [wf, Bool.and_eq_true] at h
      exact tops_wf r (i + 1) h.2 p hp
    | .arc x r, i, h, p, hp => by
      simp only [SS.tops, List.mem_cons] at hp
      simp only [wf, Bool.and_eq_true] at h
      rcases hp with rfl | hp
      · simp only [wf, Bool.and_true]; exact h.1
      · exact tops_wf r _ h.2 p hp

theorem sumv_arcs : ∀ (S : SS) (i : Nat), wf ls i S = true →
    sumv (val w ls fl b) (S.arcItems i) = (full w).loops (phi ls fl b i) (plug fl i S)
  | .nil, _, _ => rfl
  | .dot r, i, h => by
    simp only [wf, Bool.and_eq_true, Bool.not_eq_true'] at h
    have := sumv_arcs r (i + 1) h.2
    rw [phi_succ h.1] at this
    exact this
  | .arc x r, i, h => by
    have ha := phi_arc (fl := fl) (b := b) h
    have hr := sumv_arcs r (i + x.size + 2) (by simp only [wf, Bool.and_eq_true] at h; exact h.2)
    rw [ha.2] at hr
    simp only [SS.arcItems, sumv_append, hr, plug_arc, Loops.loops]
    cases hx : isNil x with
    | true =>
      have e := eq_nil hx
      subst e
      simp only [wf, hx, Bool.cond_true, Bool.and_eq_true] at h
      simp only [SS.loopItems, SS.tops, SS.arcItems, sumv, val, h.1.1, Bool.cond_true, inner, hx]; omega
    | false =>
      rw [sumv_loop (fl := fl) (b := b) w h hx]
      simp only [wf, hx, Bool.cond_false, Bool.and_eq_true, Bool.not_eq_true'] at h
      have h1 := sumv_arcs x (i + 1) h.1.2.1
      rw [phi_succ h.1.1] at h1
      rw [h1]
      simp only [inner, hx, Bool.cond_false]; omega

/-- All pairs of the plugged structure: the pairs of the motif, and the contents of the leaf pairs. -/
theorem ok_plug : ∀ (S : SS) (i : Nat), wf ls i S = true → ((full w).ok (phi ls fl b i) (plug fl i S) = true ↔
    (∀ p ∈ S.arcs i, (full w).pair (phi ls fl b p.1) (phi ls fl b p.2) = true) ∧
    ∀ l ∈ leaves i S, (full w).ok (phi ls fl b l + 1) (fl l) = true)
  | .nil, _, _ => by simp [plug, Loops.ok, SS.arcs, leaves]
  | .dot r, i, h => by
    simp only [wf, Bool.and_eq_true, Bool.not_eq_true'] at h
    have := ok_plug r (i + 1) h.2
    rw [phi_succ h.1] at this
    simpa only [plug, Loops.ok, SS.arcs, leaves] using this
  | .arc x r, i, h => by
    have ha := phi_arc (fl := fl) (b := b) h
    have hr := ok_plug r (i + x.size + 2) (by simp only [wf, Bool.and_eq_true] at h; exact h.2)
    rw [ha.2] at hr
    simp only [plug_arc, Loops.ok, SS.arcs, leaves, Bool.and_eq_true, hr, List.mem_cons, List.mem_append, ← ha.1]
    cases hx : isNil x with
    | true =>
      have e := eq_nil hx
      subst e
      simp only [inner, hx, Bool.cond_true, SS.arcs, List.not_mem_nil, false_or, List.mem_singleton]
      constructor
      · rintro ⟨⟨h1, h2⟩, h3, h4⟩
        exact ⟨fun p hp => by rcases hp with rfl | hp <;> first | exact h1 | exact h3 p hp, fun l hl => by rcases hl with rfl | hl <;> first | exact h2 | exact h4 l hl⟩
      · rintro ⟨h1, h2⟩
        exact ⟨⟨h1 _ (Or.inl rfl), h2 i (Or.inl rfl)⟩, fun p hp => h1 p (Or.inr hp), fun l hl => h2 l (Or.inr hl)⟩
    | false =>
      simp only [wf, hx, Bool.cond_false, Bool.and_eq_true, Bool.not_eq_true'] at h
      have h1 := ok_plug x (i + 1) h.1.2.1
      rw [phi_succ h.1.1] at h1
      simp only [inner, hx, Bool.cond_false, h1]
      constructor
      · rintro ⟨⟨h1, h2, h3⟩, h4, h5⟩
        exact ⟨fun p hp => by rcases hp with rfl | hp | hp <;> first | exact h1 | exact h2 p hp | exact h4 p hp, fun l hl => by rcases hl with hl | hl <;> first | exact h3 l hl | exact h5 l hl⟩
      · rintro ⟨h1, h2⟩
        exact ⟨⟨h1 _ (Or.inl rfl), fun p hp => h1 p (Or.inr (Or.inl hp)), fun l hl => h2 l (Or.inl hl)⟩,
          fun p hp => h1 p (Or.inr (Or.inr hp)), fun l hl => h2 l (Or.inr hl)⟩

end

/-! ## Local terms read only letters of the motif -/

/-- The sites of the term that must be neighbours in the full word are not separated by a leaf pair. `root`: the motif contains the
exterior loop.  `n`: number of sites of the motif. -/
def localOK (ls : List Nat) (root : Bool) (n : Nat) : Item → Bool
  | .ext i j => root && (Nat.beq i 0 || !ls.contains (i - 1)) && !ls.contains j && Nat.blt j n
  | .hairpin i j => Nat.blt i j && (run (j - i) i).all fun s => !ls.contains s
  | .interior i j k l => Nat.blt i k && Nat.blt l j && ((run (k - i) i).all fun s => !ls.contains s) && (run (j - l) l).all fun s => !ls.contains s
  | .mlClose i j => Nat.blt 0 j && !ls.contains i && !ls.contains (j - 1)
  | .mlBranch i j => Nat.blt 0 i && !ls.contains (i - 1) && !ls.contains j
  | .mlUnp => true

section
variable {ls : List Nat} {fl : Nat → SS} {b : Nat}

theorem phi_run {i : Nat} : ∀ {d : Nat}, ((run d i).all fun s => !ls.contains s) = true → ∀ s, s ≤ d → phi ls fl b (i + s) = phi ls fl b i + s
  | 0, _, s, hs => by rw [show s = 0 by omega]; rfl
  | d + 1, h, 0, _ => rfl
  | d + 1, h, s + 1, hs => by
    simp only [run, List.all_cons, Bool.and_eq_true, Bool.not_eq_true'] at h
    have := phi_run (i := i + 1) (d := d) h.2 s (by omega)
    rw [show i + (s + 1) = i + 1 + s by omega, this, phi_succ h.1]; omega

theorem letters_phi (f : Nat → Base) : ∀ (c i : Nat), (∀ s, s < c → phi ls fl b (i + s) = phi ls fl b i + s) →
    letters f c (phi ls fl b i) = letters (fun s => f (phi ls fl b s)) c i
  | 0, _, _ => rfl
  | c + 1, i, h => by
    simp only [letters]
    cases c with
    | zero => simp [letters]
    | succ c =>
      have h1 := h 1 (by omega)
      rw [← h1]
      refine congrArg _ (letters_phi f (c + 1) (i + 1) fun s hs => ?_)
      have := h (s + 1) (by omega)
      rw [show i + 1 + s = i + (s + 1) by omega, this, h1]; omega

theorem evalF_map {w : List Base} {root : Bool} {n : Nat} {t : Item} (ht : localOK ls root n t = true)
    (hroot : root = true → b = 0 ∧ phi ls fl b n = w.length) :
    evalF true w.length (site w) (mapI (phi ls fl b) t) = evalF true n (fun s => site w (phi ls fl b s)) t := by
  cases t with
  | mlUnp => rfl
  | mlClose i j =>
    simp only [localOK, Bool.and_eq_true, Nat.blt_eq, Bool.not_eq_true'] at ht
    obtain ⟨⟨hj, h1⟩, h2⟩ := ht
    have e1 := phi_succ (fl := fl) (b := b) h1
    have e2 := phi_succ (fl := fl) (b := b) h2
    rw [show j - 1 + 1 = j by omega] at e2
    simp only [mapI, evalF, e1, show phi ls fl b j - 1 = phi ls fl b (j - 1) by omega]
  | mlBranch i j =>
    simp only [localOK, Bool.and_eq_true, Nat.blt_eq, Bool.not_eq_true'] at ht
    obtain ⟨⟨hi, h1⟩, h2⟩ := ht
    have e1 := phi_succ (fl := fl) (b := b) h1
    have e2 := phi_succ (fl := fl) (b := b) h2
    rw [show i - 1 + 1 = i by omega] at e1
    simp only [mapI, evalF, e2, show phi ls fl b i - 1 = phi ls fl b (i - 1) by omega]
  | ext i j =>
    simp only [localOK, Bool.and_eq_true, Bool.or_eq_true, Nat.blt_eq, Bool.not_eq_true'] at ht
    obtain ⟨⟨⟨hr, h1⟩, h2⟩, hj⟩ := ht
    obtain ⟨hb, hn⟩ := hroot hr
    have e2 := phi_succ (fl := fl) (b := b) h2
    have hj' : phi ls fl b j + 1 < w.length ↔ j + 1 < n := by
      rw [← e2, ← hn]
      constructor
      · intro h; rcases Nat.lt_or_ge (j + 1) n with h' | h'
        · exact h'
        · rw [show n = j + 1 by omega] at h; omega
      · intro h; have := phi_mono (ls := ls) (fl := fl) (b := b) (Nat.le_of_lt h); omega
    have hi' : 0 < phi ls fl b i ↔ 0 < i := by
      constructor
      · intro h; rcases Nat.eq_zero_or_pos i with h0 | h0
        · rw [h0] at h; simp only [phi] at h; omega
        · exact h0
      · intro h; have := phi_mono (ls := ls) (fl := fl) (b := b) (Nat.zero_le i); omega
    have e1 : 0 < i → phi ls fl b i - 1 = phi ls fl b (i - 1) := by
      intro h
      have := phi_succ (fl := fl) (b := b) (h1.resolve_left (by simp; omega))
      rw [show i - 1 + 1 = i by omega] at this; omega
    simp only [mapI, evalF, extE, hj', hi', ite_true, e2]
    by_cases hi : 0 < i
    · simp only [hi, ite_true, e1 hi]
    · simp only [hi, ite_false]
  | hairpin i j =>
    simp only [localOK, Bool.and_eq_true, Nat.blt_eq] at ht
    obtain ⟨hij, hrun⟩ := ht
    have hp := phi_run (fl := fl) (b := b) hrun
    have ej := hp (j - i) (Nat.le_refl _)
    rw [show i + (j - i) = j by omega] at ej
    have e1 := hp 1 (by omega)
    have e2 := hp (j - 1 - i) (by omega)
    rw [show i + (j - 1 - i) = j - 1 by omega] at e2
    have hl := letters_phi (ls := ls) (fl := fl) (b := b) (site w) (j + 1 - i) i (fun s hs => hp s (by omega))
    have hs : special (site w) (phi ls fl b i) (phi ls fl b j) = special (fun s => site w (phi ls fl b s)) i j := by
      unfold special
      rw [show phi ls fl b j + 1 - phi ls fl b i = j + 1 - i by omega, hl]
      by_cases h : j = i + 4 ∨ j = i + 5 ∨ j = i + 7
      · rw [ite_eq_left h, ite_eq_left (by omega)]
      · rw [ite_eq_right h, ite_eq_right (by omega)]
    simp only [mapI, evalF, hairpinE, hs]
    rw [show phi ls fl b j - (phi ls fl b i + 1) = j - (i + 1) by omega, show phi ls fl b j - 1 = phi ls fl b (j - 1) by omega, ← e1]
    by_cases h : j = i + 4
    · rw [ite_eq_left h, ite_eq_left (by omega)]
    · rw [ite_eq_right h, ite_eq_right (by omega)]
  | interior i j k l =>
    simp only [localOK, Bool.and_eq_true, Nat.blt_eq] at ht
    obtain ⟨⟨⟨hik, hlj⟩, r1⟩, r2⟩ := ht
    have p1 := phi_run (fl := fl) (b := b) r1
    have p2 := phi_run (fl := fl) (b := b) r2
    have a1 := p1 (k - i) (Nat.le_refl _)
    have a2 := p1 1 (by omega)
    have a3 := p1 (k - 1 - i) (by omega)
    have b1 := p2 (j - l) (Nat.le_refl _)
    have b2 := p2 1 (by omega)
    have b3 := p2 (j - 1 - l) (by omega)
    rw [show i + (k - i) = k by omega] at a1
    rw [show i + (k - 1 - i) = k - 1 by omega] at a3
    rw [show l + (j - l) = j by omega] at b1
    rw [show l + (j - 1 - l) = j - 1 by omega] at b3
    simp only [mapI, evalF, interiorE]
    rw [show phi ls fl b k - (phi ls fl b i + 1) = k - (i + 1) by omega, show phi ls fl b j - (phi ls fl b l + 1) = j - (l + 1) by omega,
      show phi ls fl b j - 1 = phi ls fl b (j - 1) by omega, show phi ls fl b k - 1 = phi ls fl b (k - 1) by omega, ← a2, ← b2]

/-- Terms that pass `localOK` are no leaf terms, so their value is the local one. -/
theorem val_local {w : List Base} {root : Bool} {n : Nat} {t : Item} (ht : localOK ls root n t = true)
    (hroot : root = true → b = 0 ∧ phi ls fl b n = w.length) :
    val w ls fl b t = evalF true n (fun s => site w (phi ls fl b s)) t := by
  rw [← evalF_map ht hroot]
  cases t with
  | hairpin i j =>
    simp only [localOK, Bool.and_eq_true, Nat.blt_eq] at ht
    have : ls.contains i = false := by
      obtain ⟨d, hd⟩ : ∃ d, j - i = d + 1 := ⟨j - i - 1, by omega⟩
      rw [hd] at ht
      simpa only [run, List.all_cons, Bool.and_eq_true, Bool.not_eq_true'] using (show _ ∧ _ by simpa [run] using ht.2).1
    simp only [val, this, Bool.cond_false, mapI]
  | _ => rfl

end
end Motif
