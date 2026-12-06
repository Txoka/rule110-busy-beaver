const [l,c,r]=["01","","00000101"], H="01101001101000",R="01110110";
const bound=1099, pad=32, edge=2*bound+pad;
const mod=(a,n)=>(a%n+n)%n;
let row=Uint8Array.from({length:2*edge+c.length},(_,j)=>{
  const x=j-edge;return Number(x<0?l[mod(x,l.length)]:x<c.length?c[x]:r[mod(x-c.length,r.length)]);
});
for(let i=0;i<=bound;i++){
  // The seam-affected interval grows by one cell each side per step.
  // Each sampled tail keeps a whole spatial period and 13 extra cells.
  if(edge-2*i<Math.max(l.length,r.length)+H.length-1)throw Error("tail margin");
  const hit=row.join("").includes(H);
  if(hit!==(i===bound))throw Error("first hit mismatch at "+i);
  if(i<bound)row=Uint8Array.from({length:row.length-2},(_,j)=>Number(R[4*row[j]+2*row[j+1]+row[j+2]]));
}
console.log("Witness (01, empty, 00000101) first hits at 1099.");
