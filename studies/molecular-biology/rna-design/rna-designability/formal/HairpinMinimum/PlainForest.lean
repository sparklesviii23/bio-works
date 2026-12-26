import HairpinMinimum.PlainBottom
namespace RNA.Hairpin.Locality.Forest
open BottomRun (Ordinary)

def unmark : Forest → Forest
  | nil => nil
  | dot r | blocked r => dot (unmark r)
  | pair i r => pair (unmark i) (unmark r)

@[simp] theorem unmark_len (f : Forest) : f.unmark.symbols.length = f.symbols.length := by
  induction f <;> simp_all [unmark,symbols]
@[simp] theorem unmark_ep (f : Forest) (p) : f.unmark.endpoints p = f.endpoints p := by
  induction f generalizing p <;> simp_all [unmark,endpoints]
@[simp] theorem unmark_pairs (f : Forest) : f.unmark.pairs = f.pairs := by
  induction f <;> simp_all [unmark,pairs]
@[simp] theorem unmark_append (f g : Forest) : (f.append g).unmark = f.unmark.append g.unmark := by
  induction f <;> simp_all [unmark,append]
@[simp] theorem unmark_idem (f : Forest) : f.unmark.unmark = f.unmark := by
  induction f <;> simp_all [unmark]

def Plain (f : Forest) := 'x' ∉ f.symbols
theorem plain_unmark (f : Forest) : Plain f.unmark := by
  induction f <;> simp_all [Plain,unmark,symbols]
theorem plain_mask {f : Forest} (h : Plain f) (i : Fin f.symbols.length) : f.mask i = false := by
  simp only [mask,beq_eq_false_iff_ne]
  intro eq
  exact h (eq ▸ List.getElem_mem i.isLt)

def Context.unmark : Context → Context
  | .siblings a b => .siblings a.unmark b.unmark
  | .enclosed a b c => .enclosed a.unmark b.unmark c.unmark
theorem Context.unmark_fill (c : Context) (f : Forest) : (c.fill f).unmark = c.unmark.fill f.unmark := by
  induction c <;> simp_all [Context.fill,Context.unmark,Forest.unmark]
@[simp] theorem Context.unmark_before (c : Context) : c.unmark.before.length = c.before.length := by
  induction c <;> simp_all [Context.unmark,Context.before]

theorem same_ordinary {f g : Forest} (h : f.unmark = g.unmark) {θ} (d : Ordinary θ f) :
    Ordinary θ g := by
  have move {n m} (hn : n = m) (T : SecondaryStructure n) (U : SecondaryStructure m)
      (hg : geometry T = geometry U) (des : ∃ w, UniqueAt θ w T) : ∃ v, UniqueAt θ v U := by
    subst m
    rwa [geometry_injective hg] at des
  apply move (T := f.target) (hn := by simpa only [unmark_len] using congrArg (fun t : Forest => t.symbols.length) h)
  · simpa only [target_geometry,unmark_ep] using congrArg (fun t : Forest => (t.endpoints 0).toFinset) h
  · exact d

theorem marked_of_ordinary {f θ} (h : Ordinary θ f) : f.Designable θ := by
  obtain ⟨w,hw⟩ := h
  exact (design_iff_word _ _).mpr ⟨w,⟨⟨hw.1,target_open _⟩,fun S hs => hw.2 S hs.1⟩⟩

theorem ordinary_of_plain {f θ} (h : Plain f) (des : f.Designable θ) : Ordinary θ f := by
  obtain ⟨w,hw⟩ := (design_iff_word _ _).mp des
  refine ⟨w,hw.1.1,fun S hs => hw.2 S ⟨hs,?_⟩⟩
  exact fun a _ => ⟨plain_mask h a.left,plain_mask h a.right⟩

theorem unmark_bad {f θ} (h : Bad θ f) : Bad θ f.unmark := by
  refine ⟨?_,by simpa only [unmark_pairs] using h.2.1,?_⟩
  · simpa only [valid,unmark_ep] using h.1
  · intro des
    exact h.2.2 (marked_of_ordinary (same_ordinary (unmark_idem f)
      (ordinary_of_plain (plain_unmark f) des)))

end RNA.Hairpin.Locality.Forest
