#!/usr/bin/env python3
"""Re-extract the block width certificate from Cook's original PDF.
Needs Poppler pdfimages and Pillow. Run before bound.py to recheck source data.
"""
import hashlib,json,subprocess,tempfile
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parent
pdf=ROOT/'cook2009.pdf'
assert hashlib.sha256(pdf.read_bytes()).hexdigest()=='1a0688c4231bd905a60ebdf42bdd719878db2d2533cccf9980ce81742b5fa1e2'
out={}
with tempfile.TemporaryDirectory() as folder:
    prefix=Path(folder)/'block'
    subprocess.run(['pdfimages','-f','5','-l','6','-png',str(pdf),str(prefix)],check=True)
    paths=sorted(Path(folder).glob('block-*.png'));assert len(paths)==12
    for name,path in zip('ABCDEFGHIJKL',paths):
        im=Image.open(path)
        pixels=[list(im.crop((0,y,im.width,y+1)).get_flattened_data()) for y in range(im.height)]
        assert set(v for row in pixels for v in row)<={0,128,179,255}
        rows=[''.join('1' if v==0 else '0' for v in row if v in (0,255)) for row in pixels]
        period=3 if name in 'AB' else 30
        if name!='C':assert all(rows[y]==rows[y%period] for y in range(len(rows)))
        out[name]={'maximum_row_bits':max(map(len,rows)),
            'period_rows':None if name=='C' else period,'raster_width':im.width,
            'raster_height':im.height,'row_lengths':[len(row) for row in rows[:period]],
            'raster_sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
(ROOT/'block_bounds.json').write_text(json.dumps(out,indent=2)+'\n')
print({k:v['maximum_row_bits'] for k,v in out.items()})
