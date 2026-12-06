import HairpinMinimum.PlainForest
import HairpinMinimum.PeriodicSpacing
namespace RNA.Hairpin.Locality.Forest

namespace PlainSpace
def dots : Nat → Forest → Forest
  | 0,f => f
  | k+1,f => dot (dots k f)

private theorem dots_len (k f) : (dots k f).symbols.length=k+f.symbols.length := by
  induction k <;> simp_all [dots,symbols]
  omega
private theorem dots_ep (k f p) : (dots k f).endpoints p=f.endpoints (p+k) := by
  induction k generalizing p <;> simp_all [dots,endpoints,Nat.add_comm,Nat.add_left_comm]
private theorem dots_plain (k f) (h : Plain f) : Plain (dots k f) := by
  induction k <;> simp_all [dots,Plain,symbols]
private theorem dots_pairs (k f) : (dots k f).pairs = f.pairs := by
  induction k <;> simp_all [dots,pairs]

def skip (g : Nat → Nat) (p : Nat) := g (p+1)-g p-1
def place (g : Nat → Nat) : Forest → Nat → Forest
  | nil,_ => nil
  | dot r,p | blocked r,p => dot (dots (skip g p) (place g r (p+1)))
  | pair i r,p => pair (dots (skip g p) (place g i (p+1)))
      (dots (skip g (p+1+i.symbols.length)) (place g r (p+2+i.symbols.length)))

theorem plain (g f p) : Plain (place g f p) := by
  induction f generalizing p with
  | nil => simp [place,Plain,symbols]
  | dot r ih | blocked r ih =>
    have h := dots_plain (skip g p) _ (ih (p+1))
    simpa [place,Plain,symbols] using h
  | pair i r ih rh =>
    have l := dots_plain (skip g p) _ (ih (p+1))
    have h := dots_plain (skip g (p+1+i.symbols.length)) _ (rh (p+2+i.symbols.length))
    simpa [place,Plain,symbols] using And.intro l h

theorem count (g f p) : (place g f p).pairs=f.pairs := by
  induction f generalizing p <;> simp_all [place,pairs,dots_pairs]

private theorem next (g) (hg : StrictMono g) (p) : g p+1+skip g p=g (p+1) := by
  have := hg (by omega : p<p+1)
  unfold skip; omega

theorem length (g) (hg : StrictMono g) (f p) :
    g p+(place g f p).symbols.length = g (p+f.symbols.length) := by
  induction f generalizing p with
  | nil => simp [place,symbols]
  | dot r ih | blocked r ih =>
    have := ih (p+1)
    have := next g hg p
    simp only [place,symbols,List.length_cons,dots_len]
    rw [show p+(r.symbols.length+1)=p+1+r.symbols.length by omega]; omega
  | pair i r ih rh =>
    let q := p+1+i.symbols.length
    have a := ih (p+1)
    have b := rh (p+2+i.symbols.length)
    have x := next g hg p
    have y := next g hg q
    change g (p+1+i.symbols.length)+1+skip g (p+1+i.symbols.length)=g (p+1+i.symbols.length+1) at y
    rw [show p+1+i.symbols.length+1=p+2+i.symbols.length by omega] at y
    simp only [place,symbols,List.length_cons,List.length_append,dots_len]
    rw [show p+(i.symbols.length+1+(r.symbols.length+1)) = p+2+i.symbols.length+r.symbols.length by omega]
    omega

def both (g : Nat → Nat) (x : Nat × Nat) := (g x.1,g x.2)
theorem endpoints_at (g) (hg : StrictMono g) (f p) :
    (place g f p).endpoints (g p)=(f.endpoints p).map (both g) := by
  induction f generalizing p with
  | nil => rfl
  | dot r ih | blocked r ih =>
    simpa only [place,endpoints,dots_ep,next g hg] using ih (p+1)
  | pair i r ih rh =>
    have a := length g hg i (p+1)
    have x := next g hg p
    have y := next g hg (p+1+i.symbols.length)
    rw [show p+1+i.symbols.length+1=p+2+i.symbols.length by omega] at y
    simp only [place,endpoints,dots_ep,dots_len,List.map_cons,List.map_append,both]
    rw [x,ih,show g p+1+(skip g p+(place g i (p+1)).symbols.length)=g (p+1+i.symbols.length) by omega,
      show g p+2+(skip g p+(place g i (p+1)).symbols.length)+skip g (p+1+i.symbols.length)=g (p+2+i.symbols.length) by omega,rh]

def embed (g) (hg : StrictMono g) (zero : g 0=0) (f : Forest) :
    Fin f.symbols.length ↪o Fin (place g f 0).symbols.length :=
  OrderEmbedding.ofStrictMono (fun i => ⟨g i.val,by
    have eq := length g hg f 0
    simp [zero] at eq
    rw [eq]; exact hg i.isLt⟩) (fun _ _ lt => hg lt)

theorem target_eq (g) (hg : StrictMono g) (zero : g 0=0) (f) :
    (place g f 0).target=f.target.mapOrderEmbedding (embed g hg zero f) := by
  apply geometry_injective
  have ep := endpoints_at g hg f 0
  rw [zero] at ep
  rw [target_geometry,ep]
  ext v
  simp only [List.mem_toFinset,List.mem_map,geometry,Finset.mem_image]
  constructor
  · rintro ⟨z,hz,rfl⟩
    have mem : z ∈ geometry f.target := (target_geometry f) ▸ List.mem_toFinset.mpr hz
    obtain ⟨a,ha,rfl⟩ := Finset.mem_image.mp mem
    exact ⟨_,(f.target.mapOrderEmbedding_mem_iff _ _).mpr ha,rfl⟩
  · rintro ⟨b,hb,rfl⟩
    obtain ⟨a,ha,rfl⟩ := (f.target.mem_mapOrderEmbedding_iff _ _).mp hb
    have mem : (a.left.val,a.right.val) ∈ geometry f.target := Finset.mem_image_of_mem _ ha
    rw [target_geometry,List.mem_toFinset] at mem
    exact ⟨_,mem,rfl⟩

theorem bad_of_grow {h q} (g) (hg : StrictMono g) (zero : g 0=0)
    (grow : ∀ i j, i+h<j → g i+q<g j) {f} (bad : Bad h f) : Bad q (place g f 0) := by
  refine ⟨?_,by rw [count]; exact bad.2.1,?_⟩
  · intro a ha
    have ep := endpoints_at g hg f 0
    rw [zero] at ep
    rw [ep,List.mem_map] at ha
    obtain ⟨b,hb,rfl⟩ := ha
    exact grow _ _ (bad.1 b hb)
  · intro des
    obtain ⟨w,hw⟩ := ordinary_of_plain (plain g f 0) des
    rw [target_eq g hg zero] at hw
    have old := restrict_designer (embed g hg zero f) _ (target_valid bad.1)
      (fun a ha => grow _ _ ha) w hw
    exact bad.2.2 (marked_of_ordinary ⟨_,old⟩)

theorem periodic_bad {f} (h : Bad 2 f) (t : Nat) :
    Bad (2+t) (place (PeriodicSpacing.position 2 t) f 0) :=
  bad_of_grow _ (PeriodicSpacing.strict 2 t) (by simp [PeriodicSpacing.position])
    (fun i j => (PeriodicSpacing.span_iff (by decide : 0<2) t i j).mpr) h

#print axioms periodic_bad
end PlainSpace
end RNA.Hairpin.Locality.Forest
