import HairpinMinimum.BandConclusion
namespace RNA.Hairpin.Locality.Forest.BandControl


/-- Natural indexing makes equality of the observed letters independent of
casts between equal forest lengths. Only indices on the backbone are used. -/
def WindowFull (f : Forest) (w : Nat → Nucleotide) :=
  MarkedUnique 1 f.mask (fun i => w i.val) f.target
private def headF := dot (pair (blocked nil) nil)
private def tailF := dot (pair (blocked nil) (dot (blocked nil)))
private def M : Context := .enclosed nil nil (.siblings headF (.dot nil))
private def O : Context := .enclosed nil nil (.siblings nil tailF)

private def pad (l r : Forest) : Context → Context
  | .siblings a b => .siblings (l.append a) (b.append r)
  | .enclosed a b c => .enclosed (l.append a) (b.append r) c

private theorem assoc (f g h : Forest) : (f.append g).append h = f.append (g.append h) := by
  induction f <;> simp_all [append]
private theorem empty_append (f : Forest) : f.append nil = f := by induction f <;> simp_all [append]
private theorem pad_fill (l r b : Forest) (c : Context) :
    (pad l r c).fill b = l.append ((c.fill b).append r) := by
  cases c <;> simp [pad,Context.fill,assoc,append]

def windowNest : Nat → Context
  | 0 => .siblings nil nil
  | k+1 => .enclosed nil nil (pad headF (.dot nil) (windowNest k))
def windowTopSlot : Context := .enclosed nil nil (pad nil tailF (windowNest 2))

private theorem nested (k d) : (windowNest k).fill (chain d) = chain (d+k) := by
  induction k with
  | zero => simp [windowNest,Context.fill,append,empty_append]
  | succ k ih => simp [windowNest,Context.fill,pad_fill,ih,headF,append,chain,middle]
private theorem top_nested (d) : windowTopSlot.fill (chain d) = family (d+2) := by
  simp [windowTopSlot,Context.fill,pad_fill,nested,tailF,append,family,body]

private theorem crop (c : Context) (b : Forest) (v : valid 1 b) {w} (h : WindowFull (c.fill b) w) :
    WindowFull b (fun j => w (c.before.length+j)) :=
  (c.crop_trace b _ _ (target_geometry _) (target_geometry _)).restrict_unique
    (target_valid v) (target_open _) h

private theorem collapse (c : Context) (b : Forest) (len : 1 ≤ b.symbols.length)
    (v : valid 1 (c.fill (blocks 1))) {w} (h : WindowFull (c.fill b) w) :
    WindowFull (c.fill (blocks 1)) (fun j =>
      w (if j < c.before.length+1 then j else j+(b.symbols.length-1))) :=
  (c.slot_trace b 1 len _ _ (target_geometry _) (target_geometry _)).restrict_unique
    (target_valid v) (target_open _) h

private theorem offset (f : Forest) (p q : Nat) :
    (∀ a ∈ f.endpoints p, a.1+1 < a.2) ↔ (∀ a ∈ f.endpoints q, a.1+1 < a.2) := by
  induction f generalizing p q with
  | nil => simp [endpoints]
  | dot r ih | blocked r ih => exact ih _ _
  | pair i r ii ir =>
    simp only [endpoints,List.forall_mem_append,List.forall_mem_cons]
    rw [ii (p+1) (q+1),ir (p+2+i.symbols.length) (q+2+i.symbols.length)]
    simp [Nat.add_assoc]

private theorem family_valid (k) : valid 1 (family k) := by
  have v := ((two_root_crop k).1).2.1
  have inside := (offset (body k) 0 1).mp v
  have pos : 0 < (body k).symbols.length := by
    have := (two_root_crop k).2
    cases k <;> simp [body,chain,bottom,middle,append,symbols]
  unfold valid
  simp [family,endpoints,pos]
  exact fun a b ha => inside (a,b) ha

private theorem chain_valid (k) : valid 1 (chain k) :=
  valid_crop O (chain k) (family_valid k)

private theorem full_of_design (f : Forest) (h : Designable 1 f) : ∃ w, WindowFull f w := by
  obtain ⟨w,hw⟩ := (design_iff_word _ _).mp h
  refine ⟨fun i => if h : i < f.symbols.length then w ⟨i,h⟩ else .A,?_⟩
  simpa [WindowFull] using hw

/-- Equality of the two loop dots propagates down a three-level window.
At the last two levels the bottom window forbids the same equality. -/
private theorem impossible
    (mid_rule : ∀ {w}, WindowFull ((windowNest 3).fill (blocks 1)) w → w 1 = w 20 → w 6 = w 18)
    (bot_rule : ∀ {w}, WindowFull (chain 2) w → w 1 ≠ w 23) (k : Nat) (w : Nat → Nucleotide) (h : WindowFull (chain (k+2)) w)
    (same : w 1 = w (23+7*k)) : False := by
  induction k generalizing w with
  | zero => exact bot_rule h same
  | succ k ih =>
    have localWord := collapse (windowNest 3) (chain k) (by rw [chain_length]; omega)
      (by unfold valid; decide) ((nested 3 k).symm ▸ h)
    have step := mid_rule localWord
    have prefixSize : (windowNest 3).before.length = 15 := by decide
    simp only [prefixSize,chain_length] at step
    change (w 1 = w (20+(7*k+11-1))) → w 6 = w (18+(7*k+11-1)) at step
    have nxt := step (by convert same using 2; omega)
    have rest := crop M (chain (k+2)) (chain_valid _) h
    apply ih _ rest
    change w 6 = w (5+(23+7*k))
    convert nxt using 2; omega

theorem bad_of_window_constraints
    (base : ∀ {w}, WindowFull (family 1) w → False)
    (top_rule : ∀ {w}, WindowFull (windowTopSlot.fill (blocks 1)) w → w 2 = w 14)
    (mid_rule : ∀ {w}, WindowFull ((windowNest 3).fill (blocks 1)) w → w 1 = w 20 → w 6 = w 18)
    (bot_rule : ∀ {w}, WindowFull (chain 2) w → w 1 ≠ w 23) (k : Nat) (pos : 0 < k) : Bad 1 (family k) := by
  refine ⟨family_valid _,?_,?_⟩
  · simp [family,pairs]
  · intro design
    obtain ⟨w,hw⟩ := full_of_design _ design
    cases k with
    | zero => omega
    | succ k =>
      cases k with
      | zero => exact base hw
      | succ k =>
        have top := collapse windowTopSlot (chain k) (by rw [chain_length]; omega)
          (by unfold valid; decide) ((top_nested k).symm ▸ hw)
        have eq := top_rule top
        have prefixSize : windowTopSlot.before.length = 11 := by decide
        simp only [prefixSize,chain_length] at eq
        change w 2 = w (14+(7*k+11-1)) at eq
        have inner := crop O (chain (k+2)) (chain_valid _) hw
        apply impossible mid_rule bot_rule k _ inner
        change w 2 = w (1+(23+7*k))
        convert eq using 2; omega


#print axioms bad_of_window_constraints
end RNA.Hairpin.Locality.Forest.BandControl
