"""Build a self-contained HTML reading copy with Pandoc and two local figures."""
import base64
import subprocess
import re
from figure import chart,calculator,ROOT

style = """
*{box-sizing:border-box}
body{margin:0 auto;padding:46px 30px 85px;max-width:870px;background:white;color:#1c3446;
font:18px/1.65 Georgia,'Times New Roman',serif}
body:before{display:block;content:'HEMATOLOGY     /     RESEARCH NOTE';padding-top:12px;
border-top:5px solid #00776e;color:#00776e;font:700 12px system-ui;letter-spacing:1.6px}
header{margin-bottom:30px;border-bottom:1px solid #bbcece;padding-bottom:24px}
h1,h2,h3,th,.subtitle,.date,figcaption,.calc,.equation{font-family:system-ui,sans-serif}
h1{font-size:clamp(34px,6.2vw,55px);line-height:1.05;letter-spacing:-.043em;margin:24px 0 15px}
.subtitle{margin:0 0 12px;font-size:21px;line-height:1.35;color:#476174}
.date,figcaption{font-size:14px;color:#496371;margin:6px 0}
h2{font-size:29px;letter-spacing:-.028em;line-height:1.17;margin:2.1em 0 .45em;
border-top:1px solid #c8d8dc;padding-top:21px}
h3{font-size:22px;margin:1.45em 0 .25em}
p{margin:.85em 0}
a{color:#006e69;text-underline-offset:3px}
a:hover{color:#9e3f22}
figure{margin:26px 0 15px}
img{max-width:100%;height:auto;display:block;margin:auto}
figcaption{line-height:1.45}
table{width:100%;border-collapse:collapse;font:15px/1.38 system-ui,sans-serif;
font-variant-numeric:tabular-nums;margin:24px 0;letter-spacing:-.012em}
col{width:auto!important}
th,td{padding:10px 9px;border-bottom:1px solid #dde6e7;vertical-align:top}
th{background:#e8f2f1;color:#125a55;font-size:14px}
td:first-child{font-weight:550}
.equation{padding:14px;background:#eff5f5;color:#005c56;text-align:center;
font-weight:600;line-height:1.5;margin:1.2em 0}
.calc{background:#f2f7f6;padding:23px;border:1px solid #cee0db;border-radius:6px;
font-size:15px;line-height:1.45;break-inside:avoid}
label{font-weight:650;font-size:17px}
input[type=range]{accent-color:#00776e;width:100%;margin:16px 0 4px;cursor:pointer}
.scale,.estimate{display:flex;justify-content:space-between;gap:12px}
.scale{font-size:13px;color:#526b76}
.scale span:last-child{text-align:right}
.estimate{margin-top:18px;border-block:1px solid #d5e4e0;padding:16px 0}
.estimate div{width:50%}
.estimate strong{font:700 34px/1.2 system-ui;color:#006e69}
@media(max-width:620px){
body{font-size:17px;padding:24px 16px}
h2{font-size:24px}
.subtitle{font-size:18px}
th,td{padding:7px 4px;font-size:12px;overflow-wrap:anywhere}
.calc{padding:14px}.estimate strong{font-size:28px}
}
@media print{body{padding:0;max-width:none;font-size:11pt}table,figure,.equation{break-inside:avoid}
h1,h2,h3{break-after:avoid}.scale,input{display:none}a{color:inherit}}
"""


if __name__=='__main__':
    chart()
    calculator()
    html=subprocess.check_output(['pandoc','REPORT.md','-s','-f','markdown','-t','html5','--wrap=none'],
                                 cwd=ROOT,text=True)
    html=re.sub('<style>.*?</style>','<style>'+style+'</style>',html,flags=re.S)
    assert '<!-- CALCULATOR -->' in html
    html=html.replace('<!-- CALCULATOR -->',(ROOT/'work'/'calculator.html').read_text())
    for name in ['incidence','matched']:
        img='results/'+name+'.png'
        img64=base64.b64encode((ROOT/img).read_bytes()).decode()
        html=html.replace('src="'+img+'"','src="data:image/png;base64,'+img64+'"')
    assert html.count('src="data:image/png;base64,')==2
    assert 'id="q"' in html and 'RATIOS' not in html and 'color:#00776e' in html
    (ROOT/'AML-latency.html').write_text(html)
