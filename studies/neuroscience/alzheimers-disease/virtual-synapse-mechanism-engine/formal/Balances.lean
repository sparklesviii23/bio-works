import Std

/- Tier 1 stoichiometry and Tier 2 transaction bookkeeping. All amounts use a
common integer subunit. Signed transfers may run in either direction. No
choice of kinetics is made in these conservation statements. -/
namespace Balances

structure Receptors where
  syn : Int
  surface : Int
  internal : Int

def totalR (r : Receptors) := r.syn + r.surface + r.internal

def moveR (r : Receptors) (lateral uptake : Int) : Receptors :=
  ⟨r.syn - lateral, r.surface + lateral - uptake, r.internal + uptake⟩

theorem receptor_conservation (r : Receptors) (l u : Int) :
    totalR (moveR r l u) = totalR r := by
  simp only [totalR, moveR]
  omega

theorem receptor_split_step (r : Receptors) (l u h : Int) :
    totalR (moveR (moveR (moveR r l 0) 0 u) h 0) = totalR r := by
  simp only [receptor_conservation]

theorem receptor_nonnegative (r : Receptors) (l u : Int)
    (a : l ≤ r.syn) (b : -r.internal ≤ u) (c : u ≤ r.surface + l) :
    let q := moveR r l u
    0 ≤ q.syn ∧ 0 ≤ q.surface ∧ 0 ≤ q.internal := by
  simp only [moveR]
  omega

theorem ps_conservation (inner outer exchange active : Int) :
    (inner - exchange + active) + (outer + exchange - active) = inner + outer := by
  omega

theorem phosphatidylserine_trace (inner outer : Int) (xs : List Int) :
    let y := xs.foldl (fun (p : Int × Int) j => (p.1 - j, p.2 + j)) (inner,outer)
    y.1 + y.2 = inner + outer := by
  induction xs generalizing inner outer with
  | nil => rfl
  | cons j js ih =>
    simp only [List.foldl_cons]
    rw [ih]
    omega

theorem actin_and_condensate (x y a b d e : Int) :
    (x + d) + (y - d) = x + y ∧ (a + e) + (b - e) = a + b := by
  omega

theorem tau_conservation (bound released dendritic added moved : Int) :
    (bound - added) + (released + added - moved) + (dendritic + moved) =
    bound + released + dendritic := by
  omega

theorem glutamate_balance (cleft annulus bath diffusion eaat leak : Int) :
    (cleft - diffusion) + (annulus + diffusion - eaat - leak) +
      (bath + eaat + leak) = cleft + annulus + bath := by
  omega

theorem calcium_inventory (entry transfer neck pmca ncx serca ryr ip3 mam mcu efflux : Int) :
    let nano := entry - transfer
    let bulk := transfer + neck - pmca - ncx - serca + ryr + mam + efflux
    let er := serca - ryr - ip3
    let contact := ip3 - mam - mcu
    let matrix := mcu - efflux
    let bath := -entry + pmca + ncx
    let shaft := -neck
    nano + bulk + er + contact + matrix + bath + shaft = 0 := by
  dsimp
  omega

theorem adenylate_and_creatine (atp adp pcr cr synth supply useAtp ck : Int) :
    let d := synth + supply - useAtp + ck
    (atp + d) + (adp - d) = atp + adp ∧
    (pcr - ck) + (cr + ck) = pcr + cr ∧
    atp + d + (pcr - ck) - (atp + pcr) = synth + supply - useAtp := by
  dsimp
  omega

theorem ion_cycle_accounting (cycles ncx pmca serca : Int) :
    let na := -3*cycles + 3*ncx
    let k := 2*cycles
    let ca := -ncx - pmca
    let protons := 2*pmca
    let work := cycles + pmca + serca
    na + k + 2*ca + protons = -cycles + ncx ∧
    2*work = 2*cycles + 2*pmca + 2*serca := by
  dsimp
  omega

theorem complete_charge_balance (na k ca cl pump exchanger calciumPump : Int) :
    let dNa := -na - 3*pump + 3*exchanger
    let dK := -k + 2*pump
    let dCa := -ca - exchanger - calciumPump
    let dH := 2*calciumPump
    let dCl := cl
    dNa + dK + 2*dCa + dH - dCl = -(na + k + 2*ca + cl + pump - exchanger) := by
  dsimp
  omega

theorem cable_balance (qh qd qp head dendrite pv neck : Int) :
    (qh - head - neck) + (qd - dendrite + neck) + (qp - pv) +
    head + dendrite + pv = qh + qd + qp := by
  omega

theorem capacitor_step (cap dv ionic inward : Int)
    (law : cap * dv = -ionic + inward) : cap * dv + ionic - inward = 0 := by
  omega

theorem external_bath_balance (initial amount production uptake dp next : Int)
    (old : amount + uptake = initial + production) :
    next + (uptake + dp + amount - next) = initial + (production + dp) := by
  omega

end Balances

