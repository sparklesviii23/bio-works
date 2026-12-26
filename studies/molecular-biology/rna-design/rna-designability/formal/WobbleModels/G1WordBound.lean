import WobbleModels.IntervalSplit
namespace SixPair.WordBound
open IntervalSplit RNA WeightedGap

variable {n : Nat}
def gain (T : SecondaryStructure n) (e : Arc n) := (n+1) + if e ∈ T.arcs then 0 else 1

theorem upper (ok : Arc n → Prop) (cost : Arc n → Nat) (u : Nat → Nat → Nat)
    (skip : ∀ i j, i<j → j≤n → u (i+1) j ≤ u i j)
    (split : ∀ e : Arc n, ∀ j, e.right.val<j → j≤n → ok e →
      cost e + (u (e.left.val+1) e.right.val + u (e.right.val+1) j) ≤ u e.left.val j)
    {l r v : Nat} (hr : r≤n) (hit : Attains ok cost l r v) : v ≤ u l r := by
  generalize he : r-l=d
  induction d using Nat.strong_induction_on generalizing l r v with
  | h d ih =>
    rcases (step ok cost l r v).mp hit with rfl|⟨lt,sub⟩|⟨e,hl,hk,allow,x,y,hx,hy,rfl⟩
    · exact Nat.zero_le _
    · exact le_trans (ih _ (by omega) hr sub rfl) (skip _ _ lt hr)
    · have ord : e.left.val<e.right.val := e.ordered
      have xx := ih _ (show e.right.val-(l+1)<d by omega) (by omega) hx rfl
      have yy := ih _ (show r-(e.right.val+1)<d by omega) hr hy rfl
      have h := split e r hk hr allow
      rw [hl] at h
      omega

def allowed (w : Sequence n) (e : Arc n) := 0 < edge w e

theorem gives_design (T : SecondaryStructure n) (w : Sequence n) (leg : legal w T)
    (bound : ∀ v, Attains (allowed w) (gain T) 0 n v → v ≤ T.arcs.card*(n+1)) :
    Designs w T := by
  refine ⟨leg,?_⟩
  intro R lr ne
  by_contra! h
  have outside : ∃ e ∈ R.arcs, e ∉ T.arcs := by
    by_contra! contained
    exact ne (SecondaryStructure.ext (Finset.eq_of_subset_of_card_le contained h))
  have attain : Attains (allowed w) (gain T) 0 n (∑ e ∈ R.arcs, gain T e) :=
    ⟨R.arcs,⟨R.isPartialMatching,R.isNoncrossing,fun e he =>
      ⟨⟨Nat.zero_le _,e.right.isLt⟩,lr e he⟩⟩,rfl⟩
  have cap := bound _ attain
  obtain ⟨e,he,other⟩ := outside
  have one : 0 < (R.arcs.filter (fun a => a ∉ T.arcs)).card :=
    Finset.card_pos.mpr ⟨e,Finset.mem_filter.mpr ⟨he,other⟩⟩
  have eq : (∑ e ∈ R.arcs, gain T e) = R.arcs.card*(n+1)+(R.arcs.filter (fun a => a ∉ T.arcs)).card := by
    simp [gain,Finset.sum_add_distrib,Finset.card_filter,ite_not]
  rw [eq] at cap
  have := Nat.mul_le_mul_right (n+1) h
  omega

end SixPair.WordBound
