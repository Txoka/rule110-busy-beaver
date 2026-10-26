#!/usr/bin/env python3
"""Extract and check Cook's standard block seam shifts directly from his PDF.
Needs Pillow and Poppler. Time runs upwards in these source diagrams.
"""
import hashlib,json,subprocess,tempfile
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parent

def main():
    pdf=ROOT/'cook2009.pdf'
    assert hashlib.sha256(pdf.read_bytes()).hexdigest()=='1a0688c4231bd905a60ebdf42bdd719878db2d2533cccf9980ce81742b5fa1e2'
    rows={};starts={};shifts={}
    with tempfile.TemporaryDirectory() as folder:
        subprocess.run(['pdfimages','-f','5','-l','6','-png',str(pdf),str(Path(folder)/'block')],check=True)
        paths=sorted(Path(folder).glob('block-*.png'));assert len(paths)==12
        for name,path in zip('ABCDEFGHIJKL',paths):
            im=Image.open(path);p=im.load();w,h=im.size
            rr=[];xx=[]
            for y in range(h):
                cells=[(x,p[x,y]) for x in range(w) if p[x,y] in (0,255)]
                rr.append(''.join('1' if v==0 else '0' for x,v in cells));xx.append(cells[0][0])
            rows[name]=rr;starts[name]=xx
            if name not in 'DEFGHIJKL':continue
            left=set();right=set()
            for y in range(1,h-1):
                for x in range(1,w-1):
                    if p[x,y] in (0,255) and p[x,y-1]==p[x,y+1]==128:
                        if p[x-1,y]==128:left.add(y%30)
                        if p[x+1,y]==128:right.add(y%30)
            assert left=={7} and len(right)==1
            shifts[name]=(8-next(iter(right)))%30
            assert all(rr[y]==rr[y%30] for y in range(h))
            assert all(xx[y+30]-xx[y]==8 for y in range(h-30))
    # Join a right edge to the next left edge. The *previous* block's shift
    # determines the next block's row phase. Check every possible pair/phase.
    checks=0
    for a in shifts:
        for b in shifts:
            for phase in range(30):
                ss=[];xs=[]
                for t in (0,1):
                    u=phase-t;v=u+shifts[a]
                    ss.append(rows[a][u%30]+rows[b][v%30])
                    xs.append(starts[a][u%30]+8*(u//30))
                lo=max(xs[0]+1,xs[1]);hi=min(xs[0]+len(ss[0])-1,xs[1]+len(ss[1]))
                for p in range(lo,hi):
                    j=p-xs[0];aa,bb,cc=map(int,ss[0][j-1:j+2])
                    assert str((110>>(4*aa+2*bb+cc))&1)==ss[1][p-xs[1]],(a,b,phase,p)
                checks+=1
    assert checks==2430
    data={'seam_phase_shifts_mod_30':shifts,'pair_phase_checks':checks,
          'standard_block_max_widths':{k:max(map(len,rows[k])) for k in shifts}}
    (ROOT/'seam_certificate.json').write_text(json.dumps(data,indent=2)+'\n')
    print(json.dumps(data,indent=2))
if __name__=='__main__':main()
