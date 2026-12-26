import BalancedDesign.GapArcs
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover
set_option maxHeartbeats 0
set_option maxRecDepth 8192
set_option linter.unusedSimpArgs false
theorem block3 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 2) ^^^ 1 = enc (w 3))) := by
  have h := excluded design [e2_3] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block8 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 4) ^^^ 1 = enc (w 5))) := by
  have h := excluded design [e4_5] [e0_6, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block13 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 9) ^^^ 1 = enc (w 11))) := by
  have h := excluded design [e9_11] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block18 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 10) ^^^ 1 = enc (w 12))) := by
  have h := excluded design [e10_12] [e0_6, e1_5, e7_20, e8_19, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block23 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 19))) := by
  have h := excluded design [e11_19] [e0_6, e1_5, e7_20, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block28 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 14) ^^^ 1 = enc (w 16))) := by
  have h := excluded design [e14_16] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block33 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 22) ^^^ 1 = enc (w 23))) := by
  have h := excluded design [e22_23] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block38 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 23) ^^^ 1 = enc (w 26))) := by
  have h := excluded design [e23_26] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block43 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 24) ^^^ 1 = enc (w 32))) := by
  have h := excluded design [e24_32] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block48 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 27) ^^^ 1 = enc (w 28))) := by
  have h := excluded design [e27_28] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block53 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 28) ^^^ 1 = enc (w 31))) := by
  have h := excluded design [e28_31] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block58 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 36) ^^^ 1 = enc (w 38))) := by
  have h := excluded design [e36_38] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block63 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 37) ^^^ 1 = enc (w 46))) := by
  have h := excluded design [e37_46] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block68 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 38) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e38_47] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block73 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 41) ^^^ 1 = enc (w 43))) := by
  have h := excluded design [e41_43] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block78 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 43) ^^^ 1 = enc (w 44))) := by
  have h := excluded design [e43_44] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block83 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 0) ^^^ 1 = enc (w 34)) ∧ (enc (w 6) ^^^ 1 = enc (w 21))) := by
  have h := excluded design [e0_34, e6_21] [e1_5, e7_20, e8_19, e12_18, e13_17, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block88 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 8) ^^^ 1 = enc (w 12)) ∧ (enc (w 18) ^^^ 1 = enc (w 19))) := by
  have h := excluded design [e8_12, e18_19] [e0_6, e1_5, e7_20, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block93 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 26) ^^^ 1 = enc (w 27)) ∧ (enc (w 31) ^^^ 1 = enc (w 32))) := by
  have h := excluded design [e26_27, e31_32] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block98 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 6) ^^^ 1 = enc (w 8)) ∧ (enc (w 5) ^^^ 1 = enc (w 9)) ∧ (enc (w 2) ^^^ 1 = enc (w 19)) ∧ (enc (w 1) ^^^ 1 = enc (w 20))) := by
  have h := excluded design [e6_8, e5_9, e2_19, e1_20] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block103 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 6)) ∧ (enc (w 2) ^^^ 1 = enc (w 35)) ∧ (enc (w 43) ^^^ 1 = enc (w 46)) ∧ (enc (w 42) ^^^ 1 = enc (w 47)) ∧ (enc (w 40) ^^^ 1 = enc (w 48)) ∧ (enc (w 0) ^^^ 1 = enc (w 36))) := by
  have h := excluded design [e3_6, e2_35, e43_46, e42_47, e40_48, e0_36] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block108 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 17) ^^^ 1 = enc (w 20)) ∧ (enc (w 15) ^^^ 1 = enc (w 21)) ∧ (enc (w 14) ^^^ 1 = enc (w 22)) ∧ (enc (w 13) ^^^ 1 = enc (w 23)) ∧ (enc (w 12) ^^^ 1 = enc (w 33)) ∧ (enc (w 8) ^^^ 1 = enc (w 34))) := by
  have h := excluded design [e17_20, e15_21, e14_22, e13_23, e12_33, e8_34] [e0_6, e1_5, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block113 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 6)) ∧ (enc (w 2) ^^^ 1 = enc (w 22)) ∧ (enc (w 29) ^^^ 1 = enc (w 32)) ∧ (enc (w 28) ^^^ 1 = enc (w 33)) ∧ (enc (w 27) ^^^ 1 = enc (w 34)) ∧ (enc (w 0) ^^^ 1 = enc (w 26))) := by
  have h := excluded design [e3_6, e2_22, e29_32, e28_33, e27_34, e0_26] [e7_20, e8_19, e12_18, e13_17, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block118 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 6)) ∧ (enc (w 2) ^^^ 1 = enc (w 36)) ∧ (enc (w 43) ^^^ 1 = enc (w 46)) ∧ (enc (w 42) ^^^ 1 = enc (w 47)) ∧ (enc (w 41) ^^^ 1 = enc (w 48)) ∧ (enc (w 0) ^^^ 1 = enc (w 40))) := by
  have h := excluded design [e3_6, e2_36, e43_46, e42_47, e41_48, e0_40] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block123 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 20)) ∧ (enc (w 10) ^^^ 1 = enc (w 23)) ∧ (enc (w 9) ^^^ 1 = enc (w 24)) ∧ (enc (w 7) ^^^ 1 = enc (w 25))) := by
  have h := excluded design [e11_20, e10_23, e9_24, e7_25] [e0_6, e1_5, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block128 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 20) ^^^ 1 = enc (w 36)) ∧ (enc (w 19) ^^^ 1 = enc (w 40)) ∧ (enc (w 9) ^^^ 1 = enc (w 41)) ∧ (enc (w 8) ^^^ 1 = enc (w 42)) ∧ (enc (w 45) ^^^ 1 = enc (w 48)) ∧ (enc (w 7) ^^^ 1 = enc (w 43))) := by
  have h := excluded design [e20_36, e19_40, e9_41, e8_42, e45_48, e7_43] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block133 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 7)) ∧ (enc (w 2) ^^^ 1 = enc (w 8)) ∧ (enc (w 1) ^^^ 1 = enc (w 9)) ∧ (enc (w 0) ^^^ 1 = enc (w 19))) := by
  have h := excluded design [e5_7, e2_8, e1_9, e0_19] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block138 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 19) ^^^ 1 = enc (w 21)) ∧ (enc (w 18) ^^^ 1 = enc (w 22)) ∧ (enc (w 17) ^^^ 1 = enc (w 23)) ∧ (enc (w 14) ^^^ 1 = enc (w 33)) ∧ (enc (w 12) ^^^ 1 = enc (w 34)) ∧ (enc (w 7) ^^^ 1 = enc (w 9))) := by
  have h := excluded design [e19_21, e18_22, e17_23, e14_33, e12_34, e7_9] [e0_6, e1_5, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block143 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 22) ^^^ 1 = enc (w 28)) ∧ (enc (w 21) ^^^ 1 = enc (w 29)) ∧ (enc (w 6) ^^^ 1 = enc (w 30)) ∧ (enc (w 4) ^^^ 1 = enc (w 32)) ∧ (enc (w 3) ^^^ 1 = enc (w 33)) ∧ (enc (w 0) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e22_28, e21_29, e6_30, e4_32, e3_33, e0_2] [e7_20, e8_19, e12_18, e13_17, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block148 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 21) ^^^ 1 = enc (w 23)) ∧ (enc (w 20) ^^^ 1 = enc (w 26)) ∧ (enc (w 19) ^^^ 1 = enc (w 28)) ∧ (enc (w 9) ^^^ 1 = enc (w 31)) ∧ (enc (w 8) ^^^ 1 = enc (w 32)) ∧ (enc (w 7) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e21_23, e20_26, e19_28, e9_31, e8_32, e7_33] [e0_6, e1_5, e12_18, e13_17, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block153 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 35)) ∧ (enc (w 2) ^^^ 1 = enc (w 36)) ∧ (enc (w 1) ^^^ 1 = enc (w 37)) ∧ (enc (w 0) ^^^ 1 = enc (w 38))) := by
  have h := excluded design [e3_35, e2_36, e1_37, e0_38] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block158 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 6) ^^^ 1 = enc (w 23)) ∧ (enc (w 5) ^^^ 1 = enc (w 24)) ∧ (enc (w 3) ^^^ 1 = enc (w 33)) ∧ (enc (w 2) ^^^ 1 = enc (w 34))) := by
  have h := excluded design [e6_23, e5_24, e3_33, e2_34] [e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
end RNA.Balanced.Gap49
