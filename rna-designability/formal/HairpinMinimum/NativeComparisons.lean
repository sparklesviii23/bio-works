import HairpinMinimum.NativeProjection
import HairpinMinimum.MaskedSpacing
namespace RNA.Hairpin.Locality.Windows.Native
open Forest

def Clean {n} (q : Nat) (T : SecondaryStructure n) := ∃ w, (∀ i, w i ≠ .G) ∧ UniqueAt q w T

private theorem clean_lift {h q m n} (e : Fin m ↪o Fin n) (T : SecondaryStructure m)
    (span : ∀ a : Arc m, a.left.val+h<a.right.val ↔ (e a.left).val+q<(e a.right).val)
    (d : Clean h T) : Clean q (T.mapOrderEmbedding e) := by
  obtain ⟨w,ng,des⟩ := d
  let M : Fin n → Bool := fun _ => false
  have sm : MarkedUnique h (M ∘ e) w T :=
    ⟨⟨des.1,fun _ _ => ⟨rfl,rfl⟩⟩,fun S hs => des.2 S hs.1⟩
  obtain ⟨v,nv,_,big⟩ := PeriodicSpacing.lift_comparison e span M w ng T sm
  exact ⟨v,nv,big.1.1,fun S hs => big.2 S ⟨hs,fun _ _ => ⟨rfl,rfl⟩⟩⟩

theorem lower_clean (k) : Clean 2 (Trace.maskedTarget (host k).target (fun i => outer k i.val)) := by
  rw [lower_projection]
  apply clean_lift (h := 2)
  · intro a
    change _ ↔ 8+a.left.val+2 < 8+a.right.val
    omega
  · exact ⟨_,fun i => by unfold NativeBottom.word; split_ifs <;> decide,NativeBottom.bottom_design _⟩

theorem upper_clean (k) : Clean 2 (Trace.maskedTarget (host k).target (fun i => inner k i.val)) := by
  rw [upper_projection]
  have ok : SpanValid 2 ((NativeTop.compressed k).mapOrderEmbedding (upperEmb k)) := by
    rw [← upper_projection]
    exact fun a h => target_valid (host_valid k) a (Finset.mem_filter.mp h).1
  obtain ⟨w,ng,_,hw⟩ := NativeTop.placement (upperEmb k) ok (by
    intro a lo hi next
    have order : a.left.val < a.right.val := a.ordered
    change upperPos k a.right ≤ upperPos k a.left+2
    unfold upperPos NativeTop.position
    split_ifs <;> omega)
  exact ⟨w,ng,hw⟩

abbrev g (t : Nat) := PeriodicSpacing.position 2 t
theorem gmono (t) : StrictMono (g t) := PeriodicSpacing.strict 2 t
theorem gzero (t) : g t 0=0 := by simp [g,PeriodicSpacing.position]
def plainHost (t k : Nat) := PlainSpace.place (g t) (host k) 0
def site (t k : Nat) := PlainSpace.embed (g t) (gmono t) (gzero t) (host k)

def innerLarge (t k x : Nat) := decide (g t (8+k) ≤ x ∧ x < g t (8+k+15))
def outerLarge (t k x : Nat) := decide (x < g t 8 ∨ g t (8+9*k+15) ≤ x)

private theorem cut_map {m n} (e : Fin m ↪o Fin n) (T : SecondaryStructure m) (D : Fin n → Bool) :
    (Trace.maskedTarget T (D ∘ e)).mapOrderEmbedding e = Trace.maskedTarget (T.mapOrderEmbedding e) D := by
  apply SecondaryStructure.ext
  ext a
  rw [SecondaryStructure.mem_mapOrderEmbedding_iff]
  constructor
  · rintro ⟨b,hb,rfl⟩
    obtain ⟨ht,hl,hr⟩ := Finset.mem_filter.mp hb
    exact Finset.mem_filter.mpr ⟨(T.mapOrderEmbedding_mem_iff _ _).mpr ht,hl,hr⟩
  · intro h
    obtain ⟨ht,hl,hr⟩ := Finset.mem_filter.mp h
    obtain ⟨b,hb,rfl⟩ := (T.mem_mapOrderEmbedding_iff _ _).mp ht
    exact ⟨b,Finset.mem_filter.mpr ⟨hb,hl,hr⟩,rfl⟩

def Comparison (t k : Nat) (R : Nat → Bool) :=
  let f := plainHost t k
  ∃ w, MarkedUnique (2+t) (fun i => f.mask i || R i.val) w (Trace.maskedTarget f.target (fun i => R i.val))

private theorem compare_lift (t k : Nat) (R L : Nat → Bool)
    (agree : ∀ i, L (g t i)=R i)
    (small : Clean 2 (Trace.maskedTarget (host k).target (fun i => R i.val))) : Comparison t k L := by
  let e := site t k
  let D (i : Fin (plainHost t k).symbols.length) := L i.val
  have masks : D ∘ e = fun i => R i.val := funext (fun i => agree i.val)
  have old := clean_lift e _ (fun a => (PeriodicSpacing.span_iff (by decide : 0<2) t a.left.val a.right.val).symm) small
  have eq := cut_map e (host k).target D
  have mapped := congrArg (fun M => (Trace.maskedTarget (host k).target M).mapOrderEmbedding e) masks.symm
  have cutEq := mapped.trans eq
  have tgt : (plainHost t k).target = (host k).target.mapOrderEmbedding e :=
    PlainSpace.target_eq _ _ _ _
  have old2 : Clean (2+t) (Trace.maskedTarget (plainHost t k).target D) :=
    (cutEq.trans (congrArg (fun T => Trace.maskedTarget T D) tgt.symm)) ▸ old
  obtain ⟨w,_,hw⟩ := old2
  refine ⟨w,⟨hw.1,?_⟩,fun S hs => hw.2 S hs.1⟩
  intro a ha
  obtain ⟨_,hl,hr⟩ := Finset.mem_filter.mp ha
  have pm := plain_mask (PlainSpace.plain (g t) (host k) 0)
  exact ⟨Bool.or_eq_false_iff.mpr ⟨pm _,hl⟩,Bool.or_eq_false_iff.mpr ⟨pm _,hr⟩⟩

theorem terminals (t k) : Comparison t k (innerLarge t k) ∧ Comparison t k (outerLarge t k) := by
  constructor
  · exact compare_lift t k _ _ (fun i => by simp [innerLarge,inner,(gmono t).le_iff_le,(gmono t).lt_iff_lt]) (upper_clean k)
  · exact compare_lift t k _ _ (fun i => by simp [outerLarge,outer,(gmono t).le_iff_le,(gmono t).lt_iff_lt]) (lower_clean k)

#print axioms terminals
end RNA.Hairpin.Locality.Windows.Native
