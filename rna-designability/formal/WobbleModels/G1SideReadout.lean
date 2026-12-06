import WobbleModels.G1SideZip
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour BackbonePath
variable {V S : Type}

/-- Read nucleotide letters at the sites of the original grove, in trace order.
Each child checks its incoming port together with all of its outgoing ports. -/
inductive BodyOK : Grove V S → List Nucleotide → List Nucleotide → Prop where
  | nil : BodyOK .nil [] []
  | dot (i : S) {t : Grove V S} {bs ps : List Nucleotide} : BodyOK t bs ps → BodyOK (.dot i t) (.C :: bs) ps
  | edge (a : Child V S) (b : Nucleotide) {t : Grove V S}
      {inside outgoing rest ps : List Nucleotide} :
      BodyOK a.body inside outgoing → (b.comp :: outgoing).Nodup → BodyOK t rest ps →
      BodyOK (a.wrap t) (([b] ++ inside ++ [b.comp]) ++ rest) (b :: ps)

theorem BodyOK.gap (ds : List S) {t : Grove V S} {bs ps : List Nucleotide} (ok : BodyOK t bs ps) :
    BodyOK (dotRow ds t) (List.replicate ds.length .C ++ bs) ps := by
  induction ds with
  | nil => exact ok
  | cons i ds ih => simpa [dotRow,List.replicate_succ] using BodyOK.dot i ih

def sideBases (s : Side) (up : Bool) (x : Nat) (h : Int) :=
  (s.render up x h).map Site.base

private theorem gap_bases (n : Nat) (up : Bool) (x : Nat) (h : Int) :
    sideBases (dots n) up x h = List.replicate n .C := by
  induction n with
  | zero => rfl
  | succ n ih => simpa [sideBases,dots,Side.render,atom,List.replicate_succ] using congrArg (List.cons Nucleotide.C) ih

variable {up : Bool} {x : Nat} {h : Int}

private theorem cat_bases (a b : Side) :
    sideBases (.cat a b) up x h = sideBases a up x h ++ sideBases b up x h := by
  simp [sideBases,Side.render]

private theorem wrap_bases (a : Side) (d : Port) :
    sideBases (.wrap d a) up x h =
      [enter up d] ++ sideBases a up x (h + stride up d) ++ [(enter up d).comp] := by
  simp [sideBases,Side.render,atom]

theorem side_readout {t : Grove V S} {d : DTree} {s : Side} {p : Dir}
    (v : View t d) (r : Realizes up p d s) (x : Nat) (h : Int) :
    ∃ ps, BodyOK t (sideBases s up x h) ps ∧ ((enter up (port p)).comp :: ps).Nodup := by
  induction v generalizing p s h with
  | tip ds =>
    cases r
    exact ⟨[],by simpa [gap_bases] using BodyOK.gap ds (BodyOK.nil (V := V)),by simp⟩
  | one ls rs a _ ia =>
    cases r with
    | one ok ra =>
      obtain ⟨ps,body,nd⟩ := ia ra (h + stride up .axial)
      refine ⟨[enter up .axial],?_,by simpa using ok⟩
      simpa only [cat_bases,wrap_bases,gap_bases,List.append_nil,port] using
        (BodyOK.edge a (enter up .axial) body nd (BodyOK.nil.gap rs)).gap ls
  | two ls ms rs a b _ _ ia ib =>
    cases r with
    | @two p q _ _ _ _ _ _ _ ok _ _ ra rb =>
      obtain ⟨_,ba,na⟩ := ia ra (h + stride up (port p))
      obtain ⟨_,bb,nb⟩ := ib rb (h + stride up (port q))
      refine ⟨_,?_,ok⟩
      simpa only [cat_bases,wrap_bases,gap_bases,List.append_nil] using
        (BodyOK.edge a _ ba na ((BodyOK.edge b _ bb nb (BodyOK.nil.gap rs)).gap ms)).gap ls
  | three ls ms ns rs a b c _ _ _ ia ib ic =>
    cases r with
    | @three p q u _ _ _ _ _ _ _ _ _ _ ok _ _ _ ra rb rc =>
      obtain ⟨_,ba,na⟩ := ia ra (h + stride up (port p))
      obtain ⟨_,bb,nb⟩ := ib rb (h + stride up (port q))
      obtain ⟨_,bc,nc⟩ := ic rc (h + stride up (port u))
      refine ⟨_,?_,ok⟩
      simpa only [cat_bases,wrap_bases,gap_bases,List.append_nil] using
        (BodyOK.edge a _ ba na ((BodyOK.edge b _ bb nb
          ((BodyOK.edge c _ bc nc (BodyOK.nil.gap rs)).gap ns)).gap ms)).gap ls

#print axioms side_readout
end SixPair.Planted
