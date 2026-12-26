import numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt, os
from analyse import slopes, names
fig, ax = plt.subplots(1, 2, figsize=(8.2, 3.3), sharey=True); st = {'0': ('#0072B2', 'o'), '1': ('#D55E00', 's'), '5': ('#009E73', '^'), '6': ('#CC79A7', 'D'), '2': ('0.45', 'v')}
for o, a in enumerate(ax):
    for j, m in enumerate(names):
        d = {k: v for k, v in slopes(m, o).items() if v[1] < .025}; a.errorbar([k*1.414*(1+.05*(j-2)) for k in d], [v[0] for v in d.values()], [v[1] for v in d.values()], color=st[m][0], marker=st[m][1], ms=4, lw=1, capsize=2, label=names[m])
    a.axhline(2/3, color='k', ls='--', lw=.8); a.axhspan(.63, .64, color='0.85', zorder=0); a.set_xscale('log'); a.set_xticks([200, 500, 1000, 2000, 5000], ['200', '500', '1000', '2000', '5000']); a.minorticks_off(); a.set_xlabel('chain length $L$'); a.spines[['top', 'right']].set_visible(False); a.set_title(('mean height', 'pairs at fixed relative length')[o], fontsize=9)
ax[0].set_ylabel('local exponent'); ax[0].legend(frameon=False, fontsize=7, loc='upper right'); ax[1].text(4600, .6685, '2/3', fontsize=8); fig.tight_layout(); fig.savefig(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../figure.pdf')); fig.savefig('/tmp/fig_rna.png', dpi=110) if os.environ.get('PNG') else None
