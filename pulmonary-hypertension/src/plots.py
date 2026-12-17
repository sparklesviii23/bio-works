"""Generate monochrome vector plots directly from the released tables."""
import pandas as pd,numpy as np
from pathlib import Path
art=Path("paper/generated")
art.mkdir(parents=True,exist_ok=True)

def data(name):
    return pd.read_csv("results/"+name+".csv")

def forest():
    d=data('tissue_replay').set_index('name')
    agg=data('tissue_meta').set_index('comparison')
    output=[r'\begin{tikzpicture}[x=1.19cm,y=.49cm,font=\small]',
        r'\draw[dashed,thin] (0,-.8) -- (0,10.45);',
        r'\node[anchor=west] at (-6.8,11) {Series or comparison};',
        r'\node[anchor=west] at (3.05,11) {$g$ and 95\% interval};',
        r'\draw[thin] (-6.8,10.5)--(6.35,10.5);']
    labels=['113439','117261','169471','185479','210248','discovery','48149 lung','130391 artery IPAH','84538 artery PAH','held out mixed']
    for i,k in enumerate(labels):
        y=10-i-(.55 if i>=6 else 0)
        if k in agg.index:
            a=agg.loc[k];g,l,u=a.g,a.HKlow,a.HKhigh
            desc=r'\textit{'+('Discovery' if i==5 else 'Validation')+'}'
            output.append(fr'\fill ({l:.4f},{y})--({g:.4f},{y+.22})--({u:.4f},{y})--({g:.4f},{y-.22})--cycle;')
        else:
            a=d.loc[k];g=a.g;l=g-1.96*np.sqrt(a['var']);u=g+1.96*np.sqrt(a['var'])
            desc='GSE'+k
            output.extend([fr'\draw[thin] ({l:.4f},{y})--({u:.4f},{y});',fr'\fill ({g:.4f},{y}) circle (1.65pt);'])
        assert l>-3 and u<3
        output.append(fr'\node[anchor=west] at (-6.8,{y}) {{{desc}}};')
        output.append(fr'\node[anchor=west] at (3.05,{y}) {{\({g:.2f}\ [ {l:.2f},{u:.2f} ]\)}};')
    output.extend([r'\draw[thin] (-3,-.55)--(3,-.55);',r'\foreach \x in {-3,-2,-1,0,1,2,3}{\draw (\x,-.55)--(\x,-.72) node[below] {$\x$};}',r'\end{tikzpicture}'])
    (art/'forest.tex').write_text('\n'.join(output)+'\n')

def line(x,y,style='thin'):
    pts=' '.join(f'({a:.6f},{b:.6f})' for a,b in zip(x,y))
    return r'\draw['+style+r'] plot coordinates {'+pts+'};'

def waves():
    d=data('wave_twins')
    t=np.linspace(0,1,201)
    output=[r'\begin{tikzpicture}[x=11cm,y=.088cm,font=\small]',
        r'\draw (0,60)--(0,10)--(1,10);',
        r'\foreach \x in {0,.2,.4,.6,.8,1}{\draw (\x,10)--(\x,9) node[below] {$\x$};}',
        r'\foreach \y in {10,20,...,60}{\draw (0,\y)--(-.008,\y) node[left] {$\y$};}',
        r'\node[rotate=90] at (-.106,35) {Pressure (mmHg)};',
        r'\node at (.50,-.5) {Fraction of one beat};',
        r'\draw[thin,dotted] (0,35)--(1,35) node[right] {Mean};',
        r'\draw[thin,dotted] (.35,10)--(.35,57);']
    for C,style in [(1,'semithick'),(6,'semithick,dashed')]:
        row=d[(d.C==C)&(d.HR==75)&(d.f==.35)].iloc[0]
        k=row.tau_over_period;B=row.dPAP-row.PAWP;f=row.f
        h=(row.mPAP-row.PAWP)/f
        p=row.PAWP+np.where(t<=f,h+(B-h)*np.exp(-t/k),(row.sPAP-row.PAWP)*np.exp(-(t-f)/k))
        assert np.isclose(p[0],p[-1]) and np.isclose(p.max(),row.sPAP)
        output.extend([line(t,p,style),r'\node[anchor=west] at (1,'+str(p[-1])+') {$C='+str(C)+'$};'])
    output.append(r'\end{tikzpicture}')
    (art/'waves.tex').write_text('\n'.join(output)+'\n')

def traces():
    d=data('scg_alignment')
    d=d[(d.phase=='BL')&(d['offset']==0)&(d.cutoff==12)&(d.points==32)].set_index('measurement')
    a=data('scg_scenarios');a=a[a.phase=='BL'].copy()
    output=[r'\begin{tikzpicture}[font=\footnotesize]',
        r'\begin{scope}[x=.416cm,y=.71cm]',
        r'\node[anchor=west,font=\small] at (-2.4,6.1) {(a) Absolute error at baseline};',
        r'\draw (0,5.6)--(0,0)--(11,0);',
        r'\foreach \x in {0,2,4,6,8,10}{\draw (\x,0)--(\x,-.15) node[below] {$\x$};}',
        r'\node at (5,-1) {Pressure (mmHg)};']
    for i,(tag,label) in enumerate([('raw_mean','Arterial mean'),('wedge_mean','Wedge mean'),('cycle_peak','Peak'),('cycle_trough','Trough'),('cycle_mean','Cycle mean')]):
        y=5-i
        t=d.loc[tag]
        output.extend([fr'\node[anchor=east] at (0,{y}) {{{label}}};',
            fr'\draw[thin] ({t.median_abs_error:.5f},{y})--({t.max_abs_error:.5f},{y});',
            fr'\fill ({t.median_abs_error:.5f},{y}) circle (1.5pt);',
            fr'\draw ({t.max_abs_error:.5f},{y}) circle (1.5pt);'])
    output.extend([r'\end{scope}',r'\begin{scope}[xshift=7.33cm,x=1.09cm,y=.198cm]',
        r'\node[anchor=west,font=\small] at (-.6,21.9) {(b) Records compatible with the model};',
        r'\draw (0,20)--(0,0)--(5.2,0);',
        r'\foreach \x in {0,...,5}{\draw (\x,0)--(\x,-.5) node[below] {$\x$};}',
        r'\foreach \y in {0,5,10,15,20}{\draw (0,\y)--(-.06,\y) node[left] {$\y$};}',
        r'\node at (2.5,-3.6) {Allowed error (mmHg)};'])
    s=a[a.scenario.str.startswith('tolerance')|a.scenario.eq('primary')].sort_values('tolerance')
    output.append(line(s.tolerance,s.feasible))
    for _,q in s.iterrows():
        output.append(fr'\fill ({q.tolerance},{q.feasible}) circle (1.6pt);')
        output.append(fr'\node[above left] at ({q.tolerance},{q.feasible}) {{}};')
    output.extend([r'\end{scope}',r'\end{tikzpicture}'])
    (art/'traces.tex').write_text('\n'.join(output)+'\n')
if __name__=='__main__':
    forest();waves();traces()
