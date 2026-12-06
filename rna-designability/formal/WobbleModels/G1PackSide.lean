import WobbleModels.G1SideCells
namespace SixPair.Lateral
open RNA Contour BackbonePath
variable {up : Bool}


def BodyPack (up : Bool) (x : Nat) (h : Int) (d : Nat) (s : Side) :=
  ∃ cs, Packed up h x d (s.render up x (zlev up h d)) cs

private def InPort (d : Nat) : Dir → Cell → Prop
  | .axial,c => d < c.d
  | .c,c => c.d = d ∧ c.role = .hair false
  | .g,c => c.d = d ∧ c.role = .hair true

private theorem ports_apart {i j : Cell} {p q : Dir} (ne : p ≠ q)
    (hi : InPort d p i) (hj : InPort d q j) : Apart i j := by
  cases p <;> cases q <;> simp_all [InPort, Apart,different] <;> omega

private theorem axial_pack {s : Side} (inner : BodyPack up x h (d+1) s) :
    ∃ cs, Packed up h x d ((Side.wrap .axial s).render up x (zlev up h d)) cs ∧
      ∀ c ∈ cs, InPort d .axial c ∨ c.role = .quiet := by
  obtain ⟨mid,hm⟩ := inner
  let l := Cell.au d up
  let r := Cell.au (d+1) (!up)
  have pl := single (x := x) (h := h) (up := up) l trivial (Nat.le_refl _)
  have pr := single (x := x) (h := h) (up := up) r trivial (Nat.le_succ d)
  have combined := (pl.append (hm.lowerTo (Nat.le_succ d)) (by
    intro i hi j _
    obtain rfl := List.mem_singleton.mp hi
    exact Or.inr trivial)).append pr (by
      intro i _ j hj
      obtain rfl := List.mem_singleton.mp hj
      cases i <;> exact Or.inr trivial)
  refine ⟨[l] ++ mid ++ [r],?_,?_⟩
  · have eq : ((Side.wrap .axial s).render up x (zlev up h d)) =
        l.word up h x ++ s.render up x (zlev up h (d+1)) ++ r.word up h x := by
      simp only [Side.render,zlev_next]
      cases up <;> rfl
    rw [eq]
    exact combined
  · intro c hc
    rcases List.mem_append.mp hc with hc | hc
    · rcases List.mem_append.mp hc with hc | hc
      · obtain rfl := List.mem_singleton.mp hc; exact Or.inr rfl
      · exact Or.inl (hm.lower _ hc)
    · obtain rfl := List.mem_singleton.mp hc; exact Or.inr rfl

private theorem body_child {t : Contour.DTree} {s : Side} (r : Realizes up p t s)
    (pure : p = .axial ∨ wt t.erase = 0) (clear : DTree.clear t)
    (inner : BodyPack up x h (d+1) s) :
    ∃ cs, Packed up h x d ((Side.wrap (port p) s).render up x (zlev up h d)) cs ∧
      ∀ c ∈ cs, InPort d p c ∨ c.role = .quiet := by
  cases p with
  | axial => exact axial_pack inner
  | c =>
    let k := zlev up h d
    let a := Cell.hair d false (s.render up x k)
    have safe : Cell.safe up h a := branchfree_body r (pure.resolve_left (by decide)) clear
    exact ⟨[a],by simpa [a,k,Side.render,Cell.word,stride,port,enter,step] using
      (single (x := x) a safe (Nat.le_refl d)),by simpa [a,InPort,Cell.d,Cell.role]⟩
  | g =>
    let k := zlev up h d
    let a := Cell.hair d true (s.render up x k)
    have safe : Cell.safe up h a := branchfree_body r (pure.resolve_left (by decide)) clear
    exact ⟨[a],by simpa [a,k,Side.render,Cell.word,stride,port,enter,step] using
      (single (x := x) a safe (Nat.le_refl d)),by simpa [a,InPort,Cell.d,Cell.role]⟩

private theorem independent {a b : Cell} {p q : Dir} (ne : p ≠ q)
    (ha : InPort d p a ∨ a.role = .quiet) (hb : InPort d q b ∨ b.role = .quiet) : Apart a b := by
  rcases ha with ha | ha <;> rcases hb with hb | hb
  · exact ports_apart ne ha hb
  · exact Or.inr (by rw [hb]; cases a.role <;> trivial)
  · exact Or.inr (by rw [ha]; trivial)
  · exact Or.inr (by rw [ha]; trivial)

private theorem withDots {c : Cell} (hc : InPort d .axial c ∨ c.role = .quiet) :
    Apart (.dot d) c ∧ Apart c (.dot d) := by
  rcases hc with h | h
  · exact ⟨Or.inl (Nat.ne_of_lt h),Or.inl (Nat.ne_of_gt h)⟩
  · exact ⟨Or.inr (by rw [h]; trivial),Or.inr (by rw [h]; trivial)⟩

/-- Every protected, labeled small side flattens into physically disjoint
horizontal hairs. Each depth has at most one of each GC orientation, and
any exposed axial dot is at a different depth from every guard. -/
theorem pack_side {t : Contour.DTree} {s : Side} (r : Realizes up p t s)
    (clean : DTree.protectedFaces t) (x : Nat) (h : Int) (d : Nat) :
    BodyPack up x h d s := by
  induction r generalizing d with
  | tip => exact ⟨_,dot_pack _ _ _ _ _⟩
  | @one p a body l rr ok child ih =>
    obtain ⟨mid,hm,sm⟩ := axial_pack (ih clean (d+1))
    have L := dot_pack l up h x d
    have R := dot_pack rr up h x d
    refine ⟨_,L.append (hm.append R ?_) ?_⟩
    · intro i hi j hj
      obtain rfl := (List.mem_replicate.mp hj).2
      exact (withDots (sm _ hi)).2
    · intro i hi j hj
      obtain rfl := (List.mem_replicate.mp hi).2
      rcases List.mem_append.mp hj with hm | hr
      · exact (withDots (sm _ hm)).1
      · obtain rfl := (List.mem_replicate.mp hr).2; exact Or.inr trivial
  | two ok pa pb ca cb ia ib =>
    obtain ⟨⟨rfl,rfl,rfl⟩,cla,clb,ga,gb⟩ := clean
    obtain ⟨a,ha,sa⟩ := body_child ca pa cla (ia ga (d+1))
    obtain ⟨b,hb,sb⟩ := body_child cb pb clb (ib gb (d+1))
    have ne := (List.pairwise_cons.mp (List.pairwise_cons.mp ok).2).1 _ (List.mem_singleton_self _)
    have merged := ha.append hb (fun i hi j hj => independent (fun eq => ne (congrArg (fun t => enter up (port t)) eq)) (sa i hi) (sb j hj))
    exact ⟨_,by simpa only [Side.render,dots,List.nil_append,List.append_nil] using merged⟩
  | three ok pa pb pc ca cb cc ia ib ic =>
    obtain ⟨⟨rfl,rfl,rfl,rfl⟩,cla,clb,clc,ga,gb,gc⟩ := clean
    obtain ⟨a,ha,sa⟩ := body_child ca pa cla (ia ga (d+1))
    obtain ⟨b,hb,sb⟩ := body_child cb pb clb (ib gb (d+1))
    obtain ⟨c,hc,sc⟩ := body_child cc pc clc (ic gc (d+1))
    have distinct := List.pairwise_cons.mp (List.pairwise_cons.mp ok).2
    have ab := distinct.1 _ (List.mem_cons_self ..)
    have ac := distinct.1 _ (List.mem_cons_of_mem _ (List.mem_singleton_self _))
    have bc := (List.pairwise_cons.mp distinct.2).1 _ (List.mem_singleton_self _)
    have tail := hb.append hc (fun i hi j hj => independent (fun eq => bc (congrArg (fun t => enter up (port t)) eq)) (sb i hi) (sc j hj))
    have merged := ha.append tail (by
      intro i hi j hj
      rcases List.mem_append.mp hj with hj | hj
      · exact independent (fun eq => ab (congrArg (fun t => enter up (port t)) eq)) (sa i hi) (sb j hj)
      · exact independent (fun eq => ac (congrArg (fun t => enter up (port t)) eq)) (sa i hi) (sc j hj))
    exact ⟨_,by simpa only [Side.render,dots,List.nil_append,List.append_nil,List.append_assoc] using merged⟩

theorem pack_attachment {t : Contour.DTree} {s : Side} (r : Realizes up p t s)
    (clean : DTree.protectedFaces t) (x : Nat) (h : Int) :
    ∃ cs, Packed up h x 0 ((Side.wrap .axial s).render up x h) cs := by
  obtain ⟨cs,ok,_⟩ := axial_pack (d := 0) (pack_side r clean x h 1)
  exact ⟨cs,by simpa [zlev] using ok⟩

#print axioms pack_attachment
#print axioms pack_side
end SixPair.Lateral
