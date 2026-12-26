import HairpinMinimum.SiteTransport
namespace RNA.Hairpin.Locality.Forest.BandControl

def hairpin : Forest := .pair (.blocked .nil) .nil

-- (.(x).x(x))
def bottom : Forest := .pair (.dot (.pair (.blocked .nil) (.dot (.blocked hairpin)))) .nil

-- M[s] = (.(x)s.)
def middle (s : Forest) : Forest :=
  .pair (.dot (.pair (.blocked .nil) (s.append (.dot .nil)))) .nil

def chain : Nat → Forest
  | 0 => bottom
  | k+1 => middle (chain k)

-- O[s] = (s.(x).x)
def body (k : Nat) : Forest :=
  (chain k).append (.dot (.pair (.blocked .nil) (.dot (.blocked .nil))))
def family (k : Nat) : Forest := .pair (body k) .nil

private theorem append_roots (f g : Forest) : (f.append g).roots = f.roots + g.roots := by
  induction f <;> simp_all [append,roots]; omega

private theorem append_len (f g : Forest) :
    (f.append g).symbols.length = f.symbols.length + g.symbols.length := by
  induction f <;> simp_all [append,symbols] <;> omega

private theorem append_ep (f g : Forest) (p : Nat) :
    (f.append g).endpoints p = f.endpoints p ++ g.endpoints (p+f.symbols.length) := by
  induction f generalizing p with
  | nil => simp [append,symbols,endpoints]
  | dot r ih | blocked r ih =>
    simpa [append,endpoints,symbols,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using ih (p+1)
  | pair i r _ ih =>
    simp [append,endpoints,symbols,ih,List.append_assoc,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm]
    congr 1; omega

private def At (f : Forest) := ∀ p a, a ∈ f.endpoints p → a.1 + 1 < a.2

private theorem append_at {f g} (h : At f) (j : At g) : At (f.append g) := by
  intro p a ha
  rw [append_ep,List.mem_append] at ha
  exact ha.elim (h _ _) (j _ _)

private theorem chain_at (k : Nat) : At (chain k) := by
  induction k with
  | zero =>
    simp [At,chain,bottom,hairpin,endpoints,symbols]
  | succ k ih =>
    have inside := append_at ih (show At (.dot .nil) by simp [At,endpoints])
    intro p a ha
    simp only [chain,middle,endpoints,List.mem_cons,List.mem_append,List.mem_nil_iff,
      or_false] at ha
    rcases ha with rfl | rfl | ha
    · simp [symbols,append_len]
    · simp [symbols]
    · exact inside _ _ ha

theorem two_root_crop (k : Nat) : Step 1 (family k) (body k) ∧ (body k).roots = 2 := by
  have two : (body k).roots = 2 := by
    cases k <;> simp [body,chain,bottom,middle,append_roots,roots]
  refine ⟨⟨?_,?_,?_⟩,two⟩
  · exact Edit.restrict (.enclosed .nil .nil (.siblings .nil .nil)) (body k)
      (by simp [Context.fill,append_len,append,symbols]; omega)
      |> fun h => by
        have hn (f : Forest) : f.append .nil = f := by induction f <;> simp_all [append]
        simpa [family,Context.fill,append,hn] using h
  · exact append_at (chain_at k) (by simp [At,endpoints,symbols]) 0
  · have le (f : Forest) : f.roots ≤ f.pairs := by induction f <;> simp_all [roots,pairs]; omega
    have := le (body k)
    omega

private def tailSites := dot (pair (blocked nil) (dot (blocked nil)))
private def inner : Nat → Forest
  | 0 => dot (pair (blocked nil) (dot (blocked hairpin)))
  | k+1 => dot (pair (blocked nil) ((chain k).append (dot nil)))

def shallow : Forest := pair (blocked nil) tailSites

/-- At every chain length, R3 followed by R4' leaves a depth-one forest
whose two root arcs are siblings in the original family. -/
theorem shallow_siblings (k : Nat) :
    Reaches 1 (family k) shallow ∧ depth shallow = 1 ∧ roots shallow = 2 := by
  let c := Context.enclosed nil tailSites (.siblings nil nil)
  have hn (f : Forest) : f.append nil = f := by induction f <;> simp_all [append]
  have source : c.fill (inner k) = body k := by
    cases k <;> simp [c,Context.fill,append,hn,inner,body,chain,middle,bottom,tailSites]
  have pos : 0 < (inner k).pairs := by cases k <;> simp [inner,pairs] <;> omega
  have len : 1 ≤ (inner k).symbols.length := by cases k <;> simp [inner,symbols]
  have ed := Edit.replace c (inner k) 1 pos (by decide) len
  rw [source] at ed
  have step : Step 1 (body k) shallow :=
    ⟨ed,by unfold valid; decide,by decide⟩
  exact ⟨.cons (two_root_crop k).1 (.cons step (.refl _)),by decide,by decide⟩

private def arc (i j : Fin 9) (h : i < j := by decide) : Arc 9 := ⟨i,j,h⟩
private def target : SecondaryStructure 9 := ⟨{arc 0 2,arc 4 6},by decide,by decide⟩
private def word : Sequence 9 := fun i =>
  if i.val = 0 ∨ i.val = 6 then .A else if i.val = 2 ∨ i.val = 4 then .U else .C

theorem shallow_designable : Designable 1 shallow := by
  refine ⟨target,by decide,word,?_⟩
  apply @of_capacity 9 1 shallow.mask word target [arc 0 2,arc 0 4,arc 2 6,arc 4 6] _ (by decide) (by decide)
  exact ⟨⟨by decide,by decide⟩,by unfold OpenEnds; decide⟩

#print axioms shallow_designable
#print axioms shallow_siblings

/-- A shallow-core exclusion suffices for a negative basis result even before
the full marked expansion theorem has been established. -/
theorem no_basis_of_shallow_exclusion {θ} (E : Nat → Forest)
    (bad : ∀ d, Bad θ (E d))
    (exclude : ∀ d f, Reaches θ (E d) f → Core θ f → depth f ≤ d → False) :
    (∀ d, ∃ f, Core θ f ∧ d < depth f) ∧ ¬ ∃ F, Basis θ F := by
  have large (d) : ∃ f, Core θ f ∧ d < depth f := by
    obtain ⟨f,path,core⟩ := descends (E d) (bad d)
    exact ⟨f,core,Nat.lt_of_not_ge (exclude d f path core)⟩
  refine ⟨large,?_⟩
  rintro ⟨F,b⟩
  obtain ⟨d,h⟩ := (finite_marked_cores_iff_bounded_depth θ).mp (finite_cores_of_basis b)
  obtain ⟨f,core,lt⟩ := large d
  exact (Nat.not_lt_of_ge (h f core)) lt

#print axioms no_basis_of_shallow_exclusion
#print axioms two_root_crop
end RNA.Hairpin.Locality.Forest.BandControl
