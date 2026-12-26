import HairpinMinimum.NativeShallow
import HairpinMinimum.PlainDepthOne
namespace RNA.Hairpin.Locality.Forest

/-- At every positive threshold some ordinary bad input escapes every
bad motif of a prescribed maximum nesting depth under the fixed edits. -/
theorem plain_depth_witness (q : Nat) (hq : 0<q) (D : Nat) :
    ∃ f, Plain f ∧ Bad q f ∧
      ∀ z, Reaches q f z → valid q z → depth z ≤ D → z.Designable q := by
  cases q with
  | zero => omega
  | succ q =>
    cases q with
    | zero => exact BandControl.plain_witness D
    | succ t =>
      simpa only [show t+1+1=2+t by omega] using Windows.Native.large_witness t D

theorem plain_no_finite_forbidden_cover (q : Nat) (hq : 0<q) (F : Finset Forest)
    (bad : ∀ z ∈ F, Bad q z) : ∃ f, Plain f ∧ Bad q f ∧ ∀ z ∈ F, ¬ Reaches q f z := by
  obtain ⟨f,plain,h,shallow⟩ := plain_depth_witness q hq (F.sup depth)
  exact ⟨f,plain,h,fun z hz path => (bad z hz).2.2 (shallow z path (bad z hz).1 (Finset.le_sup hz))⟩

private theorem valid_end {q f z} (p : Reaches q f z) (v : valid q f) : valid q z := by
  induction p with
  | refl => exact v
  | cons step _ ih => exact ih step.2.1

/-- A finite list of ordinary patterns cannot characterize the bad ordinary
inputs, even without imposing intrinsic badness on the list in advance. -/
theorem no_plain_basis (q : Nat) (hq : 0<q) :
    ¬ ∃ F : Finset Forest, (∀ z ∈ F, Plain z) ∧
      ∀ f, Plain f → valid q f → (Bad q f ↔ ∃ z ∈ F, Reaches q f z) := by
  rintro ⟨F,plainList,iff⟩
  obtain ⟨f,p,b,sh⟩ := plain_depth_witness q hq (F.sup depth)
  obtain ⟨z,hz,path⟩ := (iff f p b.1).mp b
  have v := valid_end path b.1
  have bad := (iff z (plainList z hz) v).mpr ⟨z,hz,.refl _⟩
  exact bad.2.2 (sh z path v (Finset.le_sup hz))

theorem deep_core_from_plain (q : Nat) (hq : 0<q) (D : Nat) :
    ∃ f z, Plain f ∧ Bad q f ∧ Reaches q f z ∧ Core q z ∧ D<depth z := by
  obtain ⟨f,p,b,sh⟩ := plain_depth_witness q hq D
  obtain ⟨z,path,core⟩ := descends f b
  exact ⟨f,z,p,b,path,core,lt_of_not_ge (fun le => core.1.2.2 (sh z path core.1.1 le))⟩

/-- Minimal among plain bad reductions for the same occurrence relation.
Intermediate reductions may be marked. -/
def PlainCore (q : Nat) (f : Forest) :=
  Plain f ∧ Bad q f ∧ ∀ z, Reaches q f z → Plain z → Bad q z → z=f

private theorem join_paths {q f z y} (p : Reaches q f z) (r : Reaches q z y) : Reaches q f y := by
  induction p with
  | refl => exact r
  | cons step _ ih => exact .cons step (ih r)

private theorem rank_path {q f z} (p : Reaches q f z) : z=f ∨ z.rank<f.rank := by
  induction p with
  | refl => exact .inl rfl
  | cons step _ ih =>
    have dec := edit_decreases step.1
    rcases ih with rfl|lt
    · exact .inr dec
    · exact .inr (lt_trans lt dec)

private theorem descend_plain {q} (f : Forest) (pf : Plain f) (b : Bad q f) :
    ∃ z, Reaches q f z ∧ PlainCore q z := by
  classical
  by_cases done : ∀ z, Reaches q f z → Plain z → Bad q z → z=f
  · exact ⟨f,.refl _,pf,b,done⟩
  push Not at done
  obtain ⟨z,path,pz,bz,ne⟩ := done
  obtain ⟨y,tail,core⟩ := descend_plain z pz bz
  exact ⟨y,join_paths path tail,core⟩
termination_by f.rank
decreasing_by exact (rank_path path).resolve_left ne

theorem deep_plain_core (q : Nat) (hq : 0<q) (D : Nat) :
    ∃ z, PlainCore q z ∧ D<depth z := by
  obtain ⟨f,p,b,sh⟩ := plain_depth_witness q hq D
  obtain ⟨z,path,core⟩ := descend_plain f p b
  exact ⟨z,core,lt_of_not_ge (fun le => core.2.1.2.2 (sh z path core.2.1.1 le))⟩

#print axioms deep_plain_core
#print axioms plain_depth_witness
#print axioms plain_no_finite_forbidden_cover
#print axioms no_plain_basis
#print axioms deep_core_from_plain
end RNA.Hairpin.Locality.Forest
