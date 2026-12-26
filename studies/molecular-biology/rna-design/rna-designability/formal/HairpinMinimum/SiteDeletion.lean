import HairpinMinimum.SubsequenceDepth
namespace RNA.Hairpin.Locality.Forest

/-- Single R1 deletion with the original zero-based cut position retained. -/
inductive Delete : Forest → Nat → Forest → Prop
  | dotHead r : Delete (.dot r) 0 r
  | blockedHead r : Delete (.blocked r) 0 r
  | dotTail : Delete r k t → Delete (.dot r) (k+1) (.dot t)
  | blockedTail : Delete r k t → Delete (.blocked r) (k+1) (.blocked t)
  | inside : Delete i k j → Delete (.pair i r) (k+1) (.pair j r)
  | rest : Delete r k t → Delete (.pair i r) (i.symbols.length+2+k) (.pair i t)

private def prependCtx (l : Forest) : Context → Context
  | .siblings a b => .siblings (l.append a) b
  | .enclosed a b c => .enclosed (l.append a) b c

private theorem assoc (a b c : Forest) : (a.append b).append c = a.append (b.append c) := by
  induction a <;> simp_all [append]

private theorem prependCtx_eq (l : Forest) (c : Context) (b : Forest) :
    (prependCtx l c).fill b = l.append (c.fill b) := by cases c <;> simp [prependCtx,Context.fill,assoc]

theorem Delete.context {g k t} (d : Delete g k t) :
    ∃ (c : Context) (a : Forest), (a = dot nil ∨ a = blocked nil) ∧ c.fill a = g ∧ c.fill nil = t := by
  induction d with
  | dotHead r => exact ⟨.siblings nil r,_,Or.inl rfl,rfl,rfl⟩
  | blockedHead r => exact ⟨.siblings nil r,_,Or.inr rfl,rfl,rfl⟩
  | dotTail _ ih | blockedTail _ ih | rest _ ih =>
    obtain ⟨c,a,h,ha,hn⟩ := ih
    first
    | exact ⟨prependCtx (.dot nil) c,a,h,by rw [prependCtx_eq,ha]; rfl,by rw [prependCtx_eq,hn]; rfl⟩
    | exact ⟨prependCtx (.blocked nil) c,a,h,by rw [prependCtx_eq,ha]; rfl,by rw [prependCtx_eq,hn]; rfl⟩
    | exact ⟨prependCtx (.pair _ nil) c,a,h,by rw [prependCtx_eq,ha]; rfl,by rw [prependCtx_eq,hn]; rfl⟩
  | @inside _ _ _ r _ ih =>
    obtain ⟨c,a,h,ha,hn⟩ := ih
    exact ⟨.enclosed nil r c,a,h,by simp [Context.fill,append,ha],
      by simp [Context.fill,append,hn]⟩

theorem Delete.edit {g k t} (d : Delete g k t) : Edit g t := by
  obtain ⟨c,a,h,rfl,rfl⟩ := d.context
  rcases h with rfl | rfl
  · exact .dropDot c
  · exact .dropBlocked c

theorem Delete.size {g k t} (d : Delete g k t) :
    g.pairs = t.pairs ∧ g.symbols.length = t.symbols.length+1 ∧ k < g.symbols.length := by
  induction d <;> simp_all [symbols,pairs] <;> omega

private def delim (a : Char) := !(a == '.' || a == 'x')

private theorem delimiters (f : Forest) : f.symbols.countP delim = 2*f.pairs := by
  induction f <;> simp_all [symbols,pairs,delim]; omega

private theorem omission {x y : List Char} (sub : x.Sublist y) (ne : x ≠ y)
    (cnt : x.countP delim = y.countP delim) :
    ∃ k c, y[k]? = some c ∧ delim c = false ∧ x.Sublist (y.eraseIdx k) := by
  induction sub with
  | slnil => exact (ne rfl).elim
  | cons a h ih =>
    have le := h.countP_le (p := delim)
    have no : delim a = false := by
      cases eq : delim a <;> simp_all; omega
    exact ⟨0,a,rfl,no,h⟩
  | cons_cons a h ih =>
    obtain ⟨k,c,get,no,s⟩ := ih (fun eq => ne (eq ▸ rfl)) (by simpa [List.countP_cons] using cnt)
    exact ⟨k+1,c,get,no,s.cons_cons a⟩

private theorem erase_site (g : Forest) (k : Nat) (c : Char)
    (get : g.symbols[k]? = some c) (no : delim c = false) :
    ∃ t, Delete g k t ∧ t.symbols = g.symbols.eraseIdx k := by
  induction g generalizing k with
  | nil => simp [symbols] at get
  | dot r ih | blocked r ih =>
    cases k with
    | zero => first | exact ⟨_,.dotHead _,rfl⟩ | exact ⟨_,.blockedHead _,rfl⟩
    | succ k =>
      obtain ⟨t,d,eq⟩ := ih k get
      first
      | exact ⟨_,.dotTail d,congrArg (List.cons '.') eq⟩
      | exact ⟨_,.blockedTail d,congrArg (List.cons 'x') eq⟩
  | pair i r ii ir =>
    cases k with
    | zero => have eq : '(' = c := Option.some.inj get; subst c; contradiction
    | succ k =>
      change (i.symbols ++ ')' :: r.symbols)[k]? = some c at get
      by_cases lt : k < i.symbols.length
      · rw [List.getElem?_append_left lt] at get
        obtain ⟨t,d,eq⟩ := ii k get
        exact ⟨_,.inside d,by simp [symbols,List.eraseIdx_append_of_lt_length lt,eq]⟩
      · rw [List.getElem?_append_right (by omega)] at get
        cases hk : k-i.symbols.length with
        | zero =>
          rw [hk] at get
          have eq : ')' = c := Option.some.inj get
          subst c
          contradiction
        | succ j =>
          rw [hk] at get
          obtain ⟨t,d,eq⟩ := ir j get
          refine ⟨_,(show i.symbols.length+2+j = k+1 by omega) ▸ Delete.rest d,?_⟩
          simp [symbols,List.eraseIdx_append_of_length_le (by omega : i.symbols.length ≤ k),hk,eq]

theorem peel {f g : Forest} (sub : f.symbols.Sublist g.symbols)
    (ne : f.symbols ≠ g.symbols) (p : f.pairs = g.pairs) :
    ∃ k t, Delete g k t ∧ f.symbols.Sublist t.symbols := by
  obtain ⟨k,c,get,no,h⟩ := omission sub ne (by simp [delimiters,p])
  obtain ⟨t,d,eq⟩ := erase_site g k c get no
  exact ⟨k,t,d,eq ▸ h⟩

private def parseSymbol : Char → List Forest → List Forest
  | ')', s => nil :: s
  | '(', a :: b :: s => pair a b :: s
  | '.', a :: s => dot a :: s
  | 'x', a :: s => blocked a :: s
  | _, s => s

private theorem parse_symbols (f r : Forest) (s : List Forest) :
    f.symbols.foldr parseSymbol (r :: s) = f.append r :: s := by
  induction f generalizing r s with
  | nil => rfl
  | dot f ih | blocked f ih => simp [symbols,ih,parseSymbol,append]
  | pair i t ii it =>
    simp [symbols, List.foldr_append, it, parseSymbol, ii,append]
    have hn (a : Forest) : a.append nil = a := by induction a <;> simp_all [append]
    exact hn i

theorem symbols_inj : Function.Injective symbols := by
  intro f g h
  have eq := congrArg (fun l : List Char => l.foldr parseSymbol [nil]) h
  simp only [parse_symbols,List.cons.injEq,and_true] at eq
  have hn (a : Forest) : a.append nil = a := by induction a <;> simp_all [append]
  simpa only [hn] using eq

inductive Deletions : Forest → Forest → Prop
  | refl (g) : Deletions g g
  | cons : Delete g k t → Deletions t f → Deletions g f

theorem deletions_of_subsequence {f g : Forest} (sub : f.symbols.Sublist g.symbols)
    (p : f.pairs = g.pairs) : Deletions g f := by
  by_cases eq : f.symbols = g.symbols
  · exact symbols_inj eq ▸ Deletions.refl f
  · obtain ⟨k,t,d,h⟩ := peel sub eq p
    exact .cons d (deletions_of_subsequence h (p.trans d.size.1))
termination_by g.symbols.length
decreasing_by have := d.size; omega

private def loops (θ : Nat) : Forest → Prop
  | .nil => True
  | .dot r | .blocked r => loops θ r
  | .pair i r => θ < 1+i.symbols.length ∧ loops θ i ∧ loops θ r

private theorem loops_iff (θ : Nat) (f : Forest) (p : Nat) :
    (∀ a ∈ f.endpoints p, a.1 + θ < a.2) ↔ loops θ f := by
  induction f generalizing p with
  | nil => simp [endpoints,loops]
  | dot r ih | blocked r ih => exact ih _
  | pair i r ii ir =>
    simp only [endpoints,List.forall_mem_append,List.forall_mem_cons,ii,ir,loops]
    rw [and_assoc,Nat.add_assoc,Nat.add_lt_add_iff_left]

theorem Delete.valid_before {θ g k t} (d : Delete g k t) (v : valid θ t) : valid θ g := by
  apply (loops_iff θ g 0).mpr
  have h := (loops_iff θ t 0).mp v
  clear v
  induction d with
  | dotHead | blockedHead => exact h
  | dotTail _ ih | blockedTail _ ih => exact ih h
  | inside d ih => exact ⟨by have := d.size; have := h.1; omega, ih h.2.1,h.2.2⟩
  | rest _ ih => exact ⟨h.1,h.2.1,ih h.2.2⟩

theorem Deletions.valid_before {θ g f} (ds : Deletions g f) (v : valid θ f) : valid θ g := by
  induction ds with
  | refl => exact v
  | cons d _ ih => exact d.valid_before (ih v)

/-- To finish the unconditional depth equivalence it suffices to restrict a
design along just one syntactic, span-valid, free or blocked site deletion. -/
theorem finite_cores_iff_depth_of_R1 (θ : Nat)
    (restrictSite : ∀ {g k t}, Delete g k t → valid θ t → Designable θ g → Designable θ t) :
    {f | Core θ f}.Finite ↔ ∃ d, ∀ f, Core θ f → depth f ≤ d := by
  apply finite_cores_iff_depth_of_sublist
  intro f g hf hg p sub
  have path := deletions_of_subsequence sub p
  have restrictPath {a b : Forest} (ds : Deletions a b) (v : valid θ b)
      (design : Designable θ a) : Designable θ b := by
    induction ds with
    | refl => exact design
    | cons d ds ih => exact ih v (restrictSite d (ds.valid_before v) design)
  cases path with
  | refl => rfl
  | cons d ds =>
    have step := hg.2 _ ⟨d.edit,ds.valid_before hf.1.1,by have := hg.1.2.1; have := d.size.1; omega⟩
    exact (hf.1.2.2 (restrictPath ds hf.1.1 step)).elim

#print axioms deletions_of_subsequence
#print axioms finite_cores_iff_depth_of_R1

end RNA.Hairpin.Locality.Forest
