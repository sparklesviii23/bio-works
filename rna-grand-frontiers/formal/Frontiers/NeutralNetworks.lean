/-
FRONTIER 1.  Neutral networks of the Full Turner 2004 model (dangles -d2) are disconnected, and still allow complete divergence.

* `network11_complete`: the neutral network of `(((....).))` consists of exactly 12 of the 4^11 words.
* `network11_components`: it has exactly 6 connected components under point mutations.  Two of the 12 words have distance 2 and equal orientation of
  all pairs, and still lie in different components (`valley11`): every path of point mutations between them leaves the neutral network.
* `network11x_components`: with exchanges of whole base pairs as additional moves there are still exactly 3 components.
* `orientation` (`Neutral.lean`): for **every** target, each pair keeps its orientation along every neutral path.
  `hairpin16_components`: all 64 orientations of a hairpin with six pairs are realised, so its network has at least 64 components.
* `neutral_walk23`: 23 point mutations change **every one** of the 23 letters of a bulged stem, and each of the 24 words on the way has the target as its
  unique optimum with a gap of at least 1.6 kcal/mol.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.CertsNeutral
import Frontiers.TreesNeutral
namespace Frontiers
open FullTurner
open Turner (Base SS site)
set_option maxRecDepth 100000

/-! ## The complete neutral network of a small target -/

/-- The target with 11 sites. -/
def net11 : SS := ss! "(((....).))"

/-- All designs of the target. -/
def words11 : List (List Base) := [rna! "CCCCUCGGAGG", rna! "CCCCUCGGCGG", rna! "CCCCUCGGUGG", rna! "CCCUCCGGCGG", rna! "GCCCUCGGAGC", rna! "GCCUACGGAGC",
  rna! "GCCUCCGGAGC", rna! "GCCUGCGGAGC", rna! "GGCCUCGGACC", rna! "GGCUACGGACC", rna! "GGCUCCGGACC", rna! "GGCUGCGGACC"]

private theorem words11_perm : (Certs.designs11.map Prod.fst).isPerm words11 = true ∧ Certs.leaves11 = words11 := by decide +kernel

/-- **The complete neutral network.**  Exactly 12 of all words have `(((....).))` as their unique optimum. -/
theorem network11_complete (w : List Base) : UniqueMFE w net11 1 ↔ w ∈ words11 := by
  refine ⟨fun h => ?_, fun h => ?_⟩
  · rw [← words11_perm.2]; exact Certs.complete11 w h
  · exact allUnique_spec Certs.designs11_ok w ((List.isPerm_iff.1 words11_perm.1).mem_iff.2 h)

theorem network11_card : words11.length = 12 ∧ words11.Nodup := by decide

private def adj1 (u v : List Base) : Bool := Nat.beq (hdist u v) 1

private def adjx (u v : List Base) : Bool :=
  Nat.beq (hdist u v) 1 || !decide (u = v) && (net11.arcs 0).any fun p => (List.range 11).all fun s => Nat.beq s p.1 || Nat.beq s p.2 || decide (site u s = site v s)

private theorem labelled {l : List (List Base × Nat)} (h : (l.map Prod.fst).isPerm words11 = true) :
    (∀ e ∈ l, UniqueMFE e.1 net11 1) ∧ ∀ w, UniqueMFE w net11 1 → w ∈ l.map Prod.fst :=
  ⟨fun _ he => (network11_complete _).2 ((List.isPerm_iff.1 h).mem_iff.1 (List.mem_map_of_mem he)),
   fun w hw => (List.isPerm_iff.1 h).mem_iff.2 ((network11_complete w).1 hw)⟩

/-- **Exactly six islands.**  The neutral network of `(((....).))` under point mutations has six connected components. -/
theorem network11_components : Nat.card (NN net11).ConnectedComponent = 6 := by
  have h := labelled (l := Certs.labels11) (by decide +kernel)
  exact card_components_of_list (adj := adj1) (l := Certs.labels11) (fun u v huv => by have : hdist u.1 v.1 = 1 := huv; simp [adj1, this])
    (fun u v huv => SimpleGraph.Adj.reachable (Nat.eq_of_beq_eq_true huv)) h.1 h.2 (by decide +kernel)

/-- **Disconnected also with base-pair exchanges.**  If both letters of one target pair may change at the same time, three components remain. -/
theorem network11x_components : Nat.card (NNx net11).ConnectedComponent = 3 := by
  have h := labelled (l := Certs.labels11x) (by decide +kernel)
  have key : ∀ u v : Designs net11, (NNx net11).Adj u v ↔ adjx u.1 v.1 = true := by
    intro u v
    have hu := length_design u
    have hv := length_design v
    simp only [adjx, Bool.or_eq_true, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not, List.any_eq_true, List.all_eq_true, List.mem_range,
      decide_eq_true_eq]
    refine or_congr ⟨fun h => by rw [h]; rfl, Nat.eq_of_beq_eq_true⟩ (and_congr Iff.rfl (exists_congr fun p => and_congr Iff.rfl ⟨fun h s _ => ?_, fun h s h1 h2 => ?_⟩))
    · by_cases h1 : s = p.1
      · subst h1; exact Or.inl (Or.inl (Nat.beq_refl _))
      · by_cases h2 : s = p.2
        · subst h2; exact Or.inl (Or.inr (Nat.beq_refl _))
        · exact Or.inr (h s h1 h2)
    · by_cases hs : s < 11
      · rcases h s hs with (h3 | h3) | h3
        · exact absurd (Nat.eq_of_beq_eq_true h3) h1
        · exact absurd (Nat.eq_of_beq_eq_true h3) h2
        · exact h3
      · have e : net11.size = 11 := rfl
        have e1 : u.1.length ≤ s := by omega
        have e2 : v.1.length ≤ s := by omega
        simp [site, e1, e2]
  exact card_components_of_list (adj := adjx) (l := Certs.labels11x) (fun u v huv => (key u v).1 huv)
    (fun u v huv => ((key u v).2 huv).reachable) h.1 h.2 (by decide +kernel)

/-- The two words on both sides of the valley. -/
def valleyLeft : Designs net11 := ⟨rna! "GCCCUCGGAGC", (network11_complete _).2 (by decide)⟩
def valleyRight : Designs net11 := ⟨rna! "GCCUCCGGAGC", (network11_complete _).2 (by decide)⟩

/-- Both words are isolated from each other for a simple reason: the left one has no neutral neighbour at all. -/
theorem valleyLeft_isolated (v : Designs net11) : ¬ (NN net11).Adj valleyLeft v := by
  intro h
  have h1 : hdist valleyLeft.1 v.1 = 1 := h
  have h2 := (network11_complete v.1).1 v.2
  have key : ∀ w ∈ words11, hdist (rna! "GCCCUCGGAGC") w ≠ 1 := by decide
  exact key _ h2 h1

/-- **A certified fitness valley.**  Two designs of the same target with Hamming distance 2 and with the same orientation of all pairs lie in different
components of the neutral network: every path of point mutations between them passes through a word that does not design the target. -/
theorem valley11 : hdist valleyLeft.1 valleyRight.1 = 2 ∧ orientations net11 valleyLeft.1 = orientations net11 valleyRight.1 ∧
    ¬ (NN net11).Reachable valleyLeft valleyRight := by
  refine ⟨by decide, by decide, fun ⟨p⟩ => ?_⟩
  cases p with
  | cons h _ => exact valleyLeft_isolated _ h

/-- The neutral network is disconnected. -/
theorem network11_disconnected : ¬ (NN net11).Preconnected := fun h => valley11.2.2 (h _ _)

/-! ## At least 64 components for a hairpin -/

/-- A hairpin with six pairs. -/
def net16 : SS := ss! "((((((....))))))"

private theorem orient16_ok : (Certs.designs16.map fun e => orientations net16 e.1).Nodup ∧ Certs.designs16.length = 64 := by
  constructor <;> decide +kernel

/-- **All 64 orientations are designable**, so the neutral network of the hairpin has at least 64 components. -/
theorem hairpin16_components : 64 ≤ Nat.card (NN net16).ConnectedComponent := by
  have hl := orient16_ok.2
  have hd : ∀ i : Fin 64, UniqueMFE (Certs.designs16[i.1]'(by rw [hl]; exact i.2)).1 net16 1 := fun i =>
    (allUnique_spec Certs.designs16_ok _ (List.mem_map_of_mem (List.getElem_mem _))).mono (by decide) (by decide)
  refine components_ge (fun i => ⟨_, hd i⟩) fun i j hij => ?_
  have h := orient16_ok.1
  have hij' : (Certs.designs16.map fun e => orientations net16 e.1)[i.1]'(by rw [List.length_map, hl]; exact i.2) =
      (Certs.designs16.map fun e => orientations net16 e.1)[j.1]'(by rw [List.length_map, hl]; exact j.2) := by
    simp only [List.getElem_map]; exact hij
  exact Fin.ext ((h.getElem_inj_iff).1 hij')

/-! ## Complete divergence along a neutral walk -/

/-- The bulged stem with 23 sites. -/
def walkTarget : SS := ss! ".((((.((((....))))))))."

/-- The 24 words of the walk. -/
def walkWords : List (List Base) := Certs.walk23.map Prod.fst

/-- Every word of the walk has the target as its unique optimum, with a gap of at least 160 dcal/mol. -/
theorem walk23_gap : ∀ w ∈ walkWords, UniqueMFE w walkTarget 160 := allUnique_spec Certs.walk23_ok

def walkStart : Designs walkTarget := ⟨rna! "UGUCGAGGGCCUGGGCCCCGACC", (walk23_gap _ (by decide +kernel)).mono (by decide) (by decide)⟩
def walkEnd : Designs walkTarget := ⟨rna! "AACUACAAAUGACAAUUUUAGUA", (walk23_gap _ (by decide +kernel)).mono (by decide) (by decide)⟩

/-- **Complete divergence.**  A walk of 23 point mutations inside the neutral network joins two designs of the bulged stem that differ in all 23 letters.
Every word on the way is a certified design with a gap of at least 1.6 kcal/mol. -/
theorem neutral_walk23 : hdist walkStart.1 walkEnd.1 = 23 ∧
    ∃ p : (NN walkTarget).Walk walkStart walkEnd, p.length = 23 ∧ ∀ w ∈ p.support, UniqueMFE w.1 walkTarget 160 := by
  refine ⟨by decide, ?_⟩
  have h0 : walkWords = walkStart.1 :: walkWords.tail := by decide +kernel
  have hd : ∀ w ∈ walkWords.tail, UniqueMFE w walkTarget 1 := fun w hw => (walk23_gap w (List.mem_of_mem_tail hw)).mono (by decide) (by decide)
  obtain ⟨v, p, h1, h2, h3⟩ := walk_of_list walkWords.tail walkStart.1 walkStart.2 hd (by decide +kernel)
  have hv : v = walkEnd := Subtype.ext (by rw [h1]; decide +kernel)
  subst hv
  refine ⟨p, by rw [h2]; decide +kernel, fun w hw => walk23_gap _ ?_⟩
  rw [h0, ← h3]
  exact List.mem_map_of_mem hw

/-- The ends of the walk are in the same component although they share no letter. -/
theorem complete_divergence : (NN walkTarget).Reachable walkStart walkEnd := by
  obtain ⟨p, _⟩ := neutral_walk23.2
  exact ⟨p⟩

end Frontiers
