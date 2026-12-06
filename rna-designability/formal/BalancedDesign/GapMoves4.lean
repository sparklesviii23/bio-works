import BalancedDesign.GapArcs
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover
set_option maxHeartbeats 0
set_option maxRecDepth 8192
set_option linter.unusedSimpArgs false
theorem block4 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 2) ^^^ 1 = enc (w 4))) := by
  have h := excluded design [e2_4] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block9 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 8) ^^^ 1 = enc (w 9))) := by
  have h := excluded design [e8_9] [e0_6, e1_5, e7_20, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block14 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 9) ^^^ 1 = enc (w 12))) := by
  have h := excluded design [e9_12] [e0_6, e1_5, e7_20, e8_19, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block19 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 10) ^^^ 1 = enc (w 18))) := by
  have h := excluded design [e10_18] [e0_6, e1_5, e7_20, e8_19, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block24 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 13) ^^^ 1 = enc (w 14))) := by
  have h := excluded design [e13_14] [e0_6, e1_5, e7_20, e8_19, e12_18, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block29 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 14) ^^^ 1 = enc (w 17))) := by
  have h := excluded design [e14_17] [e0_6, e1_5, e7_20, e8_19, e12_18, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block34 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 22) ^^^ 1 = enc (w 24))) := by
  have h := excluded design [e22_24] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block39 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 23) ^^^ 1 = enc (w 32))) := by
  have h := excluded design [e23_32] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block44 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 24) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e24_33] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block49 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 27) ^^^ 1 = enc (w 29))) := by
  have h := excluded design [e27_29] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block54 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 29) ^^^ 1 = enc (w 30))) := by
  have h := excluded design [e29_30] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block59 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 36) ^^^ 1 = enc (w 39))) := by
  have h := excluded design [e36_39] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block64 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 37) ^^^ 1 = enc (w 47))) := by
  have h := excluded design [e37_47] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block69 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 39) ^^^ 1 = enc (w 40))) := by
  have h := excluded design [e39_40] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block74 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 41) ^^^ 1 = enc (w 44))) := by
  have h := excluded design [e41_44] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block79 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 43) ^^^ 1 = enc (w 45))) := by
  have h := excluded design [e43_45] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block84 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 0) ^^^ 1 = enc (w 48)) ∧ (enc (w 6) ^^^ 1 = enc (w 35))) := by
  have h := excluded design [e0_48, e6_35] [e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block89 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 12) ^^^ 1 = enc (w 13)) ∧ (enc (w 17) ^^^ 1 = enc (w 18))) := by
  have h := excluded design [e12_13, e17_18] [e0_6, e1_5, e7_20, e8_19, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block94 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 35) ^^^ 1 = enc (w 36)) ∧ (enc (w 47) ^^^ 1 = enc (w 48))) := by
  have h := excluded design [e35_36, e47_48] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block99 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 14) ^^^ 1 = enc (w 18)) ∧ (enc (w 9) ^^^ 1 = enc (w 13))) := by
  have h := excluded design [e14_18, e9_13] [e0_6, e1_5, e7_20, e8_19, e21_34, e22_33, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block104 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 17) ^^^ 1 = enc (w 20)) ∧ (enc (w 15) ^^^ 1 = enc (w 35)) ∧ (enc (w 14) ^^^ 1 = enc (w 36)) ∧ (enc (w 13) ^^^ 1 = enc (w 37)) ∧ (enc (w 12) ^^^ 1 = enc (w 47)) ∧ (enc (w 8) ^^^ 1 = enc (w 48))) := by
  have h := excluded design [e17_20, e15_35, e14_36, e13_37, e12_47, e8_48] [e0_6, e1_5, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block109 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 4) ^^^ 1 = enc (w 6)) ∧ (enc (w 3) ^^^ 1 = enc (w 21)) ∧ (enc (w 2) ^^^ 1 = enc (w 22)) ∧ (enc (w 1) ^^^ 1 = enc (w 23))) := by
  have h := excluded design [e4_6, e3_21, e2_22, e1_23] [e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block114 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 31) ^^^ 1 = enc (w 34)) ∧ (enc (w 29) ^^^ 1 = enc (w 35)) ∧ (enc (w 28) ^^^ 1 = enc (w 36)) ∧ (enc (w 27) ^^^ 1 = enc (w 37)) ∧ (enc (w 26) ^^^ 1 = enc (w 47)) ∧ (enc (w 22) ^^^ 1 = enc (w 48))) := by
  have h := excluded design [e31_34, e29_35, e28_36, e27_37, e26_47, e22_48] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block119 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 34) ^^^ 1 = enc (w 36)) ∧ (enc (w 33) ^^^ 1 = enc (w 40)) ∧ (enc (w 23) ^^^ 1 = enc (w 41)) ∧ (enc (w 22) ^^^ 1 = enc (w 42)) ∧ (enc (w 45) ^^^ 1 = enc (w 48)) ∧ (enc (w 21) ^^^ 1 = enc (w 43))) := by
  have h := excluded design [e34_36, e33_40, e23_41, e22_42, e45_48, e21_43] [e0_6, e1_5, e7_20, e8_19, e12_18, e13_17, e26_32, e27_31] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block124 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 21) ^^^ 1 = enc (w 23)) ∧ (enc (w 2) ^^^ 1 = enc (w 6)) ∧ (enc (w 1) ^^^ 1 = enc (w 24)) ∧ (enc (w 0) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e21_23, e2_6, e1_24, e0_33] [e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block129 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 11) ^^^ 1 = enc (w 21)) ∧ (enc (w 10) ^^^ 1 = enc (w 23)) ∧ (enc (w 25) ^^^ 1 = enc (w 34)) ∧ (enc (w 9) ^^^ 1 = enc (w 24))) := by
  have h := excluded design [e11_21, e10_23, e25_34, e9_24] [e0_6, e1_5, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block134 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 37)) ∧ (enc (w 4) ^^^ 1 = enc (w 47)) ∧ (enc (w 3) ^^^ 1 = enc (w 48)) ∧ (enc (w 0) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e5_37, e4_47, e3_48, e0_2] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block139 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 21)) ∧ (enc (w 2) ^^^ 1 = enc (w 22)) ∧ (enc (w 1) ^^^ 1 = enc (w 23)) ∧ (enc (w 0) ^^^ 1 = enc (w 33))) := by
  have h := excluded design [e5_21, e2_22, e1_23, e0_33] [e7_20, e8_19, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block144 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 35) ^^^ 1 = enc (w 37)) ∧ (enc (w 5) ^^^ 1 = enc (w 41)) ∧ (enc (w 4) ^^^ 1 = enc (w 42)) ∧ (enc (w 3) ^^^ 1 = enc (w 43)) ∧ (enc (w 2) ^^^ 1 = enc (w 44)) ∧ (enc (w 1) ^^^ 1 = enc (w 45))) := by
  have h := excluded design [e35_37, e5_41, e4_42, e3_43, e2_44, e1_45] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block149 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 5) ^^^ 1 = enc (w 35)) ∧ (enc (w 37) ^^^ 1 = enc (w 48)) ∧ (enc (w 3) ^^^ 1 = enc (w 36)) ∧ (enc (w 0) ^^^ 1 = enc (w 2))) := by
  have h := excluded design [e5_35, e37_48, e3_36, e0_2] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block154 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 21) ^^^ 1 = enc (w 23)) ∧ (enc (w 11) ^^^ 1 = enc (w 24)) ∧ (enc (w 10) ^^^ 1 = enc (w 25)) ∧ (enc (w 9) ^^^ 1 = enc (w 34))) := by
  have h := excluded design [e21_23, e11_24, e10_25, e9_34] [e0_6, e1_5, e12_18, e13_17, e26_32, e27_31, e35_48, e36_47, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
theorem block159 {w : Sequence 49} (design : UniqueDesigns w target) : ¬ ((enc (w 6) ^^^ 1 = enc (w 37)) ∧ (enc (w 5) ^^^ 1 = enc (w 38)) ∧ (enc (w 3) ^^^ 1 = enc (w 47)) ∧ (enc (w 2) ^^^ 1 = enc (w 48))) := by
  have h := excluded design [e6_37, e5_38, e3_47, e2_48] [e7_20, e8_19, e12_18, e13_17, e21_34, e22_33, e26_32, e27_31, e40_46, e41_45] (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, code_pair] at h
  exact h
end RNA.Balanced.Gap49
