<img src=".github/assets/hairpin.svg" width="100%" alt="Bio Works by Pomirleanu Vlad-Andrei. Four arcs connect eight of thirteen stars to form an RNA hairpin.">

<p align="center">
  <a href="#rna">RNA</a>　✦　<a href="#blood-and-circulation">Blood and circulation</a>　✦　<a href="#synaptic-memory">Synaptic memory</a>　✦　<a href="#information-capacity">Information capacity</a>
</p>

**Can a sequence of thirteen letters fold in exactly the way shown above?**

Each star on the horizontal line is one position in an RNA sequence. Each arc joins two positions that pair. The four pairs form a stem. The five positions in the middle form a loop. Together they make a hairpin.

A sequence can allow the hairpin and still fold just as well some other way. For the design to succeed, the hairpin must beat *every* alternative under the same rules. One tie is enough to rule out the sequence.

**Yes.** Take `GGGGAAAAACCCC`. Allow G to pair with C and A with U. Give each pair one point and forbid crossings. There is no U, so the five A positions stay free. Four points are possible. To score all four, the first G must pair with the last C, the second G with the penultimate C, and so on. Only the drawing above works.

[Open the interactive RNA companion](https://sparklesviii23.github.io/bio-works/rna-designability/) · [Browse all 13 studies](studies/) · [Find the files](#inside-the-repository)

## RNA

### Which folds have a design?

The four letters are A, C, G and U. In the simplest model, each allowed pair scores one point. Folding starts with a sequence and asks which structure scores highest. **Design runs the question backwards.** The structure is given. Does any sequence make it the sole winner?

[Combinatorial design](studies/molecular-biology/rna-design/rna-designability/) gives constructions for whole families of structures and examples for which no sequence works. [Computational complexity](studies/molecular-biology/rna-design/rna-complexity/) asks how hard it is to decide which case applies. A small change in the rules has a remarkable effect. When every pair must sit next to another pair in a stack, the [stacked versions of the hard examples](studies/molecular-biology/rna-design/rna-canonical-occupancy-folding/) all have designs.

### What changes when the energy counts?

Two folds can have the same number of pairs and very different energies. The [Turner model](studies/molecular-biology/rna-design/turner-designability/) accounts for the arrangement of neighbouring pairs and the loops between them. The fold with the lowest free energy wins. A separate [probability bound](studies/molecular-biology/rna-design/rna-canonical-occupancy-folding/CANONICAL_OCCUPANCY_FOLDING_RESULTS.md) asks how often that fold occurs when all the other folds are also possible.

> **178 designs. 22 impossibility results.** The two [Eterna100 benchmarks](studies/molecular-biology/rna-design/eterna-open/) contain 200 targets in total. Under the specified Turner 2004 model at 37 °C, every target has an answer. For the 22 impossible targets, even an unlimited search would fail under those rules.

Three studies change the question again.

- [Switches and pseudoknots](studies/molecular-biology/rna-design/rna-switches-and-knots/) asks when one sequence can support two prescribed states. In an arc diagram, a crossing between two pairs indicates a pseudoknot.
- [Modified nucleotides](studies/molecular-biology/rna-design/rna-mod-and-knots/) examines what happens when the chemistry of a letter changes, when two hairpin loops pair with each other, or when the model allows additional types of pairs.
- [Five frontiers of RNA design](studies/molecular-biology/rna-design/rna-grand-frontiers/) follows a fold through changes in sequence, temperature and concentration. One target has twelve designs. Changes of one letter at a time connect them in six separate groups. To pass from one group to another, the sequence must lose the design somewhere along the way.

### How tall is a random fold?

Draw a vertical line through the centre of the hairpin above. It crosses four pairing arcs. This count measures how deeply the pairs nest at that position.

For long random chains at low temperature, simulations suggest that the height grows roughly as the chain length raised to the power 0.67. Is the exponent exactly ⅔? The [random RNA study](studies/molecular-biology/rna-statistical-mechanics/random-rna-freezing/) compares five models of randomness. The exact exponent remains open.

[Paper](studies/molecular-biology/rna-statistical-mechanics/random-rna-freezing/paper.pdf) · [Measurements](studies/molecular-biology/rna-statistical-mechanics/random-rna-freezing/data/) · [Code](studies/molecular-biology/rna-statistical-mechanics/random-rna-freezing/code/)

## Blood and circulation

### Can the flow keep oscillating?

In a three-node capillary network, one branch carries no red cells. Suppose it stays that way. The [blood physics draft](studies/cardiovascular-science/hemorheology/blood-physics-open-questions/) gives a proof that every solution which stays in this regime settles to a steady state. The other two questions concern the advance of a clotting wave and the delay between a signal and the production of blood cells.

[Paper](studies/cardiovascular-science/hemorheology/blood-physics-open-questions/paper.pdf) · [Illustrated video](studies/cardiovascular-science/hemorheology/blood-physics-open-questions/video/three-questions-in-the-physics-of-blood.mp4) · [Model calculations](studies/cardiovascular-science/hemorheology/blood-physics-open-questions/code/)

### Does the same result appear in another tissue?

The [pulmonary hypertension study](studies/cardiovascular-science/pulmonary-vascular-disease/pulmonary-hypertension/) examines 40 questions. One concerns a score based on seven genes. Five discovery studies gave a positive mean difference. Three further comparisons gave a smaller estimate, with enough uncertainty to include zero. The result leaves open whether the effect persists across tissues.

The evidence index connects each question to its result and the tables behind it. It also distinguishes a model calculation from a comparison of tissue samples.

[Research paper](studies/cardiovascular-science/pulmonary-vascular-disease/pulmonary-hypertension/output/pdf/PH-Research.pdf) · [Methods](studies/cardiovascular-science/pulmonary-vascular-disease/pulmonary-hypertension/output/pdf/PH-Methods.pdf) · [Evidence index](studies/cardiovascular-science/pulmonary-vascular-disease/pulmonary-hypertension/results/evidence.csv)

## Synaptic memory

**How much of one input survives after other inputs arrive?** A model synapse can show just two values and still have several internal states. Two synapses that look identical now can respond differently to the next input.

In the [memory study](studies/neuroscience/synaptic-plasticity/synaptic-memory-limit/), consider a delay during which an average of 0.64 further inputs arrive. The best three-state synapse does as well as a device that simply copies the last input. A fourth state already improves the signal. Page 2 of the report shows how.

[Six-page report](studies/neuroscience/synaptic-plasticity/synaptic-memory-limit/paper.pdf) · [Proofs and certificates](studies/neuroscience/synaptic-plasticity/synaptic-memory-limit/supplement.pdf) · [Verification guide](studies/neuroscience/synaptic-plasticity/synaptic-memory-limit/proofs/README.md)

## Information capacity

**Four letters give two bits per position. How much remains when some sequences are forbidden?** With no restrictions, a chain of length ten has 4¹⁰ possible sequences. A folding rule removes some of them. The question is how fast the number of admissible sequences grows as the chain gets longer.

[The Shannon Capacity of Living Matter](studies/theoretical-biology/information-theory/shannon-model/) puts the capacity between 1.76277386 and 1.94764223 bits per nucleotide for the single-stem DNA model at threshold zero. The exact value remains open. The paper also examines how a messenger RNA can carry two codes at once.

[Paper](studies/theoretical-biology/information-theory/shannon-model/shannon-living-matter/paper/main.pdf) · [Theorem index](studies/theoretical-biology/information-theory/shannon-model/shannon-living-matter/THEOREM_INDEX.md) · [Lower bound](studies/theoretical-biology/information-theory/shannon-model/shannon-living-matter/capacity_tightening_r9/CERTIFIED_BOUNDS_R9.md) · [Upper bound](studies/theoretical-biology/information-theory/shannon-model/shannon-living-matter/capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md)

## Inside the repository

The [studies](studies/) follow the order **field → topic → study**. Each study has its own README. It states the assumptions, identifies the main files and explains how to check the results.

<details>
<summary><b>Where are the papers, proofs and calculations?</b></summary>

- A manuscript usually appears as `paper.pdf` or `paper/main.pdf`. The corresponding `.tex` files contain its source.
- A `formal/` folder contains proofs that Lean can check. A certificate records the information needed to verify a particular calculation. The study README gives the command for its checker.
- The programs usually live in `code/`, `tools/` or `src/`. The `data/`, `results/` and `logs/` folders hold the inputs, outputs or records of a run. Their contents vary by study.
- The [RNA design studies](studies/molecular-biology/rna-design/) share files. Keep these folders together when running the checks. The old name [rna-tier1-frontiers](studies/molecular-biology/rna-design/rna-tier1-frontiers/) points to the canonical folding study.

</details>

<details>
<summary><b>Where is the browser companion?</b></summary>

The [companion source](studies/molecular-biology/rna-design/rna-designability/companion-app/) belongs to the combinatorial design study. The [site folder](site/) contains the landing page. The [Pages workflow](.github/workflows/pages.yml) tests the solver and publishes both pages.

</details>

<p align="center">✦　<a href="#rna">Back to RNA</a>　✦</p>
