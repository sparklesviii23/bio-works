"""Empirical replay. Redirect stdout to a CSV. Python 3, C++17."""
from pathlib import Path
import tempfile,subprocess
h={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,14:510,16:530,18:550,20:570,25:610,30:630}
def hp(n):
    k=max(i for i in h if i<=n)
    return h[k]+((n**2606//k**2606).bit_length()-1)//25
with tempfile.TemporaryDirectory() as d:
    exe=Path(d)/'rate'
    subprocess.run(['c++','-O3','-std=c++17',str(Path(__file__).with_suffix('.cpp')),'-o',exe],check=True)
    subprocess.run([exe],input=' '.join(str(hp(i)) for i in range(3,2049)),text=True,check=True)
