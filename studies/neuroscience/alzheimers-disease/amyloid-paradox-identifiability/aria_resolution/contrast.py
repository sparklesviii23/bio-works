"""[IN-SILICO SIMULATION] Withhold the full randomized primary comparison together."""

import numpy as np

from common import save
from dynamics import SENS, SHAPES, C, dev, fit_pet, optimize, prob, profiles


def test_pair():
    out = []
    ranges = []
    train = np.array([False, False, True, True])
    for case, obs in SENS.items():
        for pair in ["hidden", "fit_all"]:
            keep = train if pair == "hidden" else np.ones(4, bool)
            _, k = fit_pet(keep)
            for m in ["M2", "M3"]:
                z, _ = profiles(m, k, obs)
                scales = optimize(z[:, keep], C[keep])
                p = prob(z, scales)
                loss = dev(C[keep], p[:, keep])
                w = p[:, 0, 0] - p[:, 1, 0]
                best = loss.argmin()
                near = loss <= loss.min() + 2
                out.append(
                    dict(
                        setting=case,
                        training=pair,
                        order=m,
                        loss=loss[best],
                        standard=p[best, 0, 0],
                        modified=p[best, 1, 0],
                        contrast=w[best],
                        minimum_near=w[near].min(),
                        maximum_near=w[near].max(),
                        minimum=w.min(),
                        maximum=w.max(),
                        best_id=best,
                    )
                )
                if case == "reference":
                    for j, theta in enumerate(SHAPES):
                        ranges.append(
                            dict(
                                training=pair,
                                order=m,
                                shape_id=j,
                                loss=loss[j],
                                contrast=w[j],
                                wall_speed=theta[-2],
                                weight=theta[-1],
                            )
                        )
    save("contrast", out)
    save("contrast_range", ranges)


if __name__ == "__main__":
    test_pair()
