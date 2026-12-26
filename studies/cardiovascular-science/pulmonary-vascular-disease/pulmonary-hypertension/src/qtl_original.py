"""Verify the exact source records and the release of the original eQTL Catalogue data."""
from common import np,pd,PR,save
from regional import C,record,region,blocks
from qtlcheck import primaryrows
import gzip,io,struct,hashlib
a=PR/'p3/data'
def index(q):
    with gzip.open(a/f'q{q}.tbi','rb') as f:
        assert f.read(4)==b'TBI\x01'
        count,fmt,col,start,end,meta,skip,size=struct.unpack('<8i',f.read(32))
        assert start==end==3 and col==2
        keys=f.read(size).strip(b'\x00').decode().split('\x00')
        assert len(keys)==count
        out={}
        def num():return int.from_bytes(f.read(4),'little')
        for k in keys:
            for i in range(num()):
                num();f.read(16*num())
            n=num();out[int(k) if k.isdigit() else k]=np.frombuffer(f.read(8*n),dtype='<u8')>>16
        return out
def fetch(q,gene):
    tab=pd.read_table(a/'pan'/f'q{q}_{gene}.tsv.gz')
    chrom=int(tab.chrom.iloc[0]);positions=index(q)[chrom]
    first=(tab.pos.min()>>14)-1;last=(tab.pos.max()>>14)+3
    left=int(positions[first]);right=int(positions[last])+65535
    assert 0<right-left<120000000,(left,right)
    url=f'https://ftp.ebi.ac.uk/pub/databases/spot/eQTL/sumstats/QTS000015/QTD{q:06d}/QTD{q:06d}.all.tsv.gz'
    name=C/f'original_{q}_{gene}.bgz'
    if not name.exists():
        chunk,_=region(url,left,right)
        assert len(chunk)==right-left+1
        name.write_bytes(chunk)
    record(name,url,f'BGZF bytes {left}-{right} for source verification')
    data=b"".join(blocks(name.read_bytes())).splitlines()[1:-1]
    sel=tab.gene.iloc[0].encode()+b'\t'
    rows=[r for r in data if r.startswith(sel)]
    x=pd.read_table(io.BytesIO(b'\n'.join(rows)),header=None)
    assert x.shape[1]>=13
    z=x.iloc[:,:11].copy()
    z.columns=tab.columns
    key=z.pos.between(tab.pos.min(),tab.pos.max())
    z=z[key].reset_index(drop=True)
    pd.testing.assert_frame_equal(z,tab,check_dtype=False,check_exact=True)
    return dict(gene=gene,dataset=q,matched=len(z),bytes=right-left+1,range_hash=hashlib.sha256(name.read_bytes()).hexdigest(),median_an=x.loc[key,13].median() if x.shape[1]>13 else None,columns=x.shape[1])
if __name__=='__main__':
    rows=[]
    for z in primaryrows().itertuples():
        result=fetch(271 if z.tissue=='Lung' else 131,z.gene)
        rows.append(result)
        print(z.gene,result['matched'],result['bytes'],flush=True)
    save(rows,'qtl_original')
