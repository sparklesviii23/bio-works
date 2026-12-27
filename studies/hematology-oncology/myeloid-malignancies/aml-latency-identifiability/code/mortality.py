"""Post-validation scenarios only. No causal or carrier-specific effect is fitted."""
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap

ROOT = Path(__file__).resolve().parent
AGES = np.arange(45, 100)
STARTS = (45, 55, 65)
DELTAS = (0, .005, .01, .02, .03, .05)


def inputs():
    life = pd.read_csv(ROOT / "audit/life.csv").set_index("age")
    seer = pd.read_csv(ROOT / "audit/seer_all.csv").set_index("lo")
    # Keep the open 85+ group flat. Do not interpret q100=1 as a one-year q.
    h = seer.loc[np.minimum(85, AGES // 5 * 5), "both"].to_numpy() / 1e5
    m = -np.log1p(-life.loc[AGES, "qx"].to_numpy())
    np.testing.assert_allclose(np.exp(-m.cumsum()), life.loc[AGES+1, "lx"] /
                               life.at[45, "lx"], rtol=2e-6)
    return h, m


def integrate(h, m, start, delta, fraction):
    """First-event probabilities. Annual intervals, continuous within-year response."""
    d = delta * (AGES >= start)
    responsive = h * fraction * np.exp(-delta * np.maximum(AGES - start, 0))
    fixed = h * (1 - fraction)

    def survival(u):
        exposure = -np.expm1(-d * u) / np.where(d == 0, 1, d)
        return np.exp(-(fixed + m)*u - responsive*np.where(d == 0, u, exposure))

    S = np.r_[1., survival(1).cumprod()]
    x, w = np.polynomial.legendre.leggauss(12)
    u = (1 + x[:, None]) / 2
    mass = w/2 @ survival(u) * S[:-1]
    aml = w/2 @ (survival(u) * (fixed + responsive * np.exp(-d*u))) * S[:-1]
    np.testing.assert_allclose(aml + m*mass, -np.diff(S), atol=1e-14)
    return S, aml


def scenarios():
    h, m = inputs()
    rows, annual = [], []
    # Population all-cause mortality is a proxy for death before AML. Subtracting
    # one current AML incidence rate is a sensitivity test, not a mortality estimate.
    for name, death in [('life', m), ('higher', 1.5*m), ('none', 0*m),
                        ('subtract', np.maximum(0, m-h))]:
        S0, p0 = integrate(h, death, 45, 0, 1)
        np.testing.assert_allclose(p0, -np.diff(S0)*h/(h+death), atol=1e-14)
        annual.extend(zip([name]*len(h), AGES, h, death, S0[:-1], p0))
        for fraction in (1., .5, 0.):
            for start in STARTS:
                i = start - 45
                for delta in DELTAS:
                    S, p = integrate(h, death, start, delta, fraction)
                    for origin, j in [('common', 0), ('at_start', i)]:
                        base, risk = p0[j:].sum()/S0[j], p[j:].sum()/S[j]
                        rows.append(dict(mortality=name, responsive=fraction,
                                         start=start, delta_s=delta, origin=origin,
                                         entry_age=45+j, end_age=100, baseline=base,
                                         risk=risk, fewer_per_100k=(base-risk)*1e5,
                                         relative_reduction=1-risk/base,
                                         event_free_end=S[-1]/S[j]))
    data = pd.DataFrame(rows)
    for _, g in data.query("origin == 'common'").groupby(['mortality','responsive']):
        arr = g.risk.to_numpy().reshape(len(STARTS), len(DELTAS))
        assert np.all(np.diff(arr, axis=0) >= -1e-14)
        assert np.all(np.diff(arr, axis=1) <= 1e-14)
    annual = pd.DataFrame(annual, columns=['mortality','age','aml_rate','death_rate',
                                            'event_free_start','aml_probability'])
    for name, df in [('mortality', data), ('mortality_annual', annual)]:
        df.to_csv(ROOT / f"results/{name}.csv", index=False, float_format="%.12g")
    return data, annual


def figure(data, annual, theme):
    dark = theme == 'dark'
    bg, ink, muted, teal, orange, grid = (
        ('#101e2b','#ecf5fa','#b7c9d5','#5ed6c4','#ffab80','#334857') if dark else
        ('#ffffff','#163246','#466071','#00776e','#ad4a2b','#dce5e9'))
    plt.rcParams.update({'figure.facecolor':bg, 'axes.facecolor':bg,
        'text.color':ink, 'axes.edgecolor':grid, 'xtick.color':muted,
        'ytick.color':muted, 'font.size':9, 'axes.spines.top':False,
        'axes.spines.right':False, 'xtick.major.size':0, 'ytick.major.size':0})
    fig, axes = plt.subplots(1,3,figsize=(10,4.8))
    fig.subplots_adjust(left=.055, right=.978, top=.74, bottom=.22, wspace=.34)
    fig.text(.035,.925,'AML diagnosis by age 100 under sustained growth reduction',
             fontsize=15,weight='bold')
    fig.text(.035,.865,'Population scenarios   /   Alive and AML-free at 45   /   All AML hazard assumed proportional to responsive clone burden',color=muted)
    a,b,c = axes
    for ax, title, unit in zip(axes, ['A   Mortality and incidence',
            'B   Fewer diagnoses', 'C   Relative risk reduction'],
            ['Annual events per 100,000', 'Per 100,000 at age 45', 'Percent of baseline risk']):
        ax.text(0,1.116,title,transform=ax.transAxes,weight='bold',fontsize=10.4)
        ax.text(0,1.035,unit,transform=ax.transAxes,color=muted)
        ax.grid(axis='y',color=grid,lw=.7)
        ax.set_axisbelow(True)
    life = annual.query("mortality == 'life'")
    a.stairs(life.aml_rate*1e5, np.arange(45,101), baseline=None,
             color=ink,lw=1.8,label='Per person-year at risk')
    for scenario,col,style,label in [('life',teal,'-','Per initial cohort'),
            ('higher',orange,'--','Cohort, 1.5× death rate')]:
        a.stairs(annual.query('mortality == @scenario').aml_probability*1e5,
                 np.arange(45,101),baseline=None,color=col,ls=style,lw=1.8,label=label)
    a.set(xlim=(45,100),ylim=(0,39),xticks=[45,55,65,75,85,95],yticks=range(0,36,5))
    a.legend(loc='upper left',frameon=False,fontsize=8)
    block = data.query("mortality == 'life' and responsive == 1 and origin == 'common'")
    z = block.fewer_per_100k.to_numpy().reshape(3,-1).T
    b.grid(False)
    b.imshow(z, aspect='auto', cmap=LinearSegmentedColormap.from_list('scale',
             [('#1d3443' if dark else '#eff6f5'),teal]))
    for (i,j), v in np.ndenumerate(z):
        b.text(j,i,f'{v:.0f}',ha='center',va='center',weight='bold',
               color=ink if v < z.max()*(.52 if dark else .70) else bg)
    b.set(xticks=range(3),xticklabels=STARTS,yticks=range(6),
          yticklabels=[f'{d:.3f}' for d in DELTAS])
    for s in b.spines.values():
        s.set_visible(False)
    for start,col,mk,ls in zip(STARTS,[teal,ink,orange],'os^',['-','--',':']):
        g = block.query('start == @start')
        c.plot(g.delta_s,g.relative_reduction*100,color=col,marker=mk,clip_on=False,
               ms=4.5,ls=ls,lw=1.8,label=f'Start at {start}')
    c.set(ylim=(0,90),yticks=range(0,91,15),xticks=np.arange(6)/100)
    c.legend(loc='upper left',frameon=False,fontsize=8)
    for ax, label in zip(axes,['Attained age (years)','Start age (years)','Growth reduction Δs (yr⁻¹)']):
        ax.set_xlabel(label,labelpad=8,color=ink)
    fig.text(.035,.065,'Rows in B give Δs (yr⁻¹). Panels B and C use US life-table mortality. The SEER rate for ages 85+ is held constant.',color=muted)
    fig.savefig(ROOT / f'figures/f5_{theme}.png',dpi=300)
    plt.close(fig)


if __name__ == '__main__':
    data, annual = scenarios()
    for theme in ('light', 'dark'):
        figure(data, annual, theme)
