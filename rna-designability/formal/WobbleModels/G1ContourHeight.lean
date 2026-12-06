import WobbleModels.G1Contour
namespace SixPair.Contour
open RNA BackboneGuard StackPotential

def letters (xs : List Site) : Sequence xs.length := fun i => (xs.get i).base

private theorem prefix_count (xs : List Site) (i : Fin xs.length) (x : Nucleotide) :
    countIn (letters xs) (beforeSite i) x =
    ∑ j : Fin xs.length, if j < i then (if (xs.get j).base = x then 1 else 0) else 0 := by
  unfold countIn
  apply Finset.sum_congr rfl
  intro j _
  simp only [beforeSite, Finset.mem_filter, Finset.mem_univ, true_and]
  rfl

private theorem count_succ (a : Site) (xs : List Site) (i : Fin xs.length) (x : Nucleotide) :
    countIn (letters (a :: xs)) (beforeSite i.succ) x =
    (if a.base = x then 1 else 0) + countIn (letters xs) (beforeSite i) x := by
  rw [prefix_count,prefix_count]
  change (∑ j : Fin (xs.length+1), _) = _
  rw [Fin.sum_univ_succ]
  by_cases eq : a.base = x <;> simp [eq]

private theorem height_succ (a : Site) (xs : List Site) (i : Fin xs.length) :
    siteHeight (letters (a :: xs)) i.succ = step a.base + siteHeight (letters xs) i := by
  simp only [siteHeight,count_succ]
  cases a.base <;> simp [step] <;> omega

theorem Trace.physical {xs : List Site} (t : Trace h xs q) (i : Fin xs.length) :
    (xs.get i).level = h + siteHeight (letters xs) i := by
  induction t with
  | nil => exact Fin.elim0 i
  | @cons s _ tail t ih =>
    refine Fin.cases ?_ (fun j => ?_) i
    · simp [siteHeight,prefix_count]
    · have h := ih j
      rw [height_succ]
      exact h.trans (by omega)

#print axioms Trace.physical
end SixPair.Contour
