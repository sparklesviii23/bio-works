"""Optional online retrieval of the UniProt and PDB coordinate extracts."""
from pathlib import Path
import subprocess
import pandas as pd

ROOT=Path(__file__).resolve().parent
DATA=ROOT/'data'
BIO='[OBSERVED BIOCHEMISTRY/STRUCTURE]'

def get(url):
    return subprocess.check_output(['curl','-fsSL','--retry','3',url]).decode('ascii')

def write(sequence_files,structure_files):
    DATA.mkdir(exist_ok=True)
    sequences=[]
    for n,(code,raw) in enumerate(sequence_files):
        assert code in raw.splitlines()[0]
        seq=''.join(raw.splitlines()[1:])
        assert len(seq)==383+29*n
        sequences.append(dict(form=f'{n}N4R',accession=code,sequence=seq,evidence=BIO))
    pd.DataFrame(sequences).to_csv(DATA/'tau.csv',index=False)
    atoms=[]
    for pdb,raw in structure_files:
        for record in raw.splitlines():
            if not record.startswith('ATOM  ') or record[16] not in ' A' or record[76:78].strip()=='H':
                continue
            chain=record[21]
            number=int(record[22:26])
            is_tau=chain=={'9GHK':'Q','8KDX':'B'}[pdb]
            if is_tau and pdb=='9GHK':
                number+=210
            atoms.append(dict(pdb=pdb,chain=chain,protein='tau' if is_tau else 'Fyn',
                residue=number,name=record[17:20],atom=record[12:16].strip(),x=float(record[30:38]),
                y=float(record[38:46]),z=float(record[46:54]),evidence=BIO))
    pd.DataFrame(atoms).to_csv(DATA/'atoms.csv.gz',index=False,compression={'method':'gzip','mtime':0})

if __name__=='__main__':
    write([(p,get('https://rest.uniprot.org/uniprotkb/'+p+'.fasta')) for p in ['P10636-6','P10636-7','P10636-8']],
          [(p,get('https://files.rcsb.org/download/'+p+'.pdb')) for p in ['8KDX','9GHK']])
