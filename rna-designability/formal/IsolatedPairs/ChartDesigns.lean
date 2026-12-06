import IsolatedPairs.ChainCharts
import IsolatedPairs.WalkMarks
open RNA RegularFold WalkMatching PeriodicSites
namespace ChartDesigns

variable {n m q : Nat} {G : List (Edge q)} {s : Int}

def ArcCodes (l r : Edge q) : Prop := fits l r ∧ l.mark = 1 ∧ r.mark = 2

instance (l r : Edge q) : Decidable (ArcCodes l r) := by unfold ArcCodes; infer_instance

private theorem from_slots {I : Type} [Fintype I] (W : Walk G n) (e : Fin m ↪o Fin n)
    (T : SecondaryStructure m) (enum : I → Arc m)
    (arcs : T.arcs = Finset.univ.image enum)
    (codes : ∀ i, (W.edge (e i)).base < 4)
    (arcData : ∀ k, ArcCodes (W.edge (e (enum k).left)) (W.edge (e (enum k).right)))
    (marks : W.marked = 2*pairCount T)
    (balance : s * (pairCount T : Int) + W.prefixCharge n - W.prefixCharge 0 = 0)
    (positive : 0 < s)
    (cap : ∀ {w : V}, Fold G s (W.vertex 0) (W.vertex n) w → w.1 < 0 ∨ w = (0,false)) :
    Designable T := by
  have data (a : Arc m) (ha : a ∈ T.arcs) : ArcCodes (W.edge (e a.left)) (W.edge (e a.right)) := by
    rw [arcs] at ha
    obtain ⟨k,_,rfl⟩ := Finset.mem_image.mp ha
    exact arcData k
  refine designs_from_marked_count W e T codes (fun a ha => (data a ha).1) ?_ marks balance positive cap
  intro b hb
  obtain ⟨a,ha,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e T b).mp hb
  exact (data a ha).2

private theorem left_residue (i d : Nat) (hd : d < 5) : (5*i+d)%10 = 5*(i%2)+d := by
  have := Nat.mod_add_div i 2
  omega

private theorem right_residue (m i d : Nat) (hi : i < 2*m) (hd : d < 2) :
    (6*m-1-3*i-2*d)%6 = 5-3*(i%2)-2*d := by
  have := Nat.mod_add_div i 2
  omega

namespace Suffix
open PeriodicWalks.Suffix
local notation "G" => PeriodTables.Suffix.graph

def embed (m : Nat) : Fin (4+8*(2*m)) ↪o Fin (((10*m+5)+6*m)+2) :=
  (Fin.castOrderIso (by omega)).toOrderEmbedding.trans (site m)

theorem read (m : Nat) (i : Fin (4+8*(2*m))) :
    (path m m).walk.edge (embed m i) = sample G (PeriodicSites.Suffix.actualIndex m i.val) :=
  PeriodicSites.Suffix.actual_edge m _

private theorem index_left (m p : Nat) (h : p < 10*m) :
    PeriodicSites.Suffix.actualIndex m p = p%10 := by simp [PeriodicSites.Suffix.actualIndex,h]

private theorem index_center (m p : Nat) (lo : 10*m ≤ p) (hi : p < 10*m+4) :
    PeriodicSites.Suffix.actualIndex m p = 11+(p-10*m) := by
  simp [PeriodicSites.Suffix.actualIndex,not_lt.mpr lo,hi]

private theorem index_right (m p : Nat) (lo : 10*m+4 ≤ p) :
    PeriodicSites.Suffix.actualIndex m p = 15+(p-(10*m+4))%6 := by
  simp [PeriodicSites.Suffix.actualIndex,show ¬ p<10*m by omega,not_lt.mpr lo]

private theorem code_at (i : Fin 23) :
    i.val ≠ 10 → i.val ≠ 21 → i.val ≠ 22 → (sample G i.val).base < 4 := by
  revert i
  decide

theorem codes (m : Nat) (i : Fin (4+8*(2*m))) :
    ((path m m).walk.edge (embed m i)).base < 4 := by
  rw [read]
  generalize he : PeriodicSites.Suffix.actualIndex m i.val = k
  have spec : k < 23 ∧ k ≠ 10 ∧ k ≠ 21 ∧ k ≠ 22 := by
    unfold PeriodicSites.Suffix.actualIndex at he
    have hi := i.isLt
    split_ifs at he <;> omega
  exact code_at ⟨k,spec.1⟩ spec.2.1 spec.2.2.1 spec.2.2.2

private theorem wall_table (p : Fin 2) (d : Fin 2) :
    ArcCodes (sample G (5*p.val+d.val)) (sample G (15+(5-3*p.val-2*d.val))) := by
  revert p d
  decide

private theorem leaf_table (p : Fin 2) :
    ArcCodes (sample G (5*p.val+2)) (sample G (5*p.val+4)) := by
  revert p
  decide

theorem slot_codes (m : Nat) (slot : ChainCharts.Suffix.Slots (2*m)) :
    ArcCodes ((path m m).walk.edge (embed m (ChainCharts.Suffix.localArc (2*m) slot).left))
      ((path m m).walk.edge (embed m (ChainCharts.Suffix.localArc (2*m) slot).right)) := by
  simp only [read,ChainCharts.Suffix.localArc,ChainCharts.arcOfPair]
  rcases slot with ⟨i,d⟩ | b
  · have hi := i.isLt
    have hd := d.isLt
    simp only [ChainCharts.Suffix.localLeft,ChainCharts.Suffix.localRight,ChainCharts.Suffix.slot,
      ChainArcs.left, ChainArcs.right]
    by_cases leaf : d.val = 2
    · simp only [leaf, ite_true]
      have l : 9+5*i.val+2-9 = 5*i.val+2 := by omega
      have r : 13+5*i.val-9 = 5*i.val+4 := by omega
      rw [l,r,index_left m _ (by omega),index_left m _ (by omega),
        left_residue _ _ (by decide),left_residue _ _ (by decide)]
      exact leaf_table ⟨i.val%2,by omega⟩
    · simp only [leaf, ite_false]
      have hd' : d.val < 2 := by omega
      have l : 9+5*i.val+d.val-9 = 5*i.val+d.val := by omega
      have r : 12+8*(2*m)-3*i.val-2*d.val-9-(10*m+4) = 6*m-1-3*i.val-2*d.val := by omega
      rw [l,index_left m _ (by omega),index_right m _ (by omega),r,
        left_residue _ _ (by omega),right_residue _ _ _ hi hd']
      exact wall_table ⟨i.val%2,by omega⟩ ⟨d.val,hd'⟩
  · have l : ChainCharts.Suffix.localLeft (2*m) (.inr b) = 10*m := by
      simp [ChainCharts.Suffix.localLeft,ChainCharts.Suffix.slot,ChainArcs.left] <;> omega
    have r : ChainCharts.Suffix.localRight (2*m) (.inr b) = 10*m+3 := by
      simp [ChainCharts.Suffix.localRight,ChainCharts.Suffix.slot,ChainArcs.right] <;> omega
    rw [l,r,index_center m _ (by omega) (by omega),index_center m _ (by omega) (by omega)]
    rw [Nat.sub_self,show 10*m+3-10*m=3 by omega]
    decide

theorem designs (m : Nat) : Designable (ChainFamily.suffix (2*m)) := by
  refine from_slots (path m m).walk (embed m) _ _ (ChainCharts.Suffix.arcs_eq (2*m))
    (codes m) (slot_codes m) ?_ ?_ (show 0 < (1 : Int) by decide) (cap m m)
  · rw [PeriodicSites.Suffix.marks,ChainFamily.count_suffix]
    omega
  · rw [ChainFamily.count_suffix]
    push_cast
    have h := balanced_charge m
    linarith

end Suffix

namespace Prefix
open PeriodicWalks.Prefix
local notation "G" => PeriodTables.Prefix.graph

def embed (m : Nat) : Fin (14+8*(2*m)) ↪o Fin ((((9+10*m)+1)+6*m)+7) :=
  (Fin.castOrderIso (by omega)).toOrderEmbedding.trans (site m)

theorem read (m : Nat) (i : Fin (14+8*(2*m))) :
    (path m m).walk.edge (embed m i) = sample G (PeriodicSites.Prefix.actualIndex m i.val) :=
  PeriodicSites.Prefix.actual_edge m _

private theorem index_open (m p : Nat) (h : p < 9) :
    PeriodicSites.Prefix.actualIndex m p = p := by simp [PeriodicSites.Prefix.actualIndex,h]

private theorem index_left (m p : Nat) (lo : 9 ≤ p) (hi : p < 9+10*m) :
    PeriodicSites.Prefix.actualIndex m p = 9+(p-9)%10 := by
  simp [PeriodicSites.Prefix.actualIndex,not_lt.mpr lo,hi]

private theorem index_right (m p : Nat) (lo : 9+10*m ≤ p) (hi : p < 9+16*m) :
    PeriodicSites.Prefix.actualIndex m p = 20+(p-(9+10*m))%6 := by
  simp [PeriodicSites.Prefix.actualIndex,show ¬ p<9 by omega,not_lt.mpr lo,hi]

private theorem index_close (m p : Nat) (lo : 9+16*m ≤ p) :
    PeriodicSites.Prefix.actualIndex m p = 27+(p-(9+16*m)) := by
  simp [PeriodicSites.Prefix.actualIndex,show ¬ p<9 by omega,show ¬ p<9+10*m by omega,not_lt.mpr lo]

private theorem code_at (i : Fin 33) :
    i.val ≠ 19 → i.val ≠ 26 → i.val ≠ 32 → (sample G i.val).base < 4 := by
  revert i
  decide

theorem codes (m : Nat) (i : Fin (14+8*(2*m))) :
    ((path m m).walk.edge (embed m i)).base < 4 := by
  rw [read]
  generalize he : PeriodicSites.Prefix.actualIndex m i.val = k
  have spec : k < 33 ∧ k ≠ 19 ∧ k ≠ 26 ∧ k ≠ 32 := by
    unfold PeriodicSites.Prefix.actualIndex at he
    have hi := i.isLt
    split_ifs at he <;> omega
  exact code_at ⟨k,spec.1⟩ spec.2.1 spec.2.2.1 spec.2.2.2

private theorem wall_table (p : Fin 2) (d : Fin 2) :
    ArcCodes (sample G (9+5*p.val+d.val)) (sample G (20+(5-3*p.val-2*d.val))) := by
  revert p d
  decide

private theorem leaf_table (p : Fin 2) :
    ArcCodes (sample G (9+5*p.val+2)) (sample G (9+5*p.val+4)) := by
  revert p
  decide

theorem slot_codes (m : Nat) (slot : ChainCharts.Prefix.Slots (2*m)) :
    ArcCodes ((path m m).walk.edge (embed m (ChainCharts.Prefix.localArc (2*m) slot).left))
      ((path m m).walk.edge (embed m (ChainCharts.Prefix.localArc (2*m) slot).right)) := by
  simp only [read,ChainCharts.Prefix.localArc,ChainCharts.arcOfPair]
  rcases slot with k | ⟨i,d⟩ | b
  · fin_cases k <;>
      simp [ChainCharts.Prefix.localLeft,ChainCharts.Prefix.localRight,ChainCharts.Prefix.slot,ChainArcs.left]
    · rw [index_open m 0 (by decide),index_open m 2 (by decide)]
      decide
    · rw [index_open m 3 (by decide),index_close m _ (by omega)]
      rw [show 10+8*(2*m)-(9+16*m) = 1 by omega]
      decide
    · rw [index_open m 5 (by decide),index_close m _ (by omega)]
      rw [show 9+8*(2*m)-(9+16*m) = 0 by omega]
      decide
    · rw [index_open m 6 (by decide),index_open m 8 (by decide)]
      decide
  · have hi := i.isLt
    have hd := d.isLt
    simp [ChainCharts.Prefix.localLeft,ChainCharts.Prefix.localRight,ChainCharts.Prefix.slot,
      ChainArcs.left]
    by_cases leaf : d.val = 2
    · simp only [leaf, ite_true]
      rw [index_left m _ (by omega) (by omega),index_left m _ (by omega) (by omega)]
      rw [show 9+5*i.val+2-9 = 5*i.val+2 by omega, show 13+5*i.val-9 = 5*i.val+4 by omega]
      rw [left_residue _ _ (by decide),left_residue _ _ (by decide)]
      exact leaf_table ⟨i.val%2,by omega⟩
    · simp only [leaf, ite_false]
      have hd' : d.val < 2 := by omega
      rw [index_left m _ (by omega) (by omega),index_right m _ (by omega) (by omega)]
      rw [show 9+5*i.val+d.val-9 = 5*i.val+d.val by omega,
        show 8+8*(2*m)-3*i.val-2*d.val-(9+10*m) = 6*m-1-3*i.val-2*d.val by omega]
      rw [left_residue _ _ (by omega),right_residue _ _ _ hi hd']
      simpa [Nat.add_assoc] using wall_table ⟨i.val%2,by omega⟩ ⟨d.val,hd'⟩
  · cases b
    simp [ChainCharts.Prefix.localLeft,ChainCharts.Prefix.localRight,ChainCharts.Prefix.slot,ChainArcs.left]
    rw [index_close m _ (by omega),index_close m _ (by omega)]
    rw [show 15+8*(2*m)-4-(9+16*m)=2 by omega,
      show 13+8*(2*m)-(9+16*m)=4 by omega]
    decide

theorem designs (m : Nat) : Designable (ChainFamily.prefixTarget (2*m)) := by
  refine from_slots (path m m).walk (embed m) _ _ (ChainCharts.Prefix.arcs_eq (2*m))
    (codes m) (slot_codes m) ?_ ?_ (show 0 < (2 : Int) by decide) (cap m m)
  · rw [PeriodicSites.Prefix.marks,ChainFamily.count_prefix]
    omega
  · rw [ChainFamily.count_prefix]
    push_cast
    have h := balanced_charge m
    linarith

end Prefix

/-- An infinite antichain of ambient minimal negatives for cyclic
gap containment. The witnesses come from the explicit chain hosts and
least-size negative restriction extraction. -/
theorem infinite_antichain :
    ∃ (size : Nat → Nat) (family : ∀ k, SecondaryStructure (size k)),
      StrictMono size ∧ (∀ k, GapBasis.Minimal (family k)) ∧
        ∀ i j, i ≠ j → ¬ ChainAntichain.RecutOccurs (family i) (family j) :=
  ChainCharts.antichain_of_designs (fun k => Prefix.designs (k+1)) (fun k => Suffix.designs (k+1))

#print axioms Prefix.designs
#print axioms Suffix.designs
#print axioms infinite_antichain
end ChartDesigns
