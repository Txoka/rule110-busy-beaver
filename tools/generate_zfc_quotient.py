import sys,json
from pathlib import Path
root=Path(__file__).resolve().parents[1];sys.path.insert(0,str(root/'zfc'))
from bound import tag_rules,read_table
raw=tag_rules(read_table(),215);data=json.loads((root/'zfc/reduced_tag.json').read_text());hm={tuple(s):q for s,q in data['original_to_quotient']};symbols=sorted(hm);ids={s:i for i,s in enumerate(symbols)}
def arr(xs):return '#['+','.join(xs)+']'
def ls(xs):return '['+','.join(map(str,xs))+']'
lines=['import Rule110.TagQuotient','set_option maxRecDepth 1000000','set_option maxHeartbeats 0','namespace Rule110.ZFCQuotient']
def paged(name,typ,items,default):
 for j,start in enumerate(range(0,len(items),64)):lines.append(f'noncomputable def {name}Page{j} : Array ({typ}) := '+arr(items[start:start+64]))
 lines.append(f'noncomputable def {name} (i : Nat) : {typ} := match i / 64 with')
 for j in range((len(items)+63)//64):lines.append(f'  | {j} => {name}Page{j}.getD (i%64) {default}')
 lines.append(f'  | _ => {default}')
paged('source','List Nat',[ls(ids[y] for y in raw[x]) for x in symbols],'[]')
paged('classes','Nat',[str(hm[x]) for x in symbols],'0')
paged('quotient','List Nat',[ls(rhs) for rhs in data['productions'][:2304]],'[]')
lines += ['noncomputable def h (x : Fin 3270) : Nat := classes x.val',
 'noncomputable def p (x : Fin 3270) : List (Fin 3270) := (source x.val).map (Fin.ofNat 3270)',
 'noncomputable def q (x : Nat) : List Nat := quotient x',
 'theorem hom : ∀ x : Fin 3270, (p x).map h = q (h x) := by decide +kernel',
 'theorem class_range : ∀ x : Fin 3270, h x < 2304 := by decide +kernel',
 'theorem output_symbols : ((List.range 2304).map (fun i => (q i).length)).sum = 15701 := by decide +kernel',
 'theorem quotient_preserves_run (w : List (Fin 3270)) (n : Nat) : (Tag.run 4 p n w).map h = Tag.run 4 q n (w.map h) := Tag.map_run h 4 p q hom w n',
 'theorem quotient_preserves_halting (w : List (Fin 3270)) (n : Nat) : (Tag.run 4 p n w).length < 4 ↔ (Tag.run 4 q n (w.map h)).length < 4 := Tag.halting_preserved h 4 p q hom w n',
 '#print axioms hom','#print axioms quotient_preserves_halting','end Rule110.ZFCQuotient']
(root/'lean/Rule110/ZFCQuotient.lean').write_text('\n'.join(lines)+'\n')
