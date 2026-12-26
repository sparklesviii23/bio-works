import HairpinMinimum.PlainForest
import HairpinMinimum.MarkedStretch
namespace RNA.Hairpin.Locality.Forest

def gap (t : Nat) (f : Forest) := (blocks t).append f

def padded (t : Nat) : Forest → Forest
  | nil => nil
  | dot r => dot (gap t (padded t r))
  | blocked r => blocked (gap t (padded t r))
  | pair i r => pair (gap t (padded t i)) (gap t (padded t r))

private theorem gap_symbols (t) (f : Forest) : (gap t f).symbols = List.replicate t 'x' ++ f.symbols := by
  induction t with
  | zero => rfl
  | succ t ih => simpa [gap,blocks,append,symbols,List.replicate_succ] using congrArg (List.cons 'x') ih

def spread (t : Nat) (l : List Char) := l.flatMap fun c => c :: List.replicate t 'x'

theorem padded_symbols (t) (f : Forest) : (padded t f).symbols = spread t f.symbols := by
  induction f <;> simp_all [padded,symbols,gap_symbols,spread,List.append_assoc]

theorem spread_length (t) (l : List Char) : (spread t l).length = l.length*(t+1) := by
  induction l <;> simp_all [spread,Nat.add_mul]; omega

theorem padded_length (t) (f : Forest) : (padded t f).symbols.length = f.symbols.length*(t+1) := by
  rw [padded_symbols,spread_length]

private theorem gap_ep (t p) (f : Forest) : (gap t f).endpoints p = f.endpoints (p+t) := by
  induction t generalizing p with
  | zero => simp [gap,blocks,append]
  | succ t ih => simpa [gap,blocks,append,endpoints,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using ih (p+1)

def scaled (q : Nat) (a : Nat × Nat) := (a.1*q,a.2*q)

theorem padded_ep (t) (f : Forest) (p) : (padded t f).endpoints (p*(t+1)) =
    (f.endpoints p).map (scaled (t+1)) := by
  induction f generalizing p with
  | nil => rfl
  | dot r ih | blocked r ih =>
    simpa [padded,endpoints,gap_ep,Nat.add_mul,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using ih (p+1)
  | pair i r ii ir =>
    simp only [padded,endpoints,gap_ep,gap_symbols,List.length_append,List.length_replicate,padded_length,
      List.map_cons,List.map_append,scaled]
    rw [show p*(t+1)+1+t = (p+1)*(t+1) by simp [Nat.add_mul]; omega,ii,
      show p*(t+1)+2+(t+i.symbols.length*(t+1))+t = (p+2+i.symbols.length)*(t+1) by
        simp [Nat.add_mul]; omega,ir]
    simp [Nat.add_mul]; omega

private theorem spread_get (t : Nat) (l : List Char) (i j : Nat) (hi : i < l.length) (hj : j < t+1) :
    (spread t l)[i*(t+1)+j]? = if j = 0 then l[i]? else some 'x' := by
  induction l generalizing i with
  | nil => simp at hi
  | cons c l ih =>
    change ((c :: List.replicate t 'x') ++ spread t l)[_]? = _
    cases i with
    | zero =>
      rw [List.getElem?_append_left (by simp; omega)]
      cases j with
      | zero => simp
      | succ j => simp [show j < t by omega]
    | succ i =>
      rw [List.getElem?_append_right (by simp [Nat.add_mul]; omega)]
      simp only [List.length_cons,List.length_replicate,List.getElem?_cons_succ]
      rw [show (i+1)*(t+1)+j-(t+1) = i*(t+1)+j by simp [Nat.add_mul]; omega]
      exact ih i (by simpa using hi)

def padEmb (t) (f : Forest) : Fin f.symbols.length ↪o Fin (padded t f).symbols.length :=
  OrderEmbedding.ofStrictMono (fun i => ⟨i.val*(t+1),by rw [padded_length]; exact Nat.mul_lt_mul_of_pos_right i.isLt (by omega)⟩)
    (fun _ _ h => Nat.mul_lt_mul_of_pos_right h (by omega))

theorem pad_agrees (t) (f : Forest) : (padded t f).mask ∘ padEmb t f = f.mask := by
  funext i
  have eq := spread_get t f.symbols i.val 0 i.isLt (by omega)
  simp only [Nat.add_zero,ite_true,← padded_symbols] at eq
  change (padded t f).symbols[(padEmb t f i).val]? = _ at eq
  rw [List.getElem?_eq_getElem (padEmb t f i).isLt,List.getElem?_eq_getElem i.isLt] at eq
  exact congrArg (fun c => c == 'x') (Option.some.inj eq)

theorem pad_range (t) (f : Forest) (i : Fin (padded t f).symbols.length) (op : (padded t f).mask i = false) :
    ∃ j, padEmb t f j = i := by
  have b := Nat.lt_of_lt_of_eq i.isLt (padded_length t f)
  have hi : i.val/(t+1) < f.symbols.length := (Nat.div_lt_iff_lt_mul (by omega)).mpr b
  have hj : i.val%(t+1) < t+1 := Nat.mod_lt _ (by omega)
  have eq := spread_get t f.symbols _ _ hi hj
  rw [← padded_symbols,Nat.mul_comm (i.val/(t+1)) (t+1),Nat.div_add_mod] at eq
  by_cases z : i.val%(t+1) = 0
  · exact ⟨⟨_,hi⟩,Fin.ext (by change i.val/(t+1)*(t+1) = i.val; have := Nat.div_add_mod i.val (t+1); rw [z,Nat.add_zero,Nat.mul_comm] at this; exact this)⟩
  · rw [ite_eq_right z,List.getElem?_eq_getElem i.isLt] at eq
    simp [mask,Option.some.inj eq] at op

theorem padded_target (t) (f : Forest) : (padded t f).target = f.target.mapOrderEmbedding (padEmb t f) := by
  apply geometry_injective
  rw [target_geometry,show 0 = 0*(t+1) by simp,padded_ep]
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

#print axioms padded_target
#print axioms pad_range
end RNA.Hairpin.Locality.Forest
