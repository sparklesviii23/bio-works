import HairpinMinimum.BlockedRun
namespace RNA.Hairpin.Locality
namespace Stretch
variable {n q : Nat}

/-- Uniform padding adds q-1 blocked positions after each original site,
including trailing padding. The empty sequence stays empty. -/
def emb (n q : Nat) (hq : 0 < q) : Fin n ↪o Fin (n*q) :=
  OrderEmbedding.ofStrictMono (fun i => ⟨i.val*q,Nat.mul_lt_mul_of_pos_right i.isLt hq⟩)
    (fun _ _ h => Nat.mul_lt_mul_of_pos_right h hq)

noncomputable def mask (hq : 0 < q) (A : Fin n → Bool) (j : Fin (n*q)) : Bool := by
  classical
  exact if h : ∃ i, emb n q hq i = j then A h.choose else true

private theorem agrees (hq : 0 < q) (A : Fin n → Bool) : mask hq A ∘ emb n q hq = A := by
  funext i
  simp only [Function.comp_apply,mask]
  split
  · rename_i h
    exact congrArg A ((emb n q hq).injective h.choose_spec)
  · rename_i h
    exact (h ⟨i,rfl⟩).elim

private theorem open_range (hq : 0 < q) (A : Fin n → Bool) (j : Fin (n*q))
    (h : mask hq A j = false) : ∃ i, emb n q hq i = j := by
  by_contra miss
  simp [mask,miss] at h

theorem word_iff (θ : Nat) (hq : 0 < q) (A : Fin n → Bool) (T : SecondaryStructure n)
    (w : Sequence (n*q)) :
    MarkedUnique (θ*q) (mask hq A) w (T.mapOrderEmbedding (emb n q hq)) ↔
      MarkedUnique θ A (w ∘ emb n q hq) T := by
  have span (a : Arc n) : a.left.val + θ < a.right.val ↔
      ((emb n q hq) a.left).val + θ*q < ((emb n q hq) a.right).val := by
    change _ ↔ a.left.val*q+θ*q < a.right.val*q
    rw [← Nat.add_mul]
    exact (Nat.mul_lt_mul_right hq).symm
  have eq := marked_equiv_of_range (emb n q hq) (mask hq A) w T
    (fun a h => (span a).mp h) (fun a _ h => (span a).mpr h) (open_range hq A)
  simpa only [agrees] using eq

theorem design_iff (θ : Nat) (hq : 0 < q) (A : Fin n → Bool) (T : SecondaryStructure n) :
    (∃ w, MarkedUnique (θ*q) (mask hq A) w (T.mapOrderEmbedding (emb n q hq))) ↔
      ∃ v, MarkedUnique θ A v T := by
  constructor
  · rintro ⟨w,hw⟩
    exact ⟨_,(word_iff θ hq A T w).mp hw⟩
  · rintro ⟨v,hv⟩
    let w := Function.extend (emb n q hq) v (fun _ => Nucleotide.A)
    have agree : w ∘ emb n q hq = v := Function.extend_comp (emb n q hq).injective _ _
    exact ⟨w,(word_iff θ hq A T w).mpr (agree.symm ▸ hv)⟩

#print axioms word_iff
#print axioms design_iff
end Stretch
end RNA.Hairpin.Locality
