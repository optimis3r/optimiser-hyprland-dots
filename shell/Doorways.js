.pragma library

// Mask images and hinge axes in the original 1672 × 941 lock artwork.
const scenes = {
    infernum: {
        name: "infernum",
        leftHinge: 658, rightHinge: 1014, eyeY: 514
    },
    sanguine: {
        name: "sanguine",
        latch: true, leftHinge: 551, rightHinge: 1121, eyeY: 467
    },
    overgrowth: {
        name: "overgrowth",
        pixel: true, leftHinge: 592, rightHinge: 1080, eyeY: 479
    }
};

function forTheme(theme) {
    return scenes[theme] || null;
}
