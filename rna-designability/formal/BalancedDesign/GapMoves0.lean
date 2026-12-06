import BalancedDesign.GapArcs
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover
set_option maxHeartbeats 0
set_option maxRecDepth 8192
set_option linter.unusedSimpArgs false
theorem block0 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 1) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e1_2] [e0_6, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block5 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 2) ^^^ 1 = enc (w 5))) := by
  have h := excluded design [e2_5] [e0_6, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block10 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 8) ^^^ 1 = enc (w 10))) := by
  have h := excluded design [e8_10] [e0_6, e1_5, e7_20, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block15 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 9) ^^^ 1 = enc (w 18))) := by
  have h := excluded design [e9_18] [e0_6, e1_5, e7_20, e8_19, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block20 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 10) ^^^ 1 = enc (w 19))) := by
  have h := excluded design [e10_19] [e0_6, e1_5, e7_20, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block25 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 13) ^^^ 1 = enc (w 15))) := by
  have h := excluded design [e13_15] [e0_6, e1_5, e7_20, e8_19, e12_18, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block30 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 15) ^^^ 1 = enc (w 16))) := by
  have h := excluded design [e15_16] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block35 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 22) ^^^ 1 = enc (w 25))) := by
  have h := excluded design [e22_25] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block40 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 23) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e23_33] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block45 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 25) ^^^ 1 = enc (w 26))) := by
  have h := excluded design [e25_26] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block50 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 27) ^^^ 1 = enc (w 30))) := by
  have h := excluded design [e27_30] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block55 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 29) ^^^ 1 = enc (w 31))) := by
  have h := excluded design [e29_31] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block60 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 37) ^^^ 1 = enc (w 38))) := by
  have h := excluded design [e37_38] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block65 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 38) ^^^ 1 = enc (w 39))) := by
  have h := excluded design [e38_39] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block70 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 39) ^^^ 1 = enc (w 46))) := by
  have h := excluded design [e39_46] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block75 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 42) ^^^ 1 = enc (w 43))) := by
  have h := excluded design [e42_43] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block80 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 44) ^^^ 1 = enc (w 45))) := by
  have h := excluded design [e44_45] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block85 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 7) ^^^ 1 = enc (w 8)) ∧ (enc (w 19) ^^^ 1 = enc (w 20))) := by
  have h := excluded design [e7_8, e19_20] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block90 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 21) ^^^ 1 = enc (w 22)) ∧ (enc (w 33) ^^^ 1 = enc (w 34))) := by
  have h := excluded design [e21_22, e33_34] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block95 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 36) ^^^ 1 = enc (w 40)) ∧ (enc (w 46) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e36_40, e46_47] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block100 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 7) ^^^ 1 = enc (w 9)) ∧ (enc (w 2) ^^^ 1 = enc (w 6)) ∧ (enc (w 1) ^^^ 1 = enc (w 10)) ∧ (enc (w 0) ^^^ 1 = enc (w 19))) := by
  have h := excluded design [e7_9, e2_6, e1_10, e0_19] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block105 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 4) ^^^ 1 = enc (w 6)) ∧ (enc (w 3) ^^^ 1 = enc (w 35)) ∧ (enc (w 2) ^^^ 1 = enc (w 36)) ∧ (enc (w 1) ^^^ 1 = enc (w 37))) := by
  have h := excluded design [e4_6, e3_35, e2_36, e1_37] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block110 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 37)) ∧ (enc (w 10) ^^^ 1 = enc (w 38)) ∧ (enc (w 9) ^^^ 1 = enc (w 39)) ∧ (enc (w 8) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e11_37, e10_38, e9_39, e8_47] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block115 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 28) ^^^ 1 = enc (w 32)) ∧ (enc (w 23) ^^^ 1 = enc (w 27))) := by
  have h := excluded design [e28_32, e23_27] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block120 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 42) ^^^ 1 = enc (w 46)) ∧ (enc (w 37) ^^^ 1 = enc (w 41))) := by
  have h := excluded design [e42_46, e37_41] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block125 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 6)) ∧ (enc (w 2) ^^^ 1 = enc (w 7)) ∧ (enc (w 15) ^^^ 1 = enc (w 18)) ∧ (enc (w 14) ^^^ 1 = enc (w 19)) ∧ (enc (w 12) ^^^ 1 = enc (w 20)) ∧ (enc (w 0) ^^^ 1 = enc (w 8))) := by
  have h := excluded design [e3_6, e2_7, e15_18, e14_19, e12_20, e0_8] [e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block130 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 34) ^^^ 1 = enc (w 37)) ∧ (enc (w 25) ^^^ 1 = enc (w 38)) ∧ (enc (w 24) ^^^ 1 = enc (w 39)) ∧ (enc (w 21) ^^^ 1 = enc (w 23))) := by
  have h := excluded design [e34_37, e25_38, e24_39, e21_23] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block135 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 23)) ∧ (enc (w 4) ^^^ 1 = enc (w 33)) ∧ (enc (w 3) ^^^ 1 = enc (w 34)) ∧ (enc (w 0) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e5_23, e4_33, e3_34, e0_2] [e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block140 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 21) ^^^ 1 = enc (w 23)) ∧ (enc (w 5) ^^^ 1 = enc (w 27)) ∧ (enc (w 4) ^^^ 1 = enc (w 28)) ∧ (enc (w 3) ^^^ 1 = enc (w 29)) ∧ (enc (w 2) ^^^ 1 = enc (w 30)) ∧ (enc (w 1) ^^^ 1 = enc (w 31))) := by
  have h := excluded design [e21_23, e5_27, e4_28, e3_29, e2_30, e1_31] [e7_20, e8_19, e12_18, e13_17, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block145 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 35) ^^^ 1 = enc (w 37)) ∧ (enc (w 34) ^^^ 1 = enc (w 40)) ∧ (enc (w 33) ^^^ 1 = enc (w 42)) ∧ (enc (w 23) ^^^ 1 = enc (w 45)) ∧ (enc (w 22) ^^^ 1 = enc (w 46)) ∧ (enc (w 21) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e35_37, e34_40, e33_42, e23_45, e22_46, e21_47] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block150 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 35) ^^^ 1 = enc (w 37)) ∧ (enc (w 20) ^^^ 1 = enc (w 40)) ∧ (enc (w 19) ^^^ 1 = enc (w 42)) ∧ (enc (w 9) ^^^ 1 = enc (w 45)) ∧ (enc (w 8) ^^^ 1 = enc (w 46)) ∧ (enc (w 7) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e35_37, e20_40, e19_42, e9_45, e8_46, e7_47] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block155 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 25) ^^^ 1 = enc (w 35)) ∧ (enc (w 24) ^^^ 1 = enc (w 37)) ∧ (enc (w 39) ^^^ 1 = enc (w 48)) ∧ (enc (w 23) ^^^ 1 = enc (w 38))) := by
  have h := excluded design [e25_35, e24_37, e39_48, e23_38] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block160 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 35)) ∧ (enc (w 10) ^^^ 1 = enc (w 37)) ∧ (enc (w 39) ^^^ 1 = enc (w 48)) ∧ (enc (w 9) ^^^ 1 = enc (w 38))) := by
  have h := excluded design [e11_35, e10_37, e39_48, e9_38] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
end RNA.Balanced.Gap49
