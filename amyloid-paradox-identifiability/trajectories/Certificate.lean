import Std
/-!
Arithmetic audit for the six *rounded* CDR-SB gaps (hundredths of a point).
These are integer certificates, separate from the analytic proof of the shape
condition and from the sampling problem. d is any positive common denominator.
-/
namespace TimingAudit

-- 0.37 - e ≤ x, z ≤ 0.45 + e, 9*x ≤ 4*z imply e ≥ 153/1300.
theorem cascade_lower (d x z e : Int) (_hd : 0 < d)
    (h12 : 37*d ≤ 100*(x+e)) (h18 : 100*(z-e) ≤ 45*d)
    (shape : 9*x ≤ 4*z) : 153*d ≤ 1300*e := by omega

-- 0.37 - e ≤ x, z ≤ 0.45 + e, 3*x ≤ 2*z imply e ≥ 21/500.
theorem extended_lower (d x z e : Int) (_hd : 0 < d)
    (h12 : 37*d ≤ 100*(x+e)) (h18 : 100*(z-e) ≤ 45*d)
    (shape : 3*x ≤ 2*z) : 21*d ≤ 500*e := by omega

-- Index 1 is month 3. The quadratic boundary curve is (369/650)*(i/6)^2.
def gaps : List (Int × Int) := [(1,7),(2,17),(3,23),(4,37),(5,39),(6,45)]

theorem cascade_witness : gaps.all (fun (i, b) =>
    (369*i*i*100 - b*650*36).natAbs * 1300 ≤ 153*100*650*36) = true := by decide

theorem extended_witness : gaps.all (fun (i, b) =>
    (123*i*100 - b*250*6).natAbs * 500 ≤ 21*100*250*6) = true := by decide

-- Same treated histogram (two equal-weight bins and a three-cycle), in hundredths.
theorem paired_histograms (mass : Nat → Nat) :
    6*mass 60 + 6*mass 105 + 11*mass 90 + 11*mass 135 + 11*mass 180 =
    6*mass 105 + 6*mass 60 + 11*mass 135 + 11*mass 180 + 11*mass 90 := by omega
end TimingAudit

#print axioms TimingAudit.cascade_lower
#print axioms TimingAudit.extended_lower
#print axioms TimingAudit.cascade_witness
#print axioms TimingAudit.extended_witness
#print axioms TimingAudit.paired_histograms
