import HairpinMinimum.BandConclusion
namespace RNA.Hairpin.Locality.Windows.Native

open Forest

def hairpin : Forest := pair (blocks 2) nil
def flank : Forest := dot (blocked (pair (blocks 2) (dot nil)))
def core : Forest := pair (blocked (blocked
  (pair (blocks 2) (dot (blocked (pair (blocks 2) (dot nil))))))) nil

def cell : Context := .enclosed nil nil (.siblings nil flank)
def outside : Context := .enclosed nil nil (.siblings flank (blocks 2))

def chain : Nat → Forest
  | 0 => core
  | k+1 => cell.fill (chain k)

def host (k : Nat) : Forest := outside.fill (chain k)

private theorem append_assoc (f g h : Forest) : (f.append g).append h = f.append (g.append h) := by
  induction f <;> simp_all [Forest.append]

private theorem append_nil (f : Forest) : f.append nil = f := by
  induction f <;> simp_all [Forest.append]

private def addRight (r : Forest) : Context → Context
  | .siblings a b => .siblings a (b.append r)
  | .enclosed a b c => .enclosed a (b.append r) c

private theorem addRight_fill (r f : Forest) (c : Context) :
    (addRight r c).fill f = (c.fill f).append r := by
  cases c <;> simp [addRight,Context.fill,append_assoc,Forest.append]

def nest : Nat → Context
  | 0 => .siblings nil nil
  | k+1 => .enclosed nil nil (addRight flank (nest k))


theorem nested (k d) : (nest k).fill (chain d) = chain (d+k) := by
  induction k with
  | zero => simp [nest,Context.fill,Forest.append,append_nil]
  | succ k ih => simp [nest,Context.fill,addRight_fill,ih,chain,cell,Forest.append]

private def addSides (l r : Forest) : Context → Context
  | .siblings a b => .siblings (l.append a) (b.append r)
  | .enclosed a b c => .enclosed (l.append a) (b.append r) c

private theorem addSides_fill (l r f : Forest) (c : Context) :
    (addSides l r c).fill f = l.append ((c.fill f).append r) := by
  cases c <;> simp [addSides,Context.fill,append_assoc,Forest.append]

def upperSlot : Context := .enclosed nil nil (addSides flank (blocks 2) (nest 2))

theorem top_nested (d) : upperSlot.fill (chain d) = host (d+2) := by
  simp [upperSlot,Context.fill,addSides_fill,nested,host,outside,Forest.append]

theorem chain_length (k) : (chain k).symbols.length = 9*k+15 := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [chain, Context.fill_symbols]
    simp only [List.length_append,ih]
    have b : cell.before.length = 1 := by decide
    have a : cell.after.length = 8 := by decide
    rw [b,a]
    omega

theorem append_length (f g : Forest) :
    (f.append g).symbols.length = f.symbols.length + g.symbols.length := by
  induction f <;> simp_all [Forest.append,symbols] <;> omega

theorem append_endpoints (f g : Forest) (i : Nat) :
    (f.append g).endpoints i = f.endpoints i ++ g.endpoints (i+f.symbols.length) := by
  induction f generalizing i <;>
    simp_all [Forest.append,endpoints,symbols,List.append_assoc,Nat.add_assoc,
      Nat.add_comm,Nat.add_left_comm]
  congr 1
  omega

theorem chain_valid_at (k i : Nat) :
    ∀ a ∈ (chain k).endpoints i, a.1+2 < a.2 := by
  induction k generalizing i with
  | zero =>
    simp [chain,core,blocks,endpoints,symbols]
  | succ k ih =>
    rw [chain]
    change ∀ a ∈ (pair ((chain k).append flank) nil).endpoints i, _
    simp only [endpoints, List.mem_cons, List.mem_append, List.mem_nil_iff, or_false,
      append_length,append_endpoints,chain_length]
    intro a ha
    rcases ha with rfl | inChain | inFlank
    · have h : flank.symbols.length = 7 := by decide
      simp only [h]
      omega
    · exact ih _ _ inChain
    · simp [flank,blocks,endpoints,symbols] at inFlank
      rcases inFlank with rfl
      simp

theorem host_valid (k) : valid 2 (host k) := by
  change ∀ a ∈ (pair (flank.append ((chain k).append (blocks 2))) nil).endpoints 0, _
  simp only [endpoints,List.mem_cons,List.mem_append,List.mem_nil_iff,or_false,
    append_length,append_endpoints,chain_length]
  have len : flank.symbols.length = 7 := by decide
  rw [len]
  intro a ha
  rcases ha with rfl | hf | hc | hb
  · have lb : (blocks 2).symbols.length = 2 := by decide
    simp only [lb]
    omega
  · simp [flank,blocks,endpoints,symbols] at hf
    rcases hf with rfl
    decide
  · exact chain_valid_at _ _ _ hc
  · simp [blocks,endpoints] at hb

end RNA.Hairpin.Locality.Windows.Native
