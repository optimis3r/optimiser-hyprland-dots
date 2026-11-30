.pragma library

// Outlines and hinge axes in the original 1672 × 941 lock artwork.
const scenes = {
    infernum: {
        leftHinge: 658, rightHinge: 1014, eyeY: 514,
        left: "M836 133 C738 205 674 295 666 399 L655 864 L836 864 Z",
        right: "M836 133 C929 201 998 297 1006 399 L1014 864 L836 864 Z"
    },
    sanguine: {
        leftHinge: 551, rightHinge: 1121, eyeY: 467,
        left: "M836 142 C757 144 628 167 551 166 L551 800 L836 803 Z",
        right: "M836 142 C918 145 1041 167 1120 166 L1121 799 L836 803 Z"
    },
    overgrowth: {
        leftHinge: 592, rightHinge: 1080, eyeY: 479,
        left: "M836 249 H755 L754 280 H749 L748 249 H702 L701 278 H696 L694 249 H641 L641 297 H635 L632 250 H617 L615 335 H609 L608 295 L601 293 L600 254 H592 V726 H836 Z",
        right: "M836 249 H929 L933 303 H939 L939 249 H984 L986 273 H991 L991 249 H1008 L1009 264 H1014 L1014 249 H1031 L1031 293 H1037 L1040 269 L1040 316 H1046 L1048 249 H1080 V726 H836 Z"
    }
};

function forTheme(theme) {
    return scenes[theme] || null;
}
