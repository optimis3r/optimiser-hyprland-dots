.pragma library

const profiles = {
    vesper: { name: "Black Gothic", surface: "#121315", panel: "#1d1e22", edge: "#494b52", ink: "#ecebef", muted: "#bbbcc3", accent: "#d2d5de", font: "Cinzel", fontFile: "Cinzel.ttf" },
    infernum: { name: "Infernum", surface: "#17141b", panel: "#211b28", edge: "#504359", ink: "#e4d9e9", muted: "#c2b2c8", accent: "#c9a8d7", font: "Cormorant Garamond", fontFile: "CormorantGaramond.ttf" },
    sanguine: { name: "Sanguine", surface: "#171316", panel: "#22191d", edge: "#52353c", ink: "#eee2e0", muted: "#cbb7b9", accent: "#e1939e", font: "Instrument Serif", fontFile: "InstrumentSerif.ttf" },
    overgrowth: { name: "Overgrowth", surface: "#1b221d", panel: "#2c362b", edge: "#55634a", ink: "#e5e1c9", muted: "#c2bea5", accent: "#bbcb99", font: "JetBrains Mono", fontFile: "" },
    icarus: { name: "Icarus", surface: "#101011", panel: "#19191b", edge: "#474749", ink: "#efeeeb", muted: "#b7b7b8", accent: "#f5f3f1", font: "FreeSerif", fontFile: "" }
};

function forTheme(theme) {
    return Object.prototype.hasOwnProperty.call(profiles, theme) ? profiles[theme] : profiles.vesper;
}
