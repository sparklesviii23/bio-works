"""Readable, machine-generated companion tables. The CSVs preserve more digits."""
from .config import *

def report():
    def pct(a):
        u=float(a)
        return '100' if u==1 else ('>99.99' if u>.99995 else f'{u*100:.2f}')
    def auc(a):
        u=float(a)
        return '1' if u==1 else ('>.99999' if u>.999995 else f'{u:.5f}')
    def make(k,v,nominal=None):
        data=[r for r in read_csv(k) if nominal is None or nominal(r)]
        return {(r['design'],float(r['h_days'])):v(r) for r in data}
    def at256(r):return r['N']=='256'
    nominal=make('reference',lambda r:r,at256)
    validation=make('holdout',lambda r:r,at256)
    cut=make('tolerance',lambda r:r,lambda r:at256(r) and r['target']=='0.95')
    power={(a['design'],float(a['h_days']),float(a['target'])):a for a in read_csv('requirements')}
    rows=[(d,h) for d in DESIGNS for h in HS]
    out=['# Results across all twenty design and speed combinations','',LABEL,'',
         'One decision applies to a whole synthetic group. D1 is the six-month clinical score, D2 a gap with weekly digital readings, D3 an interval crossover with weekly digital readings and D4 the selected paired chart. Half-time h is in days. See [the methods](inference.md) for what each estimate assumes.','']
    def table(headers,vals):
        out.extend(['| '+' | '.join(headers)+' |','|'+'|'.join(['---']+['---:']*(len(headers)-1))+'|'])
        out.extend('| '+' | '.join(map(str,row))+' |' for row in vals)
        out.append('')
    for label,q,pref,note in [
         ('Held-out trials with speed hidden',validation,'blind_','5,000 resampled groups of 256 per class from 12,000 people. A value of 100 or 1 counts a finite run with no observed errors or ranking inversions.'),
         ('Conditional Gaussian probabilities with speed supplied',nominal,'','Group size 256. These are distributional calculations given fitted moments. Values at numerical precision can round to 100 or 1.')]:
        out.extend(['## '+label,'',note+' Accuracy and recall are percentages. AUROC is on a 0–1 scale. The three-way AUROC is the average over the three pairwise score differences.',''])
        table(['Plan','h','A/C %','A/C AUROC','A/B/C %','Mean AUROC','A recall %','B recall %','C recall %'],
              [[d,f'{h:g}',*[fn(q[d,h][pref+k]) for fn,k in [(pct,'ac_accuracy'),(auc,'ac_auc'),
              (pct,'three_accuracy'),(auc,'hand_till_auc'),(pct,'recall_A'),(pct,'recall_B'),(pct,'recall_C')]]] for d,h in rows])
    out.extend(['## Minimum N for power under the Gaussian model','',
         'Each column is a minimum integer in the stated reference model. The first three use a directional A against C test. The next three require a unique winner and both competing explanations rejected. The last column requires only 95% average accuracy. Very large D1 numbers reflect tiny model differences and are unstable. A forced exact tie never reaches these thresholds.',''])
    table(['Plan','h','A/C 80%','A/C 90%','A/C 95%','Three 80%','Three 90%','Three 95%','Three 95% accuracy'],
        [[d,f'{h:g}',*[f"{int(power[d,h,t][metric]):,}" for metric in ('N_ac_power','N_three_power') for t in (.8,.9,.95)],
          f"{int(power[d,h,.95]['N_three_accuracy']):,}"] for d,h in rows])
    out.extend(['## Noise and residual activity at 95% accuracy','',
       'Group size 256. Each limit varies only one quantity. Noise σ is the visit SD in the units of the varied channel. Residual r is a percentage of usual input at complete washout. A dash means the target was unattainable on that axis even at zero. Retuned values allow knowing speed and recalibrating to the changed noise or residual. Frozen values are the last consecutive passing grid point from zero, speed hidden, with 3,000 resampled groups per mechanism.',''])
    frozen={(q['design'],float(q['h_days']),q['axis'],q['metric']):q['from_zero'] for q in read_csv('frozen_limits') if q['target']=='0.95'}
    def limit(v,axis):
        v=float(v)
        return '—' if v<0 else (f'{v:.4g}' if axis=='sigma' else f'{100*v:.1f}%')
    def axis(q):return [limit(q(k,m),k) for m in ['ac_accuracy','three_accuracy'] for k in ('sigma','residual')]
    table(['Plan','h','Retuned A/C σ','r','Retuned three σ','r','Frozen A/C σ','r','Frozen three σ','r'],
          [[d,f'{h:g}',*axis(lambda k,m:cut[d,h][k+'_'+m]),*axis(lambda k,m:frozen[d,h,k,m])] for d,h in rows])
    out.extend(['D1 varies latent clinical noise before half-point rounding. D2 and D3 vary digital point-equivalents. D4 varies rapid-channel noise in multiples of the assumed full modulated effect, keeping digital SD at 0.35. Baseline residual is 15%. Reference noise SDs are 0.83, 0.35, 0.35 and 0.80 respectively.','',
         '## Falsification suite','',
         'Each cell shows the lowest A/C accuracy followed by the lowest three-way accuracy, both in percent across the five speeds. Lows can occur at different speeds. The rule stays frozen. Each trial uses 256 people. A dot means that the attack only applies to the rapid channel.',''])
    stress=read_csv('adversarial')
    def value(key,d):
        v=[t for t in stress if t['scenario']==key and t['design']==d]
        if not v:return '·'
        return ' / '.join(pct(min(float(z['blind_'+k]) for z in v)) for k in ['ac_accuracy','three_accuracy'])
    table(['Scenario','D1','D2','D3','D4'],[[s,*[value(s,d) for d in DESIGNS]] for s in dict.fromkeys(t['scenario'] for t in stress)])
    out.extend(['The [scenario definitions](../results/attacks.json) specify every switch. The [full results](../results/adversarial.csv) include AUROC and recall by class. The [noise grid](../results/frozen_limits.csv) also reports isolated threshold re-entries and whether the tested range ended before a collapse.',''])
    out.extend(['## Separate test of a monotone direct response','','The [ordered windows](order.md) use four rapid readings plus two exposure reports. The result can be negative, inconclusive or positive. A flat direct response and a retained rate can coincide. The values below are percentages of groups at N = 1,024 in the reference simulation. See [the stress suite](../results/order_stress.csv) for the calibration failures.',''])
    table(['h','A detected as drop','B inconclusive','C detected as rise','Forced A/C','A/C AUROC','Minimum pattern bound'],
       [[r['h_days'],pct(r['A_negative']),pct(r['B_middle']),pct(r['C_positive']),pct(r['ac_forced']),auc(r['ac_auc']),pct(r['simultaneous_min_lower'])] for r in read_csv('order_confirmation') if r['N']=='1024'])
    out.extend(['## Three windows with a straight drift removed','',
        'Each value below is a percentage. A drop challenges a nondecreasing direct response, a rise challenges a constant rate and the middle remains inconclusive. The [six-reading method](bracket.md) includes the exposure reports, calibration band, simultaneous limits and drift failures.',''])
    z=read_csv('bracket_confirmation')
    b=[r for r in z if r['simultaneous_min_lower'] and r['scenario']=='joint']
    table(['Calibration','N','h','A drop','B open','C rise','A/C AUROC','Worst lower bound'],
         [[('Known' if r['method']=='sign' else '0.65–0.85'),f"{int(r['N']):,}",r['h_days'],
         *[pct(r[k]) for k in ('A_negative','B_middle','C_positive')],auc(r['ac_auc']),pct(r['simultaneous_min_lower'])] for r in b])
    out.extend(['## Longer digital chart without a fast sensor','',
        'The [575-day analysis](digital.md) profiles personal trends using only memory scores and recorded inputs. The primary confirmation uses groups of 20,000. Each estimate averages 512 error draws per realized group across 100 groups. The class bound is the smallest conditional lower bound over these realized groups. It is conservative at small sizes.',''])
    table(['N','h','A/C %','AUROC','Three %','Mean AUROC','Weakest %','Class bound %'],
        [[f"{int(r['N']):,}",r['h_days'],pct(r['ac_accuracy']),auc(r['ac_auc']),pct(r['three_accuracy']),auc(r['hand_till_auc']),pct(r['worst_recall']),pct(r['max_rule_min_bound'])] for r in read_csv('digital_confirmation')])
    out.extend(['The [calendar analysis](calendar.md) studies common measurement changes, staggered starts and exact cancellation. It includes a further test of the fixed rule when the population differs from the original calibration.',''])
    out.extend(['## One calendar rule for two populations','',
        'Each decision uses 40,000 people, 575 planned daily scores and input timing. The classifier sees neither the speed nor the simulated population label. The combined challenge includes two speeds, nonlinear responses, trend changes and selective dropout. Both settings use the same 64 independent groups. Each group uses 2,048 Gaussian draws. The last column is the smallest conditional class bound over those groups.',''])
    both=read_csv('clock_confirm')
    table(['Setting','h','A/C %','AUROC','Three %','Mean AUROC','Weakest %','Class bound %'],
        [[('Reference' if r['scenario']=='reference' else 'Combined'),r['h_days'],pct(r['ac_accuracy']),auc(r['ac_auc']),pct(r['three_accuracy']),auc(r['hand_till_auc']),pct(r['worst_recall']),pct(r['min_conditional_bound'])] for r in both])
    out.extend([f"**{both[0]['all_scenarios_pass']} of 64 groups** cleared 95% for every conditional bound across both settings. The one-sided 95% lower confidence limit for the fraction of groups passing the entire check is **{pct(both[0]['group_fraction_lower'])}%**. See the [independent confirmation](../results/clock_confirm.csv) and [group-level bounds](../results/clock_bounds.csv).",''])
    publish(ROOT/'docs/scorecard.md','\n'.join(out).encode('utf-8'))
if __name__=='__main__':report()
