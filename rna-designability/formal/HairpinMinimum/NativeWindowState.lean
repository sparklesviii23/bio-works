import HairpinMinimum.WindowRules
namespace RNA.Hairpin.Locality.Windows.Native

/-- Two-level signatures use the Watson–Crick orbit of ACAUCU/UCUACA.
Both reference letters may vary; the two reference pairs must be distinct. -/
def fixed : List Nat → List Atom
  | [a,c,x₂,x₃,x₄,x₅,x₆,x₇,x₈,x₉,x₁₀,x₁₁] =>
    [⟨a,x₂,0⟩,⟨a,x₃,1⟩,⟨c,x₄,0⟩,⟨a,x₅,1⟩,
     ⟨a,x₆,1⟩,⟨c,x₇,0⟩,⟨a,x₈,1⟩,⟨a,x₉,0⟩,
     ⟨c,x₁₀,0⟩,⟨a,x₁₁,0⟩]
  | _ => []

def reference (sites : List Nat) (d : BitVec 2) : Atom :=
  ⟨sites[0]?.getD 0, sites[1]?.getD 0, d⟩

def goodRows (sites : List Nat) : List (List Atom) :=
  [fixed sites ++ [reference sites 2], fixed sites ++ [reference sites 3]]

def badRows (sites : List Nat) : List (List Atom) :=
  (fixed sites).flatMap (fun a =>
    ([0,1,2,3].filter (· != a.delta)).map (fun d => [{a with delta := d}])) ++
  [[reference sites 0], [reference sites 1]]

def Holds (w : Nat → BitVec 2) (row : List Atom) : Prop :=
  ∀ a ∈ row, a.holds w

def State (w : Nat → BitVec 2) (sites : List Nat) : Prop :=
  ∃ row ∈ goodRows sites, Holds w row

theorem bad_excludes {w sites row} (mem : row ∈ badRows sites) (hr : Holds w row) :
    ¬ State w sites := by
  rintro ⟨good,hg,ok⟩
  have inv (a) (ha : a ∈ fixed sites) : a.holds w := by
    rcases (show good = _ ∨ good = _ from by simpa [goodRows] using hg) with h|h <;>
      exact ok a (h.symm ▸ List.mem_append_left _ ha)
  simp only [badRows,List.mem_append,List.mem_flatMap,List.mem_map] at mem
  have cancel {i j : Nat} {d e : BitVec 2} (h : Atom.holds w ⟨i,j,d⟩)
      (g : Atom.holds w ⟨i,j,e⟩) : d = e := by
    have eq := h.symm.trans g
    exact (by decide : ∀ a b c : BitVec 2, a ^^^ b = a ^^^ c → b = c) _ _ _ eq
  rcases mem with ⟨a,ha,d,hd,rfl⟩ | h
  · have ne := (List.mem_filter.mp hd).2
    have r := hr _ (List.mem_singleton_self _)
    have eq := cancel r (inv _ ha)
    simp [eq] at ne
  · rcases (show row = _ ∨ row = _ from by simpa using h) with rfl|rfl <;>
      rcases (show good = _ ∨ good = _ from by simpa [goodRows] using hg) with rfl|rfl
    all_goals
      have r := hr _ (List.mem_singleton_self _)
      have g := ok _ (List.mem_append_right _ (List.mem_singleton_self _))
      have eq := cancel r g
      contradiction

private def natTag {n} (tag : Tag n) (i : Nat) : Nat × BitVec 2 :=
  if h : i < n then ⟨(tag ⟨i,h⟩).1.val, (tag ⟨i,h⟩).2⟩ else (i,0)

def normalize {n} (tag : Tag n) (a : Atom) : Atom :=
  ⟨(natTag tag a.i).1, (natTag tag a.j).1,
    a.delta ^^^ (natTag tag a.i).2 ^^^ (natTag tag a.j).2⟩

private theorem normalize_holds {n} (tag : Tag n) (w : Sequence n)
    (code : ∀ i, bits (w i) = bits (w (tag i).1) ^^^ (tag i).2) (a : Atom)
    (ha : (normalize tag a).holds (toBits w)) : a.holds (toBits w) := by
  have nt (i : Nat) : toBits w i = toBits w (natTag tag i).1 ^^^ (natTag tag i).2 := by
    by_cases h : i < n
    · simpa [natTag,toBits,h] using code ⟨i,h⟩
    · simp [natTag,h]
  unfold Atom.holds at ha ⊢
  rw [nt a.j,nt a.i]
  unfold normalize at ha
  dsimp only at ha
  rw [ha]
  exact (by decide : ∀ t d l r : BitVec 2,
      (t ^^^ (d ^^^ l ^^^ r)) ^^^ r = (t ^^^ l) ^^^ d) _ _ _ _

def allRows {n} (tag : Tag n) (safe : List (List Atom)) (rivals : List (Rival n)) :=
  rows tag (safe.map (List.map (normalize tag))) rivals

theorem certify {n θ} {mask : Fin n → Bool} {T : SecondaryStructure n}
    (tag : Tag n) (safe : List (List Atom)) (rs : List (Rival n)) (tree : WordCover.Tree)
    (checked : check (allRows tag safe rs) tree (fun _ => none) = true)
    (geo : ∀ r ∈ rs, acceptable mask T r θ) {w : Sequence n} (design : MarkedUnique θ mask w T)
    (coding : ∀ i, bits (w i) = bits (w (tag i).1) ^^^ (tag i).2) :
    ∃ r ∈ safe, Holds (toBits w) r := by
  obtain ⟨row,hr,hit⟩ := restrict_states tag _ rs tree checked geo design coding
  obtain ⟨r,hm,rfl⟩ := List.mem_map.mp hr
  exact ⟨r,hm,fun a ha => normalize_holds tag w coding a (hit _ (List.mem_map_of_mem ha))⟩

/-- Overlapping two-level states carry the start invariant across a chain. -/
theorem propagate {n : Nat} (w : Nat → BitVec 2) (levels : Nat → List Nat)
    (start : State w (levels 0 ++ levels 1))
    (step : ∀ i < n, State w (levels i ++ levels (i+1)) →
      State w (levels (i+1) ++ levels (i+2))) :
    State w (levels n ++ levels (n+1)) := by
  induction n with
  | zero => exact start
  | succ n ih =>
    exact step n (by omega) (ih (fun i hi => step i (by omega)))

end RNA.Hairpin.Locality.Windows.Native
