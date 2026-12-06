import IsolatedPairs.Exchange
open RNA IsolatedPositive
namespace RivalList
variable {n : Nat}

def safe (xs : List (Arc n)) : Bool :=
  xs.all fun a => xs.all fun b => a == b || apart a b

def make (xs : List (Arc n)) (ok : safe xs = true) : SecondaryStructure n where
  arcs := xs.toFinset
  isPartialMatching := by
    intro a ha b hb shared
    have both := List.all_eq_true.mp (List.all_eq_true.mp ok a (List.mem_toFinset.mp ha)) b (List.mem_toFinset.mp hb)
    by_contra diff
    have sep : apart a b = true := by simpa [diff] using both
    exact (apart_safe sep).1 shared
  isNoncrossing := by
    intro a ha b hb
    by_cases same : a=b
    · subst b; exact Arc.not_crosses_self a
    · have both := List.all_eq_true.mp (List.all_eq_true.mp ok a (List.mem_toFinset.mp ha)) b (List.mem_toFinset.mp hb)
      exact (apart_safe (by simpa [same] using both : apart a b = true)).2

theorem ban {T : SecondaryStructure n} {w : Sequence n} (design : UniqueDesigns w T)
    (xs : List (Arc n)) (ok : safe xs = true)
    (used : (make xs ok).arcs.Nonempty) (off : Disjoint (make xs ok).arcs T.arcs)
    (enough : (Exchange.neighbors T (make xs ok)).card ≤ pairCount (make xs ok)) :
    ¬ (∀ a ∈ xs, Compatible (w a.left) (w a.right)) := by
  intro fits
  have hall := ((Exchange.strictHall_iff _ _).mp design).2 (make xs ok) used off
    (fun a h => fits a (List.mem_toFinset.mp h))
  omega

end RivalList
