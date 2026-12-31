"""Run all arithmetic certificates with the current Python interpreter and standard library."""
from pathlib import Path
import subprocess
import sys
if not __debug__:
    raise RuntimeError('Assertions required')
for script in ('verify.py','independence.py','marginal.py','contact.py','fullset.py','tables.py','squares.py'):
    subprocess.run([sys.executable,'-B',str(Path(__file__).with_name(script))],check=True)
print('All certificate checks passed.')
