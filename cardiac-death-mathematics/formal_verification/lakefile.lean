import Lake
open Lake DSL

package «cardiac_research» where
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩,
    ⟨`autoImplicit, false⟩
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "v4.34.0-rc1"

@[default_target]
lean_lib «CardiacResearch» where
  moreLeanArgs := #["-M", "4500"]
