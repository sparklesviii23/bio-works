"""Reproduce the additional Study 201 CDR-SB gaps from Figure S3B bar positions."""

import argparse
import csv
import io
from pathlib import Path

HERE = Path(__file__).resolve().parent
TABLE = HERE / "early201.csv"
ARMS = ("placebo", "2.5q2", "5q4", "5q2", "10q4", "10q2")
# Swanson et al. (2021), supplement, Figure S3B, word/media/image4.png.
# Each pair gives top and bottom SE cap centers in pixels from the top of
# the unscaled 1275 x 1092 image. Colors in order are black, magenta, gray,
# purple, blue and green. Pixel rows are zero-based. See protocol Table 8.
CAPS = {
    13: ((88, 119), (90, 146), (82, 140), (101, 145), (88, 121), (80, 117)),
    27: ((136, 173), (132, 205), (153, 226), (172, 228), (117, 157), (95, 140)),
    39: ((175, 218), (118, 205), (205, 292), (210, 276), (129, 175), (112, 167)),
    53: ((211, 258), (210, 307), (256, 352), (204, 277), (170, 220), (138, 200)),
    65: ((261, 314), (169, 278), (257, 366), (265, 347), (220, 275), (162, 231)),
    79: ((316, 376), (230, 359), (323, 450), (292, 387), (266, 331), (230, 311)),
}
ZERO = 61
SCALE = (536 - ZERO) / 2.5  # pixels per CDR-SB point, from axis ticks
CHECK_MONTHS = {53: 12, 79: 18}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check",
        action="store_true",
        help="Validate the saved CSV without rewriting it",
    )
    args = parser.parse_args()
    with (HERE / "study201.csv").open() as source:
        anchors = {
            (int(row["month"]), row["arm"]): (float(row["mean"]), float(row["se"]))
            for row in csv.DictReader(source)
            if row["outcome"] == "cdrsb"
        }
    errors = {"mean": [], "se": [], "gap": []}
    buf = io.StringIO()
    out = csv.writer(buf, lineterminator="\n")
    out.writerow(("week", "arm", "gap"))
    for week, caps in CAPS.items():
        placebo = sum(caps[0]) / 2
        for arm, (top, bottom) in zip(ARMS, caps, strict=True):
            mid = (top + bottom) / 2
            gap = (placebo - mid) / SCALE
            if week in CHECK_MONTHS:
                month = CHECK_MONTHS[week]
                mean, se = anchors[month, arm]
                errors["mean"].append(abs((mid - ZERO) / SCALE - mean))
                errors["se"].append(abs((bottom - top) / (2 * SCALE) - se))
                if arm != "placebo":
                    delta = anchors[month, "placebo"][0] - mean
                    errors["gap"].append(abs(gap - delta))
                    print(
                        f"Week {week} {arm:6}  figure {gap:+.4f}  tabulated {delta:+.4f}"
                    )
            elif arm != "placebo":
                out.writerow((week, arm, f"{gap:.3f}"))
    for name, diffs in errors.items():
        print(f"{len(diffs)} {name} checks · maximum absolute error {max(diffs):.5f}")
        if max(diffs) > 0.01:
            raise ValueError(f"{name} validation failed")
    data = buf.getvalue().encode()
    if args.check:
        if TABLE.read_bytes() != data:
            raise ValueError("CSV differs from the digitized gaps")
    else:
        TABLE.write_bytes(data)


if __name__ == "__main__":
    main()
