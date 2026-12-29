"""Optional refresh of four public summary tables. Requires openpyxl."""
from io import BytesIO
from pathlib import Path
import subprocess
import pandas as pd
import openpyxl

ROOT=Path(__file__).resolve().parent
URL='https://pmc-oa-opendata.s3.amazonaws.com/PMC13344984.1/media-1.xlsx'
MOUSE='[OBSERVED MOUSE/FLY EXPERIMENT]'
HUMAN='[OBSERVED HUMAN SINGLE-CELL/TISSUE]'

def extract(raw):
    book=openpyxl.load_workbook(BytesIO(raw),read_only=True,data_only=True)
    for num,name,columns,labels in [
        (8,'screen',[0,1,7,8,9],'gene fold p q significant'),
        (9,'mouse',[0,1,2,3,4,5,6],'gene M43 M44 M45 M46 M47 M48'),
        (12,'spatial',[0,2,3,5,11,15],'system stack unit target pre post'),
        (13,'annexin',[0,2,3,5,10,14,18],'system stack unit direction marker solo together')]:
        rows=book['Supp Table '+str(num)].values
        t=pd.DataFrame(rows,columns=next(rows)).iloc[:,columns].copy()
        t=t.dropna(how='all').copy()
        t.columns=labels.split()
        if num==13:
            t=t[t.marker=='ANX'].copy()
            # Preserve the missing source field in exactly the seven unmarked rows.
            assert t.system.isna().sum()==7 and t[t.system.isna()].direction.str.contains('FLAG').all()
        if num in [12,13]:
            t['evidence']=t.system.map({'Coculture':HUMAN,'Mouse':MOUSE}).fillna(MOUSE)
        else:
            t['evidence']=MOUSE
        t.to_csv(ROOT/'data'/('shroff_'+name+'.csv'),index=False,float_format='%.11g')
if __name__=='__main__':
    extract(subprocess.check_output(['curl','-fsSL','--retry','3',URL]))
