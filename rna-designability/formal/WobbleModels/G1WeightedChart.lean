import WobbleModels.G1ClauseSemantics
import WobbleModels.G1CertifiedChart
import WobbleModels.G1TerminalRule
namespace SixPair.WeightedChart
open RNA WeightedGap LocalRoles Chart Inflation
open TerminalRule (au)

variable {n m : Nat} {T : SecondaryStructure n} {w : Sequence n}
abbrev TargetWC (w : Sequence n) (T : SecondaryStructure n) := ∀ a ∈ T.arcs, edge w a = 2

private theorem asWC (x y : Nucleotide) : weight x y = 2 ↔ Compatible x y := by
  cases x <;> cases y <;> decide

private theorem orientation {p : Pair n} {a : Arc n} (h : arc? p = some a) :
    (a.left,a.right) = p ∨ (a.right,a.left) = p := by
  unfold arc? at h
  split at h
  · cases h; exact Or.inl rfl
  · split at h
    · cases h; exact Or.inr rfl
    · contradiction

private theorem paired (wc : TargetWC w T) {p : Pair n} (ok : targetPair T p = true) :
    w p.2 = (w p.1).comp := by
  unfold targetPair at ok
  cases h : arc? p with
  | none => simp [h] at ok
  | some a =>
    have mem : a ∈ T.arcs := by simpa [h] using ok
    have cp := (asWC _ _).mp (wc a mem)
    rcases orientation h with rfl|rfl
    · exact cp
    · exact (compatible_comm _ _).mp cp

private theorem excluded (des : WeightedGap.Designs w T) (wc : TargetWC w T)
    {row : List (Pair n)} (ok : accepted T row = true) :
    ¬ ∀ p ∈ row, Compatible (w p.1) (w p.2) := by
  let c := (Physical.check T (row.filterMap arc?).toFinset).get ok
  have bar : Barrier T row := by
    refine ⟨c.rival,c.different,c.sameCard.ge,?_⟩
    intro a ha fresh
    have mem := Finset.mem_sdiff.mpr ⟨ha,fresh⟩
    rw [c.added] at mem
    obtain ⟨p,hp,eq⟩ := List.mem_filterMap.mp (List.mem_toFinset.mp mem)
    rcases orientation eq with h|h
    · exact Or.inl (h ▸ hp)
    · exact Or.inr (h ▸ hp)
  intro same
  exact forbids des wc bar (fun p hp => (asWC _ _).mpr (same p hp))

private theorem ports_ne (des : WeightedGap.Designs w T) (wc : TargetWC w T)
    {p q : Pair n} (ok : portOK T p q = true) : w p.1 ≠ w q.1 := by
  simp only [portOK,Bool.and_eq_true] at ok
  intro eq
  apply excluded des wc ok.2
  simp only [List.mem_cons,List.not_mem_nil,or_false,forall_eq_or_imp,forall_eq]
  exact ⟨(paired wc ok.1.2).trans (congrArg Nucleotide.comp eq.symm),
         (paired wc ok.1.1).trans (congrArg Nucleotide.comp eq)⟩

private theorem family_of (d f : Nucleotide) :
    (¬ Compatible d f) → (¬ Compatible d f.comp) → au d ≠ au f := by
  cases d <;> cases f <;> decide

private theorem family (des : WeightedGap.Designs w T) (wc : TargetWC w T)
    {i : Fin n} {p : Pair n} (ok : dotOK T i p = true) : au (w i) ≠ au (w p.1) := by
  simp only [dotOK,switches,Bool.and_eq_true] at ok
  apply family_of
  · intro hit
    exact excluded des wc ok.2.1 (by simpa using hit)
  · intro hit
    rw [← paired wc ok.1.2] at hit
    exact excluded des wc ok.2.2 (by simpa using hit)

private theorem link_letters (p q d : Nucleotide) :
    au d ≠ au p → au d ≠ au q → p.comp ≠ q → p=q := by
  cases p <;> cases q <;> cases d <;> decide

private theorem chain (des : WeightedGap.Designs w T) (wc : TargetWC w T)
    {p q : Pair n} {i : Fin n} (ok : linkOK T p q i = true) : w p.1 = w q.1 := by
  simp only [linkOK,Bool.and_eq_true] at ok
  apply link_letters _ _ (w i) (family des wc ok.1.1) (family des wc ok.1.2)
  have ne := ports_ne des wc ok.2
  change w p.2 ≠ w q.1 at ne
  simpa only [paired wc (Bool.and_eq_true_iff.mp
    (Bool.and_eq_true_iff.mp ok.1.1).1).2] using ne

def forwardOK (c : Data n m) (f : Fin m → Nucleotide) (w : Sequence n) (i : Fin n) : Prop :=
  match c.kind i with
  | .opening => w i = f (c.role i)
  | .closing => w i = (f (c.role i)).comp
  | .dot => au (w i) ≠ au (f (c.role i))

theorem forwards (c : Data n m) (ok : chartOK T c = true)
    (des : WeightedGap.Designs w T) (wc : TargetWC w T) :
    (∃ f, ∀ i, forwardOK c f w i) ∧ ∀ pq ∈ c.ports, w pq.1.1 ≠ w pq.2.1 := by
  simp only [chartOK,Bool.and_eq_true,List.all_eq_true] at ok
  refine ⟨⟨fun r => w (c.pair r 0).1,?_⟩,fun p hp => ports_ne des wc (ok.2 p hp)⟩
  have same (r : Fin m) (k : Nat) (hk : k < c.len r) : w (c.pair r k).1 = w (c.pair r 0).1 := by
    induction k with
    | zero => rfl
    | succ k ih =>
      have two := chain des wc (ok.1.2 r (List.mem_finRange r) k (List.mem_range.mpr (by omega)))
      exact two.symm.trans (ih (by omega))
  intro i
  have h := Bool.and_eq_true_iff.mp (show siteOK T c i = true from ok.1.1 i (List.mem_finRange i))
  have eq := same _ _ (of_decide_eq_true h.1)
  unfold forwardOK
  cases k : c.kind i with
  | opening =>
    exact (congrArg w (of_decide_eq_true (by simpa [k] using h.2))).trans eq
  | closing =>
    simp only [k,Bool.and_eq_true] at h
    exact (congrArg w (of_decide_eq_true h.2.1)).trans ((paired wc h.2.2).trans (congrArg _ eq))
  | dot =>
    have fd := family des wc (by simpa [k] using h.2)
    rwa [eq] at fd

def dotOKAt (c : Data n m) (root : Fin m → Fin n) (prev : Fin n → Fin n) (i : Fin n) : Bool :=
  match c.kind i with
  | .dot => decide (i = root (c.role i)) ||
    (decide (prev i < i ∧ c.kind (prev i) = .dot ∧ c.role (prev i) = c.role i) &&
      barrierOK T [(i,prev i)])
  | _ => true

private theorem uniqueLetter (a b f : Nucleotide) :
    au a ≠ au f → au b ≠ au f → weight a b ≠ 2 → a=b := by
  cases a <;> cases b <;> cases f <;> decide

def describes (c : Data n m) (f d : Fin m → Nucleotide) (w : Sequence n) (i : Fin n) : Prop :=
  match c.kind i with
  | .opening => w i = f (c.role i)
  | .closing => w i = (f (c.role i)).comp
  | .dot => w i = d (c.role i) ∧ au (d (c.role i)) ≠ au (f (c.role i))

theorem weighted_roles (c : Data n m) (ok : chartOK T c = true)
    (root : Fin m → Fin n) (prev : Fin n → Fin n)
    (links : ∀ i, dotOKAt (T:=T) c root prev i = true)
    (des : WeightedGap.Designs w T) (wc : TargetWC w T) :
    (∃ f d, ∀ i, describes c f d w i) ∧ ∀ pq ∈ c.ports, w pq.1.1 ≠ w pq.2.1 := by
  obtain ⟨⟨f,reads⟩,ports⟩ := forwards c ok des wc
  have dots (i : Fin n) (k : c.kind i = .dot) : w i = w (root (c.role i)) := by
    generalize he : i.val = v
    induction v using Nat.strong_induction_on generalizing i with
    | h v ih =>
      have test := links i
      simp only [dotOKAt,k,Bool.or_eq_true,Bool.and_eq_true,decide_eq_true_eq] at test
      rcases test with same | ⟨⟨smaller,kind,role⟩,bar⟩
      · exact congrArg w same
      have ai := reads i
      have ap := reads (prev i)
      simp only [forwardOK,k] at ai
      simp only [forwardOK,kind,role] at ap
      have notWC : weight (w i) (w (prev i)) ≠ 2 := by
        intro hit
        exact forbids des wc (barrier_of_ok bar) (by simpa using hit)
      exact (uniqueLetter _ _ _ ai ap notWC).trans
        ((ih _ (he ▸ smaller) (prev i) kind rfl).trans (congrArg (fun r => w (root r)) role))
  refine ⟨⟨f,fun r => w (root r),?_⟩,ports⟩
  intro i
  have rd := reads i
  cases k : c.kind i <;> simp only [describes,k,forwardOK] at rd ⊢
  · exact rd
  · exact rd
  · exact ⟨dots i k,dots i k ▸ rd⟩

abbrev Claim (c : Data 1684 59) := ∀ w : Sequence 1684,
    WeightedGap.Designs w Literal.target → TargetWC w Literal.target →
    (∃ f d, ∀ i, describes c f d w i) ∧ ∀ pq ∈ c.ports, w pq.1.1 ≠ w pq.2.1

def certificate : Option (Σ c : Data 1684 59, PLift (Claim c)) := do
  let c ← LiteralChart.certificate
  let positions := Array.ofFn fun r : Fin 59 => (List.finRange 1684).filter fun i =>
    c.val.kind i == .dot && c.val.role i == r
  let dots (r : Fin 59) := positions[r.val]?.getD []
  let root (r : Fin 59) := (dots r).head?.getD 0
  let prev (i : Fin 1684) := ((dots (c.val.role i)).filter (· < i)).getLast?.getD i
  if h : (List.finRange 1684).all (dotOKAt (T:=Literal.target) c.val root prev) = true then
    return ⟨c.val,⟨fun _ des wc => weighted_roles c.val c.property root prev
      (fun i => List.all_eq_true.mp h i (List.mem_finRange i)) des wc⟩⟩
  else none

#print axioms certificate
end SixPair.WeightedChart
