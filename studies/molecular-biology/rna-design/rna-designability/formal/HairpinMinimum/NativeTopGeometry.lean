import HairpinMinimum.NativeCut
namespace RNA.Hairpin.Locality.NativeTop
abbrev Len (d : Nat) := 9*d+13
def spacing (r : Nat) := 8*(r/3) + 2*(r%3) + (r%3+1)/2
def position (d i : Nat) := if i < 3 then 3*i else if i < cut d then i+5
  else d+12+spacing (i-cut d)

private theorem pos_inc (d) : StrictMono (position d) := by
  apply strictMono_nat_of_lt_succ
  intro i
  simp only [position,spacing,cut]
  split_ifs <;> omega
def embed (d : Nat) : Fin (size d) ↪o Fin (Len d) :=
  OrderEmbedding.ofStrictMono (fun i => ⟨position d i,by
    have := i.isLt; unfold size at this; unfold position spacing cut Len; split_ifs <;> omega⟩)
    (fun _ _ h => pos_inc d h)

abbrev Count (d : Nat) := 2*d+2
def left (d k : Nat) := if k<2 then k else if k<d+2 then k+1 else cut d+3*(k-d-2)
def right (d k : Nat) := if k=0 then size d-1 else if k=1 then 2 else
  if k<d+2 then cut d+3*(d+1-k)+2 else cut d+3*(k-d-2)+1
def arc (d) (i : Fin (Count d)) : Arc (size d) :=
  have b : i.val < 2*d+2 := i.isLt
  ⟨⟨left d i,by unfold left cut size; split_ifs <;> omega⟩,
   ⟨right d i,by unfold right cut size; split_ifs <;> omega⟩,
   by simp only [Fin.lt_def,left,right,cut,size]; split_ifs <;> omega⟩

private theorem left_inj (d) : Function.Injective (fun i : Fin (Count d) => left d i) := by
  intro i j h
  apply Fin.ext
  dsimp only [left,cut] at h
  split_ifs at h <;> omega

def compressed (d) : SecondaryStructure (size d) where
  arcs := Finset.univ.image (arc d)
  isPartialMatching := by
    rintro a ha b hb ⟨p,hp,hq⟩
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    have bi : i.val < 2*d+2 := i.isLt
    have bj : j.val < 2*d+2 := j.isLt
    apply congrArg (arc d)
    apply Fin.ext
    rcases hp with h|h <;> rcases hq with g|g <;> have eq := congrArg Fin.val (h.symm.trans g) <;>
      dsimp only [arc,left,right,cut,size] at eq <;> split_ifs at eq <;> omega
  isNoncrossing := by
    intro a ha b hb
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    have bi : i.val < 2*d+2 := i.isLt
    have bj : j.val < 2*d+2 := j.isLt
    simp only [Arc.Crosses,Fin.lt_def,arc,left,right,cut,size]
    split_ifs <;> omega

def target (d : Nat) := (compressed d).mapOrderEmbedding (embed d)

theorem score (d) : pairCount (compressed d) = Count d := by
  change (Finset.univ.image (arc d)).card = _
  rw [Finset.card_image_of_injective]
  · simp
  · intro i j h
    exact left_inj d (congrArg (fun a : Arc (size d) => a.left.val) h)

def active (d : Nat) (i : Fin (size d)) : Nucleotide := if sign d i = 0 then .U else .A
noncomputable def word (d : Nat) : Sequence (Len d) := Function.extend (embed d) (active d) (fun _ => .C)

theorem agrees (d i) : word d (embed d i) = active d i :=
  congrFun (Function.extend_comp (embed d).injective (active d) (fun _ => .C)) i

theorem noG (d i) : word d i ≠ .G := by
  classical
  unfold word Function.extend
  split
  · unfold active; split <;> decide
  · exact (by decide : Nucleotide.C ≠ .G)

private theorem edge_labels (d) (i : Fin (Count d)) :
    sign d (left d i) ≠ sign d (right d i) := by
  have bi : i.val < 2*d+2 := i.isLt
  unfold Count at *
  simp only [left,right]
  split_ifs <;> simp only [sign,run,cut,size] <;> split_ifs <;> first | contradiction | omega

private theorem edge_span (d) (i : Fin (Count d)) :
    position d (left d i)+2 < position d (right d i) := by
  have bi : i.val < 2*d+2 := i.isLt
  unfold Count at *
  simp only [left,right]
  split_ifs <;> simp only [position,spacing,cut,size] <;> split_ifs <;> omega

theorem legal (d) : AdmissibleWord 2 (word d) (target d) := by
  have edges (a) (ha : a ∈ (target d).arcs) :
      a.left.val+2 < a.right.val ∧ Compatible (word d a.left) (word d a.right) := by
    obtain ⟨b,hb,rfl⟩ := ((compressed d).mem_mapOrderEmbedding_iff (embed d) a).mp ha
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hb
    refine ⟨edge_span d i,?_⟩
    change Compatible (word d (embed d (arc d i).left)) (word d (embed d (arc d i).right))
    rw [agrees,agrees]
    have h := edge_labels d i
    have small (k) : sign d k < 2 := by unfold sign; split_ifs <;> omega
    have l := small (left d i)
    have r := small (right d i)
    dsimp only [active,arc]
    split_ifs <;> first | decide | omega
  exact ⟨fun a h => (edges a h).1,fun a h => (edges a h).2⟩

end RNA.Hairpin.Locality.NativeTop
