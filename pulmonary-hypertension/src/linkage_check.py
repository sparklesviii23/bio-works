"""Sensitivity to ill-conditioned or inconsistent LD and tag resolution."""

from multisignal import *


def select(d, rx, ry, how, cut):
    use = np.ones(len(d), bool)
    idx = []
    order = d.pos37.to_numpy().argsort()
    if how == "descending":
        order = order[::-1]
    if how == "lead first":
        order = np.r_[d.index[d.variant == lead][0], order]
    for j in order:
        if use[j]:
            idx.append(j)
            use[(np.abs(rx[j]) >= np.sqrt(cut)) | (np.abs(ry[j]) >= np.sqrt(cut))] = (
                False
            )
    return np.array(sorted(idx))


def run():
    info, x, M = refs()
    out = []
    near = []
    for src, v in dataset().items():
        for pop, refname in [("EUR", "EUR"), ("BBJ", "EAS"), ("BBJ", "JPT")]:
            for trait in ["Ht", "Hb"]:
                full = harmonize(v, gwas(pop, trait))
                d, b1, b2 = matrix(info, x, M, full, refname)
                rx = b1 @ b1.T
                ry = b2 @ b2.T
                zx = (d.beta / d.se).to_numpy()
                zy = (d.by / d.sy).to_numpy()
                for z, rs, label, sd in [
                    (zx, rx, "RNA", d.se),
                    (zy, ry, "blood trait", d.sy),
                ]:
                    a, b = np.where(np.triu(abs(rs) > 1 - 1e-8, 1))
                    if not len(a):
                        continue
                    delta = abs(z[a] - np.sign(rs[a, b]) * z[b])
                    i = delta.argmax()
                    r, s = a[i], b[i]
                    near.append(
                        dict(
                            source=src,
                            trait=trait,
                            ld_second=refname,
                            channel=label,
                            reference_perfect_pairs=len(a),
                            above_one=(delta > 1).sum(),
                            above_half=(delta > 0.5).sum(),
                            max_abs_gap=delta.max(),
                            variant_a=d.variant[r],
                            variant_b=d.variant[s],
                            r=rs[r, s],
                            z1=z[r],
                            z2=z[s],
                        )
                    )
                for how in ["lead first", "ascending", "descending"]:
                    for cut in [0.95, 0.99]:
                        sel = select(d, rx, ry, how, cut)
                        e = d.iloc[sel].reset_index(drop=True)
                        ii, jj = np.triu_indices(len(e), 1)
                        r1 = rx[sel[ii], sel[jj]]
                        r2 = ry[sel[ii], sel[jj]]
                        assert abs(r1).max() < np.sqrt(cut) and abs(r2).max() < np.sqrt(
                            cut
                        )
                        for s in [0, 0.05]:
                            p1 = marginal(
                                zx[sel], 0.15 / e.se.to_numpy(), ii, jj, (1 - s) * r1
                            )
                            p2 = marginal(
                                zy[sel], 0.15 / e.sy.to_numpy(), ii, jj, (1 - s) * r2
                            )
                            for k in [100, 1000]:
                                p, meet = intersection(p1, p2, ii, jj, k)
                                out.append(
                                    dict(
                                        source=src,
                                        trait=trait,
                                        pop=pop,
                                        ld_second=refname,
                                        order=how,
                                        retain_r2_below=cut,
                                        n=len(e),
                                        shrink=s,
                                        p12=k * 1e-8,
                                        one_H4=coloc(e, k * 1e-8)["H4"],
                                        RNA_two=p1[2].sum(),
                                        blood_trait_two=p2[2].sum(),
                                        any_shared=p[1:].sum(),
                                        top=e.variant[meet.argmax()],
                                        top_joint=meet.max(),
                                        lead_present=lead in set(e.variant),
                                        lead_joint=meet[e.variant == lead].sum(),
                                    )
                                )
    save(near, "ld_mismatch")
    save(out, "ld_thinning")


if __name__ == "__main__":
    run()
