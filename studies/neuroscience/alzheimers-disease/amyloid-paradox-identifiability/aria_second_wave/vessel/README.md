# Cortical arteriole viewer

The opening in the vessel is a virtual dissection. The intact wall is visible from the tissue view, and the lumen view puts the eye inside the blood column. Drag to turn, use the wheel or pinch to zoom, and double-click to return to the preset camera. When WebGL2 is unavailable the viewer shows a labeled, animated 2D projection with rotation and wheel zoom.

## What the colors represent

| Appearance | Interpretation |
| --- | --- |
| Red biconcave discs | Erythrocytes moving through the lumen |
| Plum mosaic and thin pale cut edge | Endothelial lining and a schematic basal layer |
| Violet circumferential bands | Smooth muscle in the vessel wall |
| Amber clusters | Amyloid associated with the wall, representing cerebral amyloid angiopathy (CAA) |
| Pale golden aggregates | Separate plaques in brain tissue |
| Teal branching structures | Astrocytes with enlarged perivascular endfeet |
| Pink discoloration | Model state for local wall stress or injury |
| Cyan cloud and outward particles | Relative fluid leakage around selected wall sites |

The colors are invented for visibility. The pink and cyan overlays encode distinct inputs. The opening, colored patches and particle positions have no diagnostic meaning. Nothing in the scene estimates an MRI signal, ARIA-E probability or treatment effect.

## Geometry and motion

The selected lumen radius is 18 µm. The outer wall radius is 22 µm with small variations for texture. The disease model supplies scalar inputs. The view renders a spatial example using fixed seeded geometry. Actual patients differ in vessel size, amyloid distribution, wall structure and surrounding tissue. Parenchymal plaque and mural amyloid are separate inputs. Their different locations reflect the [anatomical distribution of amyloid](https://pmc.ncbi.nlm.nih.gov/articles/PMC8029317/) and the [role of basement membranes in CAA](https://pubmed.ncbi.nlm.nih.gov/33329053/). The [overview of cerebral vessel layers](https://www.frontiersin.org/journals/neurology/articles/10.3389/fneur.2020.611485/full) gives further context.

The red cells use a surface of revolution with a nominal radius of 3.9 µm, reduced slightly for size variation. The full thickness in µm at normalized radius u is

```text
sqrt(1 − u²) × (0.81 + 7.83 u² − 4.39 u⁴)
```

This approximation follows the [published biconcave erythrocyte profile](https://pmc.ncbi.nlm.nih.gov/articles/PMC3618864/). Cells follow sparse streamlines with axial speed proportional to 1 − (r/18)² and an illustrative pulse. Motion is slowed to make individual cells visible. Cell density, shape changes in flow, interactions between cells, deposition kinetics, glial branches, particle counts, tissue motion and the positions of stress sites are illustrative. No cellular fluid–structure interaction or three-dimensional physiological transport calculation is performed by this renderer.

## Integration and verification

`vessel.js` is an offline classic script. It includes Three.js and its MIT license. No installation is needed for use. Give the host element a definite size before mounting.

```js
const scene = window.createVessel(host)
scene.update({caa: 0.65, plaque: 0.67, leak: 0.5, damage: 0.38, flow: 1,
              view: "cutaway", playing: true})
scene.update({view: "tissue"})
scene.update({view: "lumen", playing: false})
scene.reset()   // reset camera only
scene.destroy()
```

The first four inputs range from zero to one. The flow input is a relative display speed. Patches retain previous values. The renderer pauses GPU work while off screen.

To rebuild and exercise the offline viewer from this folder, run `npm ci`, `npm run build` and `npm test`. The test uses a local Chrome or Chromium installation. Set `CHROME_PATH` when needed. Use `npm test -- --save` to retain local inspection images. The smoke checks cover the three camera presets, rotation, zoom, reset, changes to each disease input, animation, pause, narrow screens and canvas teardown in WebGL2 and simulated fallback mode. These checks cover rendering behavior only.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../README.md#study-index)
