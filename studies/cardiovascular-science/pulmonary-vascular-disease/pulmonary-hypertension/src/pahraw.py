"""Download unharmonized build-37 PAH summary statistics with catalog checksum."""
import base64
from gtexdata import acquire
from regional import C
url='https://ftp.ebi.ac.uk/pub/databases/gwas/summary_statistics/GCST007001-GCST008000/GCST007228/GCST007228_buildGRCh37.tsv'
def get():
    md5=bytes.fromhex('979f5448d4c6fbded04fc4b85297e064')
    return acquire(url,1667030222,base64.b64encode(md5).decode(),root=C)
if __name__=='__main__':get()
