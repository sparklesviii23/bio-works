import BalancedDesign.GapArcs
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover
set_option maxHeartbeats 0
set_option maxRecDepth 8192
set_option linter.unusedSimpArgs false
theorem block2 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 1) ^^^ 1 = enc (w 4))) := by
  have h := excluded design [e1_4] [e0_6, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block7 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 5))) := by
  have h := excluded design [e3_5] [e0_6, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block12 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 9) ^^^ 1 = enc (w 10))) := by
  have h := excluded design [e9_10] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block17 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 10) ^^^ 1 = enc (w 11))) := by
  have h := excluded design [e10_11] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block22 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 18))) := by
  have h := excluded design [e11_18] [e0_6, e1_5, e7_20, e8_19, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block27 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 14) ^^^ 1 = enc (w 15))) := by
  have h := excluded design [e14_15] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block32 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 16) ^^^ 1 = enc (w 17))) := by
  have h := excluded design [e16_17] [e0_6, e1_5, e7_20, e8_19, e12_18, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block37 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 23) ^^^ 1 = enc (w 25))) := by
  have h := excluded design [e23_25] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block42 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 24) ^^^ 1 = enc (w 26))) := by
  have h := excluded design [e24_26] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block47 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 25) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e25_33] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block52 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 28) ^^^ 1 = enc (w 30))) := by
  have h := excluded design [e28_30] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block57 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 36) ^^^ 1 = enc (w 37))) := by
  have h := excluded design [e36_37] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block62 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 37) ^^^ 1 = enc (w 40))) := by
  have h := excluded design [e37_40] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block67 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 38) ^^^ 1 = enc (w 46))) := by
  have h := excluded design [e38_46] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block72 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 41) ^^^ 1 = enc (w 42))) := by
  have h := excluded design [e41_42] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block77 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 42) ^^^ 1 = enc (w 45))) := by
  have h := excluded design [e42_45] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block82 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 0) ^^^ 1 = enc (w 20)) ∧ (enc (w 6) ^^^ 1 = enc (w 7))) := by
  have h := excluded design [e0_20, e6_7] [e1_5, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block87 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 7) ^^^ 1 = enc (w 48)) ∧ (enc (w 20) ^^^ 1 = enc (w 35))) := by
  have h := excluded design [e7_48, e20_35] [e0_6, e1_5, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block92 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 22) ^^^ 1 = enc (w 26)) ∧ (enc (w 32) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e22_26, e32_33] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block97 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 40) ^^^ 1 = enc (w 42)) ∧ (enc (w 37) ^^^ 1 = enc (w 45))) := by
  have h := excluded design [e40_42, e37_45] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block102 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 6)) ∧ (enc (w 2) ^^^ 1 = enc (w 8)) ∧ (enc (w 15) ^^^ 1 = enc (w 18)) ∧ (enc (w 14) ^^^ 1 = enc (w 19)) ∧ (enc (w 13) ^^^ 1 = enc (w 20)) ∧ (enc (w 0) ^^^ 1 = enc (w 12))) := by
  have h := excluded design [e3_6, e2_8, e15_18, e14_19, e13_20, e0_12] [e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block107 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 6)) ∧ (enc (w 2) ^^^ 1 = enc (w 21)) ∧ (enc (w 29) ^^^ 1 = enc (w 32)) ∧ (enc (w 28) ^^^ 1 = enc (w 33)) ∧ (enc (w 26) ^^^ 1 = enc (w 34)) ∧ (enc (w 0) ^^^ 1 = enc (w 22))) := by
  have h := excluded design [e3_6, e2_21, e29_32, e28_33, e26_34, e0_22] [e7_20, e8_19, e12_18, e13_17, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block112 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 6) ^^^ 1 = enc (w 22)) ∧ (enc (w 5) ^^^ 1 = enc (w 23)) ∧ (enc (w 2) ^^^ 1 = enc (w 33)) ∧ (enc (w 1) ^^^ 1 = enc (w 34))) := by
  have h := excluded design [e6_22, e5_23, e2_33, e1_34] [e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block117 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 6) ^^^ 1 = enc (w 36)) ∧ (enc (w 5) ^^^ 1 = enc (w 37)) ∧ (enc (w 2) ^^^ 1 = enc (w 47)) ∧ (enc (w 1) ^^^ 1 = enc (w 48))) := by
  have h := excluded design [e6_36, e5_37, e2_47, e1_48] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block122 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 20)) ∧ (enc (w 10) ^^^ 1 = enc (w 37)) ∧ (enc (w 9) ^^^ 1 = enc (w 38)) ∧ (enc (w 7) ^^^ 1 = enc (w 39))) := by
  have h := excluded design [e11_20, e10_37, e9_38, e7_39] [e0_6, e1_5, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block127 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 25) ^^^ 1 = enc (w 37)) ∧ (enc (w 24) ^^^ 1 = enc (w 38)) ∧ (enc (w 23) ^^^ 1 = enc (w 39)) ∧ (enc (w 22) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e25_37, e24_38, e23_39, e22_47] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block132 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 7)) ∧ (enc (w 9) ^^^ 1 = enc (w 20)) ∧ (enc (w 3) ^^^ 1 = enc (w 8)) ∧ (enc (w 0) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e5_7, e9_20, e3_8, e0_2] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block137 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 19) ^^^ 1 = enc (w 35)) ∧ (enc (w 18) ^^^ 1 = enc (w 36)) ∧ (enc (w 17) ^^^ 1 = enc (w 37)) ∧ (enc (w 14) ^^^ 1 = enc (w 47)) ∧ (enc (w 12) ^^^ 1 = enc (w 48)) ∧ (enc (w 7) ^^^ 1 = enc (w 9))) := by
  have h := excluded design [e19_35, e18_36, e17_37, e14_47, e12_48, e7_9] [e0_6, e1_5, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block142 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 35)) ∧ (enc (w 2) ^^^ 1 = enc (w 36)) ∧ (enc (w 1) ^^^ 1 = enc (w 37)) ∧ (enc (w 0) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e5_35, e2_36, e1_37, e0_47] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block147 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 8) ^^^ 1 = enc (w 14)) ∧ (enc (w 7) ^^^ 1 = enc (w 15)) ∧ (enc (w 6) ^^^ 1 = enc (w 16)) ∧ (enc (w 4) ^^^ 1 = enc (w 18)) ∧ (enc (w 3) ^^^ 1 = enc (w 19)) ∧ (enc (w 0) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e8_14, e7_15, e6_16, e4_18, e3_19, e0_2] [e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block152 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 25) ^^^ 1 = enc (w 34)) ∧ (enc (w 24) ^^^ 1 = enc (w 37)) ∧ (enc (w 23) ^^^ 1 = enc (w 38)) ∧ (enc (w 21) ^^^ 1 = enc (w 39))) := by
  have h := excluded design [e25_34, e24_37, e23_38, e21_39] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block157 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 21)) ∧ (enc (w 2) ^^^ 1 = enc (w 22)) ∧ (enc (w 1) ^^^ 1 = enc (w 23)) ∧ (enc (w 0) ^^^ 1 = enc (w 24))) := by
  have h := excluded design [e3_21, e2_22, e1_23, e0_24] [e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block162 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 3) ^^^ 1 = enc (w 7)) ∧ (enc (w 2) ^^^ 1 = enc (w 8)) ∧ (enc (w 1) ^^^ 1 = enc (w 9)) ∧ (enc (w 0) ^^^ 1 = enc (w 10))) := by
  have h := excluded design [e3_7, e2_8, e1_9, e0_10] [e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
end RNA.Balanced.Gap49
