"use strict";

const navigationButton = document.querySelector(".menu-button");
navigationButton?.addEventListener("click", () => {
  const open = document.body.classList.toggle("nav-open");
  navigationButton.setAttribute("aria-expanded", String(open));
});

const sourceElement = document.querySelector("#lean-source");
if (sourceElement) {
  const original = JSON.parse(sourceElement.textContent);
  const editor = document.querySelector("#lean-editor");
  const openLink = document.querySelector("#open-lean");
  const downloadLink = document.querySelector("#download-code");
  const message = document.querySelector("#editor-message");
  const runner = document.querySelector("#live-runner");
  const statusBadge = document.querySelector(".workbench .status");
  const storageKey = `lean-verification:${location.pathname}`;
  let downloadUrl;

  const playgroundUrl = () => {
    const parameters = new URLSearchParams({
      project: "lean-v4.36.0",
      code: editor.value,
    });
    return `https://live.lean-lang.org/#${parameters.toString()}`;
  };

  const refreshLinks = () => {
    // URLSearchParams encodes spaces as '+', while Lean's hash parser uses
    // decodeURIComponent rather than form decoding. Preserve literal spaces.
    openLink.href = playgroundUrl().replace(/\+/g, "%20");
    if (downloadUrl) URL.revokeObjectURL(downloadUrl);
    downloadUrl = URL.createObjectURL(
      new Blob([editor.value], { type: "text/plain;charset=utf-8" }),
    );
    downloadLink.href = downloadUrl;
    downloadLink.download = original.filename;
    if (statusBadge) {
      const unchanged = editor.value === original.code;
      const verified = original.completed && unchanged;
      statusBadge.textContent = unchanged
        ? (original.completed ? (original.checkedLabel ?? "Checked answer") : "Not yet done")
        : "Edited draft";
      statusBadge.className = `status ${verified ? "verified" : "pending"}`;
    }
  };

  try {
    const saved = localStorage.getItem(storageKey);
    if (saved !== null && saved !== original.code) {
      editor.value = saved;
      message.textContent = "Restored your saved draft. Run it again to check your changes.";
    }
  } catch {
    // Private browsing or browser policy can disable local storage.
  }
  refreshLinks();

  editor.addEventListener("input", () => {
    refreshLinks();
    try {
      localStorage.setItem(storageKey, editor.value);
      message.textContent = "Draft saved in this browser. Run it again to check your changes.";
    } catch {
      message.textContent = "Draft storage is unavailable. Download the file to keep your changes.";
    }
  });

  document.querySelector("#reset-code").addEventListener("click", () => {
    editor.value = original.code;
    try {
      localStorage.removeItem(storageKey);
    } catch {
      // Resetting the visible editor still works without storage.
    }
    runner.hidden = true;
    runner.replaceChildren();
    refreshLinks();
    message.textContent = "Original example restored.";
  });

  document.querySelector("#jump-exercise")?.addEventListener("click", () => {
    const start = editor.value.lastIndexOf(original.jumpMarker ?? "namespace LearnLean.Verification.Solutions");
    editor.focus();
    editor.setSelectionRange(Math.max(0, start), Math.max(0, start));
    editor.scrollTop = editor.scrollHeight;
  });

  document.querySelector("#run-code").addEventListener("click", () => {
    refreshLinks();
    const frame = document.createElement("iframe");
    frame.title = "Official Lean web editor with your current code";
    frame.src = openLink.href;
    frame.referrerPolicy = "no-referrer";
    runner.replaceChildren(frame);
    runner.hidden = false;
    message.textContent = "Lean is loading below. It checks your code on the official playground server. If it cannot load, use Open in Lean web editor.";
    frame.scrollIntoView({ behavior: "smooth", block: "start" });
  });
}
