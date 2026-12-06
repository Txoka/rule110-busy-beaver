import {gunzipSync} from "node:zlib";
import {readFileSync,readdirSync} from "node:fs";
const H="01101001101000",T="01110110";
function req(b,m) {if(!b)throw Error(m)}
const mod=(a,n)=>(a%n+n)%n;
const read=p=>JSON.parse(readFileSync(p,"utf8"));
const key=m=>m.join("|");
const deepRows=read("data/ca_deep_all_10.json").rows;
const oldOpen=new Set(deepRows.map(r=>key(r.machine)));
req(oldOpen.size===1019&&deepRows.length===1019&&deepRows.every(r=>r.kind==="unresolved"&&r.machine.join("").length===10),"incorrect frontier");
const links=read("size10-cross-time.json").edges;
const initial=read("size10-reuse.json").newlyCoveredDescriptions.map(key);
const verified=[];
function audit(data) {
 const {width:K,period:P,entries}=data;
 const [{machine:m,time,phase}]=entries;
 req(entries.length===1&&oldOpen.has(key(m))&&K>=14&&P>0&&phase===time%P,"incorrect entry record");
 req(data.table.length===P,"bad phase count");
 const rows=data.table.map(x=>new Set(x));
 const [l,c,r]=m;
 const pad=K+24, origin=2*time+pad;
 let bits=Uint8Array.from({length:2*origin+c.length},(_,j)=>{
   const i=j-origin;return Number(i<0?l[mod(i,l.length)]:i<c.length?c[i]:r[mod(i-c.length,r.length)]);
 });
 for(let t=0;t<=time;t++){
   const s=bits.join("");
   req(!s.includes(H),"halt word in prefix "+key(m));
   if(t===time){
     for(let j=0;j+K<=s.length;j++)req(rows[phase].has(s.slice(j,j+K)),"entry omitted "+key(m));
     break;
   }
   bits=Uint8Array.from({length:bits.length-2},(_,j)=>Number(T[4*bits[j]+2*bits[j+1]+bits[j+2]]));
 }
 let checked=0;
 for(let p=0;p<P;p++) for(const w of rows[p]){
   req(w.length===K&&!/[^01]/.test(w)&&!w.includes(H),"invalid factor");
   for(const z of ["00","01","10","11"]){
     const u=w+z;
     if(!rows[p].has(u.slice(1,1+K))||!rows[p].has(u.slice(2)))continue;
     let output="";
     for(let j=0;j<K;j++) output+=T[4*Number(u[j])+2*Number(u[j+1])+Number(u[j+2])];
     req(rows[(p+1)%P].has(output),"nonclosed factor");
     checked++;
   }
 }
 return {seed:key(m),width:K,period:P,entry:time,transitions:checked};
}
for(const f of readdirSync("size10-probe").filter(f=>f.endsWith(".json.gz")))verified.push(audit(JSON.parse(gunzipSync(readFileSync("size10-probe/"+f)).toString("utf8"))));
const edges=new Map([...oldOpen].map(k=>[k,[]]));
for(const [a,,b] of links){edges.get(key(a)).push(key(b));edges.get(key(b)).push(key(a));}
const solved=new Set([...initial,...verified.map(x=>x.seed)]),q=[...solved];
for(const a of q) for(const b of edges.get(a)) if(!solved.has(b)){solved.add(b);q.push(b);}
const rest=[...oldOpen].filter(k=>!solved.has(k)),todo=new Set(rest),groups=[];
for(const a of rest) if(todo.delete(a)){
 const q=[a];for(const k of q)for(const b of edges.get(k))if(todo.delete(b))q.push(b);
 groups.push(q);
}
console.log(JSON.stringify({initial:initial.length,verified,solved:solved.size,remaining:rest.length,groups},null,2));
