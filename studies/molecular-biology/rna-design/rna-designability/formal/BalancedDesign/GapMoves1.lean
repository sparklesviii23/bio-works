import BalancedDesign.GapArcs
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover
set_option maxHeartbeats 0
set_option maxRecDepth 8192
set_option linter.unusedSimpArgs false
theorem block1 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 1) ^^^ 1 = enc (w 3))) := by
  have h := excluded design [e1_3] [e0_6, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block6 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 4))) := by
  have h := excluded design [e3_4] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block11 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 8) ^^^ 1 = enc (w 11))) := by
  have h := excluded design [e8_11] [e0_6, e1_5, e7_20, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block16 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 9) ^^^ 1 = enc (w 19))) := by
  have h := excluded design [e9_19] [e0_6, e1_5, e7_20, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block21 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 12))) := by
  have h := excluded design [e11_12] [e0_6, e1_5, e7_20, e8_19, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block26 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 13) ^^^ 1 = enc (w 16))) := by
  have h := excluded design [e13_16] [e0_6, e1_5, e7_20, e8_19, e12_18, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block31 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 15) ^^^ 1 = enc (w 17))) := by
  have h := excluded design [e15_17] [e0_6, e1_5, e7_20, e8_19, e12_18, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block36 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 23) ^^^ 1 = enc (w 24))) := by
  have h := excluded design [e23_24] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block41 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 24) ^^^ 1 = enc (w 25))) := by
  have h := excluded design [e24_25] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block46 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 25) ^^^ 1 = enc (w 32))) := by
  have h := excluded design [e25_32] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block51 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 28) ^^^ 1 = enc (w 29))) := by
  have h := excluded design [e28_29] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block56 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 30) ^^^ 1 = enc (w 31))) := by
  have h := excluded design [e30_31] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block61 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 37) ^^^ 1 = enc (w 39))) := by
  have h := excluded design [e37_39] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block66 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 38) ^^^ 1 = enc (w 40))) := by
  have h := excluded design [e38_40] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block71 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 39) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e39_47] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block76 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 42) ^^^ 1 = enc (w 44))) := by
  have h := excluded design [e42_44] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block81 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 0) ^^^ 1 = enc (w 1)) ∧ (enc (w 5) ^^^ 1 = enc (w 6))) := by
  have h := excluded design [e0_1, e5_6] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block86 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 7) ^^^ 1 = enc (w 34)) ∧ (enc (w 20) ^^^ 1 = enc (w 21))) := by
  have h := excluded design [e7_34, e20_21] [e0_6, e1_5, e8_19, e12_18, e13_17, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block91 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 21) ^^^ 1 = enc (w 48)) ∧ (enc (w 34) ^^^ 1 = enc (w 35))) := by
  have h := excluded design [e21_48, e34_35] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e22_33, e26_32, e27_31, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block96 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 40) ^^^ 1 = enc (w 41)) ∧ (enc (w 45) ^^^ 1 = enc (w 46))) := by
  have h := excluded design [e40_41, e45_46] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block101 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 12) ^^^ 1 = enc (w 14)) ∧ (enc (w 9) ^^^ 1 = enc (w 17))) := by
  have h := excluded design [e12_14, e9_17] [e0_6, e1_5, e7_20, e8_19, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block106 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 26) ^^^ 1 = enc (w 28)) ∧ (enc (w 23) ^^^ 1 = enc (w 31))) := by
  have h := excluded design [e26_28, e23_31] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block111 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 23)) ∧ (enc (w 10) ^^^ 1 = enc (w 24)) ∧ (enc (w 9) ^^^ 1 = enc (w 25)) ∧ (enc (w 8) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e11_23, e10_24, e9_25, e8_33] [e0_6, e1_5, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block116 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 20) ^^^ 1 = enc (w 23)) ∧ (enc (w 11) ^^^ 1 = enc (w 24)) ∧ (enc (w 10) ^^^ 1 = enc (w 25)) ∧ (enc (w 7) ^^^ 1 = enc (w 9))) := by
  have h := excluded design [e20_23, e11_24, e10_25, e7_9] [e0_6, e1_5, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block121 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 20) ^^^ 1 = enc (w 37)) ∧ (enc (w 11) ^^^ 1 = enc (w 38)) ∧ (enc (w 10) ^^^ 1 = enc (w 39)) ∧ (enc (w 7) ^^^ 1 = enc (w 9))) := by
  have h := excluded design [e20_37, e11_38, e10_39, e7_9] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block126 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 20) ^^^ 1 = enc (w 22)) ∧ (enc (w 19) ^^^ 1 = enc (w 26)) ∧ (enc (w 9) ^^^ 1 = enc (w 27)) ∧ (enc (w 8) ^^^ 1 = enc (w 28)) ∧ (enc (w 31) ^^^ 1 = enc (w 34)) ∧ (enc (w 7) ^^^ 1 = enc (w 29))) := by
  have h := excluded design [e20_22, e19_26, e9_27, e8_28, e31_34, e7_29] [e0_6, e1_5, e12_18, e13_17, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block131 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 4) ^^^ 1 = enc (w 6)) ∧ (enc (w 3) ^^^ 1 = enc (w 7)) ∧ (enc (w 2) ^^^ 1 = enc (w 8)) ∧ (enc (w 1) ^^^ 1 = enc (w 9))) := by
  have h := excluded design [e4_6, e3_7, e2_8, e1_9] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block136 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 7) ^^^ 1 = enc (w 9)) ∧ (enc (w 5) ^^^ 1 = enc (w 13)) ∧ (enc (w 4) ^^^ 1 = enc (w 14)) ∧ (enc (w 3) ^^^ 1 = enc (w 15)) ∧ (enc (w 2) ^^^ 1 = enc (w 16)) ∧ (enc (w 1) ^^^ 1 = enc (w 17))) := by
  have h := excluded design [e7_9, e5_13, e4_14, e3_15, e2_16, e1_17] [e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block141 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 33) ^^^ 1 = enc (w 35)) ∧ (enc (w 32) ^^^ 1 = enc (w 36)) ∧ (enc (w 31) ^^^ 1 = enc (w 37)) ∧ (enc (w 28) ^^^ 1 = enc (w 47)) ∧ (enc (w 26) ^^^ 1 = enc (w 48)) ∧ (enc (w 21) ^^^ 1 = enc (w 23))) := by
  have h := excluded design [e33_35, e32_36, e31_37, e28_47, e26_48, e21_23] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block146 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 9)) ∧ (enc (w 4) ^^^ 1 = enc (w 19)) ∧ (enc (w 3) ^^^ 1 = enc (w 20)) ∧ (enc (w 0) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e5_9, e4_19, e3_20, e0_2] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block151 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 6) ^^^ 1 = enc (w 9)) ∧ (enc (w 5) ^^^ 1 = enc (w 10)) ∧ (enc (w 3) ^^^ 1 = enc (w 19)) ∧ (enc (w 2) ^^^ 1 = enc (w 20))) := by
  have h := excluded design [e6_9, e5_10, e3_19, e2_20] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block156 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 35) ^^^ 1 = enc (w 37)) ∧ (enc (w 11) ^^^ 1 = enc (w 38)) ∧ (enc (w 10) ^^^ 1 = enc (w 39)) ∧ (enc (w 9) ^^^ 1 = enc (w 48))) := by
  have h := excluded design [e35_37, e11_38, e10_39, e9_48] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block161 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 35) ^^^ 1 = enc (w 37)) ∧ (enc (w 25) ^^^ 1 = enc (w 38)) ∧ (enc (w 24) ^^^ 1 = enc (w 39)) ∧ (enc (w 23) ^^^ 1 = enc (w 48))) := by
  have h := excluded design [e35_37, e25_38, e24_39, e23_48] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
end RNA.Balanced.Gap49
