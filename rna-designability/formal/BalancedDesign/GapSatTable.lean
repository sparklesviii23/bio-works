import BalancedDesign.GapClasses
import BalancedDesign.GapOrient
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover RNA.Balanced.Table
set_option maxHeartbeats 0
set_option maxRecDepth 8192
set_option synthInstance.maxSize 16384
set_option maxSynthPendingDepth 1024
set_option exponentiation.threshold 4000000
private theorem selfBit (b : Bool) : (b == b) = true := by cases b <;> decide
private theorem localRule0 (y0 y1 : BitVec 2) : (y0 ^^^ 1 = y1) → ob y1 = !ob y0 := by revert y0 y1; decide +kernel
private theorem localRule1 (y0 y1 : BitVec 2) : (y0 ^^^ 1 = y1) → cb y1 = cb y0 := by revert y0 y1; decide +kernel
private theorem localRule2 (y0 y1 y2 : BitVec 2) : (y0 ^^^ 1 = y2) → ¬ ((y0 ^^^ 1 = y1)) → ¬ ((y1 ^^^ 1 = y2)) → cb y0 = !cb y1 := by revert y0 y1 y2; decide +kernel
private theorem localRule3 (y0 y1 y2 : BitVec 2) : (y0 ^^^ 1 = y2) → ¬ ((y0 ^^^ 1 = y1)) → ¬ ((y1 ^^^ 1 = y2)) → cb y2 = !cb y1 := by revert y0 y1 y2; decide +kernel
private theorem localRule4 (y0 y1 y2 : BitVec 2) : (y1 ^^^ 1 = y2) → ¬ ((y0 ^^^ 1 = y1)) → ¬ ((y0 ^^^ 1 = y2)) → cb y1 = !cb y0 := by revert y0 y1 y2; decide +kernel
private theorem localRule5 (y0 y1 y2 : BitVec 2) : (y1 ^^^ 1 = y2) → ¬ ((y0 ^^^ 1 = y1)) → ¬ ((y0 ^^^ 1 = y2)) → cb y2 = !cb y0 := by revert y0 y1 y2; decide +kernel
private theorem localRule6 (y0 y1 y2 y3 : BitVec 2) : ¬ ((y1 ^^^ 1 = y2)) → (y0 ^^^ 1 = y3) → ¬ ((y0 ^^^ 1 = y2)) → ¬ ((y2 ^^^ 1 = y3)) → cb y0 = !cb y1 → cb y2 = cb y1 := by revert y0 y1 y2 y3; decide +kernel
private theorem localRule7 (y0 y1 y2 y3 : BitVec 2) : ¬ ((y1 ^^^ 1 = y2)) → (y0 ^^^ 1 = y3) → ¬ ((y0 ^^^ 1 = y2)) → ¬ ((y2 ^^^ 1 = y3)) → cb y0 = !cb y1 → ob y2 = ob y1 := by revert y0 y1 y2 y3; decide +kernel
private theorem localRule8 (y0 y1 y2 y3 : BitVec 2) : (y0 ^^^ 1 = y1) → (y2 ^^^ 1 = y3) → ¬ ((y0 ^^^ 1 = y3) ∧ (y1 ^^^ 1 = y2)) → y0 ≠ y2 := by revert y0 y1 y2 y3; decide +kernel
private theorem localRule9 (y0 y1 y2 y3 : BitVec 2) : y0 ≠ y1 → y0 ≠ y2 → y0 ≠ y3 → y1 ≠ y2 → y1 ≠ y3 → y2 ≠ y3 → (if cb y0 then (1 : BitVec 6) else 0) + (if cb y1 then (1 : BitVec 6) else 0) + (if cb y2 then (1 : BitVec 6) else 0) + (if cb y3 then (1 : BitVec 6) else 0) = 2 := by revert y0 y1 y2 y3; decide +kernel
theorem incompatible (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17 x18 x19 x20 x21 x22 x23 x24 x25 x26 x27 x28 x29 x30 x31 x32 x33 x34 x35 x36 x37 x38 x39 x40 x41 x42 x43 x44 x45 x46 x47 x48 : BitVec 2)
    (t0 : (x0 ^^^ 1 = x6))
    (t1 : (x1 ^^^ 1 = x5))
    (t2 : (x7 ^^^ 1 = x20))
    (t3 : (x8 ^^^ 1 = x19))
    (t4 : (x12 ^^^ 1 = x18))
    (t5 : (x13 ^^^ 1 = x17))
    (t6 : (x21 ^^^ 1 = x34))
    (t7 : (x22 ^^^ 1 = x33))
    (t8 : (x26 ^^^ 1 = x32))
    (t9 : (x27 ^^^ 1 = x31))
    (t10 : (x35 ^^^ 1 = x48))
    (t11 : (x36 ^^^ 1 = x47))
    (t12 : (x40 ^^^ 1 = x46))
    (t13 : (x41 ^^^ 1 = x45))
    (r0 : ¬ ((x1 ^^^ 1 = x2)))
    (r1 : ¬ ((x1 ^^^ 1 = x3)))
    (r2 : ¬ ((x1 ^^^ 1 = x4)))
    (r3 : ¬ ((x2 ^^^ 1 = x3)))
    (r4 : ¬ ((x2 ^^^ 1 = x4)))
    (r5 : ¬ ((x2 ^^^ 1 = x5)))
    (r6 : ¬ ((x3 ^^^ 1 = x4)))
    (r7 : ¬ ((x3 ^^^ 1 = x5)))
    (r8 : ¬ ((x4 ^^^ 1 = x5)))
    (r9 : ¬ ((x8 ^^^ 1 = x9)))
    (r10 : ¬ ((x8 ^^^ 1 = x10)))
    (r11 : ¬ ((x8 ^^^ 1 = x11)))
    (r12 : ¬ ((x9 ^^^ 1 = x10)))
    (r13 : ¬ ((x9 ^^^ 1 = x11)))
    (r14 : ¬ ((x9 ^^^ 1 = x12)))
    (r15 : ¬ ((x9 ^^^ 1 = x18)))
    (r16 : ¬ ((x9 ^^^ 1 = x19)))
    (r17 : ¬ ((x10 ^^^ 1 = x11)))
    (r18 : ¬ ((x10 ^^^ 1 = x12)))
    (r19 : ¬ ((x10 ^^^ 1 = x18)))
    (r20 : ¬ ((x10 ^^^ 1 = x19)))
    (r21 : ¬ ((x11 ^^^ 1 = x12)))
    (r22 : ¬ ((x11 ^^^ 1 = x18)))
    (r23 : ¬ ((x11 ^^^ 1 = x19)))
    (r24 : ¬ ((x13 ^^^ 1 = x14)))
    (r25 : ¬ ((x13 ^^^ 1 = x15)))
    (r26 : ¬ ((x13 ^^^ 1 = x16)))
    (r27 : ¬ ((x14 ^^^ 1 = x15)))
    (r28 : ¬ ((x14 ^^^ 1 = x16)))
    (r29 : ¬ ((x14 ^^^ 1 = x17)))
    (r30 : ¬ ((x15 ^^^ 1 = x16)))
    (r31 : ¬ ((x15 ^^^ 1 = x17)))
    (r32 : ¬ ((x16 ^^^ 1 = x17)))
    (r33 : ¬ ((x22 ^^^ 1 = x23)))
    (r34 : ¬ ((x22 ^^^ 1 = x24)))
    (r35 : ¬ ((x22 ^^^ 1 = x25)))
    (r36 : ¬ ((x23 ^^^ 1 = x24)))
    (r37 : ¬ ((x23 ^^^ 1 = x25)))
    (r38 : ¬ ((x23 ^^^ 1 = x26)))
    (r39 : ¬ ((x23 ^^^ 1 = x32)))
    (r40 : ¬ ((x23 ^^^ 1 = x33)))
    (r41 : ¬ ((x24 ^^^ 1 = x25)))
    (r42 : ¬ ((x24 ^^^ 1 = x26)))
    (r43 : ¬ ((x24 ^^^ 1 = x32)))
    (r44 : ¬ ((x24 ^^^ 1 = x33)))
    (r45 : ¬ ((x25 ^^^ 1 = x26)))
    (r46 : ¬ ((x25 ^^^ 1 = x32)))
    (r47 : ¬ ((x25 ^^^ 1 = x33)))
    (r48 : ¬ ((x27 ^^^ 1 = x28)))
    (r49 : ¬ ((x27 ^^^ 1 = x29)))
    (r50 : ¬ ((x27 ^^^ 1 = x30)))
    (r51 : ¬ ((x28 ^^^ 1 = x29)))
    (r52 : ¬ ((x28 ^^^ 1 = x30)))
    (r53 : ¬ ((x28 ^^^ 1 = x31)))
    (r54 : ¬ ((x29 ^^^ 1 = x30)))
    (r55 : ¬ ((x29 ^^^ 1 = x31)))
    (r56 : ¬ ((x30 ^^^ 1 = x31)))
    (r57 : ¬ ((x36 ^^^ 1 = x37)))
    (r58 : ¬ ((x36 ^^^ 1 = x38)))
    (r59 : ¬ ((x36 ^^^ 1 = x39)))
    (r60 : ¬ ((x37 ^^^ 1 = x38)))
    (r61 : ¬ ((x37 ^^^ 1 = x39)))
    (r62 : ¬ ((x37 ^^^ 1 = x40)))
    (r63 : ¬ ((x37 ^^^ 1 = x46)))
    (r64 : ¬ ((x37 ^^^ 1 = x47)))
    (r65 : ¬ ((x38 ^^^ 1 = x39)))
    (r66 : ¬ ((x38 ^^^ 1 = x40)))
    (r67 : ¬ ((x38 ^^^ 1 = x46)))
    (r68 : ¬ ((x38 ^^^ 1 = x47)))
    (r69 : ¬ ((x39 ^^^ 1 = x40)))
    (r70 : ¬ ((x39 ^^^ 1 = x46)))
    (r71 : ¬ ((x39 ^^^ 1 = x47)))
    (r72 : ¬ ((x41 ^^^ 1 = x42)))
    (r73 : ¬ ((x41 ^^^ 1 = x43)))
    (r74 : ¬ ((x41 ^^^ 1 = x44)))
    (r75 : ¬ ((x42 ^^^ 1 = x43)))
    (r76 : ¬ ((x42 ^^^ 1 = x44)))
    (r77 : ¬ ((x42 ^^^ 1 = x45)))
    (r78 : ¬ ((x43 ^^^ 1 = x44)))
    (r79 : ¬ ((x43 ^^^ 1 = x45)))
    (r80 : ¬ ((x44 ^^^ 1 = x45)))
    (r81 : ¬ ((x0 ^^^ 1 = x1) ∧ (x5 ^^^ 1 = x6)))
    (r82 : ¬ ((x0 ^^^ 1 = x20) ∧ (x6 ^^^ 1 = x7)))
    (r83 : ¬ ((x0 ^^^ 1 = x34) ∧ (x6 ^^^ 1 = x21)))
    (r84 : ¬ ((x0 ^^^ 1 = x48) ∧ (x6 ^^^ 1 = x35)))
    (r85 : ¬ ((x7 ^^^ 1 = x8) ∧ (x19 ^^^ 1 = x20)))
    (r86 : ¬ ((x7 ^^^ 1 = x34) ∧ (x20 ^^^ 1 = x21)))
    (r87 : ¬ ((x7 ^^^ 1 = x48) ∧ (x20 ^^^ 1 = x35)))
    (r88 : ¬ ((x8 ^^^ 1 = x12) ∧ (x18 ^^^ 1 = x19)))
    (r89 : ¬ ((x12 ^^^ 1 = x13) ∧ (x17 ^^^ 1 = x18)))
    (r90 : ¬ ((x21 ^^^ 1 = x22) ∧ (x33 ^^^ 1 = x34)))
    (r91 : ¬ ((x21 ^^^ 1 = x48) ∧ (x34 ^^^ 1 = x35)))
    (r92 : ¬ ((x22 ^^^ 1 = x26) ∧ (x32 ^^^ 1 = x33)))
    (r93 : ¬ ((x26 ^^^ 1 = x27) ∧ (x31 ^^^ 1 = x32)))
    (r94 : ¬ ((x35 ^^^ 1 = x36) ∧ (x47 ^^^ 1 = x48)))
    (r95 : ¬ ((x36 ^^^ 1 = x40) ∧ (x46 ^^^ 1 = x47)))
    (r96 : ¬ ((x40 ^^^ 1 = x41) ∧ (x45 ^^^ 1 = x46)))
    (r97 : ¬ ((x40 ^^^ 1 = x42) ∧ (x37 ^^^ 1 = x45)))
    (r98 : ¬ ((x6 ^^^ 1 = x8) ∧ (x5 ^^^ 1 = x9) ∧ (x2 ^^^ 1 = x19) ∧ (x1 ^^^ 1 = x20)))
    (r99 : ¬ ((x14 ^^^ 1 = x18) ∧ (x9 ^^^ 1 = x13)))
    (r100 : ¬ ((x7 ^^^ 1 = x9) ∧ (x2 ^^^ 1 = x6) ∧ (x1 ^^^ 1 = x10) ∧ (x0 ^^^ 1 = x19)))
    (r101 : ¬ ((x12 ^^^ 1 = x14) ∧ (x9 ^^^ 1 = x17)))
    (r102 : ¬ ((x3 ^^^ 1 = x6) ∧ (x2 ^^^ 1 = x8) ∧ (x15 ^^^ 1 = x18) ∧ (x14 ^^^ 1 = x19) ∧ (x13 ^^^ 1 = x20) ∧ (x0 ^^^ 1 = x12)))
    (r103 : ¬ ((x3 ^^^ 1 = x6) ∧ (x2 ^^^ 1 = x35) ∧ (x43 ^^^ 1 = x46) ∧ (x42 ^^^ 1 = x47) ∧ (x40 ^^^ 1 = x48) ∧ (x0 ^^^ 1 = x36)))
    (r104 : ¬ ((x17 ^^^ 1 = x20) ∧ (x15 ^^^ 1 = x35) ∧ (x14 ^^^ 1 = x36) ∧ (x13 ^^^ 1 = x37) ∧ (x12 ^^^ 1 = x47) ∧ (x8 ^^^ 1 = x48)))
    (r105 : ¬ ((x4 ^^^ 1 = x6) ∧ (x3 ^^^ 1 = x35) ∧ (x2 ^^^ 1 = x36) ∧ (x1 ^^^ 1 = x37)))
    (r106 : ¬ ((x26 ^^^ 1 = x28) ∧ (x23 ^^^ 1 = x31)))
    (r107 : ¬ ((x3 ^^^ 1 = x6) ∧ (x2 ^^^ 1 = x21) ∧ (x29 ^^^ 1 = x32) ∧ (x28 ^^^ 1 = x33) ∧ (x26 ^^^ 1 = x34) ∧ (x0 ^^^ 1 = x22)))
    (r108 : ¬ ((x17 ^^^ 1 = x20) ∧ (x15 ^^^ 1 = x21) ∧ (x14 ^^^ 1 = x22) ∧ (x13 ^^^ 1 = x23) ∧ (x12 ^^^ 1 = x33) ∧ (x8 ^^^ 1 = x34)))
    (r109 : ¬ ((x4 ^^^ 1 = x6) ∧ (x3 ^^^ 1 = x21) ∧ (x2 ^^^ 1 = x22) ∧ (x1 ^^^ 1 = x23)))
    (r110 : ¬ ((x11 ^^^ 1 = x37) ∧ (x10 ^^^ 1 = x38) ∧ (x9 ^^^ 1 = x39) ∧ (x8 ^^^ 1 = x47)))
    (r111 : ¬ ((x11 ^^^ 1 = x23) ∧ (x10 ^^^ 1 = x24) ∧ (x9 ^^^ 1 = x25) ∧ (x8 ^^^ 1 = x33)))
    (r112 : ¬ ((x6 ^^^ 1 = x22) ∧ (x5 ^^^ 1 = x23) ∧ (x2 ^^^ 1 = x33) ∧ (x1 ^^^ 1 = x34)))
    (r113 : ¬ ((x3 ^^^ 1 = x6) ∧ (x2 ^^^ 1 = x22) ∧ (x29 ^^^ 1 = x32) ∧ (x28 ^^^ 1 = x33) ∧ (x27 ^^^ 1 = x34) ∧ (x0 ^^^ 1 = x26)))
    (r114 : ¬ ((x31 ^^^ 1 = x34) ∧ (x29 ^^^ 1 = x35) ∧ (x28 ^^^ 1 = x36) ∧ (x27 ^^^ 1 = x37) ∧ (x26 ^^^ 1 = x47) ∧ (x22 ^^^ 1 = x48)))
    (r115 : ¬ ((x28 ^^^ 1 = x32) ∧ (x23 ^^^ 1 = x27)))
    (r116 : ¬ ((x20 ^^^ 1 = x23) ∧ (x11 ^^^ 1 = x24) ∧ (x10 ^^^ 1 = x25) ∧ (x7 ^^^ 1 = x9)))
    (r117 : ¬ ((x6 ^^^ 1 = x36) ∧ (x5 ^^^ 1 = x37) ∧ (x2 ^^^ 1 = x47) ∧ (x1 ^^^ 1 = x48)))
    (r118 : ¬ ((x3 ^^^ 1 = x6) ∧ (x2 ^^^ 1 = x36) ∧ (x43 ^^^ 1 = x46) ∧ (x42 ^^^ 1 = x47) ∧ (x41 ^^^ 1 = x48) ∧ (x0 ^^^ 1 = x40)))
    (r119 : ¬ ((x34 ^^^ 1 = x36) ∧ (x33 ^^^ 1 = x40) ∧ (x23 ^^^ 1 = x41) ∧ (x22 ^^^ 1 = x42) ∧ (x45 ^^^ 1 = x48) ∧ (x21 ^^^ 1 = x43)))
    (r120 : ¬ ((x42 ^^^ 1 = x46) ∧ (x37 ^^^ 1 = x41)))
    (r121 : ¬ ((x20 ^^^ 1 = x37) ∧ (x11 ^^^ 1 = x38) ∧ (x10 ^^^ 1 = x39) ∧ (x7 ^^^ 1 = x9)))
    (r122 : ¬ ((x11 ^^^ 1 = x20) ∧ (x10 ^^^ 1 = x37) ∧ (x9 ^^^ 1 = x38) ∧ (x7 ^^^ 1 = x39)))
    (r123 : ¬ ((x11 ^^^ 1 = x20) ∧ (x10 ^^^ 1 = x23) ∧ (x9 ^^^ 1 = x24) ∧ (x7 ^^^ 1 = x25)))
    (r124 : ¬ ((x21 ^^^ 1 = x23) ∧ (x2 ^^^ 1 = x6) ∧ (x1 ^^^ 1 = x24) ∧ (x0 ^^^ 1 = x33)))
    (r125 : ¬ ((x3 ^^^ 1 = x6) ∧ (x2 ^^^ 1 = x7) ∧ (x15 ^^^ 1 = x18) ∧ (x14 ^^^ 1 = x19) ∧ (x12 ^^^ 1 = x20) ∧ (x0 ^^^ 1 = x8)))
    (r126 : ¬ ((x20 ^^^ 1 = x22) ∧ (x19 ^^^ 1 = x26) ∧ (x9 ^^^ 1 = x27) ∧ (x8 ^^^ 1 = x28) ∧ (x31 ^^^ 1 = x34) ∧ (x7 ^^^ 1 = x29)))
    (r127 : ¬ ((x25 ^^^ 1 = x37) ∧ (x24 ^^^ 1 = x38) ∧ (x23 ^^^ 1 = x39) ∧ (x22 ^^^ 1 = x47)))
    (r128 : ¬ ((x20 ^^^ 1 = x36) ∧ (x19 ^^^ 1 = x40) ∧ (x9 ^^^ 1 = x41) ∧ (x8 ^^^ 1 = x42) ∧ (x45 ^^^ 1 = x48) ∧ (x7 ^^^ 1 = x43)))
    (r129 : ¬ ((x11 ^^^ 1 = x21) ∧ (x10 ^^^ 1 = x23) ∧ (x25 ^^^ 1 = x34) ∧ (x9 ^^^ 1 = x24)))
    (r130 : ¬ ((x34 ^^^ 1 = x37) ∧ (x25 ^^^ 1 = x38) ∧ (x24 ^^^ 1 = x39) ∧ (x21 ^^^ 1 = x23)))
    (r131 : ¬ ((x4 ^^^ 1 = x6) ∧ (x3 ^^^ 1 = x7) ∧ (x2 ^^^ 1 = x8) ∧ (x1 ^^^ 1 = x9)))
    (r132 : ¬ ((x5 ^^^ 1 = x7) ∧ (x9 ^^^ 1 = x20) ∧ (x3 ^^^ 1 = x8) ∧ (x0 ^^^ 1 = x2)))
    (r133 : ¬ ((x5 ^^^ 1 = x7) ∧ (x2 ^^^ 1 = x8) ∧ (x1 ^^^ 1 = x9) ∧ (x0 ^^^ 1 = x19)))
    (r134 : ¬ ((x5 ^^^ 1 = x37) ∧ (x4 ^^^ 1 = x47) ∧ (x3 ^^^ 1 = x48) ∧ (x0 ^^^ 1 = x2)))
    (r135 : ¬ ((x5 ^^^ 1 = x23) ∧ (x4 ^^^ 1 = x33) ∧ (x3 ^^^ 1 = x34) ∧ (x0 ^^^ 1 = x2)))
    (r136 : ¬ ((x7 ^^^ 1 = x9) ∧ (x5 ^^^ 1 = x13) ∧ (x4 ^^^ 1 = x14) ∧ (x3 ^^^ 1 = x15) ∧ (x2 ^^^ 1 = x16) ∧ (x1 ^^^ 1 = x17)))
    (r137 : ¬ ((x19 ^^^ 1 = x35) ∧ (x18 ^^^ 1 = x36) ∧ (x17 ^^^ 1 = x37) ∧ (x14 ^^^ 1 = x47) ∧ (x12 ^^^ 1 = x48) ∧ (x7 ^^^ 1 = x9)))
    (r138 : ¬ ((x19 ^^^ 1 = x21) ∧ (x18 ^^^ 1 = x22) ∧ (x17 ^^^ 1 = x23) ∧ (x14 ^^^ 1 = x33) ∧ (x12 ^^^ 1 = x34) ∧ (x7 ^^^ 1 = x9)))
    (r139 : ¬ ((x5 ^^^ 1 = x21) ∧ (x2 ^^^ 1 = x22) ∧ (x1 ^^^ 1 = x23) ∧ (x0 ^^^ 1 = x33)))
    (r140 : ¬ ((x21 ^^^ 1 = x23) ∧ (x5 ^^^ 1 = x27) ∧ (x4 ^^^ 1 = x28) ∧ (x3 ^^^ 1 = x29) ∧ (x2 ^^^ 1 = x30) ∧ (x1 ^^^ 1 = x31)))
    (r141 : ¬ ((x33 ^^^ 1 = x35) ∧ (x32 ^^^ 1 = x36) ∧ (x31 ^^^ 1 = x37) ∧ (x28 ^^^ 1 = x47) ∧ (x26 ^^^ 1 = x48) ∧ (x21 ^^^ 1 = x23)))
    (r142 : ¬ ((x5 ^^^ 1 = x35) ∧ (x2 ^^^ 1 = x36) ∧ (x1 ^^^ 1 = x37) ∧ (x0 ^^^ 1 = x47)))
    (r143 : ¬ ((x22 ^^^ 1 = x28) ∧ (x21 ^^^ 1 = x29) ∧ (x6 ^^^ 1 = x30) ∧ (x4 ^^^ 1 = x32) ∧ (x3 ^^^ 1 = x33) ∧ (x0 ^^^ 1 = x2)))
    (r144 : ¬ ((x35 ^^^ 1 = x37) ∧ (x5 ^^^ 1 = x41) ∧ (x4 ^^^ 1 = x42) ∧ (x3 ^^^ 1 = x43) ∧ (x2 ^^^ 1 = x44) ∧ (x1 ^^^ 1 = x45)))
    (r145 : ¬ ((x35 ^^^ 1 = x37) ∧ (x34 ^^^ 1 = x40) ∧ (x33 ^^^ 1 = x42) ∧ (x23 ^^^ 1 = x45) ∧ (x22 ^^^ 1 = x46) ∧ (x21 ^^^ 1 = x47)))
    (r146 : ¬ ((x5 ^^^ 1 = x9) ∧ (x4 ^^^ 1 = x19) ∧ (x3 ^^^ 1 = x20) ∧ (x0 ^^^ 1 = x2)))
    (r147 : ¬ ((x8 ^^^ 1 = x14) ∧ (x7 ^^^ 1 = x15) ∧ (x6 ^^^ 1 = x16) ∧ (x4 ^^^ 1 = x18) ∧ (x3 ^^^ 1 = x19) ∧ (x0 ^^^ 1 = x2)))
    (r148 : ¬ ((x21 ^^^ 1 = x23) ∧ (x20 ^^^ 1 = x26) ∧ (x19 ^^^ 1 = x28) ∧ (x9 ^^^ 1 = x31) ∧ (x8 ^^^ 1 = x32) ∧ (x7 ^^^ 1 = x33)))
    (r149 : ¬ ((x5 ^^^ 1 = x35) ∧ (x37 ^^^ 1 = x48) ∧ (x3 ^^^ 1 = x36) ∧ (x0 ^^^ 1 = x2)))
    (r150 : ¬ ((x35 ^^^ 1 = x37) ∧ (x20 ^^^ 1 = x40) ∧ (x19 ^^^ 1 = x42) ∧ (x9 ^^^ 1 = x45) ∧ (x8 ^^^ 1 = x46) ∧ (x7 ^^^ 1 = x47)))
    (r151 : ¬ ((x6 ^^^ 1 = x9) ∧ (x5 ^^^ 1 = x10) ∧ (x3 ^^^ 1 = x19) ∧ (x2 ^^^ 1 = x20)))
    (r152 : ¬ ((x25 ^^^ 1 = x34) ∧ (x24 ^^^ 1 = x37) ∧ (x23 ^^^ 1 = x38) ∧ (x21 ^^^ 1 = x39)))
    (r153 : ¬ ((x3 ^^^ 1 = x35) ∧ (x2 ^^^ 1 = x36) ∧ (x1 ^^^ 1 = x37) ∧ (x0 ^^^ 1 = x38)))
    (r154 : ¬ ((x21 ^^^ 1 = x23) ∧ (x11 ^^^ 1 = x24) ∧ (x10 ^^^ 1 = x25) ∧ (x9 ^^^ 1 = x34)))
    (r155 : ¬ ((x25 ^^^ 1 = x35) ∧ (x24 ^^^ 1 = x37) ∧ (x39 ^^^ 1 = x48) ∧ (x23 ^^^ 1 = x38)))
    (r156 : ¬ ((x35 ^^^ 1 = x37) ∧ (x11 ^^^ 1 = x38) ∧ (x10 ^^^ 1 = x39) ∧ (x9 ^^^ 1 = x48)))
    (r157 : ¬ ((x3 ^^^ 1 = x21) ∧ (x2 ^^^ 1 = x22) ∧ (x1 ^^^ 1 = x23) ∧ (x0 ^^^ 1 = x24)))
    (r158 : ¬ ((x6 ^^^ 1 = x23) ∧ (x5 ^^^ 1 = x24) ∧ (x3 ^^^ 1 = x33) ∧ (x2 ^^^ 1 = x34)))
    (r159 : ¬ ((x6 ^^^ 1 = x37) ∧ (x5 ^^^ 1 = x38) ∧ (x3 ^^^ 1 = x47) ∧ (x2 ^^^ 1 = x48)))
    (r160 : ¬ ((x11 ^^^ 1 = x35) ∧ (x10 ^^^ 1 = x37) ∧ (x39 ^^^ 1 = x48) ∧ (x9 ^^^ 1 = x38)))
    (r161 : ¬ ((x35 ^^^ 1 = x37) ∧ (x25 ^^^ 1 = x38) ∧ (x24 ^^^ 1 = x39) ∧ (x23 ^^^ 1 = x48)))
    (r162 : ¬ ((x3 ^^^ 1 = x7) ∧ (x2 ^^^ 1 = x8) ∧ (x1 ^^^ 1 = x9) ∧ (x0 ^^^ 1 = x10)))
    (count : wt x0 + wt x1 + wt x2 + wt x3 + wt x4 + wt x5 + wt x6 + wt x7 + wt x8 + wt x9 + wt x10 + wt x11 + wt x12 + wt x13 + wt x14 + wt x15 + wt x16 + wt x17 + wt x18 + wt x19 + wt x20 + wt x21 + wt x22 + wt x23 + wt x24 + wt x25 + wt x26 + wt x27 + wt x28 + wt x29 + wt x30 + wt x31 + wt x32 + wt x33 + wt x34 + wt x35 + wt x36 + wt x37 + wt x38 + wt x39 + wt x40 + wt x41 + wt x42 + wt x43 + wt x44 + wt x45 + wt x46 + wt x47 + wt x48 = 21 ∨ wt x0 + wt x1 + wt x2 + wt x3 + wt x4 + wt x5 + wt x6 + wt x7 + wt x8 + wt x9 + wt x10 + wt x11 + wt x12 + wt x13 + wt x14 + wt x15 + wt x16 + wt x17 + wt x18 + wt x19 + wt x20 + wt x21 + wt x22 + wt x23 + wt x24 + wt x25 + wt x26 + wt x27 + wt x28 + wt x29 + wt x30 + wt x31 + wt x32 + wt x33 + wt x34 + wt x35 + wt x36 + wt x37 + wt x38 + wt x39 + wt x40 + wt x41 + wt x42 + wt x43 + wt x44 + wt x45 + wt x46 + wt x47 + wt x48 = 28) : False := by
  have o6 : ob x6 = !ob x0 := localRule0 x0 x6 t0
  have c6 : cb x6 = cb x0 := localRule1 x0 x6 t0
  have o5 : ob x5 = !ob x1 := localRule0 x1 x5 t1
  have c1 : cb x1 = !cb x2 := localRule2 x1 x2 x5 t1 r0 r5
  have c5 : cb x5 = !cb x2 := localRule3 x1 x2 x5 t1 r0 r5
  have o20 : ob x20 = !ob x7 := localRule0 x7 x20 t2
  have c20 : cb x20 = cb x7 := localRule1 x7 x20 t2
  have o19 : ob x19 = !ob x8 := localRule0 x8 x19 t3
  have c8 : cb x8 = !cb x9 := localRule2 x8 x9 x19 t3 r9 r16
  have c19 : cb x19 = !cb x9 := localRule3 x8 x9 x19 t3 r9 r16
  have o18 : ob x18 = !ob x12 := localRule0 x12 x18 t4
  have c12 : cb x12 = !cb x9 := localRule4 x9 x12 x18 t4 r14 r15
  have c18 : cb x18 = !cb x9 := localRule5 x9 x12 x18 t4 r14 r15
  have o17 : ob x17 = !ob x13 := localRule0 x13 x17 t5
  have c13 : cb x13 = !cb x14 := localRule2 x13 x14 x17 t5 r24 r29
  have c17 : cb x17 = !cb x14 := localRule3 x13 x14 x17 t5 r24 r29
  have o34 : ob x34 = !ob x21 := localRule0 x21 x34 t6
  have c34 : cb x34 = cb x21 := localRule1 x21 x34 t6
  have o33 : ob x33 = !ob x22 := localRule0 x22 x33 t7
  have c22 : cb x22 = !cb x23 := localRule2 x22 x23 x33 t7 r33 r40
  have c33 : cb x33 = !cb x23 := localRule3 x22 x23 x33 t7 r33 r40
  have o32 : ob x32 = !ob x26 := localRule0 x26 x32 t8
  have c26 : cb x26 = !cb x23 := localRule4 x23 x26 x32 t8 r38 r39
  have c32 : cb x32 = !cb x23 := localRule5 x23 x26 x32 t8 r38 r39
  have o31 : ob x31 = !ob x27 := localRule0 x27 x31 t9
  have c27 : cb x27 = !cb x28 := localRule2 x27 x28 x31 t9 r48 r53
  have c31 : cb x31 = !cb x28 := localRule3 x27 x28 x31 t9 r48 r53
  have o48 : ob x48 = !ob x35 := localRule0 x35 x48 t10
  have c48 : cb x48 = cb x35 := localRule1 x35 x48 t10
  have o47 : ob x47 = !ob x36 := localRule0 x36 x47 t11
  have c36 : cb x36 = !cb x37 := localRule2 x36 x37 x47 t11 r57 r64
  have c47 : cb x47 = !cb x37 := localRule3 x36 x37 x47 t11 r57 r64
  have o46 : ob x46 = !ob x40 := localRule0 x40 x46 t12
  have c40 : cb x40 = !cb x37 := localRule4 x37 x40 x46 t12 r62 r63
  have c46 : cb x46 = !cb x37 := localRule5 x37 x40 x46 t12 r62 r63
  have o45 : ob x45 = !ob x41 := localRule0 x41 x45 t13
  have c41 : cb x41 = !cb x42 := localRule2 x41 x42 x45 t13 r72 r77
  have c45 : cb x45 = !cb x42 := localRule3 x41 x42 x45 t13 r72 r77
  have c3 : cb x3 = cb x2 := localRule6 x1 x2 x3 x5 r3 t1 r1 r7 c1
  have o3 : ob x3 = ob x2 := localRule7 x1 x2 x3 x5 r3 t1 r1 r7 c1
  have c4 : cb x4 = cb x2 := localRule6 x1 x2 x4 x5 r4 t1 r2 r8 c1
  have o4 : ob x4 = ob x2 := localRule7 x1 x2 x4 x5 r4 t1 r2 r8 c1
  have c10 : cb x10 = cb x9 := localRule6 x8 x9 x10 x19 r12 t3 r10 r20 c8
  have o10 : ob x10 = ob x9 := localRule7 x8 x9 x10 x19 r12 t3 r10 r20 c8
  have c11 : cb x11 = cb x9 := localRule6 x8 x9 x11 x19 r13 t3 r11 r23 c8
  have o11 : ob x11 = ob x9 := localRule7 x8 x9 x11 x19 r13 t3 r11 r23 c8
  have c15 : cb x15 = cb x14 := localRule6 x13 x14 x15 x17 r27 t5 r25 r31 c13
  have o15 : ob x15 = ob x14 := localRule7 x13 x14 x15 x17 r27 t5 r25 r31 c13
  have c16 : cb x16 = cb x14 := localRule6 x13 x14 x16 x17 r28 t5 r26 r32 c13
  have o16 : ob x16 = ob x14 := localRule7 x13 x14 x16 x17 r28 t5 r26 r32 c13
  have c24 : cb x24 = cb x23 := localRule6 x22 x23 x24 x33 r36 t7 r34 r44 c22
  have o24 : ob x24 = ob x23 := localRule7 x22 x23 x24 x33 r36 t7 r34 r44 c22
  have c25 : cb x25 = cb x23 := localRule6 x22 x23 x25 x33 r37 t7 r35 r47 c22
  have o25 : ob x25 = ob x23 := localRule7 x22 x23 x25 x33 r37 t7 r35 r47 c22
  have c29 : cb x29 = cb x28 := localRule6 x27 x28 x29 x31 r51 t9 r49 r55 c27
  have o29 : ob x29 = ob x28 := localRule7 x27 x28 x29 x31 r51 t9 r49 r55 c27
  have c30 : cb x30 = cb x28 := localRule6 x27 x28 x30 x31 r52 t9 r50 r56 c27
  have o30 : ob x30 = ob x28 := localRule7 x27 x28 x30 x31 r52 t9 r50 r56 c27
  have c38 : cb x38 = cb x37 := localRule6 x36 x37 x38 x47 r60 t11 r58 r68 c36
  have o38 : ob x38 = ob x37 := localRule7 x36 x37 x38 x47 r60 t11 r58 r68 c36
  have c39 : cb x39 = cb x37 := localRule6 x36 x37 x39 x47 r61 t11 r59 r71 c36
  have o39 : ob x39 = ob x37 := localRule7 x36 x37 x39 x47 r61 t11 r59 r71 c36
  have c43 : cb x43 = cb x42 := localRule6 x41 x42 x43 x45 r75 t13 r73 r79 c41
  have o43 : ob x43 = ob x42 := localRule7 x41 x42 x43 x45 r75 t13 r73 r79 c41
  have c44 : cb x44 = cb x42 := localRule6 x41 x42 x44 x45 r76 t13 r74 r80 c41
  have o44 : ob x44 = ob x42 := localRule7 x41 x42 x44 x45 r76 t13 r74 r80 c41
  have ne0_7 : x0 ≠ x7 := localRule8 x0 x6 x7 x20 t0 t2 r82
  have ne0_21 : x0 ≠ x21 := localRule8 x0 x6 x21 x34 t0 t6 r83
  have ne0_35 : x0 ≠ x35 := localRule8 x0 x6 x35 x48 t0 t10 r84
  have ne7_21 : x7 ≠ x21 := localRule8 x7 x20 x21 x34 t2 t6 r86
  have ne7_35 : x7 ≠ x35 := localRule8 x7 x20 x35 x48 t2 t10 r87
  have ne21_35 : x21 ≠ x35 := localRule8 x21 x34 x35 x48 t6 t10 r91
  have exterior : (if cb x0 then (1 : BitVec 6) else 0) + (if cb x7 then (1 : BitVec 6) else 0) + (if cb x21 then (1 : BitVec 6) else 0) + (if cb x35 then (1 : BitVec 6) else 0) = 2 := localRule9 x0 x7 x21 x35 ne0_7 ne0_21 ne0_35 ne7_21 ne7_35 ne21_35
  change (if cb x0 then (1 : BitVec 6) else 0) + (if cb x1 then (1 : BitVec 6) else 0) + (if cb x2 then (1 : BitVec 6) else 0) + (if cb x3 then (1 : BitVec 6) else 0) + (if cb x4 then (1 : BitVec 6) else 0) + (if cb x5 then (1 : BitVec 6) else 0) + (if cb x6 then (1 : BitVec 6) else 0) + (if cb x7 then (1 : BitVec 6) else 0) + (if cb x8 then (1 : BitVec 6) else 0) + (if cb x9 then (1 : BitVec 6) else 0) + (if cb x10 then (1 : BitVec 6) else 0) + (if cb x11 then (1 : BitVec 6) else 0) + (if cb x12 then (1 : BitVec 6) else 0) + (if cb x13 then (1 : BitVec 6) else 0) + (if cb x14 then (1 : BitVec 6) else 0) + (if cb x15 then (1 : BitVec 6) else 0) + (if cb x16 then (1 : BitVec 6) else 0) + (if cb x17 then (1 : BitVec 6) else 0) + (if cb x18 then (1 : BitVec 6) else 0) + (if cb x19 then (1 : BitVec 6) else 0) + (if cb x20 then (1 : BitVec 6) else 0) + (if cb x21 then (1 : BitVec 6) else 0) + (if cb x22 then (1 : BitVec 6) else 0) + (if cb x23 then (1 : BitVec 6) else 0) + (if cb x24 then (1 : BitVec 6) else 0) + (if cb x25 then (1 : BitVec 6) else 0) + (if cb x26 then (1 : BitVec 6) else 0) + (if cb x27 then (1 : BitVec 6) else 0) + (if cb x28 then (1 : BitVec 6) else 0) + (if cb x29 then (1 : BitVec 6) else 0) + (if cb x30 then (1 : BitVec 6) else 0) + (if cb x31 then (1 : BitVec 6) else 0) + (if cb x32 then (1 : BitVec 6) else 0) + (if cb x33 then (1 : BitVec 6) else 0) + (if cb x34 then (1 : BitVec 6) else 0) + (if cb x35 then (1 : BitVec 6) else 0) + (if cb x36 then (1 : BitVec 6) else 0) + (if cb x37 then (1 : BitVec 6) else 0) + (if cb x38 then (1 : BitVec 6) else 0) + (if cb x39 then (1 : BitVec 6) else 0) + (if cb x40 then (1 : BitVec 6) else 0) + (if cb x41 then (1 : BitVec 6) else 0) + (if cb x42 then (1 : BitVec 6) else 0) + (if cb x43 then (1 : BitVec 6) else 0) + (if cb x44 then (1 : BitVec 6) else 0) + (if cb x45 then (1 : BitVec 6) else 0) + (if cb x46 then (1 : BitVec 6) else 0) + (if cb x47 then (1 : BitVec 6) else 0) + (if cb x48 then (1 : BitVec 6) else 0) = 21 ∨ (if cb x0 then (1 : BitVec 6) else 0) + (if cb x1 then (1 : BitVec 6) else 0) + (if cb x2 then (1 : BitVec 6) else 0) + (if cb x3 then (1 : BitVec 6) else 0) + (if cb x4 then (1 : BitVec 6) else 0) + (if cb x5 then (1 : BitVec 6) else 0) + (if cb x6 then (1 : BitVec 6) else 0) + (if cb x7 then (1 : BitVec 6) else 0) + (if cb x8 then (1 : BitVec 6) else 0) + (if cb x9 then (1 : BitVec 6) else 0) + (if cb x10 then (1 : BitVec 6) else 0) + (if cb x11 then (1 : BitVec 6) else 0) + (if cb x12 then (1 : BitVec 6) else 0) + (if cb x13 then (1 : BitVec 6) else 0) + (if cb x14 then (1 : BitVec 6) else 0) + (if cb x15 then (1 : BitVec 6) else 0) + (if cb x16 then (1 : BitVec 6) else 0) + (if cb x17 then (1 : BitVec 6) else 0) + (if cb x18 then (1 : BitVec 6) else 0) + (if cb x19 then (1 : BitVec 6) else 0) + (if cb x20 then (1 : BitVec 6) else 0) + (if cb x21 then (1 : BitVec 6) else 0) + (if cb x22 then (1 : BitVec 6) else 0) + (if cb x23 then (1 : BitVec 6) else 0) + (if cb x24 then (1 : BitVec 6) else 0) + (if cb x25 then (1 : BitVec 6) else 0) + (if cb x26 then (1 : BitVec 6) else 0) + (if cb x27 then (1 : BitVec 6) else 0) + (if cb x28 then (1 : BitVec 6) else 0) + (if cb x29 then (1 : BitVec 6) else 0) + (if cb x30 then (1 : BitVec 6) else 0) + (if cb x31 then (1 : BitVec 6) else 0) + (if cb x32 then (1 : BitVec 6) else 0) + (if cb x33 then (1 : BitVec 6) else 0) + (if cb x34 then (1 : BitVec 6) else 0) + (if cb x35 then (1 : BitVec 6) else 0) + (if cb x36 then (1 : BitVec 6) else 0) + (if cb x37 then (1 : BitVec 6) else 0) + (if cb x38 then (1 : BitVec 6) else 0) + (if cb x39 then (1 : BitVec 6) else 0) + (if cb x40 then (1 : BitVec 6) else 0) + (if cb x41 then (1 : BitVec 6) else 0) + (if cb x42 then (1 : BitVec 6) else 0) + (if cb x43 then (1 : BitVec 6) else 0) + (if cb x44 then (1 : BitVec 6) else 0) + (if cb x45 then (1 : BitVec 6) else 0) + (if cb x46 then (1 : BitVec 6) else 0) + (if cb x47 then (1 : BitVec 6) else 0) + (if cb x48 then (1 : BitVec 6) else 0) = 28 at count
  simp only [c1, c3, c4, c5, c6, c8, c10, c11, c12, c13, c15, c16, c17, c18, c19, c20, c22, c24, c25, c26, c27, c29, c30, c31, c32, c33, c34, c36, c38, c39, c40, c41, c43, c44, c45, c46, c47, c48] at count
  have cases_ := class_cases (cb x0) (cb x7) (cb x21) (cb x35) (cb x2) (cb x9) (cb x14) (cb x23) (cb x28) (cb x37) (cb x42) exterior count
  rcases cases_ with case_ | case_ | case_ | case_ | case_ | case_ | case_ | case_ | case_ | case_ | case_ | case_
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient0 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h82 : (!(((ob x0) ^^ (!(ob x7))) && ((!(ob x0)) ^^ (ob x7)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c20, o6, o20, v0, v7, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r82
    have h85 : (!(((ob x7) ^^ (ob x8)) && ((!(ob x8)) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, o19, o20, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r85
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h91 : (!(((ob x21) ^^ (!(ob x35))) && ((!(ob x21)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c34, c48, o34, o48, v21, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r91
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h112 : (!(((!(ob x0)) ^^ (ob x22)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x1) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c22, c33, c34, o5, o6, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r112
    have h113 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x22)) && ((ob x28) ^^ (!(ob x26))) && ((ob x28) ^^ (!(ob x22))) && ((ob x27) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x26)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c22, c26, c27, c29, c32, c33, c34, o3, o6, o29, o32, o33, o34, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r113
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h117 : (!(((!(ob x0)) ^^ (ob x36)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x1) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c36, c47, c48, o5, o6, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r117
    have h118 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x36)) && ((ob x42) ^^ (!(ob x40))) && ((ob x42) ^^ (!(ob x36))) && ((ob x41) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x40)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c36, c40, c41, c43, c46, c47, c48, o3, o6, o43, o46, o47, o48, v0, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r118
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h124 : (!(((ob x21) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c24, c33, o6, o24, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r124
    have h125 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x7)) && ((ob x14) ^^ (!(ob x12))) && ((ob x14) ^^ (!(ob x8))) && ((ob x12) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x8)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c8, c12, c15, c18, c19, c20, o3, o6, o15, o18, o19, o20, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r125
    have h126 : (!(((!(ob x7)) ^^ (ob x22)) && ((!(ob x8)) ^^ (ob x26)) && ((ob x9) ^^ (ob x27)) && ((ob x8) ^^ (ob x28)) && ((!(ob x27)) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x28)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c22, c26, c27, c29, c31, c34, o19, o20, o29, o31, o34, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r126
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h128 : (!(((!(ob x7)) ^^ (ob x36)) && ((!(ob x8)) ^^ (ob x40)) && ((ob x9) ^^ (ob x41)) && ((ob x8) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c36, c40, c41, c43, c45, c48, o19, o20, o43, o45, o48, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r128
    have h129 : (!(((ob x9) ^^ (ob x21)) && ((ob x9) ^^ (ob x23)) && ((ob x23) ^^ (!(ob x21))) && ((ob x9) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r129
    have h130 : (!(((!(ob x21)) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r130
    have h131 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c6, c8, o3, o4, o6, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r131
    have h139 : (!(((!(ob x1)) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c22, c33, o5, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r139
    have h140 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x27)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x1) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c27, c29, c30, c31, o3, o4, o5, o29, o30, o31, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r140
    have h142 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c36, c47, o5, o47, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r142
    have h144 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x41)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x1) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c41, c43, c44, c45, o3, o4, o5, o43, o44, o45, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r144
    have h146 : (!(((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x2) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c5, c19, c20, o3, o4, o5, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r146
    have h147 : (!(((ob x8) ^^ (ob x14)) && ((ob x7) ^^ (ob x14)) && ((!(ob x0)) ^^ (ob x14)) && ((ob x2) ^^ (!(ob x12))) && ((ob x2) ^^ (!(ob x8))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c6, c8, c15, c16, c18, c19, o3, o4, o6, o15, o16, o18, o19, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r147
    have h148 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x7)) ^^ (ob x26)) && ((!(ob x8)) ^^ (ob x28)) && ((ob x9) ^^ (!(ob x27))) && ((ob x8) ^^ (!(ob x26))) && ((ob x7) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c26, c31, c32, c33, o19, o20, o31, o32, o33, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r148
    have h149 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x37) ^^ (!(ob x35))) && ((ob x2) ^^ (ob x36)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c36, c48, o3, o5, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r149
    have h150 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x7)) ^^ (ob x40)) && ((!(ob x8)) ^^ (ob x42)) && ((ob x9) ^^ (!(ob x41))) && ((ob x8) ^^ (!(ob x40))) && ((ob x7) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c40, c45, c46, c47, o19, o20, o45, o46, o47, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r150
    have h152 : (!(((ob x23) ^^ (!(ob x21))) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r152
    have h154 : (!(((ob x21) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r154
    have h155 : (!(((ob x23) ^^ (ob x35)) && ((ob x23) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x23) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r155
    have h156 : (!(((ob x35) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r156
    have h160 : (!(((ob x9) ^^ (ob x35)) && ((ob x9) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x9) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r160
    have h161 : (!(((ob x35) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r161
    simp only [h82, h85, h88, h91, h92, h95, h97, h99, h101, h106, h110, h111, h112, h113, h115, h117, h118, h120, h124, h125, h126, h127, h128, h129, h130, h131, h139, h140, h142, h144, h146, h147, h148, h149, h150, h152, h154, h155, h156, h160, h161] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient1 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h81 : (!(((ob x0) ^^ (ob x1)) && ((!(ob x1)) ^^ (!(ob x0))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, o5, o6, v0, v2, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r81
    have h82 : (!(((ob x0) ^^ (!(ob x7))) && ((!(ob x0)) ^^ (ob x7)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c20, o6, o20, v0, v7, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r82
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h90 : (!(((ob x21) ^^ (ob x22)) && ((!(ob x22)) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, o33, o34, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r90
    have h91 : (!(((ob x21) ^^ (!(ob x35))) && ((!(ob x21)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c34, c48, o34, o48, v21, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r91
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h94 : (!(((ob x35) ^^ (ob x36)) && ((!(ob x36)) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c47, c48, o47, o48, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r94
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h104 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x35)) && ((ob x14) ^^ (ob x36)) && ((ob x13) ^^ (ob x37)) && ((ob x12) ^^ (!(ob x36))) && ((ob x8) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c36, c47, c48, o15, o17, o20, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r104
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h108 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x21)) && ((ob x14) ^^ (ob x22)) && ((ob x13) ^^ (ob x23)) && ((ob x12) ^^ (!(ob x22))) && ((ob x8) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c22, c33, c34, o15, o17, o20, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r108
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h116 : (!(((!(ob x7)) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r116
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h121 : (!(((!(ob x7)) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r121
    have h122 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r122
    have h123 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r123
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h136 : (!(((ob x7) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x13)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x1) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c13, c15, c16, c17, o3, o4, o5, o15, o16, o17, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r136
    have h137 : (!(((!(ob x8)) ^^ (ob x35)) && ((!(ob x12)) ^^ (ob x36)) && ((!(ob x13)) ^^ (ob x37)) && ((ob x14) ^^ (!(ob x36))) && ((ob x12) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c36, c47, c48, o17, o18, o19, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r137
    have h138 : (!(((!(ob x8)) ^^ (ob x21)) && ((!(ob x12)) ^^ (ob x22)) && ((!(ob x13)) ^^ (ob x23)) && ((ob x14) ^^ (!(ob x22))) && ((ob x12) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c22, c33, c34, o17, o18, o19, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r138
    have h153 : (!(((ob x2) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c36, c38, o3, o38, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r153
    have h157 : (!(((ob x2) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c22, c24, o3, o24, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r157
    have h158 : (!(((!(ob x0)) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x2) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c24, c33, c34, o3, o5, o6, o24, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r158
    have h159 : (!(((!(ob x0)) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x2) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c38, c47, c48, o3, o5, o6, o38, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r159
    simp only [h81, h82, h88, h90, h91, h92, h94, h95, h97, h99, h101, h104, h106, h108, h110, h111, h115, h116, h120, h121, h122, h123, h127, h136, h137, h138, h153, h157, h158, h159] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient2 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h83 : (!(((ob x0) ^^ (!(ob x21))) && ((!(ob x0)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c34, o6, o34, v0, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r83
    have h87 : (!(((ob x7) ^^ (!(ob x35))) && ((!(ob x7)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c48, o20, o48, v7, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r87
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h90 : (!(((ob x21) ^^ (ob x22)) && ((!(ob x22)) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, o33, o34, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r90
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h98 : (!(((!(ob x0)) ^^ (ob x8)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x1) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c8, c19, c20, o5, o6, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r98
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h100 : (!(((ob x7) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c10, c19, o6, o10, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r100
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h102 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x8)) && ((ob x14) ^^ (!(ob x12))) && ((ob x14) ^^ (!(ob x8))) && ((ob x13) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x12)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c8, c12, c13, c15, c18, c19, c20, o3, o6, o15, o18, o19, o20, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r102
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h107 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x21)) && ((ob x28) ^^ (!(ob x26))) && ((ob x28) ^^ (!(ob x22))) && ((ob x26) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x22)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c22, c26, c29, c32, c33, c34, o3, o6, o29, o32, o33, o34, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r107
    have h108 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x21)) && ((ob x14) ^^ (ob x22)) && ((ob x13) ^^ (ob x23)) && ((ob x12) ^^ (!(ob x22))) && ((ob x8) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c22, c33, c34, o15, o17, o20, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r108
    have h109 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c6, c22, o3, o4, o6, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r109
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h116 : (!(((!(ob x7)) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r116
    have h117 : (!(((!(ob x0)) ^^ (ob x36)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x1) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c36, c47, c48, o5, o6, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r117
    have h118 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x36)) && ((ob x42) ^^ (!(ob x40))) && ((ob x42) ^^ (!(ob x36))) && ((ob x41) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x40)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c36, c40, c41, c43, c46, c47, c48, o3, o6, o43, o46, o47, o48, v0, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r118
    have h119 : (!(((!(ob x21)) ^^ (ob x36)) && ((!(ob x22)) ^^ (ob x40)) && ((ob x23) ^^ (ob x41)) && ((ob x22) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c36, c40, c41, c43, c45, c48, o33, o34, o43, o45, o48, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r119
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h121 : (!(((!(ob x7)) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r121
    have h122 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r122
    have h123 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r123
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h132 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x9) ^^ (!(ob x7))) && ((ob x2) ^^ (ob x8)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c8, c20, o3, o5, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r132
    have h133 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c8, c19, o5, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r133
    have h135 : (!(((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x2) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c5, c33, c34, o3, o4, o5, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r135
    have h136 : (!(((ob x7) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x13)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x1) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c13, c15, c16, c17, o3, o4, o5, o15, o16, o17, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r136
    have h138 : (!(((!(ob x8)) ^^ (ob x21)) && ((!(ob x12)) ^^ (ob x22)) && ((!(ob x13)) ^^ (ob x23)) && ((ob x14) ^^ (!(ob x22))) && ((ob x12) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c22, c33, c34, o17, o18, o19, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r138
    have h142 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c36, c47, o5, o47, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r142
    have h143 : (!(((ob x22) ^^ (ob x28)) && ((ob x21) ^^ (ob x28)) && ((!(ob x0)) ^^ (ob x28)) && ((ob x2) ^^ (!(ob x26))) && ((ob x2) ^^ (!(ob x22))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c6, c22, c29, c30, c32, c33, o3, o4, o6, o29, o30, o32, o33, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r143
    have h144 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x41)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x1) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c41, c43, c44, c45, o3, o4, o5, o43, o44, o45, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r144
    have h145 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x21)) ^^ (ob x40)) && ((!(ob x22)) ^^ (ob x42)) && ((ob x23) ^^ (!(ob x41))) && ((ob x22) ^^ (!(ob x40))) && ((ob x21) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c40, c45, c46, c47, o33, o34, o45, o46, o47, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r145
    have h149 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x37) ^^ (!(ob x35))) && ((ob x2) ^^ (ob x36)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c36, c48, o3, o5, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r149
    have h155 : (!(((ob x23) ^^ (ob x35)) && ((ob x23) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x23) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r155
    have h156 : (!(((ob x35) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r156
    have h160 : (!(((ob x9) ^^ (ob x35)) && ((ob x9) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x9) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r160
    have h161 : (!(((ob x35) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r161
    simp only [h83, h87, h88, h90, h92, h95, h97, h98, h99, h100, h101, h102, h106, h107, h108, h109, h110, h111, h115, h116, h117, h118, h119, h120, h121, h122, h123, h127, h132, h133, h135, h136, h138, h142, h143, h144, h145, h149, h155, h156, h160, h161] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient3 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h81 : (!(((ob x0) ^^ (ob x1)) && ((!(ob x1)) ^^ (!(ob x0))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, o5, o6, v0, v2, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r81
    have h83 : (!(((ob x0) ^^ (!(ob x21))) && ((!(ob x0)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c34, o6, o34, v0, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r83
    have h85 : (!(((ob x7) ^^ (ob x8)) && ((!(ob x8)) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, o19, o20, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r85
    have h87 : (!(((ob x7) ^^ (!(ob x35))) && ((!(ob x7)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c48, o20, o48, v7, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r87
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h94 : (!(((ob x35) ^^ (ob x36)) && ((!(ob x36)) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c47, c48, o47, o48, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r94
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h114 : (!(((!(ob x27)) ^^ (!(ob x21))) && ((ob x28) ^^ (ob x35)) && ((ob x28) ^^ (ob x36)) && ((ob x27) ^^ (ob x37)) && ((ob x26) ^^ (!(ob x36))) && ((ob x22) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c27, c29, c31, c34, c36, c47, c48, o29, o31, o34, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r114
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h126 : (!(((!(ob x7)) ^^ (ob x22)) && ((!(ob x8)) ^^ (ob x26)) && ((ob x9) ^^ (ob x27)) && ((ob x8) ^^ (ob x28)) && ((!(ob x27)) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x28)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c22, c26, c27, c29, c31, c34, o19, o20, o29, o31, o34, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r126
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h129 : (!(((ob x9) ^^ (ob x21)) && ((ob x9) ^^ (ob x23)) && ((ob x23) ^^ (!(ob x21))) && ((ob x9) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r129
    have h130 : (!(((!(ob x21)) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r130
    have h140 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x27)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x1) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c27, c29, c30, c31, o3, o4, o5, o29, o30, o31, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r140
    have h141 : (!(((!(ob x22)) ^^ (ob x35)) && ((!(ob x26)) ^^ (ob x36)) && ((!(ob x27)) ^^ (ob x37)) && ((ob x28) ^^ (!(ob x36))) && ((ob x26) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, c32, c33, c36, c47, c48, o31, o32, o33, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r141
    have h148 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x7)) ^^ (ob x26)) && ((!(ob x8)) ^^ (ob x28)) && ((ob x9) ^^ (!(ob x27))) && ((ob x8) ^^ (!(ob x26))) && ((ob x7) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c26, c31, c32, c33, o19, o20, o31, o32, o33, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r148
    have h151 : (!(((!(ob x0)) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x2) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c10, c19, c20, o3, o5, o6, o10, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r151
    have h152 : (!(((ob x23) ^^ (!(ob x21))) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r152
    have h153 : (!(((ob x2) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c36, c38, o3, o38, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r153
    have h154 : (!(((ob x21) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r154
    have h159 : (!(((!(ob x0)) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x2) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c38, c47, c48, o3, o5, o6, o38, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r159
    have h162 : (!(((ob x2) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c8, c10, o3, o10, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r162
    simp only [h81, h83, h85, h87, h88, h92, h94, h95, h97, h99, h101, h106, h110, h111, h114, h115, h120, h126, h127, h129, h130, h140, h141, h148, h151, h152, h153, h154, h159, h162] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient4 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h84 : (!(((ob x0) ^^ (!(ob x35))) && ((!(ob x0)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c48, o6, o48, v0, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r84
    have h86 : (!(((ob x7) ^^ (!(ob x21))) && ((!(ob x7)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c34, o20, o34, v7, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r86
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h94 : (!(((ob x35) ^^ (ob x36)) && ((!(ob x36)) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c47, c48, o47, o48, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r94
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h98 : (!(((!(ob x0)) ^^ (ob x8)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x1) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c8, c19, c20, o5, o6, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r98
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h100 : (!(((ob x7) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c10, c19, o6, o10, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r100
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h102 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x8)) && ((ob x14) ^^ (!(ob x12))) && ((ob x14) ^^ (!(ob x8))) && ((ob x13) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x12)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c8, c12, c13, c15, c18, c19, c20, o3, o6, o15, o18, o19, o20, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r102
    have h103 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x35)) && ((ob x42) ^^ (!(ob x40))) && ((ob x42) ^^ (!(ob x36))) && ((ob x40) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x36)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c36, c40, c43, c46, c47, c48, o3, o6, o43, o46, o47, o48, v0, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r103
    have h104 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x35)) && ((ob x14) ^^ (ob x36)) && ((ob x13) ^^ (ob x37)) && ((ob x12) ^^ (!(ob x36))) && ((ob x8) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c36, c47, c48, o15, o17, o20, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r104
    have h105 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c6, c36, o3, o4, o6, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r105
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h112 : (!(((!(ob x0)) ^^ (ob x22)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x1) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c22, c33, c34, o5, o6, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r112
    have h113 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x22)) && ((ob x28) ^^ (!(ob x26))) && ((ob x28) ^^ (!(ob x22))) && ((ob x27) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x26)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c22, c26, c27, c29, c32, c33, c34, o3, o6, o29, o32, o33, o34, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r113
    have h114 : (!(((!(ob x27)) ^^ (!(ob x21))) && ((ob x28) ^^ (ob x35)) && ((ob x28) ^^ (ob x36)) && ((ob x27) ^^ (ob x37)) && ((ob x26) ^^ (!(ob x36))) && ((ob x22) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c27, c29, c31, c34, c36, c47, c48, o29, o31, o34, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r114
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h116 : (!(((!(ob x7)) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r116
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h121 : (!(((!(ob x7)) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r121
    have h122 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r122
    have h123 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r123
    have h124 : (!(((ob x21) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c24, c33, o6, o24, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r124
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h129 : (!(((ob x9) ^^ (ob x21)) && ((ob x9) ^^ (ob x23)) && ((ob x23) ^^ (!(ob x21))) && ((ob x9) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r129
    have h130 : (!(((!(ob x21)) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r130
    have h132 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x9) ^^ (!(ob x7))) && ((ob x2) ^^ (ob x8)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c8, c20, o3, o5, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r132
    have h133 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c8, c19, o5, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r133
    have h134 : (!(((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x2) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c5, c47, c48, o3, o4, o5, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r134
    have h136 : (!(((ob x7) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x13)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x1) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c13, c15, c16, c17, o3, o4, o5, o15, o16, o17, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r136
    have h137 : (!(((!(ob x8)) ^^ (ob x35)) && ((!(ob x12)) ^^ (ob x36)) && ((!(ob x13)) ^^ (ob x37)) && ((ob x14) ^^ (!(ob x36))) && ((ob x12) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c36, c47, c48, o17, o18, o19, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r137
    have h139 : (!(((!(ob x1)) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c22, c33, o5, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r139
    have h140 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x27)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x1) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c27, c29, c30, c31, o3, o4, o5, o29, o30, o31, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r140
    have h141 : (!(((!(ob x22)) ^^ (ob x35)) && ((!(ob x26)) ^^ (ob x36)) && ((!(ob x27)) ^^ (ob x37)) && ((ob x28) ^^ (!(ob x36))) && ((ob x26) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, c32, c33, c36, c47, c48, o31, o32, o33, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r141
    have h152 : (!(((ob x23) ^^ (!(ob x21))) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r152
    have h154 : (!(((ob x21) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r154
    simp only [h84, h86, h88, h92, h94, h95, h97, h98, h99, h100, h101, h102, h103, h104, h105, h106, h110, h111, h112, h113, h114, h115, h116, h120, h121, h122, h123, h124, h127, h129, h130, h132, h133, h134, h136, h137, h139, h140, h141, h152, h154] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient5 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h81 : (!(((ob x0) ^^ (ob x1)) && ((!(ob x1)) ^^ (!(ob x0))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, o5, o6, v0, v2, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r81
    have h84 : (!(((ob x0) ^^ (!(ob x35))) && ((!(ob x0)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c48, o6, o48, v0, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r84
    have h85 : (!(((ob x7) ^^ (ob x8)) && ((!(ob x8)) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, o19, o20, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r85
    have h86 : (!(((ob x7) ^^ (!(ob x21))) && ((!(ob x7)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c34, o20, o34, v7, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r86
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h90 : (!(((ob x21) ^^ (ob x22)) && ((!(ob x22)) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, o33, o34, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r90
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h119 : (!(((!(ob x21)) ^^ (ob x36)) && ((!(ob x22)) ^^ (ob x40)) && ((ob x23) ^^ (ob x41)) && ((ob x22) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c36, c40, c41, c43, c45, c48, o33, o34, o43, o45, o48, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r119
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h128 : (!(((!(ob x7)) ^^ (ob x36)) && ((!(ob x8)) ^^ (ob x40)) && ((ob x9) ^^ (ob x41)) && ((ob x8) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c36, c40, c41, c43, c45, c48, o19, o20, o43, o45, o48, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r128
    have h144 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x41)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x1) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c41, c43, c44, c45, o3, o4, o5, o43, o44, o45, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r144
    have h145 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x21)) ^^ (ob x40)) && ((!(ob x22)) ^^ (ob x42)) && ((ob x23) ^^ (!(ob x41))) && ((ob x22) ^^ (!(ob x40))) && ((ob x21) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c40, c45, c46, c47, o33, o34, o45, o46, o47, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r145
    have h150 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x7)) ^^ (ob x40)) && ((!(ob x8)) ^^ (ob x42)) && ((ob x9) ^^ (!(ob x41))) && ((ob x8) ^^ (!(ob x40))) && ((ob x7) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c40, c45, c46, c47, o19, o20, o45, o46, o47, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r150
    have h151 : (!(((!(ob x0)) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x2) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c10, c19, c20, o3, o5, o6, o10, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r151
    have h155 : (!(((ob x23) ^^ (ob x35)) && ((ob x23) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x23) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r155
    have h156 : (!(((ob x35) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r156
    have h157 : (!(((ob x2) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c22, c24, o3, o24, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r157
    have h158 : (!(((!(ob x0)) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x2) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c24, c33, c34, o3, o5, o6, o24, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r158
    have h160 : (!(((ob x9) ^^ (ob x35)) && ((ob x9) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x9) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r160
    have h161 : (!(((ob x35) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r161
    have h162 : (!(((ob x2) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c8, c10, o3, o10, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r162
    simp only [h81, h84, h85, h86, h88, h90, h92, h95, h97, h99, h101, h106, h110, h111, h115, h119, h120, h127, h128, h144, h145, h150, h151, h155, h156, h157, h158, h160, h161, h162] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient6 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h81 : (!(((ob x0) ^^ (ob x1)) && ((!(ob x1)) ^^ (!(ob x0))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, o5, o6, v0, v2, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r81
    have h84 : (!(((ob x0) ^^ (!(ob x35))) && ((!(ob x0)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c48, o6, o48, v0, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r84
    have h85 : (!(((ob x7) ^^ (ob x8)) && ((!(ob x8)) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, o19, o20, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r85
    have h86 : (!(((ob x7) ^^ (!(ob x21))) && ((!(ob x7)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c34, o20, o34, v7, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r86
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h90 : (!(((ob x21) ^^ (ob x22)) && ((!(ob x22)) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, o33, o34, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r90
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h119 : (!(((!(ob x21)) ^^ (ob x36)) && ((!(ob x22)) ^^ (ob x40)) && ((ob x23) ^^ (ob x41)) && ((ob x22) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c36, c40, c41, c43, c45, c48, o33, o34, o43, o45, o48, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r119
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h128 : (!(((!(ob x7)) ^^ (ob x36)) && ((!(ob x8)) ^^ (ob x40)) && ((ob x9) ^^ (ob x41)) && ((ob x8) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c36, c40, c41, c43, c45, c48, o19, o20, o43, o45, o48, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r128
    have h144 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x41)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x1) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c41, c43, c44, c45, o3, o4, o5, o43, o44, o45, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r144
    have h145 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x21)) ^^ (ob x40)) && ((!(ob x22)) ^^ (ob x42)) && ((ob x23) ^^ (!(ob x41))) && ((ob x22) ^^ (!(ob x40))) && ((ob x21) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c40, c45, c46, c47, o33, o34, o45, o46, o47, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r145
    have h150 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x7)) ^^ (ob x40)) && ((!(ob x8)) ^^ (ob x42)) && ((ob x9) ^^ (!(ob x41))) && ((ob x8) ^^ (!(ob x40))) && ((ob x7) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c40, c45, c46, c47, o19, o20, o45, o46, o47, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r150
    have h151 : (!(((!(ob x0)) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x2) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c10, c19, c20, o3, o5, o6, o10, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r151
    have h155 : (!(((ob x23) ^^ (ob x35)) && ((ob x23) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x23) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r155
    have h156 : (!(((ob x35) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r156
    have h157 : (!(((ob x2) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c22, c24, o3, o24, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r157
    have h158 : (!(((!(ob x0)) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x2) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c24, c33, c34, o3, o5, o6, o24, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r158
    have h160 : (!(((ob x9) ^^ (ob x35)) && ((ob x9) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x9) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r160
    have h161 : (!(((ob x35) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r161
    have h162 : (!(((ob x2) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c8, c10, o3, o10, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r162
    simp only [h81, h84, h85, h86, h88, h90, h92, h95, h97, h99, h101, h106, h110, h111, h115, h119, h120, h127, h128, h144, h145, h150, h151, h155, h156, h157, h158, h160, h161, h162] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient7 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h84 : (!(((ob x0) ^^ (!(ob x35))) && ((!(ob x0)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c48, o6, o48, v0, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r84
    have h86 : (!(((ob x7) ^^ (!(ob x21))) && ((!(ob x7)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c34, o20, o34, v7, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r86
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h94 : (!(((ob x35) ^^ (ob x36)) && ((!(ob x36)) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c47, c48, o47, o48, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r94
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h98 : (!(((!(ob x0)) ^^ (ob x8)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x1) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c8, c19, c20, o5, o6, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r98
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h100 : (!(((ob x7) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c10, c19, o6, o10, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r100
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h102 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x8)) && ((ob x14) ^^ (!(ob x12))) && ((ob x14) ^^ (!(ob x8))) && ((ob x13) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x12)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c8, c12, c13, c15, c18, c19, c20, o3, o6, o15, o18, o19, o20, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r102
    have h103 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x35)) && ((ob x42) ^^ (!(ob x40))) && ((ob x42) ^^ (!(ob x36))) && ((ob x40) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x36)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c36, c40, c43, c46, c47, c48, o3, o6, o43, o46, o47, o48, v0, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r103
    have h104 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x35)) && ((ob x14) ^^ (ob x36)) && ((ob x13) ^^ (ob x37)) && ((ob x12) ^^ (!(ob x36))) && ((ob x8) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c36, c47, c48, o15, o17, o20, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r104
    have h105 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c6, c36, o3, o4, o6, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r105
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h112 : (!(((!(ob x0)) ^^ (ob x22)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x1) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c22, c33, c34, o5, o6, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r112
    have h113 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x22)) && ((ob x28) ^^ (!(ob x26))) && ((ob x28) ^^ (!(ob x22))) && ((ob x27) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x26)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c22, c26, c27, c29, c32, c33, c34, o3, o6, o29, o32, o33, o34, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r113
    have h114 : (!(((!(ob x27)) ^^ (!(ob x21))) && ((ob x28) ^^ (ob x35)) && ((ob x28) ^^ (ob x36)) && ((ob x27) ^^ (ob x37)) && ((ob x26) ^^ (!(ob x36))) && ((ob x22) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c27, c29, c31, c34, c36, c47, c48, o29, o31, o34, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r114
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h116 : (!(((!(ob x7)) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r116
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h121 : (!(((!(ob x7)) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r121
    have h122 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r122
    have h123 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r123
    have h124 : (!(((ob x21) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c24, c33, o6, o24, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r124
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h129 : (!(((ob x9) ^^ (ob x21)) && ((ob x9) ^^ (ob x23)) && ((ob x23) ^^ (!(ob x21))) && ((ob x9) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r129
    have h130 : (!(((!(ob x21)) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r130
    have h132 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x9) ^^ (!(ob x7))) && ((ob x2) ^^ (ob x8)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c8, c20, o3, o5, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r132
    have h133 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c8, c19, o5, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r133
    have h134 : (!(((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x2) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c5, c47, c48, o3, o4, o5, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r134
    have h136 : (!(((ob x7) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x13)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x1) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c13, c15, c16, c17, o3, o4, o5, o15, o16, o17, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r136
    have h137 : (!(((!(ob x8)) ^^ (ob x35)) && ((!(ob x12)) ^^ (ob x36)) && ((!(ob x13)) ^^ (ob x37)) && ((ob x14) ^^ (!(ob x36))) && ((ob x12) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c36, c47, c48, o17, o18, o19, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r137
    have h139 : (!(((!(ob x1)) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c22, c33, o5, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r139
    have h140 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x27)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x1) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c27, c29, c30, c31, o3, o4, o5, o29, o30, o31, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r140
    have h141 : (!(((!(ob x22)) ^^ (ob x35)) && ((!(ob x26)) ^^ (ob x36)) && ((!(ob x27)) ^^ (ob x37)) && ((ob x28) ^^ (!(ob x36))) && ((ob x26) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, c32, c33, c36, c47, c48, o31, o32, o33, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r141
    have h152 : (!(((ob x23) ^^ (!(ob x21))) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r152
    have h154 : (!(((ob x21) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r154
    simp only [h84, h86, h88, h92, h94, h95, h97, h98, h99, h100, h101, h102, h103, h104, h105, h106, h110, h111, h112, h113, h114, h115, h116, h120, h121, h122, h123, h124, h127, h129, h130, h132, h133, h134, h136, h137, h139, h140, h141, h152, h154] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient8 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h81 : (!(((ob x0) ^^ (ob x1)) && ((!(ob x1)) ^^ (!(ob x0))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, o5, o6, v0, v2, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r81
    have h83 : (!(((ob x0) ^^ (!(ob x21))) && ((!(ob x0)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c34, o6, o34, v0, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r83
    have h85 : (!(((ob x7) ^^ (ob x8)) && ((!(ob x8)) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, o19, o20, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r85
    have h87 : (!(((ob x7) ^^ (!(ob x35))) && ((!(ob x7)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c48, o20, o48, v7, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r87
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h94 : (!(((ob x35) ^^ (ob x36)) && ((!(ob x36)) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c47, c48, o47, o48, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r94
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h114 : (!(((!(ob x27)) ^^ (!(ob x21))) && ((ob x28) ^^ (ob x35)) && ((ob x28) ^^ (ob x36)) && ((ob x27) ^^ (ob x37)) && ((ob x26) ^^ (!(ob x36))) && ((ob x22) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c27, c29, c31, c34, c36, c47, c48, o29, o31, o34, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r114
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h126 : (!(((!(ob x7)) ^^ (ob x22)) && ((!(ob x8)) ^^ (ob x26)) && ((ob x9) ^^ (ob x27)) && ((ob x8) ^^ (ob x28)) && ((!(ob x27)) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x28)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c22, c26, c27, c29, c31, c34, o19, o20, o29, o31, o34, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r126
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h129 : (!(((ob x9) ^^ (ob x21)) && ((ob x9) ^^ (ob x23)) && ((ob x23) ^^ (!(ob x21))) && ((ob x9) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r129
    have h130 : (!(((!(ob x21)) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r130
    have h140 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x27)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x1) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c27, c29, c30, c31, o3, o4, o5, o29, o30, o31, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r140
    have h141 : (!(((!(ob x22)) ^^ (ob x35)) && ((!(ob x26)) ^^ (ob x36)) && ((!(ob x27)) ^^ (ob x37)) && ((ob x28) ^^ (!(ob x36))) && ((ob x26) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, c32, c33, c36, c47, c48, o31, o32, o33, o47, o48, v21, v23, v28, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r141
    have h148 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x7)) ^^ (ob x26)) && ((!(ob x8)) ^^ (ob x28)) && ((ob x9) ^^ (!(ob x27))) && ((ob x8) ^^ (!(ob x26))) && ((ob x7) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c26, c31, c32, c33, o19, o20, o31, o32, o33, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r148
    have h151 : (!(((!(ob x0)) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x2) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c10, c19, c20, o3, o5, o6, o10, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r151
    have h152 : (!(((ob x23) ^^ (!(ob x21))) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r152
    have h153 : (!(((ob x2) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c36, c38, o3, o38, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r153
    have h154 : (!(((ob x21) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r154
    have h159 : (!(((!(ob x0)) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x2) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c38, c47, c48, o3, o5, o6, o38, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r159
    have h162 : (!(((ob x2) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c8, c10, o3, o10, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r162
    simp only [h81, h83, h85, h87, h88, h92, h94, h95, h97, h99, h101, h106, h110, h111, h114, h115, h120, h126, h127, h129, h130, h140, h141, h148, h151, h152, h153, h154, h159, h162] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient9 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h83 : (!(((ob x0) ^^ (!(ob x21))) && ((!(ob x0)) ^^ (ob x21)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c34, o6, o34, v0, v21, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r83
    have h87 : (!(((ob x7) ^^ (!(ob x35))) && ((!(ob x7)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c20, c48, o20, o48, v7, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r87
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h90 : (!(((ob x21) ^^ (ob x22)) && ((!(ob x22)) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, o33, o34, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r90
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h98 : (!(((!(ob x0)) ^^ (ob x8)) && ((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x1) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c8, c19, c20, o5, o6, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r98
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h100 : (!(((ob x7) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c10, c19, o6, o10, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r100
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h102 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x8)) && ((ob x14) ^^ (!(ob x12))) && ((ob x14) ^^ (!(ob x8))) && ((ob x13) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x12)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c8, c12, c13, c15, c18, c19, c20, o3, o6, o15, o18, o19, o20, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r102
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h107 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x21)) && ((ob x28) ^^ (!(ob x26))) && ((ob x28) ^^ (!(ob x22))) && ((ob x26) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x22)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c22, c26, c29, c32, c33, c34, o3, o6, o29, o32, o33, o34, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r107
    have h108 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x21)) && ((ob x14) ^^ (ob x22)) && ((ob x13) ^^ (ob x23)) && ((ob x12) ^^ (!(ob x22))) && ((ob x8) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c22, c33, c34, o15, o17, o20, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r108
    have h109 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c6, c22, o3, o4, o6, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r109
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h116 : (!(((!(ob x7)) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r116
    have h117 : (!(((!(ob x0)) ^^ (ob x36)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x1) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c36, c47, c48, o5, o6, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r117
    have h118 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x36)) && ((ob x42) ^^ (!(ob x40))) && ((ob x42) ^^ (!(ob x36))) && ((ob x41) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x40)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c36, c40, c41, c43, c46, c47, c48, o3, o6, o43, o46, o47, o48, v0, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r118
    have h119 : (!(((!(ob x21)) ^^ (ob x36)) && ((!(ob x22)) ^^ (ob x40)) && ((ob x23) ^^ (ob x41)) && ((ob x22) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x21) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c36, c40, c41, c43, c45, c48, o33, o34, o43, o45, o48, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r119
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h121 : (!(((!(ob x7)) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r121
    have h122 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r122
    have h123 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r123
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h132 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x9) ^^ (!(ob x7))) && ((ob x2) ^^ (ob x8)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c8, c20, o3, o5, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r132
    have h133 : (!(((!(ob x1)) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)) && ((ob x0) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c8, c19, o5, o19, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r133
    have h135 : (!(((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x2) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c5, c33, c34, o3, o4, o5, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r135
    have h136 : (!(((ob x7) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x13)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x1) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c13, c15, c16, c17, o3, o4, o5, o15, o16, o17, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r136
    have h138 : (!(((!(ob x8)) ^^ (ob x21)) && ((!(ob x12)) ^^ (ob x22)) && ((!(ob x13)) ^^ (ob x23)) && ((ob x14) ^^ (!(ob x22))) && ((ob x12) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c22, c33, c34, o17, o18, o19, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r138
    have h142 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c36, c47, o5, o47, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r142
    have h143 : (!(((ob x22) ^^ (ob x28)) && ((ob x21) ^^ (ob x28)) && ((!(ob x0)) ^^ (ob x28)) && ((ob x2) ^^ (!(ob x26))) && ((ob x2) ^^ (!(ob x22))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c6, c22, c29, c30, c32, c33, o3, o4, o6, o29, o30, o32, o33, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r143
    have h144 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x41)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x1) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c41, c43, c44, c45, o3, o4, o5, o43, o44, o45, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r144
    have h145 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x21)) ^^ (ob x40)) && ((!(ob x22)) ^^ (ob x42)) && ((ob x23) ^^ (!(ob x41))) && ((ob x22) ^^ (!(ob x40))) && ((ob x21) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, c40, c45, c46, c47, o33, o34, o45, o46, o47, v21, v23, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r145
    have h149 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x37) ^^ (!(ob x35))) && ((ob x2) ^^ (ob x36)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c36, c48, o3, o5, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r149
    have h155 : (!(((ob x23) ^^ (ob x35)) && ((ob x23) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x23) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r155
    have h156 : (!(((ob x35) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r156
    have h160 : (!(((ob x9) ^^ (ob x35)) && ((ob x9) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x9) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r160
    have h161 : (!(((ob x35) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r161
    simp only [h83, h87, h88, h90, h92, h95, h97, h98, h99, h100, h101, h102, h106, h107, h108, h109, h110, h111, h115, h116, h117, h118, h119, h120, h121, h122, h123, h127, h132, h133, h135, h136, h138, h142, h143, h144, h145, h149, h155, h156, h160, h161] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient10 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h81 : (!(((ob x0) ^^ (ob x1)) && ((!(ob x1)) ^^ (!(ob x0))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, o5, o6, v0, v2, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r81
    have h82 : (!(((ob x0) ^^ (!(ob x7))) && ((!(ob x0)) ^^ (ob x7)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c20, o6, o20, v0, v7, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r82
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h90 : (!(((ob x21) ^^ (ob x22)) && ((!(ob x22)) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c33, c34, o33, o34, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r90
    have h91 : (!(((ob x21) ^^ (!(ob x35))) && ((!(ob x21)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c34, c48, o34, o48, v21, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r91
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h94 : (!(((ob x35) ^^ (ob x36)) && ((!(ob x36)) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c47, c48, o47, o48, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r94
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h104 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x35)) && ((ob x14) ^^ (ob x36)) && ((ob x13) ^^ (ob x37)) && ((ob x12) ^^ (!(ob x36))) && ((ob x8) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c36, c47, c48, o15, o17, o20, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r104
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h108 : (!(((!(ob x13)) ^^ (!(ob x7))) && ((ob x14) ^^ (ob x21)) && ((ob x14) ^^ (ob x22)) && ((ob x13) ^^ (ob x23)) && ((ob x12) ^^ (!(ob x22))) && ((ob x8) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c13, c15, c17, c20, c22, c33, c34, o15, o17, o20, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r108
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h116 : (!(((!(ob x7)) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r116
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h121 : (!(((!(ob x7)) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r121
    have h122 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x7) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c38, c39, o10, o11, o20, o38, o39, v7, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r122
    have h123 : (!(((ob x9) ^^ (!(ob x7))) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x7) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c20, c24, c25, o10, o11, o20, o24, o25, v7, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r123
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h136 : (!(((ob x7) ^^ (ob x9)) && ((!(ob x1)) ^^ (ob x13)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x2) ^^ (ob x14)) && ((ob x1) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c13, c15, c16, c17, o3, o4, o5, o15, o16, o17, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r136
    have h137 : (!(((!(ob x8)) ^^ (ob x35)) && ((!(ob x12)) ^^ (ob x36)) && ((!(ob x13)) ^^ (ob x37)) && ((ob x14) ^^ (!(ob x36))) && ((ob x12) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c36, c47, c48, o17, o18, o19, o47, o48, v7, v9, v14, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r137
    have h138 : (!(((!(ob x8)) ^^ (ob x21)) && ((!(ob x12)) ^^ (ob x22)) && ((!(ob x13)) ^^ (ob x23)) && ((ob x14) ^^ (!(ob x22))) && ((ob x12) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, c18, c19, c22, c33, c34, o17, o18, o19, o33, o34, v7, v9, v14, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r138
    have h153 : (!(((ob x2) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c36, c38, o3, o38, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r153
    have h157 : (!(((ob x2) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c22, c24, o3, o24, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r157
    have h158 : (!(((!(ob x0)) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x2) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c24, c33, c34, o3, o5, o6, o24, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r158
    have h159 : (!(((!(ob x0)) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x2) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c6, c38, c47, c48, o3, o5, o6, o38, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r159
    simp only [h81, h82, h88, h90, h91, h92, h94, h95, h97, h99, h101, h104, h106, h108, h110, h111, h115, h116, h120, h121, h122, h123, h127, h136, h137, h138, h153, h157, h158, h159] at result
    simp at result
  · obtain ⟨v0, v7, v21, v35, v2, v9, v14, v23, v28, v37, v42⟩ := case_
    have result := orient11 (ob x0) (ob x1) (ob x7) (ob x8) (ob x12) (ob x13) (ob x21) (ob x22) (ob x26) (ob x27) (ob x35) (ob x36) (ob x40) (ob x41) (ob x2) (ob x9) (ob x14) (ob x23) (ob x28) (ob x37) (ob x42)
    have h82 : (!(((ob x0) ^^ (!(ob x7))) && ((!(ob x0)) ^^ (ob x7)))) = true := by
      apply denied
      simpa only [pair_bits, c6, c20, o6, o20, v0, v7, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r82
    have h85 : (!(((ob x7) ^^ (ob x8)) && ((!(ob x8)) ^^ (!(ob x7))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, o19, o20, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r85
    have h88 : (!(((ob x8) ^^ (ob x12)) && ((!(ob x12)) ^^ (!(ob x8))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c12, c18, c19, o18, o19, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r88
    have h91 : (!(((ob x21) ^^ (!(ob x35))) && ((!(ob x21)) ^^ (ob x35)))) = true := by
      apply denied
      simpa only [pair_bits, c34, c48, o34, o48, v21, v35, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r91
    have h92 : (!(((ob x22) ^^ (ob x26)) && ((!(ob x26)) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c26, c32, c33, o32, o33, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r92
    have h95 : (!(((ob x36) ^^ (ob x40)) && ((!(ob x40)) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c36, c40, c46, c47, o46, o47, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r95
    have h97 : (!(((ob x40) ^^ (ob x42)) && ((ob x37) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c40, c45, o45, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r97
    have h99 : (!(((ob x14) ^^ (!(ob x12))) && ((ob x9) ^^ (ob x13)))) = true := by
      apply denied
      simpa only [pair_bits, c13, c18, o18, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r99
    have h101 : (!(((ob x12) ^^ (ob x14)) && ((ob x9) ^^ (!(ob x13))))) = true := by
      apply denied
      simpa only [pair_bits, c12, c17, o17, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r101
    have h106 : (!(((ob x26) ^^ (ob x28)) && ((ob x23) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c26, c31, o31, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r106
    have h110 : (!(((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x8) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c38, c39, c47, o10, o11, o38, o39, o47, v9, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r110
    have h111 : (!(((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x8) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c10, c11, c24, c25, c33, o10, o11, o24, o25, o33, v9, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r111
    have h112 : (!(((!(ob x0)) ^^ (ob x22)) && ((!(ob x1)) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x22))) && ((ob x1) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c22, c33, c34, o5, o6, o33, o34, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r112
    have h113 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x22)) && ((ob x28) ^^ (!(ob x26))) && ((ob x28) ^^ (!(ob x22))) && ((ob x27) ^^ (!(ob x21))) && ((ob x0) ^^ (ob x26)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c22, c26, c27, c29, c32, c33, c34, o3, o6, o29, o32, o33, o34, v0, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r113
    have h115 : (!(((ob x28) ^^ (!(ob x26))) && ((ob x23) ^^ (ob x27)))) = true := by
      apply denied
      simpa only [pair_bits, c27, c32, o32, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r115
    have h117 : (!(((!(ob x0)) ^^ (ob x36)) && ((!(ob x1)) ^^ (ob x37)) && ((ob x2) ^^ (!(ob x36))) && ((ob x1) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c6, c36, c47, c48, o5, o6, o47, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r117
    have h118 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x36)) && ((ob x42) ^^ (!(ob x40))) && ((ob x42) ^^ (!(ob x36))) && ((ob x41) ^^ (!(ob x35))) && ((ob x0) ^^ (ob x40)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c36, c40, c41, c43, c46, c47, c48, o3, o6, o43, o46, o47, o48, v0, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r118
    have h120 : (!(((ob x42) ^^ (!(ob x40))) && ((ob x37) ^^ (ob x41)))) = true := by
      apply denied
      simpa only [pair_bits, c41, c46, o46, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r120
    have h124 : (!(((ob x21) ^^ (ob x23)) && ((ob x2) ^^ (!(ob x0))) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c6, c24, c33, o6, o24, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r124
    have h125 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x7)) && ((ob x14) ^^ (!(ob x12))) && ((ob x14) ^^ (!(ob x8))) && ((ob x12) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x8)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c6, c8, c12, c15, c18, c19, c20, o3, o6, o15, o18, o19, o20, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r125
    have h126 : (!(((!(ob x7)) ^^ (ob x22)) && ((!(ob x8)) ^^ (ob x26)) && ((ob x9) ^^ (ob x27)) && ((ob x8) ^^ (ob x28)) && ((!(ob x27)) ^^ (!(ob x21))) && ((ob x7) ^^ (ob x28)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c22, c26, c27, c29, c31, c34, o19, o20, o29, o31, o34, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r126
    have h127 : (!(((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x22) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c22, c24, c25, c38, c39, c47, o24, o25, o38, o39, o47, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r127
    have h128 : (!(((!(ob x7)) ^^ (ob x36)) && ((!(ob x8)) ^^ (ob x40)) && ((ob x9) ^^ (ob x41)) && ((ob x8) ^^ (ob x42)) && ((!(ob x41)) ^^ (!(ob x35))) && ((ob x7) ^^ (ob x42)))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c36, c40, c41, c43, c45, c48, o19, o20, o43, o45, o48, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r128
    have h129 : (!(((ob x9) ^^ (ob x21)) && ((ob x9) ^^ (ob x23)) && ((ob x23) ^^ (!(ob x21))) && ((ob x9) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r129
    have h130 : (!(((!(ob x21)) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x23)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r130
    have h131 : (!(((ob x2) ^^ (!(ob x0))) && ((ob x2) ^^ (ob x7)) && ((ob x2) ^^ (ob x8)) && ((ob x1) ^^ (ob x9)))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c6, c8, o3, o4, o6, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r131
    have h139 : (!(((!(ob x1)) ^^ (ob x21)) && ((ob x2) ^^ (ob x22)) && ((ob x1) ^^ (ob x23)) && ((ob x0) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c22, c33, o5, o33, v0, v2, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r139
    have h140 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x1)) ^^ (ob x27)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x2) ^^ (ob x28)) && ((ob x1) ^^ (!(ob x27))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c27, c29, c30, c31, o3, o4, o5, o29, o30, o31, v2, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r140
    have h142 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x2) ^^ (ob x36)) && ((ob x1) ^^ (ob x37)) && ((ob x0) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c5, c36, c47, o5, o47, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r142
    have h144 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x1)) ^^ (ob x41)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x2) ^^ (ob x42)) && ((ob x1) ^^ (!(ob x41))))) = true := by
      apply denied
      simpa only [pair_bits, c1, c3, c4, c5, c41, c43, c44, c45, o3, o4, o5, o43, o44, o45, v2, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r144
    have h146 : (!(((!(ob x1)) ^^ (ob x9)) && ((ob x2) ^^ (!(ob x8))) && ((ob x2) ^^ (!(ob x7))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c5, c19, c20, o3, o4, o5, o19, o20, v0, v2, v7, v9, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r146
    have h147 : (!(((ob x8) ^^ (ob x14)) && ((ob x7) ^^ (ob x14)) && ((!(ob x0)) ^^ (ob x14)) && ((ob x2) ^^ (!(ob x12))) && ((ob x2) ^^ (!(ob x8))) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c4, c6, c8, c15, c16, c18, c19, o3, o4, o6, o15, o16, o18, o19, v0, v2, v7, v9, v14, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r147
    have h148 : (!(((ob x21) ^^ (ob x23)) && ((!(ob x7)) ^^ (ob x26)) && ((!(ob x8)) ^^ (ob x28)) && ((ob x9) ^^ (!(ob x27))) && ((ob x8) ^^ (!(ob x26))) && ((ob x7) ^^ (!(ob x22))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c26, c31, c32, c33, o19, o20, o31, o32, o33, v7, v9, v21, v23, v28, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r148
    have h149 : (!(((!(ob x1)) ^^ (ob x35)) && ((ob x37) ^^ (!(ob x35))) && ((ob x2) ^^ (ob x36)) && ((ob x0) ^^ (ob x2)))) = true := by
      apply denied
      simpa only [pair_bits, c3, c5, c36, c48, o3, o5, o48, v0, v2, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r149
    have h150 : (!(((ob x35) ^^ (ob x37)) && ((!(ob x7)) ^^ (ob x40)) && ((!(ob x8)) ^^ (ob x42)) && ((ob x9) ^^ (!(ob x41))) && ((ob x8) ^^ (!(ob x40))) && ((ob x7) ^^ (!(ob x36))))) = true := by
      apply denied
      simpa only [pair_bits, c8, c19, c20, c40, c45, c46, c47, o19, o20, o45, o46, o47, v7, v9, v35, v37, v42, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r150
    have h152 : (!(((ob x23) ^^ (!(ob x21))) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x21) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c34, c38, c39, o24, o25, o34, o38, o39, v21, v23, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r152
    have h154 : (!(((ob x21) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (ob x23)) && ((ob x9) ^^ (!(ob x21))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c24, c25, c34, o10, o11, o24, o25, o34, v9, v21, v23, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r154
    have h155 : (!(((ob x23) ^^ (ob x35)) && ((ob x23) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x23) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r155
    have h156 : (!(((ob x35) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (ob x37)) && ((ob x9) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r156
    have h160 : (!(((ob x9) ^^ (ob x35)) && ((ob x9) ^^ (ob x37)) && ((ob x37) ^^ (!(ob x35))) && ((ob x9) ^^ (ob x37)))) = true := by
      apply denied
      simpa only [pair_bits, c10, c11, c38, c39, c48, o10, o11, o38, o39, o48, v9, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r160
    have h161 : (!(((ob x35) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (ob x37)) && ((ob x23) ^^ (!(ob x35))))) = true := by
      apply denied
      simpa only [pair_bits, c24, c25, c38, c39, c48, o24, o25, o38, o39, o48, v23, v35, v37, Bool.not_true, Bool.not_false, selfBit, Bool.true_and, ← Bool.and_eq_true, Bool.and_assoc] using r161
    simp only [h82, h85, h88, h91, h92, h95, h97, h99, h101, h106, h110, h111, h112, h113, h115, h117, h118, h120, h124, h125, h126, h127, h128, h129, h130, h131, h139, h140, h142, h144, h146, h147, h148, h149, h150, h152, h154, h155, h156, h160, h161] at result
    simp at result

#print axioms incompatible
end RNA.Balanced.Gap49
