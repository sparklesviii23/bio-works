/-
Derivation trees as data (no Mathlib): definitions used by the traceback of `Trace.lean`.  The theorems about them are in
`Grammar.lean`.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Energy
namespace Tier1
open Turner (SS)

/-- `m` unpaired sites. -/
def dots : Nat → SS
  | 0 => .nil
  | m + 1 => .dot (dots m)

/-- The nonterminals of the recurrences. -/
inductive Kind where
  | W | V | M1 | M
  deriving DecidableEq

/-- Derivation trees. -/
inductive D : Kind → Type
  /-- the empty prefix -/
  | eps : D .W
  /-- the last site of the prefix is unpaired -/
  | unp (w : D .W) : D .W
  /-- the last site of the prefix closes a branch -/
  | branch (w : D .W) (v : D .V) : D .W
  /-- hairpin loop with `m` sites -/
  | hairpin (m : Nat) : D .V
  /-- stack, bulge or internal loop with `a` and `b` unpaired sites -/
  | interior (a : Nat) (v : D .V) (b : Nat) : D .V
  /-- multiloop; the last branch is split off -/
  | multi (m : D .M) (x : D .M1) : D .V
  /-- a branch followed by `u` unpaired sites -/
  | stem (v : D .V) (u : Nat) : D .M1
  /-- the first branch, after `u` unpaired sites -/
  | first (u : Nat) (x : D .M1) : D .M
  /-- one more branch -/
  | snoc (m : D .M) (x : D .M1) : D .M

namespace D

/-- The structure of a derivation tree.  For `V` it is the content of the pair. -/
def toSS : {k : Kind} → D k → SS
  | _, eps => .nil
  | _, unp w => w.toSS.append (.dot .nil)
  | _, branch w v => w.toSS.append (.arc v.toSS .nil)
  | _, hairpin m => dots m
  | _, interior a v b => (dots a).append (.arc v.toSS (dots b))
  | _, multi m x => m.toSS.append x.toSS
  | _, stem v u => .arc v.toSS (dots u)
  | _, first u x => (dots u).append x.toSS
  | _, snoc m x => m.toSS.append x.toSS

/-- Number of sites; for `V` without the closing pair. -/
def size : {k : Kind} → D k → Nat
  | _, eps => 0
  | _, unp w => w.size + 1
  | _, branch w v => w.size + (v.size + 2)
  | _, hairpin m => m
  | _, interior a v b => a + (v.size + 2) + b
  | _, multi m x => m.size + x.size
  | _, stem v u => v.size + 2 + u
  | _, first u x => u + x.size
  | _, snoc m x => m.size + x.size

/-- Add an unpaired site in front. -/
def mDot : D .M → D .M
  | first u x => first (u + 1) x
  | snoc m x => snoc (mDot m) x

/-- Add a branch in front. -/
def mArc (v : D .V) : D .M → D .M
  | first u x => snoc (first 0 (stem v u)) x
  | snoc m x => snoc (mArc v m) x

/-- Add an unpaired site in front of the content of a pair. -/
def vDot : D .V → D .V
  | hairpin u => hairpin (u + 1)
  | interior a v b => interior (a + 1) v b
  | multi m x => multi (mDot m) x

/-- Add a branch in front of the content of a pair. -/
def vArc (v : D .V) : D .V → D .V
  | hairpin u => interior 0 v u
  | interior a v' b => multi (first 0 (stem v a)) (stem v' b)
  | multi m x => multi (mArc v m) x

/-- The derivation tree for the content of a pair. -/
def parseV : SS → D .V
  | .nil => hairpin 0
  | .dot r => vDot (parseV r)
  | .arc x r => vArc (parseV x) (parseV r)

def wDot : D .W → D .W
  | eps => unp eps
  | unp w => unp (wDot w)
  | branch w v => branch (wDot w) v

def wArc (v : D .V) : D .W → D .W
  | eps => branch eps v
  | unp w => unp (wArc v w)
  | branch w v' => branch (wArc v w) v'

/-- The derivation tree of a structure in the exterior loop. -/
def parseW : SS → D .W
  | .nil => eps
  | .dot r => wDot (parseW r)
  | .arc x r => wArc (parseV x) (parseW r)

/-- One more unpaired site after a branch. -/
def bump : D .M1 → D .M1
  | stem v u => stem v (u + 1)

end D
end Tier1
