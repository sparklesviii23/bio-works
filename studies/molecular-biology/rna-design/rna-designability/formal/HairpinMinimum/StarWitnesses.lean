import HairpinMinimum.FaceStars
namespace RNA.Hairpin.Locality
set_option maxHeartbeats 3000000
set_option maxRecDepth 8192
namespace Star0
abbrev shape : Forest := (.pair (.pair (.dot .nil) (.pair (.dot .nil) (.pair (.dot .nil) (.pair (.dot (.dot .nil)) (.dot .nil))))) .nil)
private abbrev n := 16
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
private def target : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 9, arc 10 13, arc 0 15},by decide,by decide⟩
private def word : Sequence n := fun i => (#[.A, .U, .A, .A, .A, .A, .U, .A, .C, .U, .C, .U, .C, .G, .C, .U] : Array Nucleotide)[i.val]?.getD .A
private def candidates : List (Arc n) := [arc 0 6, arc 0 9, arc 0 11, arc 0 15, arc 1 3, arc 1 4, arc 1 5, arc 1 7, arc 2 6, arc 2 9, arc 2 11, arc 2 15, arc 3 6, arc 3 9, arc 3 11, arc 3 15, arc 4 6, arc 4 9, arc 4 11, arc 4 15, arc 5 9, arc 5 11, arc 5 15, arc 7 9, arc 7 11, arc 7 15, arc 8 13, arc 10 13]
theorem designs : shape.Designable 1 := by
  refine ⟨target, by decide, word, ?_⟩
  change @MarkedUnique n 1 shape.mask word target
  refine @of_capacity n 1 shape.mask word target candidates ?_ (by decide) (by decide)
  refine ⟨⟨by decide,by decide⟩,?_⟩
  unfold OpenEnds
  decide
end Star0
namespace Star1
abbrev shape : Forest := (.pair (.blocked (.blocked (.blocked (.blocked (.dot .nil))))) (.dot (.dot .nil)))
private abbrev n := 9
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
private def target : SecondaryStructure n := ⟨{arc 0 6},by decide,by decide⟩
private def word : Sequence n := fun i => (#[.A, .A, .A, .A, .A, .A, .U, .A, .C] : Array Nucleotide)[i.val]?.getD .A
private def candidates : List (Arc n) := [arc 0 6]
theorem designs : shape.Designable 1 := by
  refine ⟨target, by decide, word, ?_⟩
  change @MarkedUnique n 1 shape.mask word target
  refine @of_capacity n 1 shape.mask word target candidates ?_ (by decide) (by decide)
  refine ⟨⟨by decide,by decide⟩,?_⟩
  unfold OpenEnds
  decide
end Star1
namespace Star2
abbrev shape : Forest := (.pair (.dot (.dot (.pair (.dot .nil) (.dot (.pair (.dot .nil) .nil))))) .nil)
private abbrev n := 11
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
private def target : SecondaryStructure n := ⟨{arc 3 5, arc 7 9, arc 0 10},by decide,by decide⟩
private def word : Sequence n := fun i => (#[.A, .C, .C, .A, .A, .U, .C, .U, .C, .A, .U] : Array Nucleotide)[i.val]?.getD .A
private def candidates : List (Arc n) := [arc 0 5, arc 0 7, arc 0 10, arc 3 5, arc 3 7, arc 3 10, arc 4 7, arc 4 10, arc 5 9, arc 7 9]
theorem designs : shape.Designable 1 := by
  refine ⟨target, by decide, word, ?_⟩
  change @MarkedUnique n 1 shape.mask word target
  refine @of_capacity n 1 shape.mask word target candidates ?_ (by decide) (by decide)
  refine ⟨⟨by decide,by decide⟩,?_⟩
  unfold OpenEnds
  decide
end Star2
namespace Star3
abbrev shape : Forest := (.dot (.pair (.dot .nil) (.dot (.pair (.dot .nil) (.pair (.dot (.dot (.blocked (.dot (.blocked .nil))))) .nil)))))
private abbrev n := 15
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
private def target : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 14},by decide,by decide⟩
private def word : Sequence n := fun i => (#[.A, .C, .A, .G, .A, .G, .A, .C, .G, .A, .A, .A, .A, .A, .C] : Array Nucleotide)[i.val]?.getD .A
private def candidates : List (Arc n) := [arc 1 3, arc 1 5, arc 1 8, arc 3 7, arc 3 14, arc 5 7, arc 5 14, arc 8 14]
theorem designs : shape.Designable 1 := by
  refine ⟨target, by decide, word, ?_⟩
  change @MarkedUnique n 1 shape.mask word target
  refine @of_capacity n 1 shape.mask word target candidates ?_ (by decide) (by decide)
  refine ⟨⟨by decide,by decide⟩,?_⟩
  unfold OpenEnds
  decide
end Star3
namespace Star4
abbrev shape : Forest := (.dot (.blocked (.dot (.blocked (.pair (.dot (.dot (.pair (.dot .nil) (.dot (.pair (.dot .nil) .nil))))) .nil)))))
private abbrev n := 15
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
private def target : SecondaryStructure n := ⟨{arc 7 9, arc 11 13, arc 4 14},by decide,by decide⟩
private def word : Sequence n := fun i => (#[.A, .A, .A, .A, .C, .A, .A, .C, .A, .G, .A, .G, .A, .C, .G] : Array Nucleotide)[i.val]?.getD .A
private def candidates : List (Arc n) := [arc 4 9, arc 4 11, arc 4 14, arc 7 9, arc 7 11, arc 7 14, arc 9 13, arc 11 13]
theorem designs : shape.Designable 1 := by
  refine ⟨target, by decide, word, ?_⟩
  change @MarkedUnique n 1 shape.mask word target
  refine @of_capacity n 1 shape.mask word target candidates ?_ (by decide) (by decide)
  refine ⟨⟨by decide,by decide⟩,?_⟩
  unfold OpenEnds
  decide
end Star4
end RNA.Hairpin.Locality
