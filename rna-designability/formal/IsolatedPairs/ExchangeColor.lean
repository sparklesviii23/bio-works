import IsolatedPairs.Exchange
open RNA
namespace ExchangeColor

section Parity
variable {α : Type*} (G : α → α → Bool → Prop)

inductive Walk : α → α → Bool → Prop
  | nil (x) : Walk x x false
  | step {x y z p t} : Walk x y p → G y z t → Walk x z (p ^^ t)

variable {G}
theorem single {x y : α} {t} (e : G x y t) : Walk G x y t := by
  simpa using Walk.step (Walk.nil (G := G) x) e

theorem append {x y z : α} {p q} (a : Walk G x y p) (b : Walk G y z q) :
    Walk G x z (p ^^ q) := by
  induction b with
  | nil => simpa using a
  | step path edge ih => simpa [Bool.xor_assoc] using Walk.step ih edge

theorem reverse (sym : ∀ {i j t}, G i j t → G j i t) {x y : α} {p}
    (a : Walk G x y p) : Walk G y x p := by
  induction a with
  | nil => exact Walk.nil _
  | step path e ih => simpa [Bool.xor_comm] using append (single (sym e)) ih

def EvenClosed := ∀ x : α, ¬ Walk G x x true

theorem potential_iff (sym : ∀ {i j t}, G i j t → G j i t) :
    EvenClosed (G := G) ↔ ∃ f : α → Bool, ∀ {i j t}, G i j t → (f i ^^ f j) = t := by
  constructor
  · intro even
    let s : Setoid α := {
      r := fun x y => ∃ p, Walk G x y p
      iseqv := ⟨fun x => ⟨_, Walk.nil x⟩,
                fun ⟨p,h⟩ => ⟨p,reverse (G := G) sym h⟩,
                fun ⟨_,h⟩ ⟨_,g⟩ => ⟨_,append h g⟩⟩ }
    let root (x : α) := (Quotient.mk s x).out
    have can (x : α) : ∃ p, Walk G (root x) x p := @Quotient.exact _ s _ _ (Quotient.out_eq _)
    let f (x : α) := Classical.choose (can x)
    have path (x : α) : Walk G (root x) x (f x) := Classical.choose_spec (can x)
    refine ⟨f, ?_⟩
    intro i j t e
    have eq : Quotient.mk s i = Quotient.mk s j := Quotient.sound (show ∃ p, Walk G i j p from ⟨t,single e⟩)
    have roots : root i = root j := congrArg Quotient.out eq
    have h := Walk.step (path i) e
    rw [roots] at h
    have loop := append h (reverse (G := G) sym (path j))
    cases hi : f i <;> cases hj : f j <;> cases t <;> first | rfl | exact False.elim (even _ (by simpa [hi,hj] using loop))
  · rintro ⟨f,good⟩
    have track {x y : α} {p} (path : Walk G x y p) : (f x ^^ f y) = p := by
      induction path with
      | nil => simp
      | @step y z p t path e ih =>
        rw [← ih, ← good e]
        cases f x <;> cases f y <;> cases f z <;> rfl
    intro x walk
    simpa using track walk
end Parity

variable {n : Nat}
def family : Nucleotide → Bool
  | .A | .U => false
  | .C | .G => true
def orientation : Nucleotide → Bool
  | .A | .C => false
  | .U | .G => true
def decode : Bool → Bool → Nucleotide
  | false,false => .A
  | false,true => .U
  | true,false => .C
  | true,true => .G
theorem letter (x y : Nucleotide) :
    Compatible x y ↔ family x = family y ∧ (orientation x ^^ orientation y) = true := by
  cases x <;> cases y <;> decide
@[simp] theorem fam_decode (a b) : family (decode a b) = a := by cases a <;> cases b <;> rfl
@[simp] theorem ori_decode (a b) : orientation (decode a b) = b := by cases a <;> cases b <;> rfl

def Hits (T : SecondaryStructure n) (H : Finset (Arc n)) :=
  ∀ X : SecondaryStructure n, X.arcs.Nonempty → Disjoint X.arcs T.arcs →
    (Exchange.neighbors T X).card ≤ pairCount X → ∃ a ∈ X.arcs, a ∈ H

def Incident (E : Finset (Arc n)) (i j : Fin n) :=
  ∃ a ∈ E, (a.left = i ∧ a.right = j) ∨ (a.left = j ∧ a.right = i)

theorem flip {E : Finset (Arc n)} {i j} : Incident E i j → Incident E j i := by
  rintro ⟨a,h,ends⟩
  exact ⟨a,h,ends.symm⟩

def Signed (T : SecondaryStructure n) (H : Finset (Arc n)) (c : Fin n → Bool)
    (i j : Fin n) (t : Bool) :=
  c i = c j ∧ (if t then Incident T.arcs i j else Incident H i j)

theorem signed_sym {T : SecondaryStructure n} {H} {c : Fin n → Bool} {i j t} :
    Signed T H c i j t → Signed T H c j i t := by
  rintro ⟨same,edge⟩
  exact ⟨same.symm,by cases t <;> exact flip edge⟩

def Criterion (T : SecondaryStructure n) : Prop :=
  ∃ H : Finset (Arc n), Disjoint H T.arcs ∧ Hits T H ∧
    ∃ c : Fin n → Bool, (∀ a ∈ T.arcs, c a.left = c a.right) ∧
      EvenClosed (G := Signed T H c)

theorem designable_iff (T : SecondaryStructure n) : Designable T ↔ Criterion T := by
  constructor
  · rintro ⟨w,d⟩
    let H := Finset.univ.filter (fun a : Arc n => ¬ Compatible (w a.left) (w a.right))
    have bad : ∀ a ∈ H, ¬ Compatible (w a.left) (w a.right) := fun _ h => (Finset.mem_filter.mp h).2
    refine ⟨H,Finset.disjoint_left.mpr (fun _ h g => bad _ h (d.1 _ g)),?_,family ∘ w,?_,?_⟩
    · intro X present off small
      by_contra miss
      have fits : StructureCompatible w X := by
        intro a ha
        by_contra clash
        exact miss ⟨a,ha,Finset.mem_filter.mpr ⟨Finset.mem_univ _,clash⟩⟩
      exact Nat.not_lt_of_ge small (((Exchange.strictHall_iff w T).mp d).2 X present off fits)
    · exact fun a h => ((letter _ _).mp (d.1 a h)).1
    · apply (potential_iff (G := Signed T H (family ∘ w)) signed_sym).mpr
      refine ⟨orientation ∘ w, ?_⟩
      intro i j t ⟨same,h⟩
      change family (w i) = family (w j) at same
      change (orientation (w i) ^^ orientation (w j)) = t
      cases t with
      | true =>
        obtain ⟨a,ha,ends⟩ := h
        rcases ends with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
        · exact ((letter _ _).mp (d.1 a ha)).2
        · exact ((letter _ _).mp (compatible_symm (d.1 a ha))).2
      | false =>
        have wrong : ¬ Compatible (w i) (w j) := by
          obtain ⟨a,ha,ends⟩ := h
          rcases ends with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
          · exact bad _ ha
          · exact fun g => bad _ ha (compatible_symm g)
        cases bit : orientation (w i) ^^ orientation (w j)
        · rfl
        · exact False.elim (wrong ((letter _ _).mpr ⟨same,bit⟩))
  · rintro ⟨H,_,hits,c,agree,even⟩
    obtain ⟨f,good⟩ := (potential_iff (G := Signed T H c) signed_sym).mp even
    let w : Sequence n := fun i => decode (c i) (f i)
    have pairs (i j : Fin n) : Compatible (w i) (w j) ↔ c i = c j ∧ (f i ^^ f j) = true := by
      rw [letter]
      simp only [w,fam_decode,ori_decode]
    refine ⟨w,(Exchange.strictHall_iff _ _).mpr ⟨?_,?_⟩⟩
    · intro a ha
      apply (pairs _ _).mpr
      exact ⟨agree _ ha,good (t := true) ⟨agree _ ha,a,ha,Or.inl ⟨rfl,rfl⟩⟩⟩
    · intro X present off fits
      by_contra hn
      obtain ⟨a,hx,hh⟩ := hits X present off (Nat.le_of_not_gt hn)
      obtain ⟨same,odd⟩ := (pairs _ _).mp (fits _ hx)
      have zero := good (t := false) (i := a.left) (j := a.right) ⟨same,a,hh,Or.inl ⟨rfl,rfl⟩⟩
      simp [odd] at zero

#print axioms designable_iff
end ExchangeColor
