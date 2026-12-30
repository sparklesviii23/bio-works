# What the proofs establish

[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]

These results concern constant-rate segments and a reduced control model. The fractions, thresholds and rates are assumptions. None of the theorems establishes a biological intervention effect or validates a measurement model.

Run `python3 -B proof/check.py` from the study root. It uses the installed Lean 4.34.0-rc1 binary and prebuilt Mathlib in read-only mode. On another machine set `RESCUE_LEAN` to a compatible direct binary and `RESCUE_PACKAGES` to a matching prebuilt Lake packages directory. The checker submits the complete source on stdin with warnings as errors, inspects each theorem's transitive dependencies and allows only `propext`, `Classical.choice`, and `Quot.sound`.

## The lipid threshold

In [Rescue.lean](Rescue.lean), `flow` solves x′ = d − ℓx and includes the case ℓ = 0. For the lipid use d = k = outward + leak and ℓ = 2k + f. With k,f ≥ 0 and initial x ≥ θ, `recovery_with_leak` gives a finite strict crossing below θ exactly when

    (outward + leak)(1 − 2θ) < fθ.

At equality the trajectory cannot cross. With both rates zero it stays constant. The trap lasts as long as those rates hold. ATP recovery can change the inequality.

`inverse_flux` recovers k and f from two exact net slopes at unequal PS fractions x and y under common conditions. The denominator y − x shows the noise sensitivity of nearby concentrations. `one_slope_alias` equates lower outward transport and faster inward transport at one concentration. `leak_alias` proves that any number of samples at fixed rates still identifies only the sum of the two outward routes. Unknown leak requires another control. `reference` and `mismatched_reference` address the additive lag case with identical and different gains.

## Circuit and tau

Let b be the fraction of engulfment suppressed, z the excitatory drive retained and q the offsetting drive, per unit suppression. With positive damping L, the scalar reduced circuit H′ = D + b(z − q) − LH converges to H* = (D + b(z − q))/L. `blockade_sign` proves that increasing b increases H* exactly for z > q. The transient order holds at every positive time from a common baseline. `cliff` locates H* > 0.6 at b > (0.6L − D)/(z − q) for z > q.

H itself remains bounded here. The instability is the sign change of the linear tau term g(H − 0.6)T for g,T > 0, as checked by `tau_growth`. Crossing the threshold and increasing H are separate claims. Neither establishes a population failure rate.

## Exact unit-cube window

Let a,c,s denote clearance, calming and sparing. The reduced model uses

    A = 0.032(1 − 0.65a)        k = A(1 − 0.8s) + 0.002
    f = 0.10 + 0.06a + 0.025c
    D = 0.18 + 0.54(1 − a) + 0.42s
    L = 0.8 + 0.35c − 0.25s
    G = 0.65a + 0.45c + 0.30s − 0.35c² − 0.55

Uniform vulnerability on [0,1] and repair for vulnerability below G define the fraction as G clipped to [0,1]. It is set to zero unless the lipid recovers and H* < 0.6. For fixed a,c the exact interval in `combination` is the intersection of [0,1] with

    max((0.55 − 0.65a − 0.45c + 0.35c²)/0.30,
        (0.8(A + 0.002) − 0.1f)/(0.64A)) < s < (0.54a + 0.21c − 0.24)/0.57.

`segment` connects this to a finite lipid crossing and a trajectory that stays below 0.6 from an initially subcritical circuit. The fixed point must also lie strictly below 0.6. `example_fraction` certifies 0.279625 at (0.8, 0.65, 0.55), compared with zero untreated. `example_overshoot` shows sparing raised to 1 at the same clearance and calming breaks the noise criterion despite positive repair capacity. These witnesses apply to the stated reduced equations, independently of any later stochastic or finite-time simulation.
