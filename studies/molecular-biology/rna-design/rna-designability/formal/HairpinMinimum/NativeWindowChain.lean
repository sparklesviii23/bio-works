import HairpinMinimum.NativeWindowTop
import HairpinMinimum.NativeWindowMiddle
import HairpinMinimum.NativeWindowBottom
import HairpinMinimum.NativeHostDefs
namespace RNA.Hairpin.Locality.Windows.Native

open Forest

private def Full (f : Forest) (w : Nat → Nucleotide) :=
  MarkedUnique 2 f.mask (fun i => w i.val) f.target

private theorem crop (c : Context) (b : Forest) (v : valid 2 b) {w} (h : Full (c.fill b) w) :
    Full b (fun j => w (c.before.length+j)) :=
  (c.crop_trace b _ _ (target_geometry _) (target_geometry _)).restrict_unique
    (target_valid v) (target_open _) h

private theorem collapse (c : Context) (b : Forest) (len : 2 ≤ b.symbols.length)
    (v : valid 2 (c.fill (blocks 2))) {w} (h : Full (c.fill b) w) :
    Full (c.fill (blocks 2)) (fun j =>
      w (if j < c.before.length+2 then j else j+(b.symbols.length-2))) :=
  (c.slot_trace b 2 len _ _ (target_geometry _) (target_geometry _)).restrict_unique
    (target_valid v) (target_open _) h

private theorem top_rule {w} (h : Full (upperSlot.fill (blocks 2)) w) :
    State (fun i => bits (w i)) Top.after := by
  let f := upperSlot.fill (blocks 2)
  have maskEq : f.mask = Top.mask := List.ofFn_injective (n := Top.n) rfl
  have targetEq : f.target = Top.target := by
    apply geometry_injective
    rw [target_geometry]
    decide
  change MarkedUnique 2 f.mask _ f.target at h
  rw [maskEq,targetEq] at h
  simpa [State,goodRows,fixed,reference,Holds,Atom.holds,toBits,Top.n,Top.after] using Top.constraint _ h

private theorem mid_rule {w} (h : Full ((nest 3).fill (blocks 2)) w) :
    State (fun i => bits (w i)) Middle.before → State (fun i => bits (w i)) Middle.after := by
  let f := (nest 3).fill (blocks 2)
  have maskEq : f.mask = Middle.mask := List.ofFn_injective (n := Middle.n) rfl
  have targetEq : f.target = Middle.target := by
    apply geometry_injective
    rw [target_geometry]
    decide
  change MarkedUnique 2 f.mask _ f.target at h
  rw [maskEq,targetEq] at h
  simpa [State,goodRows,fixed,reference,Holds,Atom.holds,toBits,Middle.n,Middle.before,Middle.after]
    using Middle.constraint _ h

private theorem bot_rule {w} (h : Full (chain 2) w) :
    ¬ State (fun i => bits (w i)) Bottom.before := by
  let f := chain 2
  have maskEq : f.mask = Bottom.mask := List.ofFn_injective (n := Bottom.n) rfl
  have targetEq : f.target = Bottom.target := by
    apply geometry_injective
    rw [target_geometry]
    decide
  change MarkedUnique 2 f.mask _ f.target at h
  rw [maskEq,targetEq] at h
  simpa [State,goodRows,fixed,reference,Holds,Atom.holds,toBits,Bottom.n,Bottom.before]
    using Bottom.constraint _ h

private def first (k : Nat) : List Nat :=
  [0,25+9*k,27+9*k,30+9*k,31+9*k,32+9*k,1,17+9*k,19+9*k,22+9*k,23+9*k,24+9*k]

private theorem reindex (w : Nat → BitVec 2) (f : Nat → Nat)
    (a b c d e g h i j k l m : Nat) :
    State (w ∘ f) [a,b,c,d,e,g,h,i,j,k,l,m] ↔
      State w ([a,b,c,d,e,g,h,i,j,k,l,m].map f) := by
  simp [State,goodRows,reference,Holds,Atom.holds,fixed]

private theorem first_mid_before (k : Nat) :
    Middle.before.map (fun j => if j < 5 then j else j+(9*k+15-2)) = first (k+1) := by
  simp [Middle.before,first]; omega

private theorem first_mid_after (k : Nat) :
    Middle.after.map (fun j => if j < 5 then j else j+(9*k+15-2)) =
      (first k).map (fun j => 1+j) := by
  simp [Middle.after,first]; omega

private theorem first_top (k : Nat) :
    Top.after.map (fun j => if j < 12 then j else j+(9*k+15-2)) =
      (first k).map (fun j => 8+j) := by
  simp [Top.after,first]; omega

private theorem impossible (k : Nat) (w : Nat → Nucleotide) (h : Full (chain (k+2)) w)
    (inv : State (fun i => bits (w i)) (first k)) : False := by
  induction k generalizing w with
  | zero => exact bot_rule h inv
  | succ k ih =>
    have cut := collapse (nest 3) (chain k) (by rw [chain_length]; omega)
      (by unfold valid; decide) ((nested 3 k).symm ▸ h)
    have step := mid_rule cut
    have pref : (nest 3).before.length = 3 := by decide
    rw [pref,chain_length] at step
    let F (j : Nat) := if j < 5 then j else j+(9*k+15-2)
    change State ((fun i => bits (w i)) ∘ F) Middle.before →
      State ((fun i => bits (w i)) ∘ F) Middle.after at step
    have source : State ((fun i => bits (w i)) ∘ F) Middle.before := by
      unfold Middle.before
      rw [reindex]
      change State _ (Middle.before.map F)
      simpa only [F,first_mid_before] using inv
    have next := step source
    unfold Middle.after at next
    rw [reindex] at next
    change State _ (Middle.after.map F) at next
    rw [show Middle.after.map F = (first k).map (fun j => 1+j) from first_mid_after k] at next
    have rest := crop cell (chain (k+2)) (chain_valid_at _ _) h
    apply ih _ rest
    change State ((fun i => bits (w i)) ∘ (fun j => cell.before.length+j)) (first k)
    have off : cell.before.length = 1 := by decide
    rw [off]
    unfold first
    rw [reindex]
    exact next

theorem bad_host (k : Nat) : Bad 2 (host (k+2)) := by
  refine ⟨host_valid _,?_,?_⟩
  · simp [host,outside,Context.fill,Forest.append,pairs]
  · intro des
    obtain ⟨ws,hw⟩ := (design_iff_word _ _).mp des
    let w (i : Nat) := if h : i < (host (k+2)).symbols.length then ws ⟨i,h⟩ else .A
    have full : Full (host (k+2)) w := by simpa [Full,w] using hw
    have localTop := collapse upperSlot (chain k) (by rw [chain_length]; omega)
      (by unfold valid; decide) ((top_nested k).symm ▸ full)
    have begin := top_rule localTop
    have pref : upperSlot.before.length = 10 := by decide
    rw [pref,chain_length] at begin
    let F (j : Nat) := if j < 12 then j else j+(9*k+15-2)
    change State ((fun i => bits (w i)) ∘ F) Top.after at begin
    unfold Top.after at begin
    rw [reindex] at begin
    change State _ (Top.after.map F) at begin
    rw [show Top.after.map F = (first k).map (fun j => 8+j) from first_top k] at begin
    have rest := crop outside (chain (k+2)) (chain_valid_at _ _) full
    apply impossible k _ rest
    change State ((fun i => bits (w i)) ∘ (fun j => outside.before.length+j)) (first k)
    have off : outside.before.length = 8 := by decide
    rw [off]
    unfold first
    rw [reindex]
    exact begin

#print axioms bad_host
end RNA.Hairpin.Locality.Windows.Native
