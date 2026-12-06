// Run from the repository root: node search/verify_bb110_size9.mjs
// Complements search/verify_ca.py with nonhalting checks for the nine
// remaining size-8 descriptions and the 231 remaining size-9 descriptions.
import { readFileSync } from "node:fs";

const H = "01101001101000", K = 150, P = 12;
const TABLE = "01110110";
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
function verifyRepresentative(machine, first, last, emit = false) {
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
  visit(machine,last,(t,row) => {
    if (t <= first && row.includes(H)) throw Error('representative prefix halt');
    if (t >= first) eachFactor(row,word => add(t,word));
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
  if (emit) return {
    width: K, period: P, table: sets.map(row => [...row]),
    entries: [{machine, time: first, phase: first % P}],
  };
  return {machine, words: jobs.length, checked};
}

// Verify that the retained census covers all descriptions and that the
// growth records cover exactly the raw census's open cases. The Python
// checker verifies the first-hit times, cycles and growing-word proofs.
function checkCensus(n, base, growth, expected) {
  function key(machine) {
    if (!Array.isArray(machine) || machine.length !== 3 ||
        !machine.every(word => typeof word === "string" && /^[01]*$/.test(word))) {
      throw Error(`invalid size-${n} machine description`);
    }
    const [l, c, r] = machine;
    if (!l || !r || (l + c + r).length !== n) {
      throw Error(`invalid size-${n} machine`);
    }
    return machine.join("|");
  }
  const descriptions = (n * (n - 1) / 2) * 2 ** n;
  const kinds = new Map(base.rows.map(row => [key(row.machine), row.kind]));
  if (base.rows.length !== descriptions || kinds.size !== descriptions) {
    throw Error(`incomplete or duplicate size-${n} census`);
  }
  // With distinct legal descriptions and the exact domain size, no
  // description can be missing. Choose an ordered pair of cuts from the
  // n-1 interior boundaries, allowing the two cuts to coincide. This gives
  // n*(n-1)/2 choices with nonempty L and R.
  const halt = base.rows.filter(row => row.kind === "halt");
  const cycle = base.rows.filter(row => row.kind === "cycle");
  const open = base.rows.filter(row => row.kind === "unresolved");
  const [halts, cycles, growing, pending, maximum] = expected;
  if (halts + cycles + growing + pending !== descriptions ||
      halt.length !== halts || cycle.length !== cycles || open.length !== growing + pending ||
      halt.some(row => !Number.isInteger(row.t) || row.t < 0) ||
      cycle.some(row => !Number.isInteger(row.period) || row.period <= 0) ||
      Math.max(...halt.map(row => row.t)) !== maximum) {
    throw Error(`unexpected size-${n} raw census`);
  }
  if (growth.rows.length !== open.length ||
      new Set(growth.rows.map(row => key(row.machine))).size !== growth.rows.length ||
      growth.rows.some(row => kinds.get(key(row.machine)) !== "unresolved" ||
        (row.proof !== null && (row.proof?.kind !== "growing_word" ||
          !Number.isInteger(row.proof.period) || row.proof.period <= 0)))) {
    throw Error(`growth records do not match the size-${n} open census`);
  }
  const missing = growth.rows.filter(row => row.proof === null).map(row => row.machine);
  if (missing.length !== pending) throw Error(`unexpected size-${n} unresolved count`);
  return missing;
}

function verifySize9(seeds, links, select = null) {
  const rows = new Array(seeds.length);
  const parents = seeds.map((_,i) => i);
  const bound = 28;
  // All equality checks use prefixes through at most generation 28.
  for (const [id,machine] of seeds.entries()) {
    rows[id] = [];
    visit(machine,bound,(t,row) => {
      if (row.includes(H)) throw Error("equality prefix halt");
      rows[id][t] = row;
    });
  }
  function root(i) {
    while (i !== parents[i]) i = parents[i];
    return i;
  }
  // Each record is [source index, source time, target index, target time,
  // spatial shift]. Indices refer to the open size-8 then size-9 rows in
  // archived order. Matching shifted whole rows gives the same future.
  for (const link of links) {
    if (!Array.isArray(link) || link.length !== 5 || !link.every(Number.isInteger)) {
      throw Error("invalid equality record");
    }
    const [id,t,other,u,shift] = link;
    if (id<0 || id>=seeds.length || other<0 || other>=seeds.length ||
        t<0 || t>bound || u<0 || u>bound || Math.abs(shift)>3) throw Error("equality range");
    const a=rows[id][t], b=rows[other][u];
    // Both rows are purely periodic beyond the seam light cone. 130
    // leaves a common period (at most 56) of margin on either side.
    for (let x=-130; x<=130; x++) {
      if (a[x+t+160] !== b[x-shift+u+160]) throw Error("shifted equality failed");
    }
    if (root(id) === root(other)) throw Error("duplicate component link");
    parents[root(id)] = root(other);
  }
  const roots = [...new Set(seeds.map((_,i) => root(i)))];
  if (roots.length !== 22 || roots.filter(i=>i<9).length!==3) throw Error("wrong roots");
  if (select === "roots") return roots;
  if (select !== null) {
    if (!roots.includes(select)) throw Error(`representative id must be one of: ${roots.join(",")}`);
    const cert = verifyRepresentative(seeds[select], select<9 ? 400 : 350, select<9 ? 1600 : 1000, true);
    cert.links = [];
    // Orient the finite equality tree towards the verified representative.
    // The exported delta is defined by source(x) = target(x-delta).
    const adjacent = seeds.map(() => []);
    for (const [id,t,other,u,shift] of links) {
      adjacent[other].push([id,t,u,shift]);
      adjacent[id].push([other,u,t,-shift]);
    }
    const seen = new Set([select]), visit = [select];
    for (const other of visit) {
      for (const [id,t,u,shift] of adjacent[other]) {
        if (seen.has(id)) continue;
        seen.add(id);
        visit.push(id);
        cert.links.push({
          source: seeds[id], time: t,
          target: seeds[other], targetTime: u, shift,
        });
      }
    }
    return cert;
  }
  const results=roots.map(id=>({id, ...verifyRepresentative(seeds[id], id<9 ? 400 : 350, id<9 ? 1600 : 1000)}));
  return {seeds:seeds.length, groups:roots.length, checkedEqualities:links.length, results};
}


const readData = name => JSON.parse(readFileSync(new URL(`../data/${name}`, import.meta.url), "utf8"));
const seeds = [
  ...checkCensus(8, readData("size_8.json"), readData("ca_growth_8.json"), [6294, 618, 247, 9, 737]),
  ...checkCensus(9, readData("size_9.json"), readData("ca_growth_9.json"), [15644, 1392, 1165, 231, 1098]),
];
const args = process.argv.slice(2);
if (args.length === 1 && args[0] === "--lean-roots") {
  console.log(JSON.stringify(verifySize9(seeds, readData("ca_size9_equalities.json"), "roots")));
} else if (args.length === 2 && args[0] === "--lean-root" && /^[0-9]+$/.test(args[1])) {
  console.log(JSON.stringify(verifySize9(seeds, readData("ca_size9_equalities.json"), Number(args[1]))));
} else if (args.length === 0) {
  const results = verifySize9(seeds, readData("ca_size9_equalities.json"));
  console.log(JSON.stringify(results, null, 2));
  console.log("Sizes 8 and 9: all 240 remaining descriptions verified nonhalting.");
} else {
  throw Error("Usage: node search/verify_bb110_size9.mjs [--lean-roots | --lean-root ID]");
}
