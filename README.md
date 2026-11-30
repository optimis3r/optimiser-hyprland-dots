# Vesper theme collection

Five Hyprland 0.57 profiles with top-edge Waybar layouts, custom icons, and matching launcher, terminal, notification, lock, and power screens.

![The Vesper, Infernum, Sanguine, and Overgrowth desktops](previews/collection.jpg)

## Install on Arch Linux

Download or clone the repository, open a terminal in its root, and run:

```bash
bash install.sh
```

Run as your regular desktop user. The installer uses sudo to install the required Arch packages and set up SDDM. It keeps an existing alternative login manager, saves the previous Hyprland loader before replacing it, and copies all five themes into `~/.local/share/vesper`. It also sets up NetworkManager for the next boot when no other network service is configured. When the installer finishes, log into Hyprland. A reboot also starts services newly enabled by the installer.

- `bash install.sh --theme infernum` selects the purple profile. The default on a fresh install is `vesper`. Reinstalling without `--theme` keeps your selection.
- `bash install.sh --no-sddm` leaves the login manager alone.
- `bash install.sh --user-only` copies the rice and writes the Hyprland configuration on an already provisioned system.

Wi-Fi credentials and the Acer Nitro fan-control tool are separate from the rice. Reconnect to your networks in the panel, and install Linux Fan Support separately if you use the hardware popup.

## Try a theme

Run one of these from the project directory while you are in a Wayland session.

```bash
./bin/vesper preview
./bin/vesper preview infernum
./bin/vesper preview sanguine
./bin/vesper preview overgrowth
./bin/vesper preview icarus
```

Add `--reduced-motion` to any line for shorter fades and less travel. Move the pointer to the top edge to reveal Waybar. Click the theme name to launch an app, a workspace slot to switch workspaces, or **Exit preview** to close. The parent compositor may receive Super shortcuts first. The power menu has preview-only buttons that close the menu.

| Theme | Direction and controls | Captures |
| --- | --- | --- |
| **Vesper** | Charcoal etching, reaching hands, and silver Gothic tracery. Cinzel and Roman numerals carry the bar. | [Desktop](previews/desktop.png) · [Launcher](previews/launcher.png) · [Motion](previews/motion.mp4) |
| **Infernum** | A violet moon over a Gothic castle, with Cormorant Garamond display type. **Gates** selects a workspace and **Quiet** toggles Do Not Disturb. | [Desktop](themes/infernum/previews/desktop.png) · [Gates](themes/infernum/previews/action.png) · [Motion](themes/infernum/previews/motion.mp4) |
| **Sanguine** | An oxblood photomontage with a stone angel, etched cross, and Instrument Serif display type. **Capture** copies a selected region and **System** opens btop. | [Desktop](themes/sanguine/previews/desktop.png) · [Launcher](themes/sanguine/previews/launcher.png) · [Motion](themes/sanguine/previews/motion.mp4) |
| **Overgrowth** | A moonlit block-masonry abbey, original pixel icons, and workspace slots. **Craft** opens four desktop tools and **Files** opens Thunar. | [Desktop](themes/overgrowth/previews/desktop.png) · [Craft](themes/overgrowth/previews/action.png) · [Motion](themes/overgrowth/previews/motion.mp4) |
| **Icarus** | A winged falling figure with sculptural musculature, charcoal textures, and fine etched cybersigils. **Lock** immediately opens the themed lock screen. | [Desktop](themes/icarus/previews/desktop.png) · [Launcher](themes/icarus/previews/launcher.png) · [Rest](themes/icarus/previews/action.png) · [Motion](themes/icarus/previews/motion.mp4) |

The shortcut definitions and the utility scripts needed by the desktop live in this project. The collection retains the keyboard shortcuts from the previous setup. **Super+W** picks a wallpaper and its desktop theme, and **Super+T** opens the same theme collection. When importing your own image, pick the palette it should use. The selected image and palette are saved for the next login.

**Super+A** opens ten workspace previews in a five-by-two grid. Hyprland captures whole workspace scenes, so the previews follow the actual desktop layout. Click a preview to switch workspaces, click a window to focus it, or drag a window between previews. Dropping it onto another window creates or joins a Hyprland tab group. Dragging a tab moves that tab on its own. Tabs created inside applications are handled by those applications.

Each bundled wallpaper has its own generated lock artwork, clock typography, date treatment, and password field. The greeter, lock screen, and unlock animation share the selected profile’s [closed gate](shell/lockscreens). Imported wallpapers use the gate of the palette selected in the wallpaper picker. After authentication, Infernum’s arched doors, Sanguine’s cabinet, and Overgrowth’s floodgate swing inside their fixed frames over 540 ms. The live desktop appears through the opening, then the fixed surround fades over 150 ms. Sanguine catches the cabinet latch in the light, and Overgrowth shifts a narrow strip of the water reflection by whole pixels. Vesper’s hands and Icarus’s marble relief part horizontally over the same total of 690 ms. The split plates hold at the seam for the first 62 ms. Reduced Motion uses a 200 ms fade. Each output center-crops the same 1672 × 941 plate in logical coordinates. Portrait screens trim the sides and ultrawide screens trim the top and bottom. The doors and hinges use that same crop. On shortcut, menu, and idle locks, the same timeline runs backward before Hyprlock takes over. The surround fades in and the leaves shut, or the two split halves slide together. Suspend and system session-lock requests acquire the lock immediately. Run `./bin/vesper reveal-preview` inside Hyprland to watch the close and unlock together. The Vesper SDDM installer also disables the greeter’s on-screen keyboard. [Closed, opening and revealed frames for all five themes](previews/scene-transitions.jpg).

Waybar reserves space while visible and returns it to tiled windows when it hides. The network icon shows active Ethernet or Wi-Fi and opens the themed network panel for scans, connections, and Wi-Fi controls. The panel uses NetworkManager with the Python GObject and libnm bindings. Scroll over the speaker or sun icon to adjust the corresponding level. Click the clock to open the calendar.

The autohiding bar uses GTK 3 Waybar and compiles its sliding reveal with `cc` and `pkg-config`. Reduced-motion mode uses a short fade. Preview sessions use private Wayland and D-Bus sockets and temporary app configuration.

## Login screen and file manager

The selected palette styles Thunar and reloads open Kitty windows started through Vesper. To install SDDM support on another machine, run `sudo ./bin/install-sddm-theme` from this directory, optionally passing the initial profile name. The installer backs up the current SDDM configuration. Restart the machine when convenient to load the greeter. It reads the active profile when it starts. On an existing installation, rerun the SDDM installer once to copy updated greeter artwork into its system directory. Subsequent wallpaper switches select the matching gate automatically.

## Popup artwork and terminal

The overview and power grid open at the center. Calendar and network open below the bar, and notifications arrive at the upper right. The panels combine the existing scene underlay with a newly generated material for each profile: etched paper, violet glass, oxblood rose paper, mossy masonry, or feathered marble. Arrow keys move through the ten overview tiles, and Enter selects one.

Workspace switches fade the windows and briefly reveal the selected material along the wallpaper edge on the affected output. Reduced Motion removes that movement and calendar travel. Region captures freeze the desktop before selection and show a short outline after the crop succeeds. Wallpaper changes and capture use the same session lock so a snip can wait for the wallpaper to settle.

Interface sounds start muted. Choose **Quick settings → Interface sounds → Enabled** for short, profile-specific audio feedback on volume changes and screenshots. Waybar tooltips and desktop windows also use rounded edges.

Kitty displays a themed Fastfetch card when it starts a new interactive shell. Run `fastfetch` inside a themed terminal to show it again. Narrow terminals and redirected output still get the system details in text. The linked galleries show the prior layouts. The current popup art lives in each profile’s `assets/underlay.jpg`, the terminal portrait in `assets/fetch.png`, and the terminal modules and colors in `kitty/fastfetch.jsonc`.

[Launcher and menu gallery](previews/popups.jpg) · [Fastfetch gallery](previews/terminals.jpg) · [Icarus notifications](themes/icarus/previews/drawer.png) · [Icarus power menu](themes/icarus/previews/power.png) · [Icarus Fastfetch](themes/icarus/previews/terminal.png)

## Artwork and type

The Black Gothic wallpaper combines the two supplied monochrome references into one etched plate. Infernum and Sanguine adapt the supplied violet castle and oxblood collage to wide desktops. Overgrowth is an original block-built abbey with a mossy night palette.

The display faces are [Cinzel](https://fonts.google.com/specimen/Cinzel), [Cormorant Garamond](https://fonts.google.com/specimen/Cormorant+Garamond), and [Instrument Serif](https://fonts.google.com/specimen/Instrument+Serif). Their licenses are included with the font files.

- **Icarus.** The artwork was generated from the user’s Gothic sigilism and winged physique references. The wallpaper supplies separate crops for popup backgrounds and terminal art. [Crop and icon script](themes/icarus/assets/draw-art.py)
