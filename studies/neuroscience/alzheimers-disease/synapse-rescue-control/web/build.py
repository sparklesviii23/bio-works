"""Package the offline single-contact viewer. Run from the project directory."""
import errno
import json
from time import sleep
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
LABEL = '[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]'


def render():
    records = json.loads((ROOT / 'example.json').read_text())
    assert records and all(r['rows'] and r['fate'] in (1, 2, 3) for r in records)
    template = (HERE / 'index.html').read_text()
    for key, value in {
        'STYLE': (HERE / 'main.css').read_text(),
        'LABEL': LABEL,
        'SPINE': (HERE / 'spine.svg').read_text(),
        'MODEL': (ROOT / 'model.js').read_text(),
        'EXAMPLES': json.dumps(records, separators=(',', ':'), allow_nan=False).replace('<', '\\u003c'),
        'LAB': (HERE / 'lab.js').read_text(),
    }.items():
        assert f'%%{key}%%' in template
        template = template.replace(f'%%{key}%%', value)
    assert '%%' not in template
    assert 'http://' not in template and 'https://' not in template
    return template


def publish(path, text):
    """Keep the last working page if disk space runs low during a rebuild."""
    encoded = text.encode('utf-8')
    if path.exists() and path.read_bytes() == encoded:
        return
    temp = HERE / (path.name + '.pending')
    for attempt in range(60):
        try:
            temp.write_bytes(encoded)
            assert temp.read_bytes() == encoded
            temp.replace(path)
            return
        except OSError as exc:
            if exc.errno != errno.ENOSPC or attempt == 59:
                raise
            sleep(.5)


if __name__ == '__main__':
    data = render()
    publish(ROOT / 'explore.html', data)
    print(LABEL, 'Offline viewer built.', len(data), 'characters.')
