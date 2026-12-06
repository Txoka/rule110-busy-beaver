// Untrusted proposal of the finite window tables. Lean independently checks
// every admissible transition, the start windows, and the original prefix.
import {readFileSync} from "node:fs";
const [[left,center,right],width,temporal,spatial,first,last,expected] =
  JSON.parse(readFileSync(0,"utf8"));
const halt="01101001101000", table="01110110";
if (![left,center,right].every(w=>typeof w==="string"&&/^[01]*$/.test(w)) ||
    !left || !right || width<14 || temporal<=0 || spatial<=0 || first<0 || last<first)
  throw Error("malformed window proposal");
const mod=(a,b)=>((a%b)+b)%b;
const index=(t,x)=>mod(t,temporal)*spatial+mod(x,spatial);
const combinations=Array.from({length:temporal*spatial},()=>new Set());
const jobs=[];
function add(t,x,word){
  if(word.includes(halt)) throw Error("unsafe window in proposed closure");
  const i=index(t,x), row=combinations[i];
  if(!row.has(word)){
    if(jobs.length>=200000)throw Error("resource cap; no certificate");
    row.add(word);jobs.push([i,word]);
  }
}
const margin=width+150,edge=2*last+margin;
let n=2*edge+center.length;
const start=Array.from({length:n},(_,i)=>{
 const x=i-edge;
 return x<0?left[mod(x,left.length)]:x<center.length?center[x]:right[(x-center.length)%right.length];
}).join("");
let value=BigInt("0b"+start),bound=(1n<<BigInt(n))-1n;
for(let t=0;t<=last;t++){
 const row=value.toString(2).padStart(n,"0").slice(edge-2*t-margin,edge+center.length+margin);
 if(row.includes(halt))throw Error("halt in sampling prefix");
 if(t>=first)for(let j=0;j+width<=row.length;j++)add(t,j-t-margin,row.slice(j,j+width));
 bound>>=2n;n-=2;
 const a=value>>2n,b=value>>1n;
 value=((b|value)&~(a&b&value))&bound;
}
const digits=["0","1"],mask=(1n<<BigInt(width))-1n;
function allowed(t,x,input){
 return [0,1,2].every(i=>combinations[index(t,x+i)].has(input.slice(i,i+width)));
}
function extend(t,x,input){
 if(!allowed(t,x,input))return;
 const c=BigInt("0b"+input),a=c>>2n,b=c>>1n;
 add(t+1,x+1,(((b|c)&~(a&b&c))&mask).toString(2).padStart(width,"0"));
}
for(const [id,w] of jobs){
 const t=Math.floor(id/spatial),x=id%spatial;
 for(const a of digits)for(const b of digits){
  extend(t,x,w+a+b);extend(t,x-1,a+w+b);extend(t,x-2,a+b+w);
 }
}
let count=0;
for(const [id,w] of jobs){
 const t=Math.floor(id/spatial),x=id%spatial;
 for(const a of digits)for(const b of digits){
  const input=w+a+b;
  if(!allowed(t,x,input))continue;
  const out=Array.from({length:width},(_,j)=>table[4*Number(input[j])+2*Number(input[j+1])+Number(input[j+2])]).join("");
  if(!combinations[index(t+1,x+1)].has(out))throw Error("proposal closure audit failed");
  count++;
 }
}
if(expected!==undefined&&count!==expected)throw Error(`archive transition count changed: ${count} instead of ${expected}`);
process.stdout.write(JSON.stringify({count,rows:combinations.map(s=>[...s])}));
