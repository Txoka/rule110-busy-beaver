import {readFileSync} from "node:fs";
const haltWord = "01101001101000";
const truthTable = "01110110";
function gcd(a, b) {
  while (b !== 0) [a, b] = [b, a % b];
  return a;
}
function lcm(a, b) {
  return a * b / gcd(a, b);
}
function key(machine) {
  return machine.join("|");
}
function requireCheck(ok, message) {
  if (!ok) throw Error(message);
}
function valid(machine, size) {
  const [l, c, r] = machine;
  return machine.length === 3 && l && r && (l + c + r).length === size && !/[^01]/.test(l + c + r);
}
function atZero([left, center, right], x) {
  if (x < 0) return left[((x % left.length) + left.length) % left.length];
  if (x < center.length) return center[x];
  return right[(x - center.length) % right.length];
}
function run(machine, t) {
  const edge = 2*t+130;
  let lo = -edge;
  const [l, c, r] = machine;
  let row = Array.from({length: 2*edge+c.length}, (_, i) => atZero(machine, lo + i)).join("");
  for (let step = 0; step <= t; step++) {
    // At generation step only [-step, center.length + step) can differ
    // from the periodic tail evolutions. This margin covers every halt
    // word crossing either seam and all possible starts in both tails.
    const hi = lo + row.length;
    requireCheck(-step - lo >= l.length + haltWord.length - 1 &&
      hi - c.length - step >= r.length + haltWord.length - 1, "prefix margin");
    requireCheck(!row.includes(haltWord), "prefix includes halt word");
    if (step === t) return {lo, hi, row};
    let next = "";
    for (let i = 0; i + 2 < row.length; i++) {
      const index = 4 * Number(row[i]) + 2 * Number(row[i + 1]) + Number(row[i + 2]);
      next += truthTable[index];
    }
    lo++;
    row = next;
  }
}

const comp=JSON.parse(readFileSync("size10-cross-time.json")).edges;
for(const [m,t,other,u,shift] of comp) {
  requireCheck(valid(m,10)&&valid(other,10),"bad group machine");
  const a=run(m,t),b=run(other,u);
  const lo=Math.max(a.lo,b.lo+shift),hi=Math.min(a.hi,b.hi+shift);
  requireCheck(Math.min(-t,shift-u)-lo>=lcm(m[0].length,other[0].length),"left margin");
  requireCheck(hi-Math.max(m[1].length+t,shift+other[1].length+u)>=lcm(m[2].length,other[2].length),"right margin");
  requireCheck(a.row.slice(lo-a.lo,hi-a.lo)===b.row.slice(lo-shift-b.lo,hi-shift-b.lo),JSON.stringify([m,t,other,u,shift]));
}
console.log("Verified within-size links:",comp.length);
