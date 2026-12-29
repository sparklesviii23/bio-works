"""Offline Rueda-Carrasco image reanalysis. Input arrays are described in README."""
import csv
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent
OBS = "[OBSERVED NEURON/PRECLINICAL]"
INF = "[INFERRED BOUND]"


def write(path, records):
    file = ROOT / path
    file.parent.mkdir(parents=True, exist_ok=True)
    with file.open("w", newline="", encoding="utf-8") as dest:
        out = csv.DictWriter(dest, fieldnames=list(records[0]), lineterminator="\n")
        out.writeheader()
        out.writerows(records)


def use_mask(first):
    arrow = (first[:,:,0] > 150) & (first[:,:,1] > 150) & (first[:,:,2] < 50)
    y = np.arange(512)[:,None]
    return (y >= 32) & (y < 478) & ~arrow


def registration(data):
    """Compare zero shift with all shifts of the centered, masked images."""
    mask = use_mask(data["first"])
    yy, xx = np.indices(mask.shape)
    far = np.minimum(yy, 512-yy)**2 + np.minimum(xx, 512-xx)**2 >= 100

    def spectrum(im):
        a = np.where(mask, im - im[mask].mean(), 0.)
        return np.fft.fft2(a / np.linalg.norm(a))

    out = []
    for moment in ("first", "last"):
        movie = data[moment]
        for src in ("ps","gfp"):
            a = spectrum(data[src])
            for color, im in [("magenta",movie[:,:,[0,2]].mean(2)), ("green",movie[:,:,1])]:
                cc = np.fft.ifft2(a.conj() * spectrum(im)).real
                y, x = np.unravel_index(cc.argmax(), cc.shape)
                out.append(dict(label=INF, frame=moment, raw=src, movie=color,
                                zero_shift=cc[0,0], best_dx=x, best_dy=y,
                                best_shift_ge_10px=cc[far].max()))
    return out


def movie_metrics(data, radius):
    k = radius - 2
    rgb = data["sums"][k].astype(float) / data["counts"][k]
    g = rgb[:,:,1]
    mag = rgb[:,:,[0,2]].mean(2)
    span = np.diff(np.percentile(g, [5,95], axis=0), axis=0)[0]
    # Use nonoverlapping seconds in the one-minute movie.
    ranges = np.ptp(g[:600].reshape(60,10,-1), axis=1)
    x, y = data["centers"].T
    dy, dx = np.indices((9,9))-4
    hit = dx**2 + dy**2 <= radius**2
    disk = y[:,None]+dy[hit], x[:,None]+dx[hit]
    return dict(raw_ps=data["ps"][disk].mean(1), raw_green=data["gfp"][disk].mean(1),
                green_p95_minus_p05=span, green_sd=g.std(0), magenta_sd=mag.std(0),
                green_near_ceiling=(g >= 245).mean(0),
                seconds_30=(ranges>=30).sum(0), seconds_50=(ranges>=50).sum(0),
                seconds_70=(ranges>=70).sum(0),
                first_10s_50=(ranges[:10]>=50).sum(0), last_10s_50=(ranges[-10:]>=50).sum(0))


def movie(data):
    details, contrasts = [], []
    marked = set(data["marked"])
    for radius in (2,3,4):
        stats = movie_metrics(data, radius)
        for i, (x,y) in enumerate(data["centers"]):
            details.append(dict(label=INF, id=i, x=x, y=y, marked=int(i in marked),
                                radius=radius, **{k: v[i] for k,v in stats.items()}))
        # Exploratory field comparison excluding every author-marked location.
        valid = np.array([i for i in range(len(data["centers"])) if i not in marked])
        ps, green = stats["raw_ps"], stats["raw_green"]
        q1, q3 = np.percentile(ps[valid], [25,75])
        hi, lo = valid[ps[valid]>=q3], valid[ps[valid]<=q1]
        # Nearest raw green intensity, no replacement, global closest pair first.
        a, b = [], []
        for err, i, j in sorted((abs(np.log(green[i]/green[j])), i, j) for i in hi for j in lo):
            if i not in a and j not in b and err <= np.log(1.05):
                a.append(i)
                b.append(j)
        for subset, left, right in [("quartiles",hi,lo), ("brightness_matched",a,b)]:
            for name in ("raw_green","green_p95_minus_p05","seconds_30","seconds_50","seconds_70"):
                v = stats[name]
                contrasts.append(dict(label=INF,radius=radius,subset=subset,metric=name,
                                      n_high=len(left),n_low=len(right),q1=q1,q3=q3,
                                      high_mean=v[left].mean(),low_mean=v[right].mean(),
                                      difference=v[left].mean()-v[right].mean()))
    return details, contrasts


def smooth(a):
    p = np.pad(a.astype(float), 1, mode="edge")
    return sum(p[d:d+a.shape[0], k:k+a.shape[1]] for d in range(3) for k in range(3)) / 9


def spots(g):
    h,w = g.shape
    p = np.pad(g, 4, mode="edge")
    peaks = np.maximum.reduce([p[d:d+h,k:k+w] for d in range(9) for k in range(9)])
    return [(y,x) for y,x in np.argwhere((g>=np.percentile(g,95)) & (g==peaks))
            if 4<=y<h-4 and 4<=x<w-4]


def structure(data):
    details, summary = [], []
    for arm, times in (("challenge",[0,15,30,45]),("control",[0,15,20,30])):
        ps, homer = [[smooth(image) for image in channel] for channel in data[arm].transpose(1,0,2,3)]
        sites = spots(homer[1])
        for tolerance in (0,1,2):
            def values(channel):
                def score(frame, y, x):
                    peak = frame[y-tolerance:y+tolerance+1, x-tolerance:x+tolerance+1].max()
                    return 100 * (frame <= peak).mean()
                return np.array([[score(frame,y,x) for frame in channel] for y,x in sites])

            p, h = values(ps), values(homer)
            for i, (y,x) in enumerate(sites):
                for j, t in enumerate(times):
                    details.append(dict(label=INF, field=arm, id=i, x=x, y=y, tolerance=tolerance,
                                        file_min=t, ps_percentile=p[i,j], homer_percentile=h[i,j],
                                        ps_peak=ps[j][y-tolerance:y+tolerance+1, x-tolerance:x+tolerance+1].max(),
                                        homer_peak=homer[j][y-tolerance:y+tolerance+1, x-tolerance:x+tolerance+1].max()))
            for ps_cut in (90,95,98):
                tagged = p[:,1]>=ps_cut
                for selected, label in [(tagged,"bright"),(~tagged,"other")]:
                    summary.append(dict(label=INF, field=arm, tolerance=tolerance, ps_cut=ps_cut,
                                        group=label, n=sum(selected),
                                        homer_bright_final=sum(selected & (h[:,-1]>=95)),
                                        homer_bright_both_followups=sum(selected & (h[:,2:]>=95).all(axis=1)),
                                        ps_bright_final=sum(selected & (p[:,-1]>=ps_cut))))
    return details, summary


def shifts(data):
    """Negative control. Translate the PS map only, preserving the calcium series."""
    rows = []
    x, y = data["centers"].T
    usable = np.ones(len(x), bool)
    usable[data["marked"]] = False
    ranges = movie_metrics(data, 3)["seconds_50"]
    yy, xx = np.indices((7,7)) - 3
    disc = yy**2+xx**2 <= 9
    for dy in (-15, 0, 15):
        for dx in (-15, 0, 15):
            translated = np.roll(data["ps"], (dy,dx), axis=(0,1))
            signal = translated[y[:,None]+yy[disc], x[:,None]+xx[disc]].mean(1)
            lower, upper = np.percentile(signal[usable], [25,75])
            low = ranges[usable & (signal<=lower)]
            high = ranges[usable & (signal>=upper)]
            rows.append(dict(label=INF, dx=dx, dy=dy, n_high=len(high), n_low=len(low),
                             high=high.mean(), low=low.mean(), difference=high.mean()-low.mean()))
    return rows


def tables():
    with np.load(ROOT / "data/images.npz", allow_pickle=False) as archive:
        data = dict(archive)
    regions, contrasts = movie(data)
    spots_table, sensitivity = structure(data)
    return dict(alignment=registration(data), ps_shifts=shifts(data), movie_regions=regions, movie_contrasts=contrasts,
                homer_tracking=spots_table, homer_sensitivity=sensitivity)


if __name__ == "__main__":
    for key, records in tables().items():
        write(f"results/{key}.csv", records)
