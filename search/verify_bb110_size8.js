// Run from the repository root: node search/verify_bb110_size8.js.
// Scope: verifies nonhalting for the nine unresolved seeds in the size-8
// census retained in data/.
// Combined with that census and its 737-step witness, this proves BB110(8)=737
// computationally. This script does not check the other census rows or Lean.
// Each time-phase invariant accepts only H-free 150-bit windows. Checking all
// accepted overlapping 152-bit inputs proves closure, hence safety forever
// after the checked entry time. The 160-cell halos cover at least one full
// phase of each initial tail for windows wholly outside the causal cone.
const { readFileSync } = require("node:fs");
const { join } = require("node:path");

const H = "01101001101000", K = 150, P = 12;
const TABLE = "01110110";
const groups = [
  [[["1","0","001011"],0],[["1","0","001101"],0],[["01","","111100"],1],[["10","","000111"],1]],
  [[["0","101","0100"],0],[["1","011","0100"],0]],
  [[["1","000","1101"],0],[["10","00","0111"],1],[["100","0","0011"],2]],
];
const mod = (x, p) => (x % p + p) % p;
function visit(machine, last, callback) {
  const [l,c,r] = machine;
  const edge = 2 * last + 160;
  let row = Uint8Array.from({length: 2 * edge + c.length}, (_, i) => {
    const x = i - edge;
    return Number(x < 0 ? l[mod(x,l.length)] : x < c.length ? c[x] : r[mod(x-c.length,r.length)]);
  });
  for (let t = 0; t <= last; t++) {
    // At time t the tails agree with their spatially periodic evolutions
    // outside [-t, c.length+t). Keep K+10 extra cells on each side.
    const lo = edge - 2*t - 160;
    const hi = edge + c.length + 160;
    callback(t, row.subarray(lo,hi).join(""));
    if (t === last) break;
    const next = new Uint8Array(row.length - 2);
    for (let i = 0; i < next.length; i++) {
      next[i] = Number(TABLE[4*row[i] + 2*row[i+1] + row[i+2]]);
    }
    row = next;
  }
}
function eachFactor(row, callback) {
  for (let i = 0; i + K <= row.length; i++) callback(row.slice(i,i+K));
}
function verifyGroup(group, emit = false) {
  const sets = Array.from({length:P}, () => new Set());
  const jobs = [];
  function add(t, word) {
    if (word.includes(H)) throw Error("unsafe factor");
    const phase = t % P;
    if (!sets[phase].has(word)) {
      sets[phase].add(word);
      jobs.push([phase,word]);
    }
  }
  visit(group[0][0],1600,(t,row) => {
    if (t >= 400) eachFactor(row,word => add(t,word));
  });
  const initial = jobs.length;
  const mask = (1n << BigInt(K)) - 1n;
  function extend(t,input) {
    for (let i = 0; i < 3; i++)
      if (!sets[t].has(input.slice(i,i+K))) return;
    const c = BigInt("0b" + input), b = c >> 1n, a = c >> 2n;
    add(t+1, (((b|c)&~(a&b&c))&mask).toString(2).padStart(K,"0"));
  }
  for (let i = 0; i < jobs.length; i++) {
    const [t,w] = jobs[i];
    for (const a of ["0","1"]) for (const b of ["0","1"]) {
      extend(t,w+a+b);
      extend(t,a+w+b);
      extend(t,a+b+w);
    }
  }
  // Independent closure audit. Enumerate each valid K+2 input by its
  // leading factor and update the window with the truth table.
  let checked=0;
  for(let t=0;t<P;t++) for(const w of sets[t]) {
    if (w.includes(H)) throw Error("unsafe audit word");
    for(const a of ["0","1"]) for(const b of ["0","1"]) {
      const input=w+a+b;
      if(!sets[t].has(input.slice(1,1+K)) || !sets[t].has(input.slice(2))) continue;
      let output="";
      for(let j=0;j<K;j++) output+=TABLE[4*Number(input[j])+2*Number(input[j+1])+Number(input[j+2])];
      if(!sets[(t+1)%P].has(output)) throw Error("closure audit failed");
      checked++;
    }
  }
  for(const [machine,delay] of group) {
    visit(machine,402,(t,row) => {
      if(row.includes(H)) throw Error("prefix halt");
      if(t===402) eachFactor(row,word => {
        if(!sets[(t-delay)%P].has(word)) throw Error("entry missing");
      });
    });
  }
  if (emit) return {
    width: K, period: P,
    table: sets.map(row => [...row]),
    entries: group.map(([machine, delay]) => ({
      machine, time: 402, phase: (402 - delay) % P,
    })),
  };
  return {representative: group[0][0], initial, total: jobs.length, checked, entries: group.length};
}
// Link the new certificates to the exact partition of the archived census.
// The Python checker separately verifies the older certificates and first hits.
function verifyCoverage() {
  function readRows(name) {
    return JSON.parse(readFileSync(join(__dirname, "..", "data", name), "utf8")).rows;
  }
  function key(machine) {
    if (!Array.isArray(machine) || machine.length !== 3 ||
        !machine.every(word => typeof word === "string" && /^[01]*$/.test(word))) {
      throw Error("invalid machine description");
    }
    const [l, c, r] = machine;
    if (!l || !r || l.length + c.length + r.length !== 8) {
      throw Error("invalid size-8 machine");
    }
    return machine.join("|");
  }

  const census = readRows("size_8.json");
  const growth = readRows("ca_growth_8.json");
  const kinds = new Map(census.map(row => [key(row.machine), row.kind]));
  if (census.length !== 7168 || kinds.size !== 7168) {
    throw Error("incomplete or duplicate census");
  }
  const halts = census.filter(row => row.kind === "halt");
  const cycles = census.filter(row => row.kind === "cycle");
  const open = census.filter(row => row.kind === "unresolved");
  if (halts.length !== 6294 || cycles.length !== 618 || open.length !== 256 ||
      halts.some(row => !Number.isInteger(row.t) || row.t < 0) ||
      Math.max(...halts.map(row => row.t)) !== 737) {
    throw Error("unexpected archived size-8 census");
  }
  if (growth.length !== open.length ||
      new Set(growth.map(row => key(row.machine))).size !== growth.length ||
      growth.some(row => kinds.get(key(row.machine)) !== "unresolved" ||
        (row.proof !== null && row.proof?.kind !== "growing_word"))) {
    throw Error("growing-word census does not match open cases");
  }
  const missing = new Set(growth.filter(row => row.proof === null).map(row => key(row.machine)));
  const entries = groups.flatMap(group => group.map(([machine]) => key(machine)));
  if (missing.size !== 9 || entries.length !== 9 ||
      new Set(entries).size !== 9 || entries.some(entry => !missing.has(entry))) {
    throw Error("certificate entries do not match the unresolved size-8 cases");
  }
}

verifyCoverage();
const args = process.argv.slice(2);
if (args.length === 2 && args[0] === "--lean-group" && /^(0|1|2)$/.test(args[1])) {
  console.log(JSON.stringify(verifyGroup(groups[Number(args[1])], true)));
} else if (args.length === 0) {
  console.log(groups.map(group => verifyGroup(group)));
  console.log("Size 8: all nine remaining cases verified nonhalting.");
} else {
  throw Error("Usage: node search/verify_bb110_size8.js [--lean-group 0|1|2]");
}
