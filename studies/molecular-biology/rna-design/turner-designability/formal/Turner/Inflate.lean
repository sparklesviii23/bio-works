/-
Inserting unpaired sites.

`insDots r q S` inserts `r` unpaired sites before site `q`.
* `avoid_inflate`: in a model whose loop energies do not decrease when a loop side with at least `r`
  unpaired sites grows, a lower bound for all structures different from the target passes from the
  word `u Aʳ v` to `u Aᵐ v` for all `m ≥ r`, provided `u` and `v` contain no `U`.
* `counting_deflate`: in base-pair counting, designability passes from a target with more unpaired
  sites to the target with fewer.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.InfiniteFamily
namespace Turner

/-! ## Concatenation -/

namespace SS

@[simp] theorem size_append (S T : SS) : (S.append T).size = S.size + T.size := by
  induction S with
  | nil => simp [append, size]
  | dot r ih => simp only [append, size, ih]; omega
  | arc x r _ ihr => simp only [append, size, ihr]; omega

theorem append_assoc (S T R : SS) : (S.append T).append R = S.append (T.append R) := by
  induction S with
  | nil => rfl
  | dot r ih => simp [append, ih]
  | arc x r _ ihr => simp [append, ihr]

theorem append_inj (S : SS) {T T' : SS} (h : S.append T = S.append T') : T = T' := by
  induction S with
  | nil => exact h
  | dot r ih => simp only [append, dot.injEq] at h; exact ih h
  | arc x r _ ihr => simp only [append, arc.injEq, true_and] at h; exact ihr h

theorem append_inj_right (T : SS) : ∀ {S S' : SS}, S.size = S'.size → S.append T = S'.append T → S = S' := by
  intro S
  induction S with
  | nil => intro S' h _; cases S' <;> simp [size] at h ⊢
  | dot r ih =>
    intro S' h e
    cases S' with
    | nil => simp [size] at h
    | dot r' => simp only [append, dot.injEq] at e; rw [ih (by simpa [size] using h) e]
    | arc => simp [append] at e
  | arc x r _ ihr =>
    intro S' h e
    cases S' with
    | nil => simp [size] at h
    | dot r' => simp [append] at e
    | arc x' r' =>
      simp only [append, arc.injEq] at e
      obtain ⟨rfl, e⟩ := e
      rw [ihr (by simp only [size] at h; omega) e]

end SS

theorem dots_append (a b : Nat) : (dots a).append (dots b) = dots (a + b) := by
  induction a with
  | zero => simp [dots, SS.append]
  | succ a ih => rw [show a + 1 + b = (a + b) + 1 by omega]; simp [dots, SS.append, ih]

theorem tops_append (S T : SS) : ∀ i, (S.append T).tops i = S.tops i ++ T.tops (i + S.size) := by
  induction S with
  | nil => intro i; simp [SS.append, SS.tops, SS.size]
  | dot r ih =>
    intro i
    simp only [SS.append, SS.tops, SS.size, ih]
    rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ihr =>
    intro i
    simp only [SS.append, SS.tops, SS.size, ihr, List.cons_append]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]

section Energy
variable (M : Model)

theorem forestE_append (f : Nat → Base) (c : Model.Ctx) (S T : SS) : ∀ i,
    M.forestE f c i (S.append T) = M.forestE f c i S + M.forestE f c (i + S.size) T := by
  induction S with
  | nil => intro i; simp [SS.append, Model.forestE, SS.size]
  | dot r ih =>
    intro i
    simp only [SS.append, Model.forestE, SS.size, ih]
    rw [show i + 1 + r.size = i + (r.size + 1) by omega]; omega
  | arc x r _ ihr =>
    intro i
    simp only [SS.append, Model.forestE, SS.size, ihr]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]; omega

theorem ok_append (f : Nat → Base) (S T : SS) : ∀ i,
    M.ok f i (S.append T) = (M.ok f i S && M.ok f (i + S.size) T) := by
  induction S with
  | nil => intro i; simp [SS.append, Model.ok, SS.size]
  | dot r ih =>
    intro i
    simp only [SS.append, Model.ok, SS.size, ih]
    rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ihr =>
    intro i
    simp only [SS.append, Model.ok, SS.size, ihr, Bool.and_assoc]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]

theorem forestE_dots (f : Nat → Base) (c : Model.Ctx) (n : Nat) : ∀ i, M.forestE f c i (dots n) = n * c.u := by
  induction n with
  | zero => intro i; simp [dots, Model.forestE]
  | succ n ih => intro i; simp only [dots, Model.forestE, ih]; rw [Int.natCast_add, Int.add_mul]; omega

theorem ok_dots (f : Nat → Base) (n : Nat) : ∀ i, M.ok f i (dots n) = true := by
  induction n with
  | zero => intro i; rfl
  | succ n ih => intro i; exact ih (i + 1)

/-! ## Translation -/

theorem tops_shift (S : SS) (d : Nat) : ∀ i, S.tops (i + d) = (S.tops i).map fun p => (p.1 + d, p.2) := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [SS.tops]; rw [show i + d + 1 = i + 1 + d by omega]; exact ih _
  | arc x r _ ihr =>
    intro i
    simp only [SS.tops, List.map_cons]
    rw [show i + d + x.size + 2 = i + x.size + 2 + d by omega, ihr]

variable {f f' : Nat → Base} {d : Nat}

theorem mlLoop_shift (S : SS) : ∀ i, (∀ j, i ≤ j → j < i + S.size → f' (j + d) = f j) →
    M.mlLoop f' (i + d) S = M.mlLoop f i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.mlLoop]
    rw [show i + d + 1 = i + 1 + d by omega, ih (i + 1) fun j a b => h j (by omega) (by omega)]
  | arc x r _ ihr =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.mlLoop]
    rw [show i + d + x.size + 2 = i + x.size + 2 + d by omega, show i + d + x.size + 1 = i + x.size + 1 + d by omega,
      ihr _ fun j a b => h j (by omega) (by omega), h i (by omega) (by omega), h (i + x.size + 1) (by omega) (by omega)]

theorem loop_shift (x : SS) (i : Nat) (h : ∀ j, i ≤ j → j < i + x.size + 2 → f' (j + d) = f j) :
    M.loop f' (i + d) x = M.loop f i x := by
  have ht : x.tops (i + d + 1) = (x.tops (i + 1)).map fun p => (p.1 + d, p.2) := by
    rw [show i + d + 1 = i + 1 + d by omega]; exact tops_shift x d _
  have h1 := h i (by omega) (by omega)
  have h2 := h (i + x.size + 1) (by omega) (by omega)
  have e2 : i + d + x.size + 1 = i + x.size + 1 + d := by omega
  unfold Model.loop
  simp only [ht, e2, h1, h2]
  match hc : x.tops (i + 1) with
  | [] => rfl
  | [(k, y)] =>
    have hr := x.tops_range (i + 1) k y (by rw [hc]; exact List.mem_cons_self ..)
    have h3 := h k (by omega) (by omega)
    have h4 := h (k + y.size + 1) (by omega) (by omega)
    simp only [List.map_cons, List.map_nil, h3]
    rw [show k + d + y.size + 1 = k + y.size + 1 + d by omega, h4,
      show k + d - (i + d + 1) = k - (i + 1) by omega,
      show i + x.size + 1 + d - (k + d + y.size + 2) = i + x.size + 1 - (k + y.size + 2) by omega]
  | a :: b :: t =>
    simp only [List.map_cons]
    rw [show i + d + 1 = i + 1 + d by omega, mlLoop_shift M x (i + 1) fun j a b => h j (by omega) (by omega)]

theorem loops_shift (S : SS) : ∀ i, (∀ j, i ≤ j → j < i + S.size → f' (j + d) = f j) →
    M.loops f' (i + d) S = M.loops f i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.loops]
    rw [show i + d + 1 = i + 1 + d by omega]
    exact ih (i + 1) fun j a b => h j (by omega) (by omega)
  | arc x r ihx ihr =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.loops]
    rw [loop_shift M x i fun j a b => h j a (by omega), show i + d + 1 = i + 1 + d by omega,
      ihx (i + 1) fun j a b => h j (by omega) (by omega), show i + d + x.size + 2 = i + x.size + 2 + d by omega,
      ihr _ fun j a b => h j (by omega) (by omega)]

theorem arcE_shift (x : SS) (i : Nat) (h : ∀ j, i ≤ j → j < i + x.size + 2 → f' (j + d) = f j) :
    M.arcE f' (i + d) x = M.arcE f i x := by
  unfold Model.arcE
  rw [loop_shift M x i h, show i + d + 1 = i + 1 + d by omega,
    loops_shift M x (i + 1) fun j a b => h j (by omega) (by omega)]

theorem forestE_shift (c : Model.Ctx) (S : SS) : ∀ i, (∀ j, i ≤ j → j < i + S.size → f' (j + d) = f j) →
    M.forestE f' c (i + d) S = M.forestE f c i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.forestE]
    rw [show i + d + 1 = i + 1 + d by omega, ih (i + 1) fun j a b => h j (by omega) (by omega)]
  | arc x r _ ihr =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.forestE]
    rw [arcE_shift M x i fun j a b => h j a (by omega), show i + d + x.size + 2 = i + x.size + 2 + d by omega,
      show i + d + x.size + 1 = i + x.size + 1 + d by omega, ihr _ fun j a b => h j (by omega) (by omega),
      h i (by omega) (by omega), h (i + x.size + 1) (by omega) (by omega)]

theorem ok_shift (S : SS) : ∀ i, (∀ j, i ≤ j → j < i + S.size → f' (j + d) = f j) →
    M.ok f' (i + d) S = M.ok f i S := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.ok]
    rw [show i + d + 1 = i + 1 + d by omega, ih (i + 1) fun j a b => h j (by omega) (by omega)]
  | arc x r ihx ihr =>
    intro i h
    simp only [SS.size] at h
    simp only [Model.ok]
    rw [show i + d + 1 = i + 1 + d by omega, show i + d + x.size + 2 = i + x.size + 2 + d by omega,
      show i + d + x.size + 1 = i + x.size + 1 + d by omega, ihx (i + 1) fun j a b => h j (by omega) (by omega),
      ihr _ fun j a b => h j (by omega) (by omega), h i (by omega) (by omega), h (i + x.size + 1) (by omega) (by omega)]

end Energy

/-! ## Concatenation of words -/

theorem site_append_left {u v : List Base} {i : Nat} (h : i < u.length) : site (u ++ v) i = site u i := by
  unfold site; rw [List.getD_eq_getElem?_getD, List.getElem?_append_left h, ← List.getD_eq_getElem?_getD]

theorem site_append_right (u v : List Base) (i : Nat) : site (u ++ v) (i + u.length) = site v i := by
  unfold site
  rw [List.getD_eq_getElem?_getD, List.getElem?_append_right (by omega), Nat.add_sub_cancel,
    ← List.getD_eq_getElem?_getD]

theorem energy_forest (M : Model) (w : List Base) (S : SS) :
    M.energy w S = M.forestE (site w) M.extCtx 0 S := M.ext_split (site w) S 0

/-- Energies add over the exterior loop. -/
theorem energy_append (M : Model) {u v : List Base} {S T : SS} (h : S.size = u.length) :
    M.energy (u ++ v) (S.append T) = M.energy u S + M.energy v T := by
  simp only [energy_forest, forestE_append]
  have h1 := forestE_shift M (f := site u) (f' := site (u ++ v)) (d := 0) M.extCtx S 0
    fun j _ hj => site_append_left (by omega)
  have h2 := forestE_shift M (f := site v) (f' := site (u ++ v)) (d := u.length) M.extCtx T 0
    fun j _ _ => site_append_right u v j
  simp only [Nat.add_zero] at h1
  rw [h1, h, h2]

theorem compat_append (M : Model) {u v : List Base} {S T : SS} (h : S.size = u.length) :
    M.Compat (u ++ v) (S.append T) ↔ M.Compat u S ∧ M.Compat v T := by
  unfold Model.Compat
  have h1 := ok_shift M (f := site u) (f' := site (u ++ v)) (d := 0) S 0 fun j _ hj => site_append_left (by omega)
  have h2 := ok_shift M (f := site v) (f' := site (u ++ v)) (d := u.length) T 0 fun j _ _ => site_append_right u v j
  simp only [Nat.add_zero] at h1
  rw [ok_append, h1, h, h2, SS.size_append, List.length_append, Bool.and_eq_true]
  constructor
  · rintro ⟨a, b, c⟩; exact ⟨⟨rfl, b⟩, by omega, c⟩
  · rintro ⟨⟨_, b⟩, c, e⟩; exact ⟨by omega, b, e⟩

theorem energy_dots (M : Model) (w : List Base) (n : Nat) : M.energy w (dots n) = 0 := by
  rw [energy_forest, forestE_dots]; simp [Model.extCtx]

/-! ## Inserting unpaired sites -/

/-- Insert `r` unpaired sites before site `q`. -/
def insDots (r : Nat) : SS → Nat → SS
  | S, 0 => (dots r).append S
  | .nil, _ + 1 => dots r
  | .dot s, q + 1 => .dot (insDots r s q)
  | .arc x s, q + 1 => if q ≤ x.size then .arc (insDots r x q) s else .arc x (insDots r s (q - x.size - 1))

@[simp] theorem insDots_zero (r : Nat) (S : SS) : insDots r S 0 = (dots r).append S := by
  cases S <;> rfl

theorem size_insDots (r : Nat) (S : SS) : ∀ q, (insDots r S q).size = S.size + r := by
  induction S with
  | nil => intro q; cases q <;> simp [insDots, SS.size]
  | dot s ih => intro q; cases q <;> simp [insDots, SS.size, ih] <;> omega
  | arc x s ihx ihs =>
    intro q
    cases q with
    | zero => simp [insDots, SS.size]; omega
    | succ q =>
      simp only [insDots]
      split <;> simp only [SS.size, ihx, ihs] <;> omega

theorem insDots_append (r : Nat) (A Z : SS) (q : Nat) :
    insDots r (A.append Z) (A.size + q) = A.append (insDots r Z q) := by
  induction A with
  | nil => simp [SS.append, SS.size]
  | dot s ih =>
    simp only [SS.append, SS.size]
    rw [show s.size + 1 + q = (s.size + q) + 1 by omega]
    simp [insDots, ih]
  | arc x s _ ihs =>
    simp only [SS.append, SS.size]
    rw [show x.size + s.size + 2 + q = (x.size + s.size + 1 + q) + 1 by omega]
    simp only [insDots]
    rw [ite_eq_right (by omega), show x.size + s.size + 1 + q - x.size - 1 = s.size + q by omega, ihs]

theorem insDots_inj {r : Nat} (S : SS) : ∀ {T : SS} {q : Nat}, q ≤ S.size → q ≤ T.size →
    insDots r S q = insDots r T q → S = T := by
  induction S with
  | nil =>
    intro T q hS _ h
    simp only [SS.size, Nat.le_zero] at hS
    subst hS
    simp only [insDots_zero] at h
    exact SS.append_inj _ h
  | dot s ih =>
    intro T q hS hT h
    cases q with
    | zero => simp only [insDots_zero] at h; exact SS.append_inj _ h
    | succ q =>
      cases T with
      | nil => simp [SS.size] at hT
      | dot t =>
        simp only [insDots, SS.dot.injEq] at h
        simp only [SS.size] at hS hT
        rw [ih (by omega) (by omega) h]
      | arc y t => simp only [insDots] at h; split at h <;> simp at h
  | arc x s ihx ihs =>
    intro T q hS hT h
    cases q with
    | zero => simp only [insDots_zero] at h; exact SS.append_inj _ h
    | succ q =>
      cases T with
      | nil => simp [SS.size] at hT
      | dot t => simp only [insDots] at h; split at h <;> simp at h
      | arc y t =>
        simp only [SS.size] at hS hT
        simp only [insDots] at h
        split at h <;> split at h <;> simp only [SS.arc.injEq] at h
        · obtain ⟨h1, rfl⟩ := h
          rw [ihx (by omega) (by omega) h1]
        · obtain ⟨h1, h2⟩ := h
          have := congrArg SS.size h1
          rw [size_insDots] at this
          omega
        · obtain ⟨h1, h2⟩ := h
          have := congrArg SS.size h1
          rw [size_insDots] at this
          omega
        · obtain ⟨rfl, h2⟩ := h
          rw [ihs (by omega) (by omega) h2]

/-- A structure whose sites `q, …, q + r - 1` are unpaired arises by insertion. -/
theorem exists_insDots {r : Nat} (hr : 1 ≤ r) (S : SS) : ∀ i q, q + r ≤ S.size →
    (∀ p ∈ S.arcs i, (p.1 < i + q ∨ i + q + r ≤ p.1) ∧ (p.2 < i + q ∨ i + q + r ≤ p.2)) →
    ∃ S', S = insDots r S' q ∧ q ≤ S'.size := by
  -- a run at the very beginning
  have start : ∀ r (S : SS) i, r ≤ S.size → (∀ p ∈ S.arcs i, i + r ≤ p.1) → ∃ S', S = (dots r).append S' := by
    intro r
    induction r with
    | zero => intro S i _ _; exact ⟨S, rfl⟩
    | succ r ih =>
      intro S i h hp
      cases S with
      | nil => simp [SS.size] at h
      | dot s =>
        simp only [SS.size] at h
        obtain ⟨S', e⟩ := ih s (i + 1) (by omega) fun p h => by have := hp p h; omega
        exact ⟨S', by simp [dots, SS.append, ← e]⟩
      | arc x s =>
        exfalso
        have := hp (i, i + x.size + 1) (by simp [SS.arcs])
        simp only at this; omega
  induction S with
  | nil => intro i q h _; simp only [SS.size] at h; omega
  | dot s ih =>
    intro i q h hp
    cases q with
    | zero =>
      obtain ⟨S', e⟩ := start r (.dot s) i (by omega) fun p h => by
        have h1 := (hp p h).1
        have h2 : i ≤ p.1 := by
          clear h1 ih
          have : ∀ (S : SS) i p, p ∈ S.arcs i → i ≤ p.1 := by
            intro S
            induction S with
            | nil => intro i p h; simp [SS.arcs] at h
            | dot s ih => intro i p h; have := ih (i + 1) p h; omega
            | arc x s ihx ihs =>
              intro i p h
              simp only [SS.arcs, List.mem_cons, List.mem_append] at h
              rcases h with rfl | h | h
              · exact Nat.le_refl _
              · have := ihx _ p h; omega
              · have := ihs _ p h; omega
          exact this _ i p h
        omega
      exact ⟨S', by simpa using e, by omega⟩
    | succ q =>
      simp only [SS.size] at h
      obtain ⟨S', e, hq⟩ := ih (i + 1) q (by omega) fun p hp' => by
        have := hp p hp'
        rw [show i + 1 + q = i + (q + 1) by omega]; exact this
      exact ⟨.dot S', by simp [insDots, ← e], by simp only [SS.size]; omega⟩
  | arc x s ihx ihs =>
    intro i q h hp
    have h0 := hp (i, i + x.size + 1) (by simp [SS.arcs])
    simp only at h0
    simp only [SS.size] at h
    cases q with
    | zero => omega
    | succ q =>
      by_cases hc : q + r ≤ x.size
      · obtain ⟨x', e, hq⟩ := ihx (i + 1) q hc fun p hp' => by
          have := hp p (by simp [SS.arcs, hp'])
          rw [show i + 1 + q = i + (q + 1) by omega]; exact this
        exact ⟨.arc x' s, by simp [insDots, hq, ← e], by simp only [SS.size]; omega⟩
      · have hq1 : x.size + 1 ≤ q := by omega
        obtain ⟨s', e, hq⟩ := ihs (i + x.size + 2) (q - x.size - 1) (by omega) fun p hp' => by
          have := hp p (by simp [SS.arcs, hp'])
          rw [show i + x.size + 2 + (q - x.size - 1) = i + (q + 1) by omega]; exact this
        exact ⟨.arc x s', by simp only [insDots]; rw [ite_eq_right (by omega), ← e], by simp only [SS.size]; omega⟩

/-! ## Monotonicity -/

/-- Loop energies do not decrease when a side with at least `r` unpaired sites grows. -/
structure Mono (M : Model) (r : Nat) : Prop where
  hairpin : ∀ l d x y, r ≤ l → M.hairpin l x y ≤ M.hairpin (l + d) x y
  left : ∀ a b d x y u v, r ≤ a → M.interior a b x y u v ≤ M.interior (a + d) b x y u v
  right : ∀ a b d x y u v, r ≤ b → M.interior a b x y u v ≤ M.interior a (b + d) x y u v
  unp : 0 ≤ M.mlUnp

/-- `f'` arises from `f` by inserting `d` letters before site `Q`. -/
structure Stretch (f f' : Nat → Base) (Q d : Nat) : Prop where
  before : ∀ j, j < Q → f' j = f j
  after : ∀ j, Q ≤ j → f' (j + d) = f j

theorem length_tops_insDots (r : Nat) (S : SS) : ∀ q i j, ((insDots r S q).tops i).length = (S.tops j).length := by
  have hs : ∀ (S : SS) i j, (S.tops i).length = (S.tops j).length := by
    intro S
    induction S with
    | nil => intro i j; rfl
    | dot s ih => intro i j; exact ih _ _
    | arc x s _ ihs => intro i j; simp only [SS.tops, List.length_cons]; rw [ihs]
  induction S with
  | nil => intro q i j; cases q <;> simp [insDots, SS.tops, tops_append]
  | dot s ih =>
    intro q i j
    cases q with
    | zero => simp [tops_append, SS.tops]; exact hs _ _ _
    | succ q => simp only [insDots, SS.tops]; exact ih _ _ _
  | arc x s _ ihs =>
    intro q i j
    cases q with
    | zero => simp [tops_append, SS.tops]; exact hs _ _ _
    | succ q =>
      simp only [insDots]
      split <;> simp only [SS.tops, List.length_cons]
      · rw [hs]
      · rw [ihs]

/-- The form of a loop content with exactly one outermost pair. -/
theorem single_form (x : SS) : ∀ i k y, x.tops i = [(k, y)] →
    ∃ a b, x = (dots a).append (.arc y (dots b)) ∧ k = i + a := by
  induction x with
  | nil => intro i k y h; simp [SS.tops] at h
  | dot s ih =>
    intro i k y h
    obtain ⟨a, b, e, hk⟩ := ih (i + 1) k y h
    exact ⟨a + 1, b, by simp [dots, SS.append, ← e], by omega⟩
  | arc z s _ _ =>
    intro i k y h
    simp only [SS.tops, List.cons.injEq, Prod.mk.injEq] at h
    obtain ⟨⟨rfl, rfl⟩, h⟩ := h
    exact ⟨0, s.size, by rw [← eq_dots h]; rfl, rfl⟩

theorem arcE_single (M : Model) (f : Nat → Base) (i a b : Nat) (y : SS) :
    M.arcE f i ((dots a).append (.arc y (dots b))) =
      M.interior a b (f i) (f (i + a + y.size + b + 3)) (f (i + 1 + a)) (f (i + 1 + a + y.size + 1)) +
        M.arcE f (i + 1 + a) y := by
  rw [M.arcE_interior f (k := i + 1 + a) (y := y) (by simp [tops_append, SS.tops])]
  simp only [SS.size_append, size_dots, SS.size]
  rw [show i + 1 + a - (i + 1) = a by omega,
    show i + (a + (y.size + b + 2)) + 1 - (i + 1 + a + y.size + 2) = b by omega,
    show i + (a + (y.size + b + 2)) + 1 = i + a + y.size + b + 3 by omega]

theorem insDots_dots (r n : Nat) : ∀ q, q ≤ n → insDots r (dots n) q = dots (n + r) := by
  induction n with
  | zero => intro q h; obtain rfl : q = 0 := by omega
            simp [dots]; rw [SS.append_nil]
  | succ n ih =>
    intro q h
    cases q with
    | zero => rw [insDots_zero, dots_append, Nat.add_comm]
    | succ q =>
      rw [show n + 1 + r = (n + r) + 1 by omega]
      simp only [dots, insDots]
      rw [ih q (by omega)]

theorem inflate_mono {M : Model} {r r' : Nat} (hM : Mono M r) (hr : r ≤ r') {f f' : Nat → Base} : ∀ n,
    (∀ c : Model.Ctx, 0 ≤ c.u → ∀ S : SS, S.size ≤ n → ∀ i q, q ≤ S.size → Stretch f f' (i + q + r) (r' - r) →
      M.forestE f c i (insDots r S q) ≤ M.forestE f' c i (insDots r' S q)) ∧
    (∀ x : SS, x.size ≤ n → ∀ i q, q ≤ x.size → Stretch f f' (i + 1 + q + r) (r' - r) →
      M.arcE f i (insDots r x q) ≤ M.arcE f' i (insDots r' x q)) := by
  intro n
  induction n with
  | zero =>
    have hx : ∀ x : SS, x.size ≤ 0 → x = .nil := fun x h => by cases x <;> simp [SS.size] at h ⊢
    constructor
    · intro c hc S hS i q hq _
      obtain rfl := hx S hS
      obtain rfl : q = 0 := by simpa [SS.size] using hq
      simp only [insDots_zero, SS.append_nil, forestE_dots]
      exact Int.mul_le_mul_of_nonneg_right (by omega) hc
    · intro x hS i q hq hf
      obtain rfl := hx x hS
      obtain rfl : q = 0 := by simpa [SS.size] using hq
      simp only [insDots_zero, SS.append_nil]
      rw [M.arcE_hairpin f (by simp), M.arcE_hairpin f' (by simp)]
      simp only [size_dots]
      have h1 := hM.hairpin r (r' - r) (f i) (f (i + r + 1)) (Nat.le_refl _)
      rw [show r + (r' - r) = r' by omega] at h1
      have h2 := hf.after (i + r + 1) (by omega)
      rw [show i + r + 1 + (r' - r) = i + r' + 1 by omega] at h2
      rw [hf.before i (by omega), h2]; exact h1
  | succ n ih =>
    obtain ⟨ihF, ihA⟩ := ih
    -- forests first: their contents are smaller
    have hF : ∀ c : Model.Ctx, 0 ≤ c.u → ∀ S : SS, S.size ≤ n + 1 → ∀ i q, q ≤ S.size →
        Stretch f f' (i + q + r) (r' - r) →
        M.forestE f c i (insDots r S q) ≤ M.forestE f' c i (insDots r' S q) := by
      intro c hc S hS i q hq hf
      cases q with
      | zero =>
        simp only [insDots_zero, forestE_append, forestE_dots, size_dots]
        have h1 := forestE_shift M (f := f) (f' := f') (d := r' - r) c S (i + r)
          fun j a b => hf.after j (by omega)
        rw [show i + r + (r' - r) = i + r' by omega] at h1
        rw [h1]
        have := Int.mul_le_mul_of_nonneg_right (show (r : Int) ≤ r' by omega) hc
        omega
      | succ q =>
        cases S with
        | nil => simp [SS.size] at hq
        | dot s =>
          simp only [SS.size] at hS hq
          have := ihF c hc s (by omega) (i + 1) q (by omega) (by
            rw [show i + 1 + q + r = i + (q + 1) + r by omega]; exact hf)
          simp only [insDots, Model.forestE]; omega
        | arc x s =>
          simp only [SS.size] at hS hq
          simp only [insDots]
          split
          · rename_i hx
            simp only [Model.forestE, size_insDots]
            have h1 := ihA x (by omega) i q hx (by
              rw [show i + 1 + q + r = i + (q + 1) + r by omega]; exact hf)
            have h2 := forestE_shift M (f := f) (f' := f') (d := r' - r) c s (i + (x.size + r) + 2)
              fun j a b => hf.after j (by omega)
            rw [show i + (x.size + r) + 2 + (r' - r) = i + (x.size + r') + 2 by omega] at h2
            have h3 := hf.after (i + (x.size + r) + 1) (by omega)
            rw [show i + (x.size + r) + 1 + (r' - r) = i + (x.size + r') + 1 by omega] at h3
            rw [h2, h3, hf.before i (by omega)]; omega
          · rename_i hx
            simp only [Model.forestE]
            have h1 := arcE_shift M (f := f) (f' := f') (d := 0) x i fun j a b => hf.before j (by omega)
            simp only [Nat.add_zero] at h1
            have h2 := ihF c hc s (by omega) (i + x.size + 2) (q - x.size - 1) (by omega) (by
              rw [show i + x.size + 2 + (q - x.size - 1) + r = i + (q + 1) + r by omega]; exact hf)
            rw [h1, hf.before i (by omega), hf.before (i + x.size + 1) (by omega)]; omega
    refine ⟨hF, ?_⟩
    intro x hS i q hq hf
    have hl := length_tops_insDots r x q (i + 1) (i + 1)
    have hl' := length_tops_insDots r' x q (i + 1) (i + 1)
    match ht : x.tops (i + 1) with
    | [] =>
      rw [eq_dots ht, insDots_dots r _ q hq, insDots_dots r' _ q hq, M.arcE_hairpin f (by simp),
        M.arcE_hairpin f' (by simp)]
      simp only [size_dots]
      have h1 := hM.hairpin (x.size + r) (r' - r) (f i) (f (i + (x.size + r) + 1)) (by omega)
      rw [show x.size + r + (r' - r) = x.size + r' by omega] at h1
      have h2 := hf.after (i + (x.size + r) + 1) (by omega)
      rw [show i + (x.size + r) + 1 + (r' - r) = i + (x.size + r') + 1 by omega] at h2
      rw [hf.before i (by omega), h2]; exact h1
    | [(k, y)] =>
      obtain ⟨a, b, rfl, hk⟩ := single_form x _ _ _ ht
      simp only [SS.size_append, size_dots, SS.size] at hS hq
      by_cases h1 : q ≤ a
      · -- insertion on the 5' side
        have e : ∀ r, insDots r ((dots a).append (.arc y (dots b))) q = (dots (a + r)).append (.arc y (dots b)) := by
          intro r
          obtain ⟨a', rfl⟩ : ∃ a', a = q + a' := ⟨a - q, by omega⟩
          have e0 := insDots_append r (dots q) ((dots a').append (.arc y (dots b))) 0
          rw [size_dots, Nat.add_zero, ← SS.append_assoc, dots_append, insDots_zero, ← SS.append_assoc,
            ← SS.append_assoc, dots_append, dots_append] at e0
          rw [e0]; congr 2; omega
        rw [e, e, arcE_single, arcE_single]
        have h2 := hM.left (a + r) b (r' - r) (f i) (f (i + (a + r) + y.size + b + 3)) (f (i + 1 + (a + r)))
          (f (i + 1 + (a + r) + y.size + 1)) (by omega)
        rw [show a + r + (r' - r) = a + r' by omega] at h2
        have h3 := arcE_shift M (f := f) (f' := f') (d := r' - r) y (i + 1 + (a + r)) fun j a b => hf.after j (by omega)
        have h4 := hf.after (i + (a + r) + y.size + b + 3) (by omega)
        have h5 := hf.after (i + 1 + (a + r)) (by omega)
        have h6 := hf.after (i + 1 + (a + r) + y.size + 1) (by omega)
        rw [show i + (a + r) + y.size + b + 3 + (r' - r) = i + (a + r') + y.size + b + 3 by omega] at h4
        rw [show i + 1 + (a + r) + (r' - r) = i + 1 + (a + r') by omega] at h3 h5
        rw [show i + 1 + (a + r) + y.size + 1 + (r' - r) = i + 1 + (a + r') + y.size + 1 by omega] at h6
        rw [h3, h4, h5, h6, hf.before i (by omega)]; omega
      · obtain ⟨q', rfl⟩ : ∃ q', q = a + (q' + 1) := ⟨q - a - 1, by omega⟩
        have e : ∀ r, insDots r ((dots a).append (.arc y (dots b))) (a + (q' + 1)) =
            (dots a).append (insDots r (.arc y (dots b)) (q' + 1)) := by
          intro r
          have := insDots_append r (dots a) (.arc y (dots b)) (q' + 1)
          rwa [size_dots] at this
        rw [e, e]
        simp only [insDots]
        split
        · -- insertion inside the inner pair
          rename_i hy
          rw [arcE_single, arcE_single]
          simp only [size_insDots]
          have h2 := ihA y (by omega) (i + 1 + a) q' hy (by
            rw [show i + 1 + a + 1 + q' + r = i + 1 + (a + (q' + 1)) + r by omega]; exact hf)
          have h3 := hf.after (i + a + (y.size + r) + b + 3) (by omega)
          have h4 := hf.after (i + 1 + a + (y.size + r) + 1) (by omega)
          rw [show i + a + (y.size + r) + b + 3 + (r' - r) = i + a + (y.size + r') + b + 3 by omega] at h3
          rw [show i + 1 + a + (y.size + r) + 1 + (r' - r) = i + 1 + a + (y.size + r') + 1 by omega] at h4
          rw [h3, h4, hf.before i (by omega), hf.before (i + 1 + a) (by omega)]; omega
        · -- insertion on the 3' side
          rename_i hy
          rw [insDots_dots r b _ (by omega), insDots_dots r' b _ (by omega), arcE_single, arcE_single]
          have h2 := hM.right a (b + r) (r' - r) (f i) (f (i + a + y.size + (b + r) + 3)) (f (i + 1 + a))
            (f (i + 1 + a + y.size + 1)) (by omega)
          rw [show b + r + (r' - r) = b + r' by omega] at h2
          have h3 := arcE_shift M (f := f) (f' := f') (d := 0) y (i + 1 + a) fun j a b => hf.before j (by omega)
          simp only [Nat.add_zero] at h3
          have h4 := hf.after (i + a + y.size + (b + r) + 3) (by omega)
          rw [show i + a + y.size + (b + r) + 3 + (r' - r) = i + a + y.size + (b + r') + 3 by omega] at h4
          rw [h3, h4, hf.before i (by omega), hf.before (i + 1 + a) (by omega),
            hf.before (i + 1 + a + y.size + 1) (by omega)]; omega
    | p1 :: p2 :: t =>
      rw [ht] at hl hl'
      simp only [List.length_cons] at hl hl'
      rw [M.arcE_multi f (by omega), M.arcE_multi f' (by omega)]
      have h1 := hF M.mlCtx hM.unp x hS (i + 1) q hq hf
      simp only [size_insDots]
      have h2 := hf.after (i + (x.size + r) + 1) (by omega)
      rw [show i + (x.size + r) + 1 + (r' - r) = i + (x.size + r') + 1 by omega] at h2
      rw [h2, hf.before i (by omega)]; omega

/-- Compatibility passes between the two words as long as `r` sites keep the pairs apart. -/
theorem ok_insDots {M : Model} {r r' : Nat} (ht : M.theta ≤ r) (hr : r ≤ r') {f f' : Nat → Base} (S : SS) :
    ∀ i q, q ≤ S.size → Stretch f f' (i + q + r) (r' - r) → M.ok f' i (insDots r' S q) = true →
    M.ok f i (insDots r S q) = true := by
  have zero : ∀ (S : SS) i, Stretch f f' (i + r) (r' - r) → M.ok f' i ((dots r').append S) = true →
      M.ok f i ((dots r).append S) = true := by
    intro S i hf h
    rw [ok_append, ok_dots, Bool.true_and, size_dots] at h ⊢
    have h1 := ok_shift M (f := f) (f' := f') (d := r' - r) S (i + r) fun j a b => hf.after j (by omega)
    rw [show i + r + (r' - r) = i + r' by omega] at h1
    rwa [← h1]
  induction S with
  | nil =>
    intro i q hq hf h
    obtain rfl : q = 0 := by simpa [SS.size] using hq
    simp only [insDots_zero] at *
    exact zero _ i hf h
  | dot s ih =>
    intro i q hq hf h
    cases q with
    | zero => simp only [insDots_zero] at *; exact zero _ i hf h
    | succ q =>
      simp only [SS.size] at hq
      simp only [insDots, Model.ok] at *
      exact ih (i + 1) q (by omega) (by rw [show i + 1 + q + r = i + (q + 1) + r by omega]; exact hf) h
  | arc x s ihx ihs =>
    intro i q hq hf h
    cases q with
    | zero => simp only [insDots_zero] at *; exact zero _ i hf h
    | succ q =>
      simp only [SS.size] at hq
      simp only [insDots] at *
      split at h
      · rename_i hx
        rw [ite_eq_left hx]
        simp only [Model.ok, size_insDots, Bool.and_eq_true, decide_eq_true_eq] at *
        obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
        have e1 := hf.after (i + (x.size + r) + 1) (by omega)
        rw [show i + (x.size + r) + 1 + (r' - r) = i + (x.size + r') + 1 by omega] at e1
        rw [e1, hf.before i (by omega)] at h1
        have e2 := ok_shift M (f := f) (f' := f') (d := r' - r) s (i + (x.size + r) + 2) fun j a b => hf.after j (by omega)
        rw [show i + (x.size + r) + 2 + (r' - r) = i + (x.size + r') + 2 by omega] at e2
        exact ⟨⟨⟨h1, by omega⟩, ihx (i + 1) q hx (by
          rw [show i + 1 + q + r = i + (q + 1) + r by omega]; exact hf) h3⟩, by rwa [← e2]⟩
      · rename_i hx
        rw [ite_eq_right hx]
        simp only [Model.ok, Bool.and_eq_true, decide_eq_true_eq] at *
        obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
        rw [hf.before i (by omega), hf.before (i + x.size + 1) (by omega)] at h1
        have e2 := ok_shift M (f := f) (f' := f') (d := 0) x (i + 1) fun j a b => hf.before j (by omega)
        simp only [Nat.add_zero] at e2
        exact ⟨⟨⟨h1, h2⟩, by rwa [← e2]⟩, ihs (i + x.size + 2) (q - x.size - 1) (by omega) (by
          rw [show i + x.size + 2 + (q - x.size - 1) + r = i + (q + 1) + r by omega]; exact hf) h4⟩

/-! ## Transfer of certificates -/

/-- Every compatible structure other than `T` has energy at least `θ`. -/
def Avoids (M : Model) (w : List Base) (T : SS) (θ : Int) : Prop :=
  ∀ S, M.Compat w S → S ≠ T → θ ≤ M.energy w S

/-- The word `u Aᵐ v`. -/
def padWord (u v : List Base) (m : Nat) : List Base := u ++ (List.replicate m .A ++ v)

theorem length_padWord (u v : List Base) (m : Nat) : (padWord u v m).length = u.length + (m + v.length) := by
  simp [padWord]

theorem stretch_padWord (u v : List Base) {r m : Nat} (h : r ≤ m) :
    Stretch (site (padWord u v r)) (site (padWord u v m)) (u.length + r) (m - r) := by
  have left : ∀ m j, j < u.length + m → site (padWord u v m) j = if j < u.length then site u j else .A := by
    intro m j hj
    unfold padWord
    split
    · exact site_append_left ‹_›
    · obtain ⟨k, rfl⟩ : ∃ k, j = k + u.length := ⟨j - u.length, by omega⟩
      rw [site_append_right, site_append_left (by simp; omega)]
      unfold site
      rw [List.getD_eq_getElem?_getD, List.getElem?_replicate]
      split <;> rfl
  have right : ∀ m j, site (padWord u v m) (j + (u.length + m)) = site v j := by
    intro m j
    unfold padWord
    rw [show j + (u.length + m) = (j + m) + u.length by omega, site_append_right]
    have := site_append_right (List.replicate m .A) v j
    simpa using this
  constructor
  · intro j hj; rw [left m j (by omega), left r j hj]
  · intro j hj
    obtain ⟨k, rfl⟩ : ∃ k, j = k + (u.length + r) := ⟨j - (u.length + r), by omega⟩
    rw [right r k, show k + (u.length + r) + (m - r) = k + (u.length + m) by omega, right m k]

/-- In a word without `U`, the letter `A` never pairs. -/
theorem noU_unpaired {M : Model} (hM : M.Standard) {w : List Base} (hU : ∀ b ∈ w, b ≠ .U) {S : SS}
    (hS : M.Compat w S) {q r : Nat} (hA : ∀ j, q ≤ j → j < q + r → site w j = .A) :
    ∀ p ∈ S.arcs 0, (p.1 < 0 + q ∨ 0 + q + r ≤ p.1) ∧ (p.2 < 0 + q ∨ 0 + q + r ≤ p.2) := by
  intro p hp
  have h1 := ((ok_iff_arcs M (site w) S 0).mp hS.2 p hp).1
  have hs : ∀ i, site w i ≠ .U := by
    intro i
    unfold site
    rw [List.getD_eq_getElem?_getD]
    cases hc : w[i]? with
    | none => simp
    | some b => simpa using hU b (List.mem_of_getElem? hc)
  have h2 := hM _ _ h1
  constructor
  · by_cases h : q ≤ p.1 ∧ p.1 < q + r
    · rw [hA p.1 h.1 h.2] at h2
      have := hs p.2
      cases hx : site w p.2 <;> simp [hx, legalGU] at h2 this
    · omega
  · by_cases h : q ≤ p.2 ∧ p.2 < q + r
    · rw [hA p.2 h.1 h.2] at h2
      have := hs p.1
      cases hx : site w p.1 <;> simp [hx, legalGU] at h2 this
    · omega

/-- **One certificate for all lengths.**  A lower bound for the structures different from the target
on `u Aʳ v` holds for all words `u Aᵐ v` with `m ≥ r`. -/
theorem avoid_inflate {M : Model} (hM : M.Standard) {r : Nat} (hmono : Mono M r) (ht : M.theta ≤ r) (hr : 1 ≤ r)
    {u v : List Base} (hu : ∀ b ∈ u, b ≠ .U) (hv : ∀ b ∈ v, b ≠ .U) {T : SS} (hT : u.length ≤ T.size) {θ : Int}
    (h : Avoids M (padWord u v r) (insDots r T u.length) θ) {m : Nat} (hm : r ≤ m) :
    Avoids M (padWord u v m) (insDots m T u.length) θ := by
  intro S hS hne
  have hU : ∀ b ∈ padWord u v m, b ≠ .U := by
    intro b hb
    simp only [padWord, List.mem_append, List.mem_replicate] at hb
    rcases hb with hb | ⟨_, rfl⟩ | hb
    · exact hu b hb
    · decide
    · exact hv b hb
  have hA : ∀ j, u.length ≤ j → j < u.length + m → site (padWord u v m) j = .A := by
    intro j h1 h2
    obtain ⟨k, rfl⟩ : ∃ k, j = k + u.length := ⟨j - u.length, by omega⟩
    rw [padWord, site_append_right, site_append_left (by simp; omega)]
    unfold site
    rw [List.getD_eq_getElem?_getD, List.getElem?_replicate]
    split <;> rfl
  have hlen := hS.1
  rw [length_padWord] at hlen
  obtain ⟨S', rfl, hq⟩ := exists_insDots (r := m) (by omega) S 0 u.length (by omega)
    (noU_unpaired hM hU hS hA)
  have hst := stretch_padWord u v hm
  rw [size_insDots] at hlen
  have hc : M.Compat (padWord u v r) (insDots r S' u.length) := by
    refine ⟨by rw [size_insDots, length_padWord]; omega, ?_⟩
    exact ok_insDots ht hm S' 0 u.length hq (by simpa using hst) hS.2
  have hne' : insDots r S' u.length ≠ insDots r T u.length := by
    intro e
    exact hne (by rw [insDots_inj S' hq hT e])
  have h1 := h _ hc hne'
  have h2 := (inflate_mono hmono hm S'.size).1 M.extCtx (by simp [Model.extCtx]) S' (Nat.le_refl _) 0 u.length hq
    (by simpa using hst)
  rw [← energy_forest, ← energy_forest] at h2
  omega

/-! ## Base-pair counting: undesignability passes upwards -/

theorem pairs_insDots (r : Nat) (S : SS) : ∀ q, (insDots r S q).pairs = S.pairs := by
  have hd : ∀ r (S : SS), ((dots r).append S).pairs = S.pairs := by
    intro r S
    induction r with
    | zero => rfl
    | succ r ih => simpa [dots, SS.append, SS.pairs] using ih
  induction S with
  | nil => intro q; cases q with
    | zero => rw [insDots_zero, hd]
    | succ q => simp only [insDots]; have := hd r .nil; rwa [SS.append_nil] at this
  | dot s ih => intro q; cases q with
    | zero => rw [insDots_zero, hd]
    | succ q => simp [insDots, SS.pairs, ih]
  | arc x s ihx ihs => intro q; cases q with
    | zero => rw [insDots_zero, hd]
    | succ q => simp only [insDots]; split <;> simp [SS.pairs, ihx, ihs]

theorem counting_energy (legal : Base → Base → Bool) (t : Nat) (w : List Base) (S : SS) :
    (counting legal t).energy w S = -(S.pairs : Int) := by
  have h1 : ∀ (S : SS) (f : Nat → Base) i, (counting legal t).extLoop f i S = 0 := by
    intro S f
    induction S with
    | nil => intro i; rfl
    | dot s ih => intro i; exact ih _
    | arc x s _ ihs => intro i; change (0 : Int) + Model.extLoop _ f _ s = 0; rw [ihs]; rfl
  have h2 : ∀ (S : SS) (f : Nat → Base) i, (counting legal t).mlLoop f i S = 0 := by
    intro S f
    induction S with
    | nil => intro i; rfl
    | dot s ih => intro i; change (0 : Int) + Model.mlLoop _ f _ s = 0; rw [ih]; rfl
    | arc x s _ ihs => intro i; change (0 : Int) + Model.mlLoop _ f _ s = 0; rw [ihs]; rfl
  have h3 : ∀ (x : SS) (f : Nat → Base) i, (counting legal t).loop f i x = -1 := by
    intro x f i
    unfold Model.loop
    simp only
    split
    · rfl
    · rfl
    · rw [h2]; rfl
  have h4 : ∀ (S : SS) (f : Nat → Base) i, (counting legal t).loops f i S = -(S.pairs : Int) := by
    intro S f
    induction S with
    | nil => intro i; rfl
    | dot s ih => intro i; exact ih _
    | arc x s ihx ihs => intro i; simp only [Model.loops, h3, ihx, ihs, SS.pairs]; omega
  simp only [Model.energy, h1, h4]; omega

/-- Every pair of `S` encloses at least `t` sites. -/
def spans (t : Nat) (S : SS) : Bool := (S.arcs 0).all fun p => decide (t + p.1 + 1 ≤ p.2)

/-- Insertion keeps all pairs legal. -/
theorem ok_insert {M : Model} {d : Nat} {f f' : Nat → Base} (S : SS) : ∀ i q, q ≤ S.size → Stretch f f' (i + q) d →
    M.ok f i S = true → M.ok f' i (insDots d S q) = true := by
  have zero : ∀ (S : SS) i, Stretch f f' i d → M.ok f i S = true → M.ok f' i ((dots d).append S) = true := by
    intro S i hf h
    rw [ok_append, ok_dots, Bool.true_and, size_dots,
      ok_shift M (f := f) (f' := f') (d := d) S i fun j a b => hf.after j a]
    exact h
  induction S with
  | nil =>
    intro i q hq hf h
    obtain rfl : q = 0 := by simpa [SS.size] using hq
    rw [insDots_zero]; exact zero _ i hf h
  | dot s ih =>
    intro i q hq hf h
    cases q with
    | zero => rw [insDots_zero]; exact zero _ i hf h
    | succ q =>
      simp only [SS.size] at hq
      simp only [insDots, Model.ok] at *
      exact ih (i + 1) q (by omega) (by rw [show i + 1 + q = i + (q + 1) by omega]; exact hf) h
  | arc x s ihx ihs =>
    intro i q hq hf h
    cases q with
    | zero => rw [insDots_zero]; exact zero _ i hf h
    | succ q =>
      simp only [SS.size] at hq
      simp only [Model.ok, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
      simp only [insDots]
      split
      · rename_i hx
        simp only [Model.ok, size_insDots, Bool.and_eq_true, decide_eq_true_eq]
        have e1 := hf.after (i + x.size + 1) (by omega)
        have e2 := ok_shift M (f := f) (f' := f') (d := d) s (i + x.size + 2) fun j a b => hf.after j (by omega)
        rw [show i + x.size + 1 + d = i + (x.size + d) + 1 by omega] at e1
        rw [show i + x.size + 2 + d = i + (x.size + d) + 2 by omega] at e2
        refine ⟨⟨⟨?_, by omega⟩, ihx (i + 1) q hx (by rw [show i + 1 + q = i + (q + 1) by omega]; exact hf) h3⟩, by rwa [e2]⟩
        rw [e1, hf.before i (by omega)]; exact h1
      · rename_i hx
        simp only [Model.ok, Bool.and_eq_true, decide_eq_true_eq]
        have e2 := ok_shift M (f := f) (f' := f') (d := 0) x (i + 1) fun j a b => hf.before j (by omega)
        simp only [Nat.add_zero] at e2
        refine ⟨⟨⟨?_, h2⟩, by rwa [e2]⟩, ihs (i + x.size + 2) (q - x.size - 1) (by omega) (by
          rw [show i + x.size + 2 + (q - x.size - 1) = i + (q + 1) by omega]; exact hf) h4⟩
        rw [hf.before i (by omega), hf.before (i + x.size + 1) (by omega)]; exact h1

/-- Letters at the pairs of `S` are the letters at the pairs of the enlarged structure. -/
theorem legal_delete {M : Model} {d : Nat} {f f' : Nat → Base} (S : SS) : ∀ i q, q ≤ S.size →
    Stretch f f' (i + q) d → M.ok f' i (insDots d S q) = true →
    ∀ p ∈ S.arcs i, M.legal (f p.1) (f p.2) = true := by
  have all : ∀ (S : SS) (g g' : Nat → Base) i e, (∀ j, i ≤ j → j < i + S.size → g' (j + e) = g j) →
      M.ok g' (i + e) S = true → ∀ p ∈ S.arcs i, M.legal (g p.1) (g p.2) = true := by
    intro S g g' i e h hok p hp
    rw [ok_shift M S i h] at hok
    exact ((ok_iff_arcs M g S i).mp hok p hp).1
  have zero : ∀ (S : SS) i, Stretch f f' i d → M.ok f' i ((dots d).append S) = true →
      ∀ p ∈ S.arcs i, M.legal (f p.1) (f p.2) = true := by
    intro S i hf h
    rw [ok_append, ok_dots, Bool.true_and, size_dots] at h
    exact all S f f' i d (fun j a b => hf.after j a) h
  induction S with
  | nil => intro i q _ _ _ p hp; simp [SS.arcs] at hp
  | dot s ih =>
    intro i q hq hf h
    cases q with
    | zero => rw [insDots_zero] at h; exact zero _ i hf h
    | succ q =>
      simp only [SS.size] at hq
      simp only [insDots, Model.ok] at h
      exact ih (i + 1) q (by omega) (by rw [show i + 1 + q = i + (q + 1) by omega]; exact hf) h
  | arc x s ihx ihs =>
    intro i q hq hf h
    cases q with
    | zero => rw [insDots_zero] at h; exact zero _ i hf h
    | succ q =>
      simp only [SS.size] at hq
      simp only [insDots] at h
      intro p hp
      simp only [SS.arcs, List.mem_cons, List.mem_append] at hp
      split at h
      · rename_i hx
        simp only [Model.ok, size_insDots, Bool.and_eq_true, decide_eq_true_eq] at h
        obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
        have e1 := hf.after (i + x.size + 1) (by omega)
        rw [show i + x.size + 1 + d = i + (x.size + d) + 1 by omega] at e1
        rcases hp with rfl | hp | hp
        · rw [e1, hf.before i (by omega)] at h1; exact h1
        · exact ihx (i + 1) q hx (by rw [show i + 1 + q = i + (q + 1) by omega]; exact hf) h3 p hp
        · exact all s f f' (i + x.size + 2) d (fun j a b => hf.after j (by omega))
            (by rw [show i + x.size + 2 + d = i + (x.size + d) + 2 by omega]; exact h4) p hp
      · rename_i hx
        simp only [Model.ok, Bool.and_eq_true, decide_eq_true_eq] at h
        obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
        rcases hp with rfl | hp | hp
        · rw [hf.before i (by omega), hf.before (i + x.size + 1) (by omega)] at h1; exact h1
        · exact all x f f' (i + 1) 0 (fun j a b => hf.before j (by omega)) h3 p hp
        · exact ihs (i + x.size + 2) (q - x.size - 1) (by omega) (by
            rw [show i + x.size + 2 + (q - x.size - 1) = i + (q + 1) by omega]; exact hf) h4 p hp

/-- **Deflation in base-pair counting.**  Deleting unpaired sites keeps a target designable, as long
as its pairs stay `t` sites apart.  Hence undesignability is inherited by all longer targets. -/
theorem counting_deflate {legal : Base → Base → Bool} {t d q : Nat} {T : SS} (hq : q ≤ T.size)
    (hT : spans t T = true) (h : (counting legal t).Designable (insDots d T q)) :
    (counting legal t).Designable T := by
  obtain ⟨w', g, hg, hc, hu⟩ := h
  have hlen := hc.1
  rw [size_insDots] at hlen
  let w := w'.take q ++ w'.drop (q + d)
  have htl : (w'.take q).length = q := by rw [List.length_take]; omega
  have hst : Stretch (site w) (site w') (0 + q) d := by
    constructor
    · intro j hj
      rw [site_append_left (by omega)]
      unfold site
      rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD, List.getElem?_take, ite_eq_left (by omega)]
    · intro j hj
      obtain ⟨k, rfl⟩ : ∃ k, j = k + (w'.take q).length := ⟨j - q, by omega⟩
      rw [site_append_right]
      unfold site
      rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD, List.getElem?_drop, htl]
      congr 2; omega
  have hwl : w.length = T.size := by
    simp only [w, List.length_append, htl, List.length_drop]; omega
  refine ⟨w, g, hg, ⟨hwl.symm, ?_⟩, ?_⟩
  · refine (ok_iff_arcs _ _ T 0).mpr fun p hp => ⟨legal_delete T 0 q hq hst hc.2 p hp, ?_⟩
    exact of_decide_eq_true (List.all_eq_true.mp hT p hp)
  · intro S hS hne
    have h1 := hu (insDots d S q) ⟨by rw [size_insDots, hS.1]; omega, ok_insert S 0 q (by rw [hS.1]; omega) hst hS.2⟩
      (fun e => hne (insDots_inj S (by rw [hS.1]; omega) hq e))
    rw [counting_energy, counting_energy, pairs_insDots, pairs_insDots] at h1
    rw [counting_energy, counting_energy]; exact h1

/-- A larger minimum hairpin size removes rivals only. -/
theorem counting_theta_mono {legal : Base → Base → Bool} {s t : Nat} (hst : s ≤ t) {T : SS}
    (hT : spans t T = true) (h : (counting legal s).Designable T) : (counting legal t).Designable T := by
  obtain ⟨w, g, hg, hc, hu⟩ := h
  refine ⟨w, g, hg, ⟨hc.1, ?_⟩, ?_⟩
  · exact (ok_iff_arcs _ _ T 0).mpr fun p hp =>
      ⟨((ok_iff_arcs _ _ T 0).mp hc.2 p hp).1, of_decide_eq_true (List.all_eq_true.mp hT p hp)⟩
  · intro S hS hne
    have := hu S ⟨hS.1, (ok_iff_arcs _ _ S 0).mpr fun p hp => by
      have h1 := (ok_iff_arcs _ _ S 0).mp hS.2 p hp
      exact ⟨h1.1, by have := h1.2; simp only [counting] at *; omega⟩⟩ hne
    rw [counting_energy, counting_energy] at this ⊢
    exact this

end Turner
