import WobbleModels.G1TrackReadout
import WobbleModels.G1FaceMultiplicity
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour
variable {V S : Type}

def portsAtRoot : Grove V S → List S
  | .nil => []
  | .dot _ t => portsAtRoot t
  | .edge _ i _ _ t => i :: portsAtRoot t

def faceRowsOf : Grove V S → List (V × List S)
  | .nil => []
  | .dot _ t => faceRowsOf t
  | .edge q _ j b t => (q,j :: portsAtRoot b) :: (faceRowsOf b ++ faceRowsOf t)

def table (p : V) (t : Grove V S) := (p,portsAtRoot t) :: faceRowsOf t

theorem row_keys (t : Grove V S) : ((faceRowsOf t).map Prod.fst : Multiset V) = t.vertices := by
  induction t <;> simp [faceRowsOf,vertices,Multiset.singleton_add,← Multiset.cons_coe,← Multiset.coe_add, *]

theorem port_in_table (p : V) (t : Grove V S)
    {q u : V} {i j : S} (m : Mark.port q i u j ∈ t.marks p) : ∃ ls, (q,ls) ∈ table p t ∧ i ∈ ls := by
  induction t generalizing p with
  | nil => simp [marks] at m
  | dot k t ih =>
    apply ih p
    simpa [marks] using m
  | edge a l r b t ib it =>
    simp only [marks,Multiset.mem_add,Multiset.mem_singleton,Mark.port.injEq] at m
    rcases m with (((⟨rfl,rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl,rfl⟩) | mb) | mt)
    · exact ⟨_,List.mem_cons_self,List.mem_cons_self⟩
    · exact ⟨_,List.mem_cons_of_mem _ List.mem_cons_self,List.mem_cons_self⟩
    · obtain ⟨ls,mem,inRow⟩ := ib a mb
      rcases List.mem_cons.mp mem with eq | mid
      · cases eq; exact ⟨_,List.mem_cons_of_mem _ List.mem_cons_self,List.mem_cons_of_mem _ inRow⟩
      · exact ⟨_,by simp [table,faceRowsOf,mid],inRow⟩
    · obtain ⟨ls,mem,inRow⟩ := it p mt
      rcases List.mem_cons.mp mem with eq | later
      · cases eq; exact ⟨_,List.mem_cons_self,List.mem_cons_of_mem _ inRow⟩
      · exact ⟨_,by simp [table,faceRowsOf,later],inRow⟩

theorem BodyOK.length_eq {t : Grove V S} {bs ps : List Nucleotide} (ok : BodyOK t bs ps) : t.trace.length = bs.length := by
  induction ok <;> simp [Child.wrap,trace, *] <;> omega

/-- Conditions on original site labels obtained by reading a typed grove word. -/
structure SoundBody (t : Grove V S) (label : S → Nucleotide) (ps : List Nucleotide) : Prop where
  root : (portsAtRoot t).map label = ps
  rows : ∀ a ∈ faceRowsOf t, (a.2.map label).Nodup
  dots : ∀ p q i, Mark.dot q i ∈ t.marks p → label i = .C
  wc : ∀ p q i u j, Mark.port q i u j ∈ t.marks p → label j = (label i).comp

theorem BodyOK.sound {t : Grove V S} {bs ps : List Nucleotide} (ok : BodyOK t bs ps)
    (label : S → Nucleotide) (read : t.trace.map label = bs) : SoundBody t label ps := by
  induction ok with
  | nil => exact ⟨rfl,by simp [faceRowsOf],by simp [marks],by simp [marks]⟩
  | dot i h ih =>
    obtain ⟨hi,rest⟩ := List.cons.inj read
    have old := ih rest
    refine ⟨old.root,old.rows,?_,?_⟩
    · intro p q j m
      simp only [marks,Multiset.mem_add,Multiset.mem_singleton,Mark.dot.injEq] at m
      rcases m with ⟨rfl,rfl⟩ | m
      · exact hi
      · exact old.dots _ _ _ m
    · intro p q j u k m
      apply old.wc p q j u k
      simpa [marks] using m
  | @edge a base t inside outgoing rest ps body nd next ib it =>
    simp only [Child.wrap,trace,List.map_append,List.map_cons,List.singleton_append,List.cons_append,
      List.append_assoc,List.cons.injEq,List.nil_append] at read
    obtain ⟨hl,mid⟩ := read
    have len : (a.body.trace.map label).length = inside.length := by simpa using body.length_eq
    have eq := List.append_inj mid len
    obtain ⟨hr,ht⟩ := List.cons.inj eq.2
    have b := ib eq.1
    have r := it ht
    refine ⟨by simp [Child.wrap,portsAtRoot,hl,r.root],?_,?_,?_⟩
    · intro row mem
      rcases List.mem_cons.mp mem with e | e
      · cases e; simpa [hr,b.root] using nd
      · rcases List.mem_append.mp e with m | m
        · exact b.rows _ m
        · exact r.rows _ m
    · intro p q i mem
      simp [Child.wrap,marks] at mem
      rcases mem with m | m
      · exact b.dots _ _ _ m
      · exact r.dots _ _ _ m
    · intro p q i u j mem
      simp only [Child.wrap,marks,Multiset.mem_add,Multiset.mem_singleton,Mark.port.injEq] at mem
      rcases mem with (((⟨rfl,rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl,rfl⟩) | m) | m)
      · simp [hl,hr]
      · rw [hl,hr]; cases base <;> rfl
      · exact b.wc _ _ _ _ _ m
      · exact r.wc _ _ _ _ _ m

theorem table_injective {t : Grove V S} {ps : List Nucleotide} {label : S → Nucleotide}
    (ok : SoundBody t label ps) (distinct : ps.Nodup) (p : V)
    (inv : ({p} + t.vertices).Nodup)
    {q u v : V} {i j k l : S} (m : Mark.port q i u j ∈ t.marks p)
    (n : Mark.port q k v l ∈ t.marks p) (e : label i = label k) : i = k := by
  obtain ⟨xs,hx,hi⟩ := port_in_table p t m
  obtain ⟨ys,hy,hk⟩ := port_in_table p t n
  have keys : ((table p t).map Prod.fst).Nodup := by
    change (p :: (faceRowsOf t).map Prod.fst).Nodup
    change (p ::ₘ (((faceRowsOf t).map Prod.fst : List V) : Multiset V)).Nodup
    simpa only [row_keys,Multiset.singleton_add] using inv
  have eq : (q,xs) = (q,ys) := List.inj_on_of_nodup_map keys hx hy rfl
  cases eq
  have unique : (xs.map label).Nodup := by
    rcases List.mem_cons.mp hx with same | inner
    · cases same; simpa only [ok.root] using distinct
    · exact ok.rows _ inner
  exact List.inj_on_of_nodup_map unique hi hk e

#print axioms table_injective
#print axioms BodyOK.sound
end SixPair.Planted
