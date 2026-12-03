// User settings, shared by the overview and its bar widget. They live inline on
// the widget's bar layout entry in shell.json.

var DEFAULTS = {
  orientation: "horizontal",
  verticalSide: "right",
  edgeEnabled: true,
  duration: 1300,
  cardWidth: 112,
  cardGap: 10,
  panelMargin: 44,
  sideMargin: 12
}

var LIMITS = {
  duration: [300, 10000],
  cardWidth: [64, 360],
  cardGap: [0, 64],
  panelMargin: [0, 400],
  sideMargin: [0, 400]
}

function integer(value, key) {
  var n = typeof value === "number" ? value : NaN
  if (!isFinite(n)) return DEFAULTS[key]
  return Math.round(Math.max(LIMITS[key][0], Math.min(LIMITS[key][1], n)))
}

// shell.json is hand-editable, so every value is validated before use.
function normalize(entry) {
  var e = entry || {}
  var out = {
    orientation: e.orientation === "vertical" ? "vertical" : DEFAULTS.orientation,
    verticalSide: e.verticalSide === "left" ? "left" : DEFAULTS.verticalSide,
    edgeEnabled: typeof e.edgeEnabled === "boolean" ? e.edgeEnabled : DEFAULTS.edgeEnabled
  }
  for (var key in LIMITS) out[key] = integer(e[key], key)
  return out
}

function findEntry(barConfig, id) {
  var layout = barConfig && barConfig.layout
  if (!layout) return null
  for (var section in layout) {
    var entries = layout[section]
    if (!entries) continue
    for (var i = 0; i < entries.length; i++) {
      if (entries[i] && entries[i].id === id) return entries[i]
    }
  }
  return null
}
