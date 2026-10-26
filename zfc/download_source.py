#!/usr/bin/env python3
import hashlib,urllib.request
from pathlib import Path
p=Path(__file__).resolve().parent/'cook2009.pdf'
if not p.exists():
    raw=urllib.request.urlopen('https://arxiv.org/pdf/0906.3248',timeout=60).read()
    assert hashlib.sha256(raw).hexdigest()=='1a0688c4231bd905a60ebdf42bdd719878db2d2533cccf9980ce81742b5fa1e2','Source PDF changed; audit before use'
    p.write_bytes(raw)
assert hashlib.sha256(p.read_bytes()).hexdigest()=='1a0688c4231bd905a60ebdf42bdd719878db2d2533cccf9980ce81742b5fa1e2'
print('Pinned Cook PDF verified:',p)
