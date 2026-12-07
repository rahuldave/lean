// Check the browser controller without replacing the live browser preview.
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

const page = fs.readFileSync("_site/completed/1-contracts.html", "utf8");
const payload = JSON.parse(
  page.match(/id="lean-source" type="application\/json">(.*?)<\/script>/s)[1],
);
const elements = new Map();
for (const id of [
  "lean-editor", "open-lean", "download-code", "editor-message", "live-runner",
  "reset-code", "run-code", "jump-exercise",
]) {
  elements.set(`#${id}`, {
    value: payload.code,
    listeners: {},
    addEventListener(name, callback) { this.listeners[name] = callback; },
    replaceChildren(...children) { this.children = children; },
    focus() {},
    setSelectionRange() {},
  });
}
elements.set("#lean-source", { textContent: JSON.stringify(payload) });
elements.set(".workbench .status", {});
const saved = new Map();
const context = {
  document: {
    querySelector: selector => elements.get(selector) ?? null,
    createElement: () => ({ scrollIntoView() {} }),
  },
  location: { pathname: "/lean/completed/1-contracts.html" },
  localStorage: {
    getItem: key => saved.get(key) ?? null,
    setItem: (key, value) => saved.set(key, value),
    removeItem: key => saved.delete(key),
  },
  URL, URLSearchParams, Blob,
};
vm.runInNewContext(fs.readFileSync("docs/assets/site.js", "utf8"), context);
assert.equal(elements.get(".workbench .status").textContent, "Checked answer");

// Lean's URL parser must receive exactly the edited source, including symbols.
const edited = 'def text := "a+b & c=d"\nexample (n : Nat) : n ≤ n := by rfl\n';
elements.get("#lean-editor").value = edited;
elements.get("#lean-editor").listeners.input();
assert.equal(elements.get(".workbench .status").textContent, "Edited draft");
assert.equal(elements.get(".workbench .status").className, "status pending");
elements.get("#run-code").listeners.click();
const frame = elements.get("#live-runner").children[0];
const argumentsFromLeanUrl = Object.fromEntries(
  new URL(frame.src).hash.slice(1).split("&").map(
    pair => pair.split("=").map(decodeURIComponent),
  ),
);
assert.equal(argumentsFromLeanUrl.code, edited);
assert.equal(argumentsFromLeanUrl.project, "lean-v4.36.0");
assert.equal(saved.size, 1);

elements.get("#reset-code").listeners.click();
assert.equal(elements.get("#lean-editor").value, payload.code);
assert.equal(elements.get(".workbench .status").textContent, "Checked answer");
assert.equal(saved.size, 0);
assert.equal(elements.get("#live-runner").hidden, true);
console.log("Editor checks passed: source encoding, draft status, saving, run, and reset.");
