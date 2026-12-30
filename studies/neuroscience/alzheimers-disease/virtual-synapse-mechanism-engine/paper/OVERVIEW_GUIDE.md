# Can a synapse come back after the brain marks it for removal?

**A warning can fade. Whether the same connection gets its old electrical response back is a separate question.**

A synapse is a tiny place where one nerve cell sends a message to another. A *spine* is often the small bump that receives the message. Imagine watching a single bump, marking it on a map, and returning to it tomorrow. Finding the bump still there tells you it survived the observation period. To know whether it works as before, you would have to send the same message through the same connection and measure the reply.

[Watch the virtual slice](../interactive/virtual_brain_slice.html) · [Read the full study](MANUSCRIPT.md) · [See the public-data analysis](PUBLIC_HOLDOUT.md)

## What we actually saw in public data

**Tier 1 · What researchers measured.** [Gobbo and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC13032744/) exposed cultured mouse brain slices to material from human brains. They imaged a probe that lights up near an exposed membrane lipid called phosphatidylserine, or PS. They also recorded whether individual spines remained visible the next day. This is a preparation in a dish. Nobody tracked an individual human memory.

**Tier 2 · What we calculated.** In the [public tables](https://doi.org/10.7488/ds/8077), 413 spines in the amyloid-containing condition showed at least twice their initial probe signal after 2 hours. **224 were still visible the next day.** That is 54.2%. A doubled probe signal is our comparison rule. It does not certify that a cell has issued an irreversible destruction order.

![Actual retention, proximity and prediction performance](../figures/Fig7_observations.svg)

If returning to the original function requires the spine to remain visible, the data permit anything from **none to all 224** of those survivors to have recovered. The calcium activity records and lipid records cover different slices. No simulation can turn the missing measurement into an observation.

We tried predicting disappearance on mice whose data had been left out of training. Using starting brightness, the early change and proximity to a support cell, the model scored 58.6% balanced accuracy. That score gives equal importance to correctly identifying losses and survivors. It is too uncertain to decide the fate of a particular connection.

**Could a file with later activity settle it?** We found one. In the amyloid-containing group, 43 records passed our label checks and had an early calcium event rate at least twice or at most half the original rate. The next day, 6 were back within 20% of their own starting rate. But if we shuffled the later readings among the spines in each slice, we got at least that many close matches 32.3% of the time.

Some labels in that file even point to spines listed as lost in another table. And a spine can receive more messages while doing a worse job with each one. The [activity analysis](ACTIVITY_LINKAGE.md) shows why we still need the same identified spine, the same input and a measured response.

## What happens inside the virtual spine?

**Tier 1 · The parts are real.** Nerve cells use electricity and chemicals. Receptors detect the message. Pumps spend energy to restore ion concentrations. Support cells help clear leftover transmitter. Immune cells can take up material from synapses. [The biology notes](BIOLOGICAL_SOURCES.md) explain the evidence for each part.

**Tier 2 · The chain below is one way those parts could work together.** We chose the strengths and timing of many links. Other choices produce different outcomes.

- **The message gets weaker.** Soluble amyloid-beta, abbreviated Aβ, occupies sites near the membrane. The model immediately reduces one part of the response. Another part changes slowly as receptors move away from the contact and its supporting structure loosens.
- **Calcium and energy get out of balance.** A wider spine neck lets more fuel arrive from the parent branch. A narrow neck restricts that supply. A stressed contact spends more ATP, the cell’s energy currency, moving ions back across the membrane. The simulation includes local supply, mitochondria and a short-term energy buffer.
- **A lipid becomes visible.** Much of the PS normally faces inward. Calcium-sensitive proteins can move lipids between the two sides. ATP-powered proteins help return PS inward. In the model, switching off that inward work makes the warning persist.
- **The warning competes with protection.** The model combines exposed PS and a complement signal with a protective signal resembling CD47. A running score rises when the warning wins. It falls when protection wins. At the top of the scale we explicitly remove the connection. Real immune cells have more choices than this rule allows.
- **The circuit can become more active while one message fades.** Inhibitory PV cells usually restrain other neurons. Tau moving away from its normal location, changes in signaling around the synapse, and weaker inhibition can raise the modeled circuit rate even when the spine receives less useful input.

## The most informative experiment to try first

Open **Tag and release**. Choose **Jump to event**. The first day of exposure has just ended. Amber marks show exposed PS. Now press play. The sharp electrical pulse above the slow traces is a short test repeated on the current state of the contact.

**Tier 2 · Same modeled contact.** At that point its signal was 26.5% of its starting value. After 14 days in a clean bath, its largest deviation from its own baseline over six tests was 3.25%. The tests cover the received current, two voltage responses, two calcium responses and the ability to strengthen after stimulation. We kept the contact’s identity fixed. There was no replacement.

We repeated the check while carrying the spine’s altered calcium into the electrical test. The largest deviation was still 3.25%. With many model settings changed together by up to 25%, 63 of the 64 contacts in the electrical subset showed the warning and met the recovery criterion. This is evidence that recovery is possible **under these equations**.

**Why a deadline can mislead.** We also tried one alternative that fits published binding measurements under simple assumptions and passes a tougher energy screen. After the same short exposure, the largest difference across the six tests was 5.26% at two weeks. That just misses our 5% cutoff. After four weeks it was 0.94%. The exact date depends on how the model is built.

## Why stopping earlier can matter

In **Two neighbors**, the two spines share one circuit. Only the width of the connecting neck differs. The narrower one was removed after 33.02 days. The wider one was still present at the end of the run. This split occurred in 105 of 512 variations. Geometry mattered in some settings. It did not determine fate on its own across the study.

In **Energy cliff**, widen the neck and replay. ATP can fall sharply, but it does not switch between two stable values in the local energy equation. A smooth drop and an irreversible event are different things.

At the standard high exposure, passive removal of Aβ switched from successful to too late between 168.625 and 168.650 hours on a refined calculation. Under uninterrupted exposure, removal occurred at about 177.97 hours. The warning can keep accumulating even after Aβ is gone. Applying the simulated immune brake at the first missed time still prevented removal. **The deadline depends on which action is available.** Only a contact already removed is unreachable by every action here, and that follows from the model rule.

![Neck geometry and the conditional withdrawal boundary](../figures/Fig2_boundaries.svg)

## Why the same two actions can give opposite outcomes

Choose **Rescue order**. The simulation makes two copies of the same late-stage contact. Each action lasts 24 hours. Both copies get the same actions for the same length of time. You can switch which copy you see with the two order buttons.

- When the immune brake comes first, the score falls far enough to buy time. The later PV support cannot fully prevent the score rising again. It stays just below removal.
- With PV support first, the score reaches removal before the immune brake arrives.

The winning order kept that contact alive. Its worst electrical error was still **14.43% after two weeks**, falling to **2.01% after four weeks**. Across all 584 late-stage schedules, 168 preserved a contact. None of those survivors passed the strict six-test check at two weeks. All 168 did at four. The extra calcium arriving outside the main receptor cluster was especially slow to return to baseline.

We followed the same winning order more closely. In the selected model, all six tests first passed on the daily checks at day **22**. Checking between days put the change near **21.52 days**. In the alternate model it came near 19.44 days. There, the last thing to recover was the ability to get stronger after a train of signals. These times depend on how close to normal we require the response to be.

This reversal was sensitive to the starting condition. The specific immune-first advantage appeared in 71 of 512 variations when triggered by damage and 12 when triggered by the same elapsed time. These timings need experimental testing and offer no guidance for treating people.

![Reversal matrix, damage trajectory and delayed recovery](../figures/Fig5_rescue.svg)

## Three explanations for what happens when clearance pauses

**Story C · The immediate effect.** The current fraction of occupied sites sets the direct part of the signal. Reach the same occupancy twice and the direct response is the same. Free Aβ in the bath can change before binding catches up.

**Story A · The delayed effect.** The contact remembers earlier conditions through the locations of receptors, tau and other slow states. At equal occupancy, the full response differed by up to 19.69 percentage points in the selected pause experiment. Watch how the return path separates from the outward path in the response loop.

**Story B · The structural effect.** A preserved connection can still transmit later. A removed one cannot return in this simulation. Across twelve model contacts, 12 remained with continuous clearance, 3 after the pause and 1 without clearance at the restart time. Contacts were lost during the pause. The difference persisted through follow-up.

These are different contributions to a response. They can occur together. In one simulated contact, the direct contribution dominated first, slow changes dominated next, and removal dominated last. This does not establish that people pass through three universal disease stages.

There is also a trap in the suggested restart window. On all five sampled days the direct factor improved relative to the early pause and the receptor fraction remained lower. Total transmission crossed back above its comparison level at about day 5.48. Which signal you measure changes the answer.

![Direct, delayed and structural effects](../figures/Fig4_restart.svg)

## Three ways to test what is coming back

**Tier 2 · Start with a fair comparison.** Imagine making two identical copies of the slice just before restarting clearance. Restart one and leave the other paused. At day 1.5, the difference from early pause was -3.44 percentage points. Against the copy that stayed paused, the difference was +15.54 points. The first number tells us how far it was from an earlier state. The second tells us how restarting changed its course in this simulation.

**Open Find the same binding twice.** Press **Match binding**. Both readings show the same fraction of occupied sites. If this were the only thing controlling transmission, we would get the same answer twice. The second signal is 19.88 points stronger. Press **Try more binding**. The signal can still be stronger even with more Aβ attached. A hidden kind of binding can fool this test, so we designed another one.

**Open Same exposure, different spacing.** Use the original binding model. We exposed one spine in short bursts with clean gaps. The next day we repeated the same total exposure without the gaps. Now look at the results together.

- More sites were occupied the second time, yet transmission rose from 57.4% to 66.1% of normal.
- More of the spine’s signal receivers, called AMPA receptors, were back at the contact. When we put only these receptors back into their earlier locations on the computer, the advantage disappeared.
- Try **Spaced twice**, then **Continuous, then spaced**. Finally return to the original timing and choose **Optical fit · very tight sites**. This last setting allows unusually sticky binding outside our original range. It changes the answer despite matching the same early fluorescence readings.

![Two exposures of the same duration with different timing](../figures/Fig15_pulses.svg)

**Why this matters.** Suppose binding can only weaken a message, the gaps can only clear harmful material, each burst preserves which spine state has more bound material, and the second train starts with at least as much bound as the first. Then removing gaps cannot improve the signal if lasting damage is the only other change. A stronger second response would force us to reconsider at least one of those assumptions. This is a [testable prediction](PULSE_ORDER.md). It has yet to be demonstrated for those same marked spines in the public data.

## Two different problems can look the same

In **A · Delayed return**, switch the model selector between **Selected** and **Scaffold**. Both versions pass all our internal checks. In one, putting tau back in its starting locations at restart is enough to reverse the early deficit. In the other, restoring the scaffold does it. These are computer experiments where we can change one set of variables while leaving everything else alone.

**Now try the separate Paired experiment below the main slice.** We built a harder pair with the same tau reaction rates. Press **Original pulse**. All seven readings agree to the displayed precision. Even after checking at several later times, the largest difference across the 77 readings was less than one hundredth on these scales. The last row is a subtraction, so it does not add a new measurement.

Press **One week**. With a lower, longer input, the scaffold remains at **65.1%** of its untreated level in one model and **19.8%** in the other. The strong pulse had pushed both models into nearly the same response. The weaker exposure leaves room for their differences to show. The separation persisted when we matched the total time that binding sites were occupied.

![Why a different exposure helps distinguish two lookalikes](../figures/Fig9_discrimination.svg)

**How reliable is that trick?** Across 12,288 newly simulated settings, 421 passed our screening rules. Of those, 183 had a mixed result. Measuring bound tau a week after the original pulse gave 98.5% balanced accuracy if we already knew that only one of the two resets worked. When we included mixed cases, a two-reading test scored 63.9%. The simulator tells us which measurement is worth trying. It cannot tell us whether the same measurement works in a brain.

## Is a quieter synapse part of a louder circuit?

In **Quiet spine, fast circuit**, wait until the end. In the selected model the contact transmits 15.3% as strongly as before, while the mean excitatory rate rises by 68.5%. Blocking excess input and restoring inhibition together brought the mean rate close to baseline.

We also tested actual modeled spikes. The control and exposed cells gave equal spike counts across 17 matched current inputs. A small shift in the current needed for three spikes appeared only under finer testing. Calling that a demonstrated outbreak of abnormal bursts would overstate what we found.

**Then we gave the inhibitory cell its own input.** Open **Drive the two cells**. The control inhibitory cell fires 16 times. The exposed one fires 6 times. With that weaker brake the main cell fires 5 times instead of 1. Choose **PV sodium conductance** to restore the cell’s ability to fire. Then compare **GABA conductance**, which strengthens the signal sent by each inhibitory spike.

This strong increase appeared at 22 of 425 current combinations. Try sliding the PV input down to zero. The difference disappears at this setting. That is a narrower result than saying the circuit always becomes overactive.

![Extra evoked spikes depend on the input](../figures/Fig10_spiking.svg)

## What happened when we counted individual spikes?

**Tier 2 · The energy check.** The slice normally estimates the energy cost of repeated electrical pulses from their average rates. We replayed the individual pulses. In the narrowest spine, the healthy case consumed more energy than estimated and the exposed one consumed less. The predicted gap shrank. The original model passed only 2 of four detailed energy checks.

Try **ATP test** in the model selector. It changes how easily ATP can reach the spine through the neck. This alternative passed all four checks. We still need a measurement to decide which speed makes sense. The [energy supplement](ENERGY_AUDIT.md) explains the calculation and a second example that also includes the fluorescence evidence. The interactive display uses the faster average calculation for long periods.

## Did the search uncover a hidden protein?

**No Tier 3 candidate was required.** We screened 2,373 parameter settings. A single set of values passed all twelve **internal** tests with all optional switches off. Only 26 of 512 simultaneous variations still passed the entire set. A good fit is one possible explanation.

The six switches let you test ideas at **Tier 2**. A sharper calcium switch makes lipid movement rise more abruptly. A curvature sensor responds to membrane bending. A neck valve slows fuel delivery. A checkpoint delays immune recognition. A tether adds local energy support. A displacement moves the release site out of alignment with its receptors. Known proteins could implement parts of these effects. The calculation cannot tell us their exact shape or how many copies exist.

The best example of a missing **function** is the membrane pump. Randomly moving lipids between the two sides tends to equalize them. When fewer than half are outside, random movement alone cannot restore the very low outside fraction. We need some source of direction. The known ATP-powered pumps already supply one. That is why the atlas has no new protein to name.

## What failed and what would settle it?

The strongest failure is timing. The model cannot remove a contact starting at zero damage within the first day under its chosen removal clock. In the public experiment 630 of 1,831 spines disappeared within a day in the amyloid-containing condition. Even the comparison condition lost 239 of 1,128. Background turnover, pre-existing injury, different biology or changes in visibility can all contribute. The simulator also missed a reported benefit at a very low Aβ concentration.

The decisive observation is a time series from **the same spine and the same input**. Measure its original response, observe a warning, watch whether the warning disappears, then repeat the original test. Track the presynaptic partner so a new connection cannot quietly replace the old one. For the pause question, measure the amount bound at the site at the same time as the response. Repeat the spacing test and check that binding during the clean gaps actually declines. Otherwise slow binding outside the contact can still look like recovery inside it.

[Full equations and limitations](MANUSCRIPT.md) · [Evidence and sources](BIOLOGICAL_SOURCES.md) · [All scheduled actions](../results/selected_orders.json)
