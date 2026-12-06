import BalancedDesign.GapSatTable
import BalancedDesign.SumGC
import BalancedDesign.GapMoves0
import BalancedDesign.GapMoves1
import BalancedDesign.GapMoves2
import BalancedDesign.GapMoves3
import BalancedDesign.GapMoves4
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover
set_option maxHeartbeats 0
set_option maxRecDepth 8192
set_option linter.unusedSimpArgs false
private theorem expanded (f : Nat → BitVec 6) : addPrefix f 49 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 + f 43 + f 44 + f 45 + f 46 + f 47 + f 48 := by
  have h1 : addPrefix f 1 = f 0 := BitVec.zero_add _
  have h2 : addPrefix f 2 = f 0 + f 1 := congrArg (· + f 1) h1
  have h3 : addPrefix f 3 = f 0 + f 1 + f 2 := congrArg (· + f 2) h2
  have h4 : addPrefix f 4 = f 0 + f 1 + f 2 + f 3 := congrArg (· + f 3) h3
  have h5 : addPrefix f 5 = f 0 + f 1 + f 2 + f 3 + f 4 := congrArg (· + f 4) h4
  have h6 : addPrefix f 6 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 := congrArg (· + f 5) h5
  have h7 : addPrefix f 7 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 := congrArg (· + f 6) h6
  have h8 : addPrefix f 8 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 := congrArg (· + f 7) h7
  have h9 : addPrefix f 9 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 := congrArg (· + f 8) h8
  have h10 : addPrefix f 10 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 := congrArg (· + f 9) h9
  have h11 : addPrefix f 11 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 := congrArg (· + f 10) h10
  have h12 : addPrefix f 12 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 := congrArg (· + f 11) h11
  have h13 : addPrefix f 13 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 := congrArg (· + f 12) h12
  have h14 : addPrefix f 14 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 := congrArg (· + f 13) h13
  have h15 : addPrefix f 15 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 := congrArg (· + f 14) h14
  have h16 : addPrefix f 16 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 := congrArg (· + f 15) h15
  have h17 : addPrefix f 17 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 := congrArg (· + f 16) h16
  have h18 : addPrefix f 18 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 := congrArg (· + f 17) h17
  have h19 : addPrefix f 19 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 := congrArg (· + f 18) h18
  have h20 : addPrefix f 20 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 := congrArg (· + f 19) h19
  have h21 : addPrefix f 21 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 := congrArg (· + f 20) h20
  have h22 : addPrefix f 22 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 := congrArg (· + f 21) h21
  have h23 : addPrefix f 23 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 := congrArg (· + f 22) h22
  have h24 : addPrefix f 24 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 := congrArg (· + f 23) h23
  have h25 : addPrefix f 25 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 := congrArg (· + f 24) h24
  have h26 : addPrefix f 26 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 := congrArg (· + f 25) h25
  have h27 : addPrefix f 27 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 := congrArg (· + f 26) h26
  have h28 : addPrefix f 28 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 := congrArg (· + f 27) h27
  have h29 : addPrefix f 29 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 := congrArg (· + f 28) h28
  have h30 : addPrefix f 30 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 := congrArg (· + f 29) h29
  have h31 : addPrefix f 31 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 := congrArg (· + f 30) h30
  have h32 : addPrefix f 32 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 := congrArg (· + f 31) h31
  have h33 : addPrefix f 33 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 := congrArg (· + f 32) h32
  have h34 : addPrefix f 34 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 := congrArg (· + f 33) h33
  have h35 : addPrefix f 35 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 := congrArg (· + f 34) h34
  have h36 : addPrefix f 36 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 := congrArg (· + f 35) h35
  have h37 : addPrefix f 37 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 := congrArg (· + f 36) h36
  have h38 : addPrefix f 38 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 := congrArg (· + f 37) h37
  have h39 : addPrefix f 39 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 := congrArg (· + f 38) h38
  have h40 : addPrefix f 40 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 := congrArg (· + f 39) h39
  have h41 : addPrefix f 41 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 := congrArg (· + f 40) h40
  have h42 : addPrefix f 42 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 := congrArg (· + f 41) h41
  have h43 : addPrefix f 43 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 := congrArg (· + f 42) h42
  have h44 : addPrefix f 44 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 + f 43 := congrArg (· + f 43) h43
  have h45 : addPrefix f 45 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 + f 43 + f 44 := congrArg (· + f 44) h44
  have h46 : addPrefix f 46 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 + f 43 + f 44 + f 45 := congrArg (· + f 45) h45
  have h47 : addPrefix f 47 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 + f 43 + f 44 + f 45 + f 46 := congrArg (· + f 46) h46
  have h48 : addPrefix f 48 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 + f 43 + f 44 + f 45 + f 46 + f 47 := congrArg (· + f 47) h47
  have h49 : addPrefix f 49 = f 0 + f 1 + f 2 + f 3 + f 4 + f 5 + f 6 + f 7 + f 8 + f 9 + f 10 + f 11 + f 12 + f 13 + f 14 + f 15 + f 16 + f 17 + f 18 + f 19 + f 20 + f 21 + f 22 + f 23 + f 24 + f 25 + f 26 + f 27 + f 28 + f 29 + f 30 + f 31 + f 32 + f 33 + f 34 + f 35 + f 36 + f 37 + f 38 + f 39 + f 40 + f 41 + f 42 + f 43 + f 44 + f 45 + f 46 + f 47 + f 48 := congrArg (· + f 48) h48
  exact h49
private theorem endpoint_count (w : Sequence 49) (count : (∑ i, gc (w i)) = 21 ∨ (∑ i, gc (w i)) = 28) :
wt (enc (w 0)) + wt (enc (w 1)) + wt (enc (w 2)) + wt (enc (w 3)) + wt (enc (w 4)) + wt (enc (w 5)) + wt (enc (w 6)) + wt (enc (w 7)) + wt (enc (w 8)) + wt (enc (w 9)) + wt (enc (w 10)) + wt (enc (w 11)) + wt (enc (w 12)) + wt (enc (w 13)) + wt (enc (w 14)) + wt (enc (w 15)) + wt (enc (w 16)) + wt (enc (w 17)) + wt (enc (w 18)) + wt (enc (w 19)) + wt (enc (w 20)) + wt (enc (w 21)) + wt (enc (w 22)) + wt (enc (w 23)) + wt (enc (w 24)) + wt (enc (w 25)) + wt (enc (w 26)) + wt (enc (w 27)) + wt (enc (w 28)) + wt (enc (w 29)) + wt (enc (w 30)) + wt (enc (w 31)) + wt (enc (w 32)) + wt (enc (w 33)) + wt (enc (w 34)) + wt (enc (w 35)) + wt (enc (w 36)) + wt (enc (w 37)) + wt (enc (w 38)) + wt (enc (w 39)) + wt (enc (w 40)) + wt (enc (w 41)) + wt (enc (w 42)) + wt (enc (w 43)) + wt (enc (w 44)) + wt (enc (w 45)) + wt (enc (w 46)) + wt (enc (w 47)) + wt (enc (w 48)) = 21 ∨ wt (enc (w 0)) + wt (enc (w 1)) + wt (enc (w 2)) + wt (enc (w 3)) + wt (enc (w 4)) + wt (enc (w 5)) + wt (enc (w 6)) + wt (enc (w 7)) + wt (enc (w 8)) + wt (enc (w 9)) + wt (enc (w 10)) + wt (enc (w 11)) + wt (enc (w 12)) + wt (enc (w 13)) + wt (enc (w 14)) + wt (enc (w 15)) + wt (enc (w 16)) + wt (enc (w 17)) + wt (enc (w 18)) + wt (enc (w 19)) + wt (enc (w 20)) + wt (enc (w 21)) + wt (enc (w 22)) + wt (enc (w 23)) + wt (enc (w 24)) + wt (enc (w 25)) + wt (enc (w 26)) + wt (enc (w 27)) + wt (enc (w 28)) + wt (enc (w 29)) + wt (enc (w 30)) + wt (enc (w 31)) + wt (enc (w 32)) + wt (enc (w 33)) + wt (enc (w 34)) + wt (enc (w 35)) + wt (enc (w 36)) + wt (enc (w 37)) + wt (enc (w 38)) + wt (enc (w 39)) + wt (enc (w 40)) + wt (enc (w 41)) + wt (enc (w 42)) + wt (enc (w 43)) + wt (enc (w 44)) + wt (enc (w 45)) + wt (enc (w 46)) + wt (enc (w 47)) + wt (enc (w 48)) = 28 := by
  let f (i : Nat) := wt (enc (w ⟨i%49,Nat.mod_lt _ (by decide)⟩))
  have eq := (expanded f).symm.trans (count49 w)
  rcases count with h|h
  · exact Or.inl (eq.trans (congrArg (fun z : Nat => (z : BitVec 6)) h))
  · exact Or.inr (eq.trans (congrArg (fun z : Nat => (z : BitVec 6)) h))

theorem no_endpoint {w : Sequence 49} (design : UniqueDesigns w target) :
    ¬ ((∑ i, gc (w i)) = 21 ∨ (∑ i, gc (w i)) = 28) := by
  intro count
  apply incompatible (enc (w 0)) (enc (w 1)) (enc (w 2)) (enc (w 3)) (enc (w 4)) (enc (w 5)) (enc (w 6)) (enc (w 7)) (enc (w 8)) (enc (w 9)) (enc (w 10)) (enc (w 11)) (enc (w 12)) (enc (w 13)) (enc (w 14)) (enc (w 15)) (enc (w 16)) (enc (w 17)) (enc (w 18)) (enc (w 19)) (enc (w 20)) (enc (w 21)) (enc (w 22)) (enc (w 23)) (enc (w 24)) (enc (w 25)) (enc (w 26)) (enc (w 27)) (enc (w 28)) (enc (w 29)) (enc (w 30)) (enc (w 31)) (enc (w 32)) (enc (w 33)) (enc (w 34)) (enc (w 35)) (enc (w 36)) (enc (w 37)) (enc (w 38)) (enc (w 39)) (enc (w 40)) (enc (w 41)) (enc (w 42)) (enc (w 43)) (enc (w 44)) (enc (w 45)) (enc (w 46)) (enc (w 47)) (enc (w 48))
  · exact (code_pair ..).mp (design.1 e0_6 (by decide))
  · exact (code_pair ..).mp (design.1 e1_5 (by decide))
  · exact (code_pair ..).mp (design.1 e7_20 (by decide))
  · exact (code_pair ..).mp (design.1 e8_19 (by decide))
  · exact (code_pair ..).mp (design.1 e12_18 (by decide))
  · exact (code_pair ..).mp (design.1 e13_17 (by decide))
  · exact (code_pair ..).mp (design.1 e21_34 (by decide))
  · exact (code_pair ..).mp (design.1 e22_33 (by decide))
  · exact (code_pair ..).mp (design.1 e26_32 (by decide))
  · exact (code_pair ..).mp (design.1 e27_31 (by decide))
  · exact (code_pair ..).mp (design.1 e35_48 (by decide))
  · exact (code_pair ..).mp (design.1 e36_47 (by decide))
  · exact (code_pair ..).mp (design.1 e40_46 (by decide))
  · exact (code_pair ..).mp (design.1 e41_45 (by decide))
  · exact block0 design
  · exact block1 design
  · exact block2 design
  · exact block3 design
  · exact block4 design
  · exact block5 design
  · exact block6 design
  · exact block7 design
  · exact block8 design
  · exact block9 design
  · exact block10 design
  · exact block11 design
  · exact block12 design
  · exact block13 design
  · exact block14 design
  · exact block15 design
  · exact block16 design
  · exact block17 design
  · exact block18 design
  · exact block19 design
  · exact block20 design
  · exact block21 design
  · exact block22 design
  · exact block23 design
  · exact block24 design
  · exact block25 design
  · exact block26 design
  · exact block27 design
  · exact block28 design
  · exact block29 design
  · exact block30 design
  · exact block31 design
  · exact block32 design
  · exact block33 design
  · exact block34 design
  · exact block35 design
  · exact block36 design
  · exact block37 design
  · exact block38 design
  · exact block39 design
  · exact block40 design
  · exact block41 design
  · exact block42 design
  · exact block43 design
  · exact block44 design
  · exact block45 design
  · exact block46 design
  · exact block47 design
  · exact block48 design
  · exact block49 design
  · exact block50 design
  · exact block51 design
  · exact block52 design
  · exact block53 design
  · exact block54 design
  · exact block55 design
  · exact block56 design
  · exact block57 design
  · exact block58 design
  · exact block59 design
  · exact block60 design
  · exact block61 design
  · exact block62 design
  · exact block63 design
  · exact block64 design
  · exact block65 design
  · exact block66 design
  · exact block67 design
  · exact block68 design
  · exact block69 design
  · exact block70 design
  · exact block71 design
  · exact block72 design
  · exact block73 design
  · exact block74 design
  · exact block75 design
  · exact block76 design
  · exact block77 design
  · exact block78 design
  · exact block79 design
  · exact block80 design
  · exact block81 design
  · exact block82 design
  · exact block83 design
  · exact block84 design
  · exact block85 design
  · exact block86 design
  · exact block87 design
  · exact block88 design
  · exact block89 design
  · exact block90 design
  · exact block91 design
  · exact block92 design
  · exact block93 design
  · exact block94 design
  · exact block95 design
  · exact block96 design
  · exact block97 design
  · exact block98 design
  · exact block99 design
  · exact block100 design
  · exact block101 design
  · exact block102 design
  · exact block103 design
  · exact block104 design
  · exact block105 design
  · exact block106 design
  · exact block107 design
  · exact block108 design
  · exact block109 design
  · exact block110 design
  · exact block111 design
  · exact block112 design
  · exact block113 design
  · exact block114 design
  · exact block115 design
  · exact block116 design
  · exact block117 design
  · exact block118 design
  · exact block119 design
  · exact block120 design
  · exact block121 design
  · exact block122 design
  · exact block123 design
  · exact block124 design
  · exact block125 design
  · exact block126 design
  · exact block127 design
  · exact block128 design
  · exact block129 design
  · exact block130 design
  · exact block131 design
  · exact block132 design
  · exact block133 design
  · exact block134 design
  · exact block135 design
  · exact block136 design
  · exact block137 design
  · exact block138 design
  · exact block139 design
  · exact block140 design
  · exact block141 design
  · exact block142 design
  · exact block143 design
  · exact block144 design
  · exact block145 design
  · exact block146 design
  · exact block147 design
  · exact block148 design
  · exact block149 design
  · exact block150 design
  · exact block151 design
  · exact block152 design
  · exact block153 design
  · exact block154 design
  · exact block155 design
  · exact block156 design
  · exact block157 design
  · exact block158 design
  · exact block159 design
  · exact block160 design
  · exact block161 design
  · exact block162 design
  · exact endpoint_count w count
#print axioms no_endpoint
end RNA.Balanced.Gap49
