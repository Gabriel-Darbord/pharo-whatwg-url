#!/usr/bin/env node
// Makes addresses at random from pieces of the official ones, reads each with
// the class URL of Node, and writes one JSON array for each to the standard
// output: the input, the base or null, and the parts, or null after a refusal.
//
//   node scripts/node-cases.mjs [how many] [seed] > cases.jsonl
//
// The first line says which Node, and which Unicode, answered. The same seed
// gives the same addresses. WhatwgNodeComparison reads the file in Pharo.
import { readFileSync } from "node:fs";

const count = Number(process.argv[2] ?? 100000);
const seed = Number(process.argv[3] ?? 1);
const parts = ["href", "origin", "protocol", "username", "password", "host", "hostname", "port", "pathname", "search", "hash"];

const official = JSON.parse(readFileSync(new URL("../data/wpt/url/resources/urltestdata.json", import.meta.url), "utf8"))
  .filter((one) => typeof one === "object");
const inputs = official.map((one) => one.input.toWellFormed());
const bases = [...new Set(official.map((one) => one.base).filter(Boolean))];

// A piece is a delimiter, or what is between two of them.
const pieces = [...new Set(inputs.flatMap((one) => one.split(/([:/\\?#@[\]. ]|%[0-9A-Fa-f]{2})/u)).filter(Boolean))]
  .filter((one) => one.length < 100);
const schemes = ["http:", "https:", "http://", "https://", "ws://", "ftp://", "file:", "file://", "file:///", "foo:", "foo://", "blob:", ""];

// mulberry32, a small generator with a seed.
let state = seed >>> 0;
function random(limit) {
  state = (state + 0x6d2b79f5) >>> 0;
  let t = state;
  t = Math.imul(t ^ (t >>> 15), t | 1);
  t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
  return ((t ^ (t >>> 14)) >>> 0) % limit;
}
const pick = (list) => list[random(list.length)];

// An official address with some pieces changed, or a scheme and some pieces.
function address() {
  if (random(2) === 0) {
    const own = pick(inputs).split(/([:/\\?#@[\]. ])/u);
    for (let left = 1 + random(3); left > 0; left--) {
      const at = random(own.length + 1);
      own.splice(at, random(2), pick(pieces));
    }
    return own.join("");
  }
  let made = pick(schemes);
  for (let left = 1 + random(7); left > 0; left--) made += pick(pieces);
  return made;
}

function read(input, base) {
  try {
    const url = base === null ? new URL(input) : new URL(input, base);
    return parts.map((part) => url[part]);
  } catch {
    return null;
  }
}

const lines = [JSON.stringify([process.version, process.versions.unicode, process.versions.ada, seed])];
for (let made = 0; made < count; made++) {
  const input = address();
  const base = random(2) === 0 ? null : random(4) === 0 ? address() : pick(bases);
  lines.push(JSON.stringify([input, base, read(input, base)]));
}
process.stdout.write(lines.join("\n") + "\n");
