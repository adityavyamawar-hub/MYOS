"use strict";
const byId = id => document.getElementById(id);
function redraw() {
  const prefs = {};
  for (const key of ["shortcut","barSize","windowMode"]) prefs[key] = byId(key).value;
  prefs.swap = byId("bottom").checked;
  prefs.seconds = byId("seconds").checked;
  for (const key of ["gaps","focusWidth","windowRadius"]) prefs[key] = Number(byId(key).value);
  const {gaps,focusWidth,windowRadius} = prefs;
  byId("g").textContent = gaps;
  byId("f").textContent = focusWidth;
  byId("r").textContent = windowRadius;
  byId("demo").style.flexDirection = prefs.swap ? "column-reverse" : "column";
  byId("bar").style.height = ({Compact:30,Standard:34,Roomy:44})[prefs.barSize] + "px";
  const floating = prefs.windowMode === "Floating";
  byId("windows").className = floating ? "floating" : "";
  byId("windows").style.gap = gaps + "px";
  for (const card of byId("windows").children) card.style.borderRadius = windowRadius + "px";
  byId("windows").firstElementChild.style.outlineWidth = focusWidth + "px";
  byId("pin").textContent = prefs.shortcut === "None" ? "" : prefs.shortcut;
  byId("time").textContent = prefs.seconds ? "09:41:25" : "09:41";
  byId("json").textContent = JSON.stringify(prefs,null,2);
  byId("kdl").textContent = 'layout {\n    gaps '+gaps+'\n    focus-ring { width '+focusWidth+'; }\n}\nwindow-rule {\n'+(floating ? '    open-floating true\n' : '')+'    geometry-corner-radius '+windowRadius+'\n    clip-to-geometry true\n}';
  byId("message").textContent = "";
}
byId("options").addEventListener("input", redraw);
byId("options").addEventListener("reset", () => setTimeout(redraw,0));
byId("copy").addEventListener("click",async () => {
  try {
    await navigator.clipboard.writeText(byId("json").textContent);
    byId("message").textContent = "Copied. Paste into Drift Settings.";
  } catch {
    const range = document.createRange();
    range.selectNodeContents(byId("json"));
    const selection = window.getSelection();
    selection.removeAllRanges();
    selection.addRange(range);
    byId("message").textContent = "Press Ctrl+C to copy the selection.";
  }
});
redraw();
