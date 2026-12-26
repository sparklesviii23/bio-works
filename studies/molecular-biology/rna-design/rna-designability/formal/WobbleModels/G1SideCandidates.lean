import WobbleModels.G1SideLayout
namespace SixPair.Lateral
open RNA Contour
variable {up : Bool}


private def opening (g : Bool) : Nucleotide := if g then .G else .C

private theorem hair_at {body : List Site} :
    At ((Cell.hair d b body).word up h x) o j s ↔
      (o = j ∧ atom x (zlev up h d) (opening b) = s) ∨
      At body (o+1) j s ∨
      (o+body.length+1 = j ∧ atom x (zlev up h d) (opening b).comp = s) := by
  change At (([_] ++ body) ++ [_]) _ _ _ ↔ _
  rw [at_cat,at_cat,at_one,at_one]
  simp [opening,List.length_append,or_assoc,Nat.add_comm,Nat.add_left_comm,Nat.add_assoc]

private theorem at_hair_G {body : List Site} (safe : (Cell.hair d b body).safe up h)
    (pos : At ((Cell.hair d b body).word up h x) o j s) (g : s.base = .G) :
    j = (guardAt o d b body).g ∧ s.level = zlev up h d := by
  rcases hair_at.mp pos with ⟨rfl,rfl⟩ | inner | ⟨rfl,rfl⟩
  · cases b <;> simp_all [Guard.g,guardAt,atom,opening]
  · obtain ⟨i,_,rfl⟩ := inner
    exact ((safe _ (List.get_mem _ _)).1 g).elim
  · cases b <;> simp_all [Guard.g,guardAt,atom,opening,Nucleotide.comp]

private theorem at_hair_C {body : List Site} (safe : (Cell.hair d b body).safe up h)
    (pos : At ((Cell.hair d b body).word up h x) o j s) (c : s.base = .C) :
    (j = (guardAt o d b body).c ∧ s.level = zlev up h d) ∨
    ((guardAt o d b body).inside j ∧ deeper up (zlev up h d) s.level) := by
  rcases hair_at.mp pos with ⟨rfl,rfl⟩ | inner | ⟨rfl,rfl⟩
  · left; cases b <;> simp_all [Guard.c,guardAt,atom,opening]
  · obtain ⟨i,eq,rfl⟩ := inner
    exact Or.inr ⟨by change o < j ∧ j < o+body.length+1; omega,(safe _ (List.get_mem _ _)).2 c⟩
  · left; cases b <;> simp_all [Guard.c,guardAt,atom,opening,Nucleotide.comp]

def guardList (up : Bool) (h : Int) (x o : Nat) (cs : List Cell) :=
  (layout up h x o cs).filterMap Place.maybe

private theorem cell_mem {cs : List Cell} {p : Place} (m : p ∈ layout up h x o cs) : p.cell ∈ cs := by
  rw [← layout_cells cs up h x o]
  exact List.mem_map.mpr ⟨p,m,rfl⟩

theorem locate_G {cs : List Cell} (safe : ∀ c ∈ cs, c.safe up h)
    (pos : At (emit up h x cs) o j s) (g : s.base = .G) :
    ∃ a ∈ guardList up h x o cs, j = a.g ∧ s.level = zlev up h a.depth := by
  obtain ⟨⟨k,c⟩,m,p⟩ := At.locate.mp pos
  cases c with
  | au d b =>
    obtain ⟨_,rfl⟩ := at_one.mp p
    cases b <;> contradiction
  | dot d =>
    obtain ⟨_,rfl⟩ := at_one.mp p; contradiction
  | hair d b body =>
    exact ⟨_,guard_mem.mpr ⟨k,d,b,body,m,rfl⟩,at_hair_G (safe _ (cell_mem m)) p g⟩

theorem locate_C {cs : List Cell} (safe : ∀ c ∈ cs, c.safe up h)
    (ord : cs.Pairwise Apart) {a : Guard} (ga : a ∈ guardList up h x o cs)
    (pos : At (emit up h x cs) o j s) (c : s.base = .C) (eq : s.level = zlev up h a.depth) :
    (∃ b ∈ guardList up h x o cs, b.depth = a.depth ∧ j = b.c) ∨
    ∃ b ∈ guardList up h x o cs, b.depth < a.depth ∧ b.inside j := by
  obtain ⟨⟨k,cell⟩,m,p⟩ := At.locate.mp pos
  cases cell with
  | au d b =>
    obtain ⟨_,rfl⟩ := at_one.mp p
    cases b <;> contradiction
  | dot d =>
    obtain ⟨_,rfl⟩ := at_one.mp p
    exact ((dot_excludes_guard ord m ga) ((zlev_inj up h).mp eq)).elim
  | hair d b body =>
    let q := guardAt k d b body
    have mem : q ∈ guardList up h x o cs := guard_mem.mpr ⟨k,d,b,body,m,rfl⟩
    rcases at_hair_C (safe _ (cell_mem m)) p c with ⟨jpos,lev⟩ | ⟨inside,deep⟩
    · exact Or.inl ⟨q,mem,(zlev_inj up h).mp (lev.symm.trans eq),jpos⟩
    · rw [eq] at deep
      exact Or.inr ⟨q,mem,(zlev_lt up h).mp deep,inside⟩

theorem guard_G {cs : List Cell} (ga : a ∈ guardList up h x o cs) :
    At (emit up h x cs) o a.g (atom x (zlev up h a.depth) .G) := by
  obtain ⟨k,d,b,body,m,rfl⟩ := guard_mem.mp ga
  apply At.locate.mpr
  refine ⟨_,m,hair_at.mpr ?_⟩
  cases b <;> simp [guardAt,Guard.g,opening,Nucleotide.comp]

/-- Every physical G in a packed side has the same partner in all saturated
equal-height matchings that keep its partner inside this occurrence of the
side. No assumption restricts other pairs in the ambient structure. -/
def Internal (xs : List Site) (o : Nat) (R : SecondaryStructure n) :=
  ∀ j s, At xs o j s → s.base = .G →
    ∃ k t, Joined R j k ∧ At xs o k t ∧ t.base = .C ∧ t.level = s.level

theorem packed_forced {cs : List Cell} {xs : List Site} (pack : Packed up h x d xs cs)
    (keep : Internal xs o R) :
    ∀ a ∈ guardList up h x o cs, Joined R a.g a.c := by
  apply force_guards _ (layout_order pack.order _ _ _ _)
  · intro a ha
    obtain ⟨k,_,pair,_⟩ := keep _ _ (pack.word ▸ guard_G ha) rfl
    exact ⟨k,pair⟩
  · intro a ha k pair
    obtain ⟨q,t,m,p,c,eq⟩ := keep _ _ (pack.word ▸ guard_G ha) rfl
    have same := pair.unique m
    subst q
    exact locate_C pack.safe pack.order ha (pack.word ▸ p) c eq

theorem packed_consensus {cs : List Cell} {xs : List Site} (pack : Packed up h x d xs cs)
    (a : Internal xs o R) (b : Internal xs o T)
    (pos : At xs o j s) (g : s.base = .G) (p : Joined R j k) : Joined T j k := by
  obtain ⟨guard,hit,rfl,_⟩ := locate_G pack.safe (pack.word ▸ pos) g
  have lock := packed_forced pack a _ hit
  have eq := p.unique lock
  exact eq ▸ packed_forced pack b _ hit

#print axioms packed_consensus
end SixPair.Lateral
