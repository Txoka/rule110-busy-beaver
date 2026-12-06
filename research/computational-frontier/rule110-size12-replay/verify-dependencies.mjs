import { readFileSync as read } from "node:fs";
import { strict as assert } from "node:assert";
const [sweep12, links12, sweep11Output, pieces] = process.argv.slice(2);
const load = name => JSON.parse(read(name,"utf8"));
const inline = (file,name) => {
  const match=read(file,"utf8").match(new RegExp("const "+name+" = (\\[[\\s\\S]*?\\n\\]);"));
  assert(match, "Missing inline list: "+name);
  return JSON.parse(match[1]);
};
const key = machine => machine.join("|");
const size10 = load("data/ca_deep_all_10.json").rows.map(r=>key(r.machine));
const size11 = load(sweep11Output).pending.map(key);
const embedded11 = inline(sweep12,"known11").map(key);
assert.equal(new Set(size11).size,741);
assert.deepEqual(embedded11.sort(),size11.sort());
assert.equal(new Set(size10).size,1019);
const certified = new Set([...size10,...size11]);
const smallerTargets = inline(links12,"smallerTargets").map(key);
assert.equal(new Set(smallerTargets).size,61);
for (const target of smallerTargets) assert(certified.has(target), "Unverified dependency: "+target);
for (const d of load(pieces)) {
  assert.equal(d.matches.length,d.cuts.length+1);
  for (const p of d.matches) assert.equal(p.m[1].length,p.cut-p.lo);
}
console.log("Dependency audit: matched all 741 size-11 representatives and all 61 smaller link targets.");
