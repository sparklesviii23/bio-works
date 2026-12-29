"""Recompute PS masking comparisons, checking the source archive and graph scales."""
from argparse import ArgumentParser
import csv
from hashlib import sha256
from io import BytesIO, StringIO
from pathlib import Path
import re
from statistics import mean, median
from urllib.request import urlopen
from xml.etree import ElementTree as ET
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parent
SOURCES = ROOT / 'sources'
AWS = 'https://pmc-oa-opendata.s3.amazonaws.com/'
FILES = {
    'EMBJ-39-e105380-s003.xlsx': '47dee90ce29ad106c3557bdc15643a174c5747d7103e6ca0b59e5ebec80850df',
    'EMBJ-39-e105380-s009.zip': '1e6bf97e54a7052a7bb8b3787f0fbdc10ff9899247c13d26a6017ebe913e477d',
    'PMC9195048.1.pdf': '130f32f1374a36788caaf71ef1b902b72c97b30affc38cbf7a947a023954a0d3',
}
OBS = '[OBSERVED NEURON/PRECLINICAL]'
INF = '[INFERRED BOUND]'
# Columns listed in biological order here, not necessarily workbook order.
# Numeric rows verified from both original workbooks. A missing row is an error.
# panel, metric, letters, first row, expected entries, groups, cells per legend
ARMS = ('neurons_AnnV', 'WT', 'WT_AnnV')
KO = ('neurons_AnnV', 'Trem2_KO', 'Trem2_KO_AnnV')
PURE = ('neurons', 'neurons_AnnV')
MEASURES = [
    ('2A', 'total_per_um', 'ABC', 4, (47, 35, 44), ARMS, (25, 19, 18)),
    ('2A', 'mushroom_per_um', 'EFG', 4, (47, 35, 44), ARMS, (25, 19, 18)),
    ('2B', 'mEPSC_Hz', 'LJK', 3, (16, 18, 15), ARMS, (16, 18, 15)),
    ('2C', 'total_per_um', 'OPQ', 4, (64, 40, 17), KO, (8, 8, 7)),
    ('2C', 'mushroom_per_um', 'STU', 4, (47, 17, 17), KO, ('', '', '')),
    ('2D', 'mEPSC_Hz', 'XYZ', 3, (20, 12, 15), KO, (20, 12, 15)),
    ('EV1D', 'total_per_um', 'WX', 4, (29, 18), PURE, ('', '')),
    ('EV1D', 'mEPSC_Hz', 'TU', 4, (19, 29), PURE, ('', '')),
]


def checked(name, fetch=False):
    if fetch:
        folder = 'PMC9195048.1/' if name.endswith('.pdf') else 'PMC7429741.1/'
        with urlopen(AWS + folder + name, timeout=60) as response:
            data = response.read()
    else:
        data = (SOURCES / name).read_bytes()
    if sha256(data).hexdigest() != FILES[name]:
        raise ValueError(f'Unexpected SHA-256 for {name}')
    return data


def download():
    # Keep original archives, discard the PDF after checking its identity.
    SOURCES.mkdir(exist_ok=True)
    for name in FILES:
        data = checked(name, fetch=True)
        if not name.endswith('.pdf'):
            (SOURCES / name).write_bytes(data)


def read_xlsx(contents, sheet):
    with ZipFile(BytesIO(contents)) as xlsx:
        names = ET.fromstring(xlsx.read('xl/workbook.xml')).findall('.//{*}sheet')
        if names[0].get('name') != sheet:
            raise ValueError(sheet)
        xml = ET.fromstring(xlsx.read('xl/worksheets/sheet1.xml'))
        cells = {}
        for cell in xml.iterfind('.//{*}c'):
            v = cell.findtext('{*}v')
            if v and cell.get('t', 'n') == 'n':
                if cell.find('{*}f') is not None:
                    raise ValueError('Formula in expected numeric source')
                cells[cell.get('r')] = float(v)
        return cells


def culture():
    fig = read_xlsx(checked('EMBJ-39-e105380-s003.xlsx'), 'Fig2')
    with ZipFile(BytesIO(checked('EMBJ-39-e105380-s009.zip'))) as archive:
        ev = read_xlsx(archive.read(
            'EV_Figure_Source_Data/EMBOJ-2020-105380R1-Figure_EV1_Source_Data-sd.xlsx'
        ), 'EV1')
    groups = []
    values = {}
    for panel, metric, cols, start, counts, arms, cells in MEASURES:
        sheet = 'EV1' if panel == 'EV1D' else 'Fig2'
        book = ev if sheet == 'EV1' else fig
        for col, n, arm, ncell in zip(cols, counts, arms, cells, strict=True):
            keys = [f'{col}{i}' for i in range(start, start + n)]
            if set(keys) != {k for k in book if re.fullmatch(col + r'\d+', k)}:
                raise ValueError(f'Changed counts in {sheet} column {col}')
            x = [book[k] for k in keys]
            values[sheet, col] = x
            groups.append(dict(evidence=OBS, panel=panel, metric=metric, arm=arm,
                               source=f'{sheet}!{keys[0]}:{keys[-1]}', n_entries=n,
                               cells_in_legend=ncell, mean=mean(x), median=median(x)))
    return values, groups


def bounds(x, k, balanced=False):
    """Extrema of the equally weighted mean of k nonempty groups of these entries."""
    n = len(x)
    if not 1 <= k <= n:
        raise ValueError('Infeasible cluster count')
    q, r = divmod(n, k)
    sizes = [q] * (k - r) + [q + 1] * r if balanced else [1] * (k - 1) + [n-k+1]
    weights = [1 / size for size in sizes for _ in range(size)]
    return tuple(sum(w * v for w, v in zip(weights, sorted(x, reverse=rev))) / k
                 for rev in (False, True))


def contrasts(v):
    rows = []
    for panel, metric, cols, _, _, arms, cells in MEASURES:
        sheet = 'EV1' if panel == 'EV1D' else 'Fig2'
        x, y = (v[sheet, c] for c in cols[-2:])  # unmasked, pre-masked
        masked, unmasked = mean(y), mean(x)
        row = dict(evidence=OBS, panel=panel, metric=metric, arm=arms[-2],
                   unmasked=unmasked, masked=masked, masked_minus_unmasked=masked-unmasked,
                   relative_percent=100 * (masked/unmasked-1), median_difference=median(y)-median(x))
        rows.append(row)
    sensitivity = []
    for panel, metric, cols, _, _, arms, cells in MEASURES:
        if panel == 'EV1D' or (panel == '2C' and metric == 'mushroom_per_um'):
            continue
        x, y = (v['Fig2', c] for c in cols[-2:])
        is_frequency = metric == 'mEPSC_Hz'
        a, b = (3, 3) if is_frequency else cells[-2:]
        for balanced in (True, False):
            xlow, xhigh = bounds(x, a, balanced)
            ylow, yhigh = bounds(y, b, balanced)
            sensitivity.append(dict(evidence=INF, panel=panel, metric=metric,
                                    unit='hypothetical_experiment' if is_frequency else 'cell',
                                    units_unmasked=a, units_masked=b,
                                    sizes='balanced' if balanced else 'arbitrary_nonempty',
                                    delta_low=ylow-xhigh, delta_high=yhigh-xlow))
    return rows, sensitivity


def digitized():
    with (SOURCES / 'kurematsu_points.csv').open(encoding='utf-8', newline='') as fp:
        points = list(csv.DictReader(fp))
    rows = []
    for d in points:
        def read_y(y):
            y0, y1 = float(d['y0_px']), float(d['y1_px'])
            v0, v1 = float(d['value0']), float(d['value1'])
            return v0 + (y - y0) * (v1 - v0) / (y1 - y0)
        e, m = (read_y(float(d[arm + '_y_px'])) for arm in ['EPT', 'D89E'])
        rows.append(dict(evidence=OBS, panel=d['panel'], metric=d['metric'], EPT=e, D89E=m,
                         difference=m-e, max_delta_shift_3px=abs(read_y(6)-read_y(0))))
    # The denominator in Figure 6 is the union over two visits.
    for p in ('6D', '6G'):
        data = {r['metric']: r for r in rows if r['panel'] == p}
        def retention(arm, direction=0):
            a, lost = data['added_pct_union'], data['lost_pct_union']
            add = a[arm] + direction*a['max_delta_shift_3px']/2
            loss = lost[arm] + direction*lost['max_delta_shift_3px']/2
            return 100 * (1 - loss/(100 - add))
        e, m = retention('EPT'), retention('D89E')
        shift = max(abs(retention('D89E', z) - retention('EPT', -z) - (m-e)) for z in (-1, 1))
        rows.append(dict(evidence=INF, panel=p, metric='retention_ratio_of_means_pct',
                         EPT=e, D89E=m, difference=m-e, max_delta_shift_3px=shift))
    return rows


def outputs():
    values, groups = culture()
    obs, sensitivity = contrasts(values)
    return {'groups.csv': groups, 'comparisons.csv': obs,
            'clustering.csv': sensitivity, 'figure_readings.csv': digitized()}


def as_csv(rows):
    buf = StringIO()
    writer = csv.DictWriter(buf, list(rows[0]), lineterminator='\n')
    writer.writeheader()
    for row in rows:
        writer.writerow({k: f'{x:.8f}' if isinstance(x, float) else x for k,x in row.items()})
    return buf.getvalue()


if __name__ == '__main__':
    parser = ArgumentParser()
    parser.add_argument('--fetch', action='store_true', help='Verify PMC files and refresh the source workbooks')
    if parser.parse_args().fetch:
        download()
    for filename, rows in outputs().items():
        (ROOT / filename).write_text(as_csv(rows), encoding='utf-8')
