import Complexity.Local

/-!
# Rigidity of line targets

Every design of a line target is, up to an automorphism of Watson--Crick
pairing, a labelled line: the clusters sample the letter `A`, the lines run in
direction `C` or `G`, and the bridges are `A`--`U` pairs.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

variable {m : Model}

theorem all_mem {α : Type*} {l : List α} {p : α → Bool} (h : l.all p = true) {x : α} (hx : x ∈ l) :
    p x = true := List.all_eq_true.1 h x hx

section facts

variable {need : Bool} {T : RT} {R : List RT} {k : ℕ}

theorem loc_dot (hn : need = false → m.θ = 0)
    (hT : T.str = [.op, .dot, .dot, .dot, .op, .dot, .dot, .dot, .dot, .cl, .dot, .cl])
    (hc : chkDot m.wt need T R = true) (hk : 1 ≤ k) {x a b : Nucleotide}
    {c₀ c₁ c' v : List Nucleotide} {tv : List Br} {kv : ℕ} (hx : Vert x) (h0 : Clu m.θ .A k c₀)
    (h1 : c₁.length = clen m.θ k) (hv : Fold m v tv kv) (hc' : m.θ ≤ c'.length) (hab : m.wt a b ≠ 0)
    (hr : Rel m (x :: ((c₀ ++ (a :: ((c₁ ++ v) ++ b :: c'))) ++ [x.comp]))
      (.op :: ((Ds c₀.length ++ (.op :: ((Ds c₁.length ++ tv) ++ .cl :: Ds c'.length))) ++ [.cl]))) :
    a = x ∧ b = x.comp ∧ Clu m.θ .A k c₁ := by
  have key : ∀ i < k, a = x ∧ b = x.comp ∧ smp m.θ c₁ i = .A := by
    intro i hi
    have pc := Pc.cons x .op (((pc_clu1 hk h0).append (Pc.cons a .op (((pc_one h1 hi).append
      (Pc.blk hv)).append (Pc.cons b .cl (Pc.gap hc'))))).append (Pc.lt x.comp .cl))
    have ht := pc.test hn hT R hr
    have := all_mem (all_mem (all_mem (all_mem hc (mem_V2 hx)) (mem_N4 a)) (mem_N4 (smp m.θ c₁ i)))
      (mem_N4 b)
    have ht' : okW m.wt need T R [.lt x, .gap, .lt .A, .gap, .lt a, .gap, .lt (smp m.θ c₁ i), .gap,
      .blk, .lt b, .gap, .lt x.comp] = true := ht
    simp only [ht', hab, decide_false, Bool.not_true, Bool.or_self, Bool.false_or, Bool.and_eq_true,
      decide_eq_true_eq] at this
    exact ⟨this.1.1, this.1.2, this.2⟩
  exact ⟨(key 0 (by omega)).1, (key 0 (by omega)).2.1, clu_of_smp h1 fun i hi => (key i hi).2.2⟩

theorem loc_port (hn : need = false → m.θ = 0) (hT : T.str = H10)
    (hc : chkPort m.wt need T R = true) (hk : 3 ≤ k) {a b : Nucleotide}
    {c v : List Nucleotide} {tv : List Br} {kv : ℕ}
    (h1 : c.length = clen m.θ k) (hv : Fold m v tv kv) (hab : m.wt a b ≠ 0)
    (hr : Rel m (a :: ((c ++ v) ++ [b])) (.op :: ((Ds c.length ++ tv) ++ [.cl]))) :
    b = a.comp ∧ ∃ q, fo a q = true ∧ Clu m.θ q k c := by
  have key : ∀ t, 2 ≤ t → t < k → smp m.θ c 1 = smp m.θ c 0 ∧ smp m.θ c t = smp m.θ c 0 ∧
      b = a.comp ∧ fo a (smp m.θ c 0) = true := by
    intro t ht htk
    have pc := Pc.cons a .op (((pc_three h1 ht htk).append (Pc.blk hv)).append (Pc.lt b .cl))
    have hok := pc.test hn hT R hr
    have := all_mem (all_mem (all_mem (all_mem (all_mem hc (mem_N4 a)) (mem_N4 b))
      (mem_N4 (smp m.θ c 0))) (mem_N4 (smp m.θ c 1))) (mem_N4 (smp m.θ c t))
    have hok' : okW m.wt need T R [.lt a, .gap, .lt (smp m.θ c 0), .gap, .lt (smp m.θ c 1), .gap,
      .lt (smp m.θ c t), .gap, .blk, .lt b] = true := hok
    simp only [hok', hab, decide_false, Bool.not_true, Bool.or_self, Bool.false_or,
      Bool.and_eq_true, decide_eq_true_eq] at this
    exact ⟨this.1.1.1, this.1.1.2, this.1.2, this.2⟩
  have k2 := key 2 le_rfl (by omega)
  refine ⟨k2.2.2.1, smp m.θ c 0, k2.2.2.2, clu_of_smp h1 fun i hi => ?_⟩
  rcases i with _ | _ | i
  · rfl
  · exact k2.1
  · exact (key (i + 2) (by omega) hi).2.1

theorem loc_start (hn : need = false → m.θ = 0)
    (hT : T.str = [.dot, .dot, .dot, .op, .dot, .dot, .dot, .dot, .cl])
    (hc : chkStart m.wt need T R = true) (hk : 1 ≤ k) {a b : Nucleotide}
    {c₀ c₁ v : List Nucleotide} {tv : List Br} {kv : ℕ} (h0 : c₀.length = clen m.θ k)
    (h1 : c₁.length = clen m.θ k) (hv : Fold m v tv kv) (hab : m.wt a b ≠ 0)
    (hr : Rel m (c₀ ++ (a :: ((c₁ ++ v) ++ [b])))
      (Ds c₀.length ++ (.op :: ((Ds c₁.length ++ tv) ++ [.cl])))) :
    b = a.comp ∧ ∃ q, fo a q = true ∧ Clu m.θ q k c₀ ∧ Clu m.θ q k c₁ := by
  have key : ∀ i < k, ∀ j < k, smp m.θ c₁ j = smp m.θ c₀ i ∧ b = a.comp ∧
      fo a (smp m.θ c₀ i) = true := by
    intro i hi j hj
    have pc := (pc_one h0 hi).append (Pc.cons a .op (((pc_one h1 hj).append (Pc.blk hv)).append
      (Pc.lt b .cl)))
    have hok := pc.test hn hT R hr
    have := all_mem (all_mem (all_mem (all_mem hc (mem_N4 (smp m.θ c₀ i))) (mem_N4 a))
      (mem_N4 (smp m.θ c₁ j))) (mem_N4 b)
    have hok' : okW m.wt need T R [.gap, .lt (smp m.θ c₀ i), .gap, .lt a, .gap, .lt (smp m.θ c₁ j),
      .gap, .blk, .lt b] = true := hok
    simp only [hok', hab, decide_false, Bool.not_true, Bool.or_self, Bool.false_or,
      Bool.and_eq_true, decide_eq_true_eq] at this
    exact ⟨this.1.1, this.1.2, this.2⟩
  have k0 := key 0 (by omega) 0 (by omega)
  refine ⟨k0.2.1, smp m.θ c₀ 0, k0.2.2, clu_of_smp h0 fun i hi => ?_, clu_of_smp h1 fun i hi =>
    (key 0 (by omega) i hi).1⟩
  rw [← (key i hi 0 (by omega)).1, k0.1]

/-- The conclusion about a branching face. -/
def BrOK (x e : Nucleotide) (pU pD pW : Nucleotide × Nucleotide) : Prop :=
  pW = (x, .A) ∧ (e = .A ∨ e = .U) ∧ ∃ y, Vert y ∧ pU = (y, .A) ∧ pD = (y.comp, .A)

theorem loc_br0 (hθ : m.θ = 0) (hd : chkDown0 m.wt = true) (hb : chkBr0 m.wt = true) (hk : 3 ≤ k)
    {x a b e f : Nucleotide} {c₀ c' U D W : List Nucleotide} {tU tD tW : List Br} {kE kW : ℕ}
    {pU pD pW : Nucleotide × Nucleotide} (hx : Vert x) (h0 : Clu m.θ .A k c₀)
    (hU : Prt m k pU U tU) (hD : Prt m k pD D tD) (hW : Prt m k pW W tW)
    (fU : fo pU.1 pU.2 = true) (fD : fo pD.1 pD.2 = true) (fW : fo pW.1 pW.2 = true)
    (hE : Fold m (e :: ((U ++ D) ++ [f])) (.op :: ((tU ++ tD) ++ [.cl])) kE) (hWf : Fold m W tW kW)
    (hab : m.wt a b ≠ 0) (hef : m.wt e f ≠ 0)
    (r1 : Rel m (x :: ((c₀ ++ (a :: (((e :: ((U ++ D) ++ [f])) ++ W) ++ b :: c'))) ++ [x.comp]))
      (.op :: ((Ds c₀.length ++ (.op :: (((.op :: ((tU ++ tD) ++ [.cl])) ++ tW) ++
        .cl :: Ds c'.length))) ++ [.cl])))
    (r2 : Rel m (c₀ ++ (a :: (((e :: ((U ++ D) ++ [f])) ++ W) ++ [b])))
      (Ds c₀.length ++ (.op :: (((.op :: ((tU ++ tD) ++ [.cl])) ++ tW) ++ [.cl])))) :
    a = x ∧ b = x.comp ∧ f = e.comp ∧ BrOK x e pU pD pW := by
  have hn : false = false → m.θ = 0 := fun _ => hθ
  have hab' : a = x ∧ b = x.comp := by
    have pc := Pc.cons x .op (((pc_clu1 (by omega) h0).append (Pc.cons a .op ((Pc.blk
      (hE.append hWf)).append (Pc.cons b .cl (Pc.gap (v := c') (by omega)))))).append
      (Pc.lt x.comp .cl))
    have hok := pc.test hn (T := Tdown0) rfl Rdown0 r1
    have := all_mem (all_mem (all_mem hd (mem_V2 hx)) (mem_N4 a)) (mem_N4 b)
    have hok' : okW m.wt false Tdown0 Rdown0 [.lt x, .gap, .lt .A, .gap, .lt a, .blk, .lt b, .gap,
      .lt x.comp] = true := hok
    simpa only [hok', hab, decide_false, Bool.not_true, Bool.or_self, Bool.false_or,
      Bool.and_eq_true, decide_eq_true_eq] using this
  obtain ⟨rfl, rfl⟩ := hab'
  have h1 := all_mem (all_mem hb (mem_V2 hx)) (mem_ports fW)
  have ok1 : okW m.wt false Tup0 Rup0 (a7 ++ .lt a :: .blk :: (pt pW ++ [.lt a.comp])) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((Pc.blk hE).append ((pc_prt hk hW).append
      (Pc.lt a.comp .cl))))
    exact pc.test hn (T := Tup0) rfl Rup0 (by simpa using r2)
  rw [ok1, Bool.not_true, Bool.false_or] at h1
  have h2 := all_mem (all_mem h1 (mem_N4 e)) (mem_N4 f)
  rw [decide_eq_false hef, Bool.false_or] at h2
  have h3 := all_mem (all_mem h2 (mem_ports fU)) (mem_ports fD)
  have ok2 : okW m.wt false Tebl0 Rebl0 (a7 ++ .lt a :: .lt e :: (pt pU ++ (pt pD ++ .lt f :: .blk ::
      (pt pW ++ [.lt a.comp])))) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op (Pc.cons e .op ((pc_prt hk hU).append
      ((pc_prt hk hD).append (Pc.cons f .cl ((Pc.blk Fold.nil).append ((pc_prt hk hW).append
      (Pc.lt a.comp .cl))))))))
    exact pc.test hn (T := Tebl0) rfl Rebl0 (by simpa using r2)
  rw [ok2, Bool.not_true, Bool.false_or] at h3
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h3
  obtain ⟨⟨⟨h4, h5⟩, h6⟩, h7⟩ := h3
  refine ⟨rfl, rfl, h5, h4, h6, ?_⟩
  rcases h7 with ⟨h7, h8⟩ | ⟨h7, h8⟩
  · exact ⟨.C, Or.inl rfl, h7, h8⟩
  · exact ⟨.G, Or.inr rfl, h7, h8⟩

theorem loc_br1 (hw : m.wt = wcWt) (hk : 3 ≤ k)
    {x a b e : Nucleotide} {c₀ c' F1 F2 F4 F5 U D W : List Nucleotide}
    {t1 t2 t4 t5 tU tD tW : List Br} {kE k2 k5 kU kD kW : ℕ}
    {p1 p2 p4 p5 pU pD pW : Nucleotide × Nucleotide} (hx : Vert x) (h0 : Clu m.θ .A k c₀)
    (hc' : m.θ ≤ c'.length)
    (hF1 : Prt m k p1 F1 t1) (hF2 : Prt m k p2 F2 t2) (hF4 : Prt m k p4 F4 t4)
    (hF5 : Prt m k p5 F5 t5)
    (hU : Prt m k pU U tU) (hD : Prt m k pD D tD) (hW : Prt m k pW W tW)
    (f1 : fo p1.1 p1.2 = true) (f2 : fo p2.1 p2.2 = true) (f4 : fo p4.1 p4.2 = true)
    (f5 : fo p5.1 p5.2 = true)
    (fU : fo pU.1 pU.2 = true) (fD : fo pD.1 pD.2 = true) (fW : fo pW.1 pW.2 = true)
    (q2 : Fold m F2 t2 k2) (q5 : Fold m F5 t5 k5) (qU : Fold m U tU kU) (qD : Fold m D tD kD)
    (hE : Fold m (e :: ((F4 ++ (U ++ (D ++ F5))) ++ [e.comp]))
      (.op :: ((t4 ++ (tU ++ (tD ++ t5))) ++ [.cl])) kE) (hWf : Fold m W tW kW)
    (hab : m.wt a b ≠ 0)
    (r1 : Rel m (x :: ((c₀ ++ (a :: ((F1 ++ ((e :: ((F4 ++ (U ++ (D ++ F5))) ++ [e.comp])) ++
        (F2 ++ W))) ++ b :: c'))) ++ [x.comp]))
      (.op :: ((Ds c₀.length ++ (.op :: ((t1 ++ ((.op :: ((t4 ++ (tU ++ (tD ++ t5))) ++ [.cl])) ++
        (t2 ++ tW))) ++ .cl :: Ds c'.length))) ++ [.cl])))
    (r2 : Rel m (c₀ ++ (a :: ((F1 ++ ((e :: ((F4 ++ (U ++ (D ++ F5))) ++ [e.comp])) ++
        (F2 ++ W))) ++ [b])))
      (Ds c₀.length ++ (.op :: ((t1 ++ ((.op :: ((t4 ++ (tU ++ (tD ++ t5))) ++ [.cl])) ++
        (t2 ++ tW))) ++ [.cl])))) :
    a = x ∧ b = x.comp ∧ BrOK x e pU pD pW ∧ p1 = (x.comp, .A) ∧ p2 = (x, .A) ∧ p4 = pU ∧
      p5 = pD := by
  have hn : true = false → m.θ = 0 := by simp
  have hb : chkBr1 m.wt = true := hw ▸ br1
  have hd : chkDown1 m.wt = true := hw ▸ down1
  have hab' : a = x ∧ b = x.comp := by
    have pc := Pc.cons x .op (((pc_clu1 (by omega) h0).append (Pc.cons a .op (((pc_prt hk hF1).append
      (Pc.blk (hE.append (q2.append hWf)))).append (Pc.cons b .cl (Pc.gap hc'))))).append
      (Pc.lt x.comp .cl))
    have hok := pc.test hn (T := Tdown1) rfl Rdown1 r1
    have := all_mem (all_mem (all_mem (all_mem hd (mem_V2 hx)) (mem_N4 a)) (mem_N4 b)) (mem_ports f1)
    have hok' : okW m.wt true Tdown1 Rdown1 ([.lt x, .gap, .lt .A, .gap, .lt a] ++ (pt p1 ++
        [.blk, .lt b, .gap, .lt x.comp])) = true := hok
    rw [hok'] at this
    simpa only [hab, decide_false, Bool.not_true, Bool.or_self, Bool.false_or,
      Bool.and_eq_true, decide_eq_true_eq] using this
  obtain ⟨rfl, rfl⟩ := hab'
  have s1 := all_mem (all_mem hb (mem_V2 hx)) (mem_ports f1)
  have ok1 : okW m.wt true Ta1 Ra1 (a7 ++ .lt a :: (pt p1 ++ [.blk, .lt a.comp])) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((pc_prt hk hF1).append ((Pc.blk (hE.append
      (q2.append hWf))).append (Pc.lt a.comp .cl))))
    exact pc.test hn (T := Ta1) rfl Ra1 (by simpa using r2)
  rw [ok1, Bool.not_true, Bool.false_or] at s1
  have s2 := all_mem s1 (mem_ports f2)
  have ok2 : okW m.wt true Tb1 Rb1 (a7 ++ .lt a :: (pt p1 ++ .blk :: (pt p2 ++
      [.blk, .lt a.comp]))) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((pc_prt hk hF1).append ((Pc.blk hE).append
      ((pc_prt hk hF2).append ((Pc.blk hWf).append (Pc.lt a.comp .cl))))))
    exact pc.test hn (T := Tb1) rfl Rb1 (by simpa using r2)
  rw [ok2, Bool.not_true, Bool.false_or] at s2
  have s3 := all_mem s2 (mem_ports fW)
  have ok3 : okW m.wt true Tc1 Rc1 (a7 ++ .lt a :: (pt p1 ++ .blk :: (pt p2 ++ (pt pW ++
      [.lt a.comp])))) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((pc_prt hk hF1).append ((Pc.blk hE).append
      ((pc_prt hk hF2).append ((pc_prt hk hW).append (Pc.lt a.comp .cl))))))
    exact pc.test hn (T := Tc1) rfl Rc1 (by simpa using r2)
  rw [ok3, Bool.not_true, Bool.false_or] at s3
  have s4 := all_mem (all_mem s3 (mem_N4 e)) (mem_ports f4)
  have ok4 : okW m.wt true Td1 Rd1 (a7 ++ .lt a :: (pt p1 ++ .lt e :: (pt p4 ++ .blk :: .lt e.comp ::
      (pt p2 ++ (pt pW ++ [.lt a.comp]))))) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((pc_prt hk hF1).append (Pc.cons e .op
      ((pc_prt hk hF4).append ((Pc.blk (qU.append (qD.append q5))).append (Pc.cons e.comp .cl
      ((pc_prt hk hF2).append ((pc_prt hk hW).append (Pc.lt a.comp .cl)))))))))
    exact pc.test hn (T := Td1) rfl Rd1 (by simpa using r2)
  rw [ok4, Bool.not_true, Bool.false_or] at s4
  have s5 := all_mem s4 (mem_ports fU)
  have ok5 : okW m.wt true Td2 Rd2 (a7 ++ .lt a :: (pt p1 ++ .lt e :: (pt p4 ++ (pt pU ++ .blk ::
      .lt e.comp :: (pt p2 ++ (pt pW ++ [.lt a.comp])))))) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((pc_prt hk hF1).append (Pc.cons e .op
      ((pc_prt hk hF4).append ((pc_prt hk hU).append ((Pc.blk (qD.append q5)).append
      (Pc.cons e.comp .cl ((pc_prt hk hF2).append ((pc_prt hk hW).append (Pc.lt a.comp .cl))))))))))
    exact pc.test hn (T := Td2) rfl Rd2 (by simpa using r2)
  rw [ok5, Bool.not_true, Bool.false_or] at s5
  have s6 := all_mem s5 (mem_ports fD)
  have ok6 : okW m.wt true Td3 Rd3 (a7 ++ .lt a :: (pt p1 ++ .lt e :: (pt p4 ++ (pt pU ++ (pt pD ++
      .blk :: .lt e.comp :: (pt p2 ++ (pt pW ++ [.lt a.comp]))))))) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((pc_prt hk hF1).append (Pc.cons e .op
      ((pc_prt hk hF4).append ((pc_prt hk hU).append ((pc_prt hk hD).append ((Pc.blk q5).append
      (Pc.cons e.comp .cl ((pc_prt hk hF2).append ((pc_prt hk hW).append (Pc.lt a.comp .cl)))))))))))
    exact pc.test hn (T := Td3) rfl Rd3 (by simpa using r2)
  rw [ok6, Bool.not_true, Bool.false_or] at s6
  have s7 := all_mem s6 (mem_ports f5)
  have ok7 : okW m.wt true Td4 Rd4 (a7 ++ .lt a :: (pt p1 ++ .lt e :: (pt p4 ++ (pt pU ++ (pt pD ++
      (pt p5 ++ .blk :: .lt e.comp :: (pt p2 ++ (pt pW ++ [.lt a.comp])))))))) = true := by
    have pc := (pc_clu hk h0).append (Pc.cons a .op ((pc_prt hk hF1).append (Pc.cons e .op
      ((pc_prt hk hF4).append ((pc_prt hk hU).append ((pc_prt hk hD).append ((pc_prt hk hF5).append
      ((Pc.blk Fold.nil).append (Pc.cons e.comp .cl ((pc_prt hk hF2).append ((pc_prt hk hW).append
      (Pc.lt a.comp .cl))))))))))))
    exact pc.test hn (T := Td4) rfl Rd4 (by simpa using r2)
  rw [ok7, Bool.not_true, Bool.false_or] at s7
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at s7
  obtain ⟨⟨⟨⟨⟨⟨⟨g1, g2⟩, g3⟩, g4⟩, g5⟩, g6⟩, g7⟩, g8⟩ := s7
  refine ⟨rfl, rfl, ⟨g3, g4, pU.1, ?_, ?_, ?_⟩, g1, g2, g6, g8⟩
  · have g5' : pU = (.C, .A) ∨ pU = (.G, .A) := g5
    rcases g5' with g5 | g5
    · exact Or.inl (congrArg Prod.fst g5)
    · exact Or.inr (congrArg Prod.fst g5)
  · have g5' : pU = (.C, .A) ∨ pU = (.G, .A) := g5
    rcases g5' with g5 | g5 <;> rw [g5]
  · exact g7

end facts

end RNAComplexity
