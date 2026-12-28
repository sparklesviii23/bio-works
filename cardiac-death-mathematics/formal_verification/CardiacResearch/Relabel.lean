import CardiacResearch.Clinical
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Sum
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-! B9. One-way changes in a binary reference label, with scores frozen. -/
namespace CardiacResearch.Relabel
open Clinical
noncomputable section
variable {A B C : Type} [Fintype A] [Fintype B] [Fintype C]
def credit (x : A → ℝ) (y : B → ℝ) : ℝ := ∑ i, ∑ j, concordance (x i) (y j)
def size (A : Type) [Fintype A] : ℝ := Fintype.card A
def mean (x : A → ℝ) (y : B → ℝ) := credit x y / (size A * size B)
theorem mean_bounds (x : A → ℝ) (y : B → ℝ) : 0 ≤ mean x y ∧ mean x y ≤ 1 := by
  have hc : ∀ a b, 0 ≤ concordance (x a) (y b) ∧ concordance (x a) (y b) ≤ 1 := by
    intro a b
    unfold concordance
    split_ifs <;> norm_num
  have hn : 0 ≤ credit x y :=
    Finset.sum_nonneg fun a _ => Finset.sum_nonneg fun b _ => (hc a b).1
  have hb : credit x y ≤ size A * size B := by
    calc
      _ ≤ ∑ _i : A, ∑ _j : B, (1 : ℝ) :=
        Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => (hc i j).2
      _ = _ := by simp [size]
  unfold mean
  exact ⟨div_nonneg hn (by unfold size; positivity),div_le_one_of_le₀ hb (by unfold size; positivity)⟩

theorem split_auc [Nonempty A] [Nonempty B] [Nonempty C] (x : A → ℝ) (y : B → ℝ) (z : C → ℝ) :
    mean x (Sum.elim y z) = (size B * mean x y + size C * mean x z) / (size B + size C) ∧
    mean (Sum.elim x y) z = (size A * mean x z + size B * mean y z) / (size A + size B) := by
  have ha : 0 < size A := by unfold size; positivity
  have hb : 0 < size B := by unfold size; positivity
  have hc : 0 < size C := by unfold size; positivity
  have l : credit x (Sum.elim y z) = credit x y + credit x z := by
    simp [credit,Fintype.sum_sum_type,Finset.sum_add_distrib]
  have r : credit (Sum.elim x y) z = credit x z + credit y z := by
    simp [credit,Fintype.sum_sum_type]
  have s (I J : Type) [Fintype I] [Fintype J] : size (I ⊕ J) = size I + size J := by
    simp [size]
  unfold mean
  rw [l,r,s,s]
  constructor <;> field_simp

def change (p q u v w : ℝ) := ((1-q)*v + q*w) - (p*u + (1-p)*v)
theorem sharp_change {p q u v w : ℝ} (hp : 0 ≤ p) (hq : 0 ≤ q)
    (hu : 0 ≤ u ∧ u ≤ 1) (hv : 0 ≤ v ∧ v ≤ 1) (hw : 0 ≤ w ∧ w ≤ 1) :
    |change p q u v w| ≤ max p q := by
  unfold change
  have hpu := mul_le_mul_of_nonneg_left hu.2 hp
  have hqw := mul_le_mul_of_nonneg_left hw.2 hq
  have hp0 := mul_nonneg hp hu.1
  have hq0 := mul_nonneg hq hw.1
  rcases le_total p q with h|h
  · rw [max_eq_right h]
    have h1 := mul_nonneg (sub_nonneg.mpr h) hv.1
    have h2 := mul_le_mul_of_nonneg_left hv.2 (sub_nonneg.mpr h)
    exact abs_le.mpr (by constructor <;> linarith)
  · rw [max_eq_left h]
    have h1 := mul_nonneg (sub_nonneg.mpr h) hv.1
    have h2 := mul_le_mul_of_nonneg_left hv.2 (sub_nonneg.mpr h)
    exact abs_le.mpr (by constructor <;> linarith)

theorem attainable (p q : ℝ) :
    ∃ x y z : ℝ, change p q (concordance x y) (concordance x z) (concordance y z) = max p q := by
  rcases le_total p q with h|h
  · refine ⟨0,2,1,?_⟩
    rw [max_eq_right h]
    norm_num [change,concordance]
  · refine ⟨1,2,0,?_⟩
    rw [max_eq_left h]
    norm_num [change,concordance]
theorem relabel_bound [Nonempty A] [Nonempty B] [Nonempty C] (x : A → ℝ) (y : B → ℝ) (z : C → ℝ) :
    |mean (Sum.elim x y) z - mean x (Sum.elim y z)| ≤
      max (size B / (size B + size C)) (size B / (size A + size B)) := by
  obtain ⟨hl,hr⟩ := split_auc x y z
  have ha : 0 < size A := by unfold size; positivity
  have hb : 0 < size B := by unfold size; positivity
  have hc : 0 < size C := by unfold size; positivity
  rw [hr,hl]
  have h := sharp_change (p:=size B / (size B + size C)) (q:=size B / (size A + size B))
    (by positivity) (by positivity) (mean_bounds x y) (mean_bounds x z) (mean_bounds y z)
  convert h using 2
  unfold change
  field_simp
  ring

theorem huca_certificate :
    let ab : ℝ := (2176 + 5/2) / (76*86)
    let ac : ℝ := (7221 + 13/2) / (76*201)
    let bc : ℝ := (11383 + 10/2) / (86*201)
    let old := (86*ab + 201*ac)/287
    let updated := (76*ac + 86*bc)/162
    0.4312 < old ∧ old < 0.4313 ∧ 0.5716 < updated ∧ updated < 0.5717 ∧
      0.1404 < updated-old ∧ updated-old < 0.1405 := by
  norm_num
theorem mean_const (I J : Type) [Fintype I] [Fintype J] [Nonempty I] [Nonempty J] (x y : ℝ) :
    mean (fun _ : I => x) (fun _ : J => y) = concordance x y := by
  simp [mean,credit,size]
  field_simp

theorem attained_groups (I J K : Type) [Fintype I] [Fintype J] [Fintype K]
    [Nonempty I] [Nonempty J] [Nonempty K] :
    ∃ (x : I → ℝ) (y : J → ℝ) (z : K → ℝ),
      mean (Sum.elim x y) z - mean x (Sum.elim y z) =
      max (size J/(size J+size K)) (size J/(size I+size J)) := by
  obtain ⟨a,b,c,h⟩ := attainable (size J/(size J+size K)) (size J/(size I+size J))
  refine ⟨fun _ => a,fun _ => b,fun _ => c,?_⟩
  obtain ⟨hl,hr⟩ := split_auc (fun _ : I => a) (fun _ : J => b) (fun _ : K => c)
  rw [hr,hl,mean_const,mean_const,mean_const,← h]
  have hi : 0 < size I := by unfold size; positivity
  have hj : 0 < size J := by unfold size; positivity
  have hk : 0 < size K := by unfold size; positivity
  unfold change
  field_simp
  ring
end
end CardiacResearch.Relabel
