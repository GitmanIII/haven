// Unit test for the assignment-matching logic in shell-plugin/background/Background.qml.
// It mirrors screenKeys(), parseAssignments() and assignmentForScreen() from that file
// (they cannot be imported out of QML directly); keep them in sync if either changes.
// `ipc` mirrors Hyprland.monitorFor(screen).lastIpcObject (make/model/serial).

import assert from "node:assert/strict";

function trim(value) {
  return String(value || "").trim();
}

const root = { configState: { version: 1, displays: {} } };

function screenKeys(screen, ipc) {
  if (!screen) return [];
  const connector = trim(screen.name);
  const info = ipc || null;
  const make = trim((info && info.make) || screen.manufacturer);
  const product = trim((info && info.model) || screen.model);
  const serial = trim((info && info.serial) || screen.serialNumber);
  const keys = [];
  if (serial) keys.push([make, product, serial].filter(Boolean).join(":"));
  if (connector) keys.push(connector);
  return keys;
}

function parseAssignments(raw) {
  try {
    const parsed = JSON.parse(String(raw || ""));
    if (!parsed || typeof parsed !== "object" || parsed.version !== 1)
      return { version: 1, displays: {} };
    const source = parsed.displays && typeof parsed.displays === "object" ? parsed.displays : {};
    const displays = {};
    Object.keys(source).forEach(function(key) {
      const value = source[key];
      const k = trim(key);
      if (!k || !value || typeof value !== "object") return;
      const path = trim(value.path);
      if (!path) return;
      displays[k] = { id: trim(value.id), path: path };
    });
    return { version: 1, displays: displays };
  } catch (error) {
    return { version: 1, displays: {} };
  }
}

function assignmentForScreen(screen) {
  const displays = root.configState && root.configState.displays ? root.configState.displays : {};
  const keys = screenKeys(screen);
  for (let i = 0; i < keys.length; i++) {
    const assignment = displays[keys[i]];
    if (assignment && trim(assignment.path))
      return assignment;
  }
  return null;
}

function assignedPaths() {
  const out = [];
  const displays = root.configState && root.configState.displays ? root.configState.displays : {};
  for (const key in displays) {
    const path = displays[key] && displays[key].path ? trim(displays[key].path) : "";
    if (path && out.indexOf(path) === -1) out.push(path);
  }
  return out;
}

// Mirrors pruneNativeSizes(): keep global transition paths plus every
// currently assigned wallpaper path so assigned panels keep decodeSize().
function pruneNativeSizes(globalPaths, nativeSizes, assigned) {
  const kept = {};
  const paths = [...globalPaths, ...assigned];
  for (let i = 0; i < paths.length; i++) {
    if (paths[i] && nativeSizes[paths[i]] !== undefined) kept[paths[i]] = nativeSizes[paths[i]];
  }
  return kept;
}

const dp4 = {
  name: "DP-4",
  manufacturer: "LG Electronics",
  model: "LG ULTRAGEAR",
  serialNumber: "010NTQDHH228",
};
const hdmi = {
  name: "HDMI-A-2",
  manufacturer: "LG Electronics",
  model: "LG ULTRAGEAR+",
  serialNumber: "502NTNH45639",
};

// screenKeys: serial-first key (trimmed, skipping empty parts), then connector.
// Hyprland's lastIpcObject supplies make/model/serial when available.
assert.deepEqual(screenKeys({ name: "DP-4" }, {
  make: "LG Electronics", model: "LG ULTRAGEAR", serial: "010NTQDHH228",
}), ["LG Electronics:LG ULTRAGEAR:010NTQDHH228", "DP-4"]);
assert.deepEqual(screenKeys(dp4), [
  "LG Electronics:LG ULTRAGEAR:010NTQDHH228",
  "DP-4",
]);
assert.deepEqual(screenKeys({ name: "eDP-1" }), ["eDP-1"]);
assert.deepEqual(screenKeys({ name: "DP-1", serialNumber: "S1" }), ["S1", "DP-1"]);
assert.deepEqual(screenKeys(null), []);

// parseAssignments: Haven's shape is { version: 1, displays: { key: { id, path } } }.
const state = parseAssignments(JSON.stringify({
  version: 1,
  displays: {
    "LG Electronics:LG ULTRAGEAR:010NTQDHH228": { id: "6lglqw", path: " /walls/a.png " },
    "DP-4": { id: "x", path: "/walls/conn.png" },
    "empty": { id: "y", path: "   " },
    "weird": null,
  },
}));
assert.equal(Object.keys(state.displays).length, 2);
assert.deepEqual(state.displays["LG Electronics:LG ULTRAGEAR:010NTQDHH228"], {
  id: "6lglqw",
  path: "/walls/a.png",
});
assert.equal(state.displays.empty, undefined);
assert.equal(state.displays.weird, undefined);

// Missing / unreadable / malformed data behaves like stock (no assignments).
assert.deepEqual(parseAssignments("").displays, {});
assert.deepEqual(parseAssignments("{oops").displays, {});
assert.deepEqual(parseAssignments(JSON.stringify({ version: 2, displays: {} })).displays, {});
assert.deepEqual(parseAssignments(JSON.stringify({ version: 1 })).displays, {});

// Serial key wins over connector name.
root.configState = state;
assert.equal(assignmentForScreen(dp4).path, "/walls/a.png");
root.configState = parseAssignments(JSON.stringify({
  version: 1,
  displays: {
    "DP-4": { id: "conn", path: "/walls/conn.png" },
  },
}));
assert.equal(assignmentForScreen(dp4).path, "/walls/conn.png");

// No match for this screen -> null (global background).
assert.equal(assignmentForScreen(hdmi), null);

// Empty path entry is ignored even if present directly in configState.
root.configState = { version: 1, displays: { "HDMI-A-2": { id: "z", path: " " } } };
assert.equal(assignmentForScreen(hdmi), null);

// Global transitions must keep assigned wallpaper native sizes (regression:
// dropping them made assigned panels decode at 0x0 and render transparent).
root.configState = parseAssignments(JSON.stringify({
  version: 1,
  displays: {
    "HDMI-A-2": { id: "a", path: "/walls/a.png" },
    "DP-4": { id: "b", path: "/walls/b.png" },
  },
}));
assert.deepEqual(assignedPaths(), ["/walls/a.png", "/walls/b.png"]);
const sizes = {
  "/walls/a.png": { width: 3840, height: 2160, signature: "1" },
  "/walls/b.png": { width: 1440, height: 2560, signature: "2" },
  "/walls/global.png": { width: 3840, height: 2160, signature: "3" },
  "/walls/old.png": { width: 100, height: 100, signature: "4" },
};
const kept = pruneNativeSizes(["/walls/global.png"], sizes, assignedPaths());
assert.deepEqual(Object.keys(kept).sort(), ["/walls/a.png", "/walls/b.png", "/walls/global.png"]);
assert.equal(kept["/walls/a.png"].width, 3840);
assert.equal(kept["/walls/old.png"], undefined);
root.configState = parseAssignments(JSON.stringify({
  version: 1,
  displays: { "HDMI-A-2": { id: "a", path: "/walls/a.png" } },
}));
assert.deepEqual(assignedPaths(), ["/walls/a.png"]);

console.log("ok assignment logic: 19 assertions");
