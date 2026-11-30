.pragma library

const profiles = {
    vesper: { name: "Black Gothic", surface: "#121315", panel: "#1d1e22", edge: "#494b52", ink: "#ecebef", muted: "#bbbcc3", accent: "#d2d5de", lockRadius: 4, lockSide: "left", lockDate: "dddd, d MMMM", lockError: "#e9a09c", font: "Cinzel", fontFile: "Cinzel.ttf" },
    infernum: { name: "Infernum", surface: "#17141b", panel: "#211b28", edge: "#504359", ink: "#e4d9e9", muted: "#c2b2c8", accent: "#c9a8d7", lockRadius: 22, lockSide: "left", lockDate: "dddd, d MMMM", lockError: "#f2a3bc", font: "Cormorant Garamond", fontFile: "CormorantGaramond.ttf" },
    sanguine: { name: "Sanguine", surface: "#171316", panel: "#22191d", edge: "#52353c", ink: "#eee2e0", muted: "#cbb7b9", accent: "#e1939e", lockRadius: 6, lockSide: "right", lockDate: "d MMMM · dddd", lockError: "#ff98aa", font: "Instrument Serif", fontFile: "InstrumentSerif.ttf" },
    overgrowth: { name: "Overgrowth", surface: "#1b221d", panel: "#2c362b", edge: "#55634a", ink: "#e5e1c9", muted: "#c2bea5", accent: "#bbcb99", lockRadius: 2, lockSide: "left", lockDate: "ddd  /  dd MMM", lockError: "#f5a580", font: "JetBrains Mono", fontFile: "" },
    icarus: { name: "Icarus", surface: "#101011", panel: "#19191b", edge: "#474749", ink: "#efeeeb", muted: "#b7b7b8", accent: "#f5f3f1", lockRadius: 1, lockSide: "left", lockDate: "d MMMM yyyy", lockError: "#e7aaa3", font: "FreeSerif", fontFile: "" }
};

function forTheme(theme) {
    return Object.prototype.hasOwnProperty.call(profiles, theme) ? profiles[theme] : profiles.vesper;
}
