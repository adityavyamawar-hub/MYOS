// Exercise the offline layout form without browser packages or network access.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const read = name => fs.readFileSync(__dirname + "/../docs/" + name, "utf8");
const fields = {};
for (const [, id] of read("customize.html").matchAll(/id="([^"]+)"/g)) {
  fields[id] = {style:{}, addEventListener(event, cb){ this[event] = cb; }};
}
fields.windows.children = [{style:{}},{style:{}}];
fields.windows.firstElementChild = fields.windows.children[0];
global.document = {getElementById: id => fields[id]};
Object.assign(fields.seconds,{checked:true});
fields.bottom.checked = true;
for (const [id,value] of Object.entries({windowMode:"Tiling",shortcut:"Files",barSize:"Roomy",gaps:"20",focusWidth:"3",windowRadius:"18"}))
  fields[id].value = value;
require("../docs/customize.js");
assert.deepEqual(JSON.parse(fields.json.textContent), {
  windowMode:"Tiling",shortcut:"Files",barSize:"Roomy",swap:true,seconds:true,gaps:20,focusWidth:3,windowRadius:18
});
assert.equal(fields.demo.style.flexDirection,"column-reverse");
assert.equal(fields.bar.style.height,"44px");
assert.match(fields.kdl.textContent,/geometry-corner-radius 18/);
assert.doesNotMatch(fields.kdl.textContent,/open-floating/);
fields.windowMode.value="Floating";
fields.options.input();
assert.match(fields.kdl.textContent,/open-floating true/);
assert.equal(fields.windows.className,"floating");
assert.equal(JSON.parse(fields.json.textContent).windowMode,"Floating");
fields.gaps.value = "0";
fields.options.input();
assert.equal(fields.windows.style.gap,"0px");
assert.equal(read("base.kdl"),fs.readFileSync(__dirname + "/../base.kdl","utf8"));
console.log("PASS: layout preview, input event, exported JSON, KDL and exact base file");
