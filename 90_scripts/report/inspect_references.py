"""Read-only local references, render every PDF page into review contact sheets."""

# Resolve shared tooling by repository role when this file is invoked directly.
import sys as _sys
from pathlib import Path as _Path
_repo = next(p for p in _Path(__file__).resolve().parents if (p / '04_rtl').is_dir())
for _role in ('program', 'simulation', 'scenarios', 'verification', 'analysis', 'fpga'):
    _sys.path.insert(0, str(_repo / '90_scripts' / _role))
from pathlib import Path
import subprocess, zipfile, xml.etree.ElementTree as ET, hashlib, json
from PIL import Image, ImageDraw
ROOT=_repo
SRC=Path('D:/Data/AI-Workspace/CODEX_final_project_kit/references')
OUT=ROOT/'99_build/final_project/references'
OUT.mkdir(parents=True,exist_ok=True)
records=[]
for p in sorted(SRC.iterdir()):
    rec={'file':p.name,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size}
    if p.suffix=='.pdf':
        dest=OUT/p.stem;dest.mkdir(exist_ok=True)
        subprocess.run(['pdftotext','-layout',str(p),str(OUT/(p.stem+'.txt'))],check=True)
        subprocess.run(['pdftoppm','-scale-to','800','-png',str(p),str(dest/'page')],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.PIPE)
        pages=sorted(dest.glob('page-*.png'));rec['pages']=len(pages)
        for start in range(0,len(pages),8):
            canvas=Image.new('RGB',(1600,4*480),'#dddddd');d=ImageDraw.Draw(canvas)
            for j,page in enumerate(pages[start:start+8]):
                im=Image.open(page);im.thumbnail((800,450));x=(j%2)*800;y=(j//2)*480
                canvas.paste(im,(x,y+25));d.text((x+5,y+5),page.name,fill='black')
            canvas.save(dest/f'contact-{start//8+1}.png')
    elif p.suffix=='.docx':
        with zipfile.ZipFile(p) as z:
            x=ET.fromstring(z.read('word/document.xml'));ns={'w':'http://schemas.openxmlformats.org/wordprocessingml/2006/main'}
            lines=[''.join(e.itertext()) for e in x.findall('.//w:p',ns)]
            # Only native w:t nodes avoid duplicated nested text.
            lines=[''.join(t.text or '' for t in e.findall('.//w:t',ns)) for e in x.findall('.//w:p',ns)]
            (OUT/'report_template.txt').write_text('\n'.join(lines),encoding='utf-8')
            rec['paragraphs']=len(lines)
    records.append(rec)
(OUT/'inventory.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(records,ensure_ascii=False,indent=2))
