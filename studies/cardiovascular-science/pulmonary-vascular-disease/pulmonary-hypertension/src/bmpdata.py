"""Download published, non-clinical pathway measurements. No third-party code is run."""
import io,zipfile,struct,hashlib
from pathlib import Path
from regional import region,record
from geo import grab
D=Path('cache/bmp');D.mkdir(exist_ok=True,parents=True)
base='https://pmc-oa-opendata.s3.amazonaws.com/'
def phospho():
    return grab(base+'PMC10910747.1/12964_2024_1486_MOESM1_ESM.zip')
def combo():
    return grab(base+'PMC9127470.1/NIHMS1799293-supplement-2.xlsx')
def shear():
    return grab(base+'PMC10854672.1/cells-13-00285-s001.zip')

class RemoteZip(io.RawIOBase):
    def __init__(self,url,size):
        self.url=url;self.size=size;self.pos=0;self.part=b'';self.start=size;self.end=size
    def readable(self):return True
    def seekable(self):return True
    def tell(self):return self.pos
    def seek(self,offset,whence=0):
        self.pos=[0,self.pos,self.size][whence]+offset
        assert self.pos>=0
        return self.pos
    def read(self,n=-1):
        if self.pos>=self.size or n==0:return b''
        end=self.size if n<0 else min(self.pos+n,self.size)
        if self.pos<self.start or end>self.end:
            self.start=max(0,self.pos-8388608) if self.pos>self.size-8388608 else self.pos
            self.end=min(self.size,max(end,self.start+1024*512))
            self.part,size=region(self.url,self.start,self.end-1)
            assert size==self.size
        s=self.part[self.pos-self.start:end-self.start]
        assert len(s)==end-self.pos
        self.pos=end;return s

url='https://data.caltech.edu/api/records/4ry4k-5gf89/files/equivalence_paper_analysis.zip/content'
def archive():
    return zipfile.ZipFile(RemoteZip(url,760723899))
def getfile(f):
    dst=D/Path(f).name
    if not dst.exists():
        with archive() as z:
            candidates=[m for m in z.namelist() if m.endswith('/'+f) and '__MACOSX' not in m]
            assert len(candidates)==1,candidates
            data=z.read(candidates[0])
            dst.write_bytes(data)
    record(dst,url,'CaltechDATA ZIP member '+f+' with CRC verification')
    return dst
