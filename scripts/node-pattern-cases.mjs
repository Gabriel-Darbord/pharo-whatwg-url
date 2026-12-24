#!/usr/bin/env node
// Makes URL patterns and addresses at random, asks the class URLPattern of
// Node, and writes one JSON array for each pair to the standard output:
//
//   [pattern, base, ignoreCase, address, base of the address, answer]
//
// A pattern and an address are a string or a dictionary, a base is a string or
// null. The answer is null when the constructor refuses the pattern. Otherwise
// it is an array of
//
// - the pattern strings of the eight components,
// - hasRegExpGroups,
// - false when exec gives no match, "error" when it throws, and otherwise the
//   input and the groups of each component. A group that is undefined is null.
//
//   node scripts/node-pattern-cases.mjs [how many] [seed] > pattern-cases.jsonl
//
// The first line says which Node, and which Unicode, answered. The same seed
// gives the same pairs, and no pair is there twice. WhatwgNodePatternComparison
// reads the file in Pharo.
import { readFileSync } from "node:fs";

const count = Number(process.argv[2] ?? 20000);
const seed = Number(process.argv[3] ?? 1);
const components = ["protocol", "username", "password", "hostname", "port", "pathname", "search", "hash"];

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
const chance = (percent) => random(100) < percent;

// The patterns and the addresses of web-platform-tests.
const official = JSON.parse(readFileSync(new URL("../data/wpt/urlpattern/resources/urlpatterntestdata.json", import.meta.url), "utf8"))
  .filter((one) => typeof one === "object");
function wellFormed(value) {
  if (typeof value === "string") return value.toWellFormed();
  if (value === null || typeof value !== "object") return value;
  return Object.fromEntries(Object.entries(value).map(([key, text]) => [key, wellFormed(text)]));
}
const isAddress = (value) => typeof value === "string" || (typeof value === "object" && value !== null);
const officialPatterns = official.map((one) => wellFormed(one.pattern[0])).filter(isAddress);
const officialInputs = official.flatMap((one) => one.inputs ?? []).map(wellFormed).filter(isAddress);

// A pattern grows with a text that it matches, most of the time. Each maker
// answers both: { p: the pattern, t: the text }.
const words = ["a", "b", "foo", "bar", "index.html", "v2", "Tea", "x-y", "a_b", "1", "42", "caf\u00e9", "\u4e2d", "\u{1f6b2}", "%2F", "%2f",
  "%20", "%C3%A9", "a%2Fb", "~", "!", "$1", ";v=1", "a=b", "&", "%", "@", "it's"];
const hostWords = ["a", "shop", "example", "www", "xn--caf-dma", "caf\u00e9", "b\u00fccher", "EXAMPLE", "1", "x-y", "\u4e2d"];
const names = ["id", "name", "a", "b", "_x", "$y", "caf\u00e9", "\u4e2d", "id2"];
const expressions = [
  ["\\d+", "42"], ["[a-z]+", "abc"], ["a|b", "b"], [".*", "a/b"], ["(?:a|b)+", "abab"], ["\\w{2,3}", "a_1"], ["[^/]+", "foo"],
  ["[a-z&&[^b]]+", "ac"], ["[\\w--\\d]+", "ab"], ["(?i:TEA)", "tea"], ["\\p{L}+", "Tea"], ["(?=a)\\w+", "ab"], ["(?!a).", "b"],
  ["\\x61", "a"], ["[\\q{ab|c}]", "ab"], [".", "a"], ["", ""], ["(", ""], ["a**", ""], ["[^\\/]+?", "a"], ["\\p{Lu}", "T"], ["(?<n>a)\\k<n>", "aa"],
  ["(?<n>a)", "a"], ["a?", ""], ["[a", ""], ["caf\u00e9", ""], ["\\.\\?\\#", ".?#"], ["[?#:]", ":"], ["%2F", "%2F"], ["(?<!b)a", "a"],
];
const modifier = () => pick(["", "", "", "", "?", "?", "*", "+"]);

function group(word, separator) {
  const kind = random(10);
  if (kind < 5) return { p: ":" + pick(names), t: word() };
  if (kind < 7) return { p: "*", t: word() + (chance(30) ? separator + word() : "") };
  const [source, text] = pick(expressions);
  return { p: (chance(60) ? ":" + pick(names) : "") + "(" + source + ")", t: text };
}

function item(word, separator, depth) {
  const kind = random(20);
  if (kind < 9) {
    const text = word();
    return { p: chance(5) ? "\\" + text : text.replace(/[+*?(){}]/g, "\\$&"), t: text };
  }
  if (kind < 15 || depth === 0) {
    const one = group(word, separator);
    const mark = modifier();
    if (mark === "?" && chance(50)) return { p: one.p + mark, t: "" };
    if ((mark === "*" || mark === "+") && chance(50)) return { p: one.p + mark, t: one.t + separator + one.t };
    return { p: one.p + mark, t: one.t };
  }
  const inside = item(word, separator, 0);
  const before = chance(50) ? pick([separator, word(), "?", "#", ":", ""]) : "";
  const after = chance(30) ? word() : "";
  const mark = modifier();
  const once = before + inside.t + after;
  const text = mark === "" || mark === "+" ? once : pick(["", once, once + once]);
  return { p: "{" + before + inside.p + after + "}" + mark, t: mark === "" ? once : text };
}

function series(word, separator, length, start = "") {
  const made = { p: start, t: start };
  for (let index = 0; index < length; index++) {
    const one = item(word, separator, 1);
    const between = index > 0 && chance(85) ? separator : "";
    // The separator before an optional group goes away with the group.
    made.p += between + one.p;
    made.t += (one.t === "" && chance(70) ? "" : between) + one.t;
  }
  return made;
}

const one = (text) => ({ p: text, t: text });
const makers = {
  protocol: () => pick([one("https"), one("http"), one("data"), one("foo"), one("HTTPS"), { p: "http{s}?", t: pick(["http", "https"]) },
    { p: ":scheme", t: "ws" }, { p: "(https|data)", t: pick(["https", "data"]) }, { p: "*", t: "ftp" }, one("ws"), one("file"), one("caf\u00e9")]),
  username: () => series(() => pick(words), "", 1 + random(2)),
  password: () => series(() => pick(words), "", 1 + random(2)),
  hostname: () => pick([() => series(() => pick(hostWords), ".", 1 + random(3)), () => series(() => pick(hostWords), ".", 1 + random(3)),
    () => ({ p: "[\\:\\:1]", t: "[::1]" }), () => ({ p: "[\\:\\:*]", t: "[::ab]" }), 
    () => ({ p: "(127\\.0\\.0\\.\\d+)", t: "127.0.0.1" }), () => chance(20) ? { p: "127.0.0.:n", t: "127.0.0.1" } : one("192.0.2.7"),
    () => one("a b"), () => one("")])(),
  port: () => pick([one(""), one("80"), one("443"), one("8080"), { p: ":port", t: "81" }, { p: "(\\d+)", t: "8000" }, { p: "80{80}?", t: "8080" }, one("0"), one("99999"), one("8a"),
    one(chance(30) ? "0080" : "65535")]),
  pathname: () => series(() => pick(words), "/", random(4), chance(85) ? "/" : pick(["", "../", "./", "a b"])),
  search: () => series(() => pick(words), "&", random(3), chance(15) ? "?" : pick(["", "q="])),
  hash: () => series(() => pick(words), "-", random(3), chance(15) ? "#" : ""),
};

// Both forms of a pattern: a string for the whole address, and a dictionary.
function wholePattern() {
  const opaque = chance(12);
  const scheme = opaque ? pick([one("data"), one("mailto"), one("foo")]) : makers.protocol();
  const path = makers.pathname();
  const made = opaque
    ? { p: scheme.p + pick([":", "\\:"]) + path.p, t: scheme.t + ":" + path.t }
    : { p: scheme.p + "://", t: scheme.t + "://" };
  if (!opaque) {
    if (chance(10)) { const user = makers.username(); made.p += user.p + "@"; made.t += user.t + "@"; }
    else if (chance(5)) { const user = makers.username(), word = makers.password(); made.p += user.p + pick([":", "\\:"]) + word.p + "@"; made.t += user.t + ":" + word.t + "@"; }
    const host = chance(5) ? one("[::1]") : makers.hostname();
    made.p += host.p; made.t += host.t;
    if (chance(20)) { const port = makers.port(); made.p += ":" + port.p; made.t += ":" + port.t; }
    if (chance(90)) { made.p += path.p; made.t += path.t; }
  }
  if (chance(35)) { const search = makers.search(); made.p += pick(["?", "?", "\\?"]) + search.p; made.t += "?" + search.t; }
  if (chance(20)) { const hash = makers.hash(); made.p += "#" + hash.p; made.t += "#" + hash.t; }
  return made;
}

const bases = ["https://example.com/a/b?q#f", "https://me:secret@shop.example:8080/", "http://example.com", "data:text/x", "file:///C:/a/b",
  "https://caf\u00e9.example/x%2Fy/z", "foo://host/p/q", "https://example.com/a+(b)*/{c}?d=:e", "nowhere", ""];

function dictionaryPair() {
  const made = { p: {}, t: {} };
  for (const name of components) {
    if (!chance(name === "pathname" ? 65 : 22)) continue;
    const text = makers[name]();
    made.p[name] = text.p;
    made.t[name] = text.t;
  }
  // Everything from the base, or from the base of one of the two only.
  if (chance(3)) made.t = {};
  if (chance(30)) made.p.baseURL = made.t.baseURL = pick(bases);
  else if (chance(10)) made.t.baseURL = pick(bases);
  return made;
}

function relativePair() {
  const kind = random(4);
  const path = kind === 0 ? one("") : makers.pathname();
  const made = { p: path.p, t: path.t };
  if (kind === 1 || chance(25)) { const search = makers.search(); made.p += "?" + search.p; made.t += "?" + search.t; }
  if (kind === 0 || chance(15)) { const hash = makers.hash(); made.p += "#" + hash.p; made.t += "#" + hash.t; }
  return made;
}

// A text with one to three small changes.
function changed(text) {
  const own = [...text];
  for (let left = 1 + random(3); left > 0; left--) {
    own.splice(random(own.length + 1), random(2), pick(["/", "?", "#", ":", ".", "a", "B", "1", " ", "%", "\\", "*", "(", ")", "{", "}", "+", "\u00e9", "'", "[", "]", "@", "|", "\t"]));
  }
  return own.join("");
}
function changedValue(value) {
  if (typeof value === "string") return changed(value);
  const keys = Object.keys(value).filter((key) => typeof value[key] === "string");
  if (keys.length === 0) return { pathname: "/" };
  const key = pick(keys);
  return { ...value, [key]: changed(value[key]) };
}

// Answers the pattern, its base, the address and its base.
function pair() {
  const kind = random(20);
  let made, base = null, addressBase = null;
  if (kind < 8) made = wholePattern();
  else if (kind < 13) made = dictionaryPair();
  else if (kind < 17) {
    made = relativePair();
    base = pick(bases);
    addressBase = chance(80) ? base : pick(bases);
  } else {
    made = { p: pick(officialPatterns), t: pick(officialInputs) };
    if (typeof made.p === "string" && chance(30)) base = pick(bases);
    if (typeof made.t === "string" && chance(30)) addressBase = pick(bases);
  }
  let { p, t } = made;
  if (chance(12)) p = changedValue(p);
  if (chance(15)) t = changedValue(t);
  // The other input form: the same address as a dictionary, or a base that is not allowed.
  if (typeof t === "string" && addressBase === null && chance(15)) {
    try {
      const url = new URL(t);
      t = Object.fromEntries(components.map((name) => [name, url[name]]));
    } catch { /* It stays a string. */ }
  }
  if (typeof t === "object" && chance(2)) addressBase = pick(bases);
  if (typeof p === "object" && chance(2)) base = pick(bases);
  return [wellFormed(p), base, chance(20), wellFormed(t), addressBase];
}

// A repeat inside a repeat, such as ** or :a*:b, takes Node a time that doubles
// with each character of a component that does not match. A repeat right after a
// name, a group or braces is one too. Such pairs stay short.
const everything = new URLPattern({});
function takesTooLong([pattern, , , address, addressBase]) {
  const text = typeof pattern === "string" ? pattern : Object.values(pattern).join(" ");
  if (!/[^\s/][*+]|[*+][^\s:/]*[*+]/.test(text)) return false;
  const input = addressBase === null || typeof address === "object" ? [address] : [address, addressBase];
  const match = everything.exec(...input);
  return match !== null && components.some((name) => match[name].input.length > 20);
}

function answer([pattern, base, ignoreCase, address, addressBase]) {
  let made;
  try {
    made = base === null ? new URLPattern(pattern, { ignoreCase }) : new URLPattern(pattern, base, { ignoreCase });
  } catch {
    return null;
  }
  const strings = components.map((name) => made[name]);
  const input = addressBase === null ? [address] : [address, addressBase];
  let match;
  try {
    match = made.exec(...input);
    if (made.test(...input) !== (match !== null)) throw new Error("test and exec do not agree");
  } catch (error) {
    if (!(error instanceof TypeError)) throw error;
    return [strings, made.hasRegExpGroups, "error"];
  }
  const found = match !== null && components.map((name) => [
    match[name].input,
    Object.fromEntries(Object.entries(match[name].groups).map(([key, value]) => [key, value ?? null])),
  ]);
  return [strings, made.hasRegExpGroups, found];
}

process.stdout.write(JSON.stringify([process.version, process.versions.unicode, process.versions.v8, process.versions.ada, seed]) + "\n");
const seen = new Set();
while (seen.size < count) {
  const made = pair();
  const key = JSON.stringify(made);
  if (seen.has(key) || takesTooLong(made)) continue;
  seen.add(key);
  process.stdout.write(JSON.stringify([...made, answer(made)]) + "\n");
}
