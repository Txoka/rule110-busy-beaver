// Run from the Rule 110 repository root with Node.
// The size-10 certificates must already have been verified.
// Computed from data/ca_deep_all_10.json, blob 1178ea83780cbbbc8c370fb01f5b9d48e81ab1b4.
import { readFileSync } from "node:fs";

const H="01101001101000",T=28,EDGE=94,TABLE="01110110";
function primary(s){for(let i=1;i<=s.length;i++)if(s.length%i===0&&s.slice(0,i).repeat(s.length/i)===s)return s.slice(0,i);}
function rotate(s,i){const j=((i%s.length)+s.length)%s.length;return s.slice(j)+s.slice(0,j);}
function tape(m,edge=EDGE){const [l,c,r]=m;return rotate(l,-edge).repeat(Math.ceil(edge/l.length)).slice(0,edge)+c+r.repeat(Math.ceil(edge/r.length)).slice(0,edge);}
function canonical(row,pl,pr){
 const l=primary(row.slice(0,pl)),r=primary(row.slice(-pr));
 let begin=0;
 while(begin<row.length&&row[begin]===l[begin%l.length])begin++;
 if(begin===row.length)return [Array.from(l,(_,i)=>rotate(l,i)).sort()[0],"","uniform",0].join("|");
 let end=row.length;
 while(end>begin&&row[end-1]===r[(end-1-row.length+r.length*row.length)%r.length])end--;
 return [rotate(l,begin),row.slice(begin,end),rotate(r,end-row.length)].join('|');
}
function packed(row,c){
 const b=c>>1n,a=c>>2n,n=row.length-2;
 return (((b|c)&~(a&b&c))&((1n<<BigInt(n))-1n)).toString(2).padStart(n,"0");
}
function advance(row) {
  const x = BigInt("0b" + row);
  const a = x >> 2n;
  const b = x >> 1n;
  const width = row.length - 2;
  const mask = (1n << BigInt(width)) - 1n;
  return (((b | x) & ~(a & b & x)) & mask).toString(2).padStart(width, "0");
}

function normalizeEarly(machine, row) {
  // At generation <= 22 the outer 50 cells are still in each periodic
  // tail. The first deviation from the left periodic continuation fixes
  // the shift, and the last departure from the right tail fixes the end
  // of the center. A fully periodic row uses its least cyclic rotation.
  return canonical(row, machine[0].length, machine[2].length);
}

function collectRoots(known) {
  const prelude = 22;
  const visited = new Map();
  for (const machine of known) {
    let row = tape(machine);
    for (let t = 0; t <= prelude; t++) {
      if (row.includes(H)) throw Error("known size-10 nonhalting prefix hit");
      visited.set(normalizeEarly(machine, row), "known");
      if (t < prelude) row = advance(row);
    }
  }
  const roots = [];
  const multiplicity = [];
  let scanned = 0;
  let earlyHalts = 0;
  let matchedKnown = 0;
  let alias = 0;
  for (let word = 0; word < 2048; word++) {
    const binary = word.toString(2).padStart(11, "0");
    for (let left = 1; left < 11; left++) for (let right = left; right < 11; right++) {
      const machine = [binary.slice(0, left), binary.slice(left, right), binary.slice(right)];
      scanned++;
      let row = tape(machine);
      for (let t = 0; t <= prelude; t++) {
        if (row.includes(H)) { earlyHalts++; break; }
        const key = normalizeEarly(machine, row);
        const kind = visited.get(key);
        if (kind !== undefined) {
          if (kind === "known") matchedKnown++;
          else {
            alias++;
            multiplicity[kind]++;
          }
          break;
        }
        // Every stored size-11 reference is at generation 22, so a link
        // made at generation t <= 22 cannot increase its first halt time.
        if (t === prelude) {
          visited.set(key, roots.length);
          roots.push(machine);
          multiplicity.push(1);
        } else row = advance(row);
      }
    }
  }
  return {scanned, earlyHalts, matchedKnown, alias, roots, multiplicity};
}

function atZero([left,center,right],x){return x<0?left[(x%left.length+left.length)%left.length]:x<center.length?center[x]:right[(x-center.length)%right.length];}
function run(m,max){
 const pad=2*max+24;
 const span=2*pad+m[1].length;
 const initial=Array.from({length:span},(_,i)=>atZero(m,i-pad)).join("");
 let w=BigInt("0b"+initial),width=span,mask=(1n<<BigInt(width))-1n;
 for(let t=0;t<=max;t++){
   const row=w.toString(2).padStart(width,"0");
   const p=row.indexOf(H);
   if(p>=0)return [t,p-pad+t];
   const b=w>>1n,a=w>>2n;
   mask>>=2n;
   w=((b|w)&~(a&b&w))&mask;
   width-=2;
 }
 return null;
}

const data = JSON.parse(readFileSync("data/ca_deep_all_10.json", "utf8"));
const known = data.rows.map(row => row.machine);
if (known.length !== 1019 || new Set(known.map(m => m.join("|"))).size !== 1019) {
  throw Error("unexpected size-10 proof input");
}
const census = collectRoots(known);
const pending = [];
let maxObserved = 0;
let haltingRoots = 0;
let haltingDescriptions = census.earlyHalts;
const pendingMultiplicity = [];
for (const [index, machine] of census.roots.entries()) {
  // Linking through the prelude can move a halt up by at most 22 steps.
  const hit = run(machine, 1622);
  if (hit === null) {
    pending.push(machine);
    pendingMultiplicity.push(census.multiplicity[index]);
  }
  else {
    haltingRoots++;
    haltingDescriptions+=census.multiplicity[index];
    maxObserved = Math.max(maxObserved, hit[0]);
  }
}
const witness = ["01", "0", "00001010"];
const witnessResult = run(witness, 1099);
if (witnessResult?.[0] !== 1099) throw Error("size-11 witness mismatch");
const {roots, multiplicity, ...counts} = census;
const pendingDescriptions = pendingMultiplicity.reduce((a, b) => a + b, 0);
if (haltingDescriptions + pendingDescriptions + counts.matchedKnown !== counts.scanned) {
  throw Error("partition does not cover enumeration");
}
console.log(JSON.stringify({...counts, roots: roots.length, haltingRoots, haltingDescriptions,
  maxObserved, witness, witnessResult, pendingDescriptions, pending, pendingMultiplicity}, null, 2));

