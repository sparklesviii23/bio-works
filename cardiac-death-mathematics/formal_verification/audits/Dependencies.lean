import CardiacResearch
open Lean Elab Command
run_cmd do
  let env ← getEnv
  for (n, ci) in env.constants do
    if n.toString.startsWith "CardiacResearch." && ci.isTheorem then
      let refs := ci.getUsedConstantsAsSet.toList.map Name.toString
      let project := refs.filter fun s => s.startsWith "CardiacResearch."
      IO.println s!"EDGE {n} {String.intercalate " " project}"
