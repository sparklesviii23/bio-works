"""Independent check against versioned release 8 parquet groups, using aggregate summaries."""
from eqtl import equrl,footer,Slice,C,region,record,pq,pd
from common import np,PR,save
from pathlib import Path
import hashlib,io
def raw(n,first,last):
    url=equrl(15,n)
    path=C/f'QTD{n:06d}_v8_{first}_{last}.chunk'
    pf=footer(url)
    lead=lambda c:min(k for k in [c.dictionary_page_offset,c.data_page_offset] if k is not None)
    allcols=[rg.column(j) for i in range(first,last+1) for rg in [pf.metadata.row_group(i)] for j in range(rg.num_columns)]
    start=min(map(lead,allcols));end=max(lead(c)+c.total_compressed_size for c in allcols)-1
    if not path.exists():
        chunk,total=region(url,start,end)
        path.write_bytes(chunk)
    record(path,url,f'Parquet bytes {start}-{end}')
    src=Slice(end+1,start,path.read_bytes())
    pp=pq.ParquetFile(src,metadata=pf.metadata)
    d=pp.read_row_groups(list(range(first,last+1)),use_threads=False).to_pandas()
    return d
