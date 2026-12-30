# Can the same marked spine be followed through recovery?

[INFERRED BOUND] **A strong PS signal can coexist with a visible postsynaptic marker or fluctuating calcium. Neither observation establishes recovery.** One set of live images shows short-term persistence of a postsynaptic marker. A different field links PS staining to a one-minute activity movie. The public records do not connect either field to later transmission in the same synapse under blocked engulfment.

[OBSERVED NEURON/PRECLINICAL] The sources are [Rueda-Carrasco et al., EMBO Journal 2023, PMID 37575021](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) and the [2024 correction, PMID 39085649](https://pmc.ncbi.nlm.nih.gov/articles/PMC11377753/). PSVue labels exposed phosphatidylserine (PS), Homer1 marks postsynaptic material and GCaMP7 reports calcium. The correction identifies magenta in Figure 2A as PSVue. Figure 2C separately uses CD68 for lysosomes.

## Is there a physical link between PS and calcium?

[OBSERVED NEURON/PRECLINICAL] The [Figure 2 archive](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s001.zip) contains a 512 × 512 two-plane TIFF named `Figure 2/2D/Figure 2_Raw.tif`. ImageJ lookup tables label the first channel magenta and the second green. Both planes together describe one field. [Movie EV5](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s007.zip) has 601 rendered frames spanning 60 seconds. Its caption identifies PSVue and GCaMP7 after an oligomer challenge. It specifies no Annexin V or microglial genotype.

[INFERRED BOUND] **Both channels place the raw field at the same coordinates as the movie.** In the first frame, correlation with the raw PS channel was .745 for magenta and .196 for green. The raw GCaMP channel gave .885 for green and .242 for magenta. Both expected matches peaked at zero displacement in the first and last frames. At displacements of at least ten pixels, the largest first-frame correlations were .117 and .413 respectively. This verifies spatial alignment. It gives no timestamp for the raw TIFF, no proof that PS was acquired on every frame and no matching key for the experimental arms. [Alignment checks](results/alignment.csv)

[INFERRED BOUND] I measured the five locations indicated by yellow arrows in EV5 using three-pixel-radius disks. At each location, the mean green signal changed by at least 50 units on a 0–255 display scale in **14 to 32 of 60 one-second windows**. Green standard deviations were 34–58 units, while magenta varied by only 2.8–3.5 units. The PS overlay could be static. These counts describe changes in rendered fluorescence. The compressed, partly saturated movie cannot recover raw calcium transient counts, synaptic transmission or tag reversal. [Disk-level results](results/movie_regions.csv)

[INFERRED BOUND] To check how much the arrows selected unusual examples, I screened the raw green plane for local maxima. Of 182 candidates, 177 were outside those five locations. Comparing the top and bottom PS quartiles among those 177 gave a mean **17.62 vs 2.58** windows with large green changes. After pairing by raw green brightness within a factor of 1.05, 35 pairs gave **16.46 vs 2.74**. Using two- or four-pixel disks preserved the direction. Eight displacements of the PS map gave unpaired differences from −5.82 to +3.02 windows, compared with +15.04 at the original location. [Comparisons](results/movie_contrasts.csv) · [Position controls](results/ps_shifts.csv)

[INFERRED BOUND] This is a within-field association from one selected recording. Candidate maxima can include shafts and other features. Motions, calcium shared across a dendrite, rendering and signal bleed could alter the association. The field supplies no independent biological replicates or pre-injury measurement. Elevated spontaneous activity could itself reflect dysfunction.

## Does postsynaptic material remain visible?

[OBSERVED NEURON/PRECLINICAL] The [Figure 1 archive](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s012.zip) has four paired Homer1 and PSVue images each for challenge and control in panel 1F. The TIFF color tables reverse channel order between groups. Challenge filenames give 0, 15, 30 and 45 minutes, control filenames 0, 15, 20 and 30. The [printed panel on page 3](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s010.pdf#page=3) labels the columns 0, 15, 20 and 45 minutes. The analysis retains filenames and avoids timed contrasts across fields.

[INFERRED BOUND] At 15 minutes in the challenged field, **7 of 37** Homer1 maxima had nearby PS signal in that frame’s brightest 5%. All seven still had a bright Homer1 signal nearby in both later images, including the 45-minute endpoint. Five remained in the top PS band at the endpoint. Of 30 remaining sites, 26 had a bright Homer1 signal at both later images. The calculation allows a two-pixel shift along each axis. A one-pixel allowance gives 3/4 retained, and exact coordinates give 2/2. [Site trajectories and intensities](results/homer_tracking.csv) · [PS and proximity sensitivity](results/homer_sensitivity.csv)

[INFERRED BOUND] These are **marker locations**, with a relative cutoff imposed separately in each frame. The control image also contained seven high-PS locations by this rule. A falling rank need not mean PS removal. Persistent Homer1 could indicate residual material, a nearby punctum or a persistent postsynaptic structure. The images lack both a functional channel and an engulfment-blockade arm.

## What else is in the public files?

[OBSERVED NEURON/PRECLINICAL] The [supplement list](data/supplements.csv) contains URLs, sizes and SHA-256 digests for 15 original files and four correction files. The [archive inventory](data/members.csv) gives 101 files from ten ZIPs, after omitting directories and macOS resource forks. It includes image dimensions, channel metadata, video header fields and worksheet names where available. The [article’s data availability statement](https://pmc.ncbi.nlm.nih.gov/articles/PMC10548173/) reports no external repository deposit.

| Record | [OBSERVED NEURON/PRECLINICAL] Contents | [INFERRED BOUND] Missing link |
|---|---|---|
| [Movie EV1](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s011.zip) | Microglial uptake of isolated synaptosomes | No attached, functioning synapse |
| [EV2](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s014.zip) and [EV3](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s008.zip), Fig. 2A–C | Rendered microglia, Homer1 and PSVue. Five 2A snapshots. The 2C raw stack has three channels and 20 depths | No calcium, blockade trajectory or recovery check |
| [EV4](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s009.zip) | Nonlinear display of calcium, 567 frames | No PS channel or fate |
| [EV5](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s007.zip), Fig. 2D | PS signal and spontaneous calcium in one field | No subsequent structural survival or documented blockade |
| [EV6](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s003.zip) | R47H microglial morphology and motility | No synaptic readout |
| [Fig. 2I](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s001.zip) | Neurons, coculture and coculture with Annexin V. One two-plane TIFF each, PSVue and neuronal marker after fixation at 48 h | No time series, spine identifiers or evoked response |
| [Fig. 3](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s015.zip) and [Fig. 4](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s005.zip) | Uptake, tissue markers, fixed images, calcium summaries, blots | No shared spine identity linking marker survival to calcium recovery |

[OBSERVED NEURON/PRECLINICAL] The authors explain in the [review correspondence, p. 11](https://pmc-oa-opendata.s3.amazonaws.com/PMC10548173.1/EMBJ-42-e113246-s002.pdf#page=11) that they changed opacity in the rendering to help viewers recognize material scored as internalized.

[INFERRED BOUND] The appearance of a solid object in that rendering therefore cannot independently validate the internalization call. No cell or spine IDs connect the calcium and engulfment movies. The [earlier workbook analysis](../../microglia/README.md) describes the separate arm-level summaries. Linking them by row number would invent longitudinal data.

## Reproduction and analytical choices

Run here with Python 3.10+, NumPy and pytest.

```bash
python -B ps_images.py
python -B -m pytest -q -p no:cacheprovider test_ps_images.py
```

[INFERRED BOUND] [Offline arrays](data/images.npz) retain the paired TIFF planes for Fig. 1F, both raw Fig. 2D channels, the first and last decoded EV5 frames, zero-based x/y centers, marked indices, disk pixel counts and 16-bit RGB sums indexed by radius, frame, location and color. The [analysis](ps_images.py) uses these for all six result tables. No subject IDs are inferred.

- [INFERRED BOUND] For alignment, mask the time and scale areas and yellow arrow pixels, mean-center the remaining pixels and set omitted pixels to zero. Compute all circular shifts by Fourier correlation with a common normalization. Magenta is the red/blue average.
- [INFERRED BOUND] For EV5, apply a one-pixel Gaussian smoothing to the raw green plane. Require an 11 × 11 local maximum ≥180, mean within three pixels at least 40 above the median at radii greater than five through eight, and no arrow overlap in the three-pixel disk. Each arrow target has one candidate within two pixels. For matched comparisons, take the nearest available pair by absolute log green ratio without replacement until the 1.05 limit. The 60 windows use ten frames each, leaving the endpoint for alignment and full-series summaries. Thresholds of 30, 50 and 70 units are descriptive. The position control shifts PS by −15, 0 or +15 in each direction with wraparound.
- [INFERRED BOUND] For Fig. 1F, smooth both channels by a 3 × 3 mean. Identify 9 × 9 Homer1 maxima in the top 5% at 15 minutes, excluding a four-pixel border. Record the brightest smoothed signal in a fixed square per channel and frame, with half-widths 0, 1 or 2 pixels. Test PS cutoffs at the 90th, 95th and 98th percentiles. This procedure permits small displacements and cannot distinguish neighboring objects.

Optional [source extraction](extract_ps_images.py) also uses curl, Pillow and SciPy. It verifies the three source ZIPs against the supplied manifest. Adding `--inventory` refreshes the manifest and scans all 19 downloads. Cache files go under `.work/trial`. Allow roughly 650 MB for the full audit.

```bash
python -B extract_ps_images.py
python -B extract_ps_images.py --inventory
```

Image data © Rueda-Carrasco et al. 2023, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The offline arrays are selected, decoded and rearranged measurements, with regional RGB sums derived from Movie EV5.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../../../../../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../../../../../README.md#study-index)
