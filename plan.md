# Vesper Rice — Motion and Creative Direction Plan

A theme-by-theme creative brief for extending the five Vesper profiles. The ideas below are proposals for future implementation. Artwork-led moments use newly generated raster imagery in each profile's established visual language. No hand-drawn substitutes, generic cross motifs, or motion that covers the user's work.

## Creative rules shared by every theme

- **Keep the desktop legible.** Reserve long movement for unlock, login, workspace changes, and deliberate panel entry. Keep hover, focus, and status feedback short.
- **Give every transition a visible cause.** A panel emerges from the edge it belongs to. A workspace change carries a small amount of direction. A lock reveal opens the scene's own gate.
- **Use image generation for illustrative content.** Generate art from the supplied wallpaper palette, lighting, material, and composition. Build motion from existing artwork through masks, compositing, and compositor transforms. Do not add hand-drawn ornament as a stand-in for generated detail.
- **Protect the existing art.** Use wallpaper-specific crops, lighting, and composition. Avoid placing a clock, pop-up, cursor, or bright notification over the scene's focal point.
- **Keep desktop actions quick.** Most frequent bar, launcher, and setting responses should feel immediate. Save longer, more theatrical motion for login, unlock, and other rare transitions.
- **Make each animation interruptible.** A second shortcut, click, workspace switch, relock, or theme change should finish safely from the current state. No stuck overlays or blank frame.
- **Respect reduced motion.** Replace depth, parallax, and large spatial shifts with short fades. Preserve clear input and focus feedback.
- **Keep the whole set cohesive.** Reuse timing and interaction rules across profiles. Let each theme's material, palette, sound design, and scene determine its character.
- **Avoid unnecessary decoration.** Animated particles should be sparse, low contrast, and confined to moments when they serve the scene. Never keep wallpaper effects running underneath work.

## Theme 1 — Vesper · Black Gothic

**Visual language.** Soot-dark monochrome collage, silver etching, reaching hands, fine tracery, distressed photographic grain, Cinzel display type, and a quiet charcoal desktop. The lock art has hands reaching across a central seam. Keep their fingertips as the emotional focus.

### Motion concepts

1. **Fingertip separation at unlock.** Continue the current horizontal split. Add a moment of tension as the two halves begin to separate, then reveal the active desktop. Keep the existing image plate undistorted and preserve the exact contact point until motion begins.
2. **Etched reveal on login.** Reveal generated black-paper and silver-engraving login artwork using a gentle exposure lift, as if an archival print is appearing from darkness. Keep the login form steady and readable.
3. **Tracery workspace change.** Use slim silver tracery along the outgoing and incoming workspace edges as a generated texture treatment. Let the new desktop appear below the departing one with only a restrained depth shift.
4. **Archive drawer.** Let the overview enter like a thin cabinet drawer, with the gallery rising just enough to suggest a dark folio opening. Keep thumbnails still after entry.
5. **Notification as a plate.** Fade notifications in over a subdued charcoal panel with a narrow etched edge. Let the panel settle once, with no ongoing shimmer.
6. **Launcher focus as engraved light.** Move keyboard focus with a brief silver edge and small luminance change. Do not animate every menu row independently.
7. **Calendar phase transition.** Slide the month grid a short distance in the direction of travel. Use muted monochrome moon photography only as a background texture when a supplied/generated asset exists.
8. **Power choices as reliquary tiles.** Fade the controls in with shallow depth. Keep their icons and labels static and obvious.
9. **Screenshot capture confirmation.** Show a very brief dark-to-silver frame around the selected region or a small photographic flash, then get out of the way.
10. **Wallpaper transition.** Use a slow exposure dissolve between monochrome plates. Align the tonal range so a bright wallpaper does not flash when changing from a dark one.
11. **Waybar reveal.** Retain the existing restrained top-edge movement. Let a fine silver border become visible with the bar and disappear with it.
12. **Idle scene.** If desired, use an opt-in wallpaper-only slow grain shift or near-static light drift. Keep the effect off by default and freeze it while capturing screenshots.

### Generated asset direction

Commission image-generation prompts around black copperplate etching, aged silver leaf, smoke-black paper, hands reaching across negative space, and fine archival grain. Generate wide lock and login plates plus small, low-detail panel textures from the same lighting setup. Keep the human hand pose anatomically clear and unaltered between paired door panels.

## Theme 2 — Infernum · Purple Gothic

**Visual language.** Violet moon, clouded night, castle on a height, deep purple shadows, lit windows, pointed stone arch, Cormorant Garamond display face. The lock image centers a closed arched castle door under a fixed moon.

### Motion concepts

1. **Arched gate opens in place.** Animate the two door leaves from their actual arched boundaries and hinge positions. The surrounding castle and moon remain fixed. Reveal the current desktop through the opening, then let the scene recede cleanly.
2. **Moonlit login reveal.** Let the generated login scene arrive from the night sky with a tiny exposure rise. Keep the moon fixed, preserve the castle silhouette, and give the sign-in surface a violet stone edge.
3. **Gate-to-workspace transition.** Use the arch as a brief framing device at workspace changes. A faint generated arch silhouette can close and reopen over the new wallpaper, with the movement kept much shorter than unlock.
4. **Workspace gates.** Present the ten-workspace overview as ten small castle windows. The active workspace glows softly. Selecting one should make its window brighten and then resolve directly into the desktop.
5. **Gates menu selection.** Since “Gates” already names workspace selection, have the selected row's violet window light once. Keep the list stable so selection remains easy.
6. **Network panel as a castle map.** Animate signal strength with a small change to the existing symbol. Bring connection details in as a compact stone panel, without a sprawling illustrated map.
7. **Notification as a high window.** Place a generated stained-glass-like violet texture in the panel background at very low contrast. The notice itself arrives with a short upward settle.
8. **Calendar moonlight.** Month changes travel horizontally like clouds. Use a small moon phase as static supporting art only if it stays subordinate to the dates.
9. **Power menu as a portcullis.** Raise a narrow top edge to uncover the controls. Keep the controls in a fixed grid, then reverse the same movement to close.
10. **Launcher as a tower opening.** Reveal the application list with a vertical lift and soft violet backlight, echoing the upward silhouette of the castle spire.
11. **Waybar active workspace.** Give the active workspace a restrained violet glow and narrow lower edge. No repeated pulsing.
12. **Wallpaper transition.** Preserve the moon's position or fade it gently where compositions differ. Let the castle arrive through drifting cloud-mask shapes rather than a sudden zoom.
13. **Quiet mode.** Mute the status icon once with a brief dimming transition, then leave it still.
14. **Unlock close.** If a user relocks during the reveal, the arched leaves return to their closed positions around the lock art before the password screen appears.

### Generated asset direction

Use generated violet night studies with detailed castle stone, luminous but legible windows, turbulent cloud texture, and restrained amethyst highlights. Generate paired door states from one composition so arch geometry, door handles, and moon placement stay consistent.

## Theme 3 — Sanguine · Oxblood Memento Mori

**Visual language.** Oxblood collage, mourning angel, lunar imagery, roses, photographic ephemera, black cabinet, silver and tarnished brass, Instrument Serif. The lock art centers a richly ornamented cabinet with paired doors.

### Motion concepts

1. **Reliquary cabinet opens.** Swing only the generated cabinet doors around the pictured outer hinges. Keep the angel, moon, candle, flowers, cards, and room fixed. Let the live desktop show through the cabinet opening.
2. **Hinge and latch response.** Give the center latch a brief warm metallic glint immediately before the doors begin to move. The glint is a generated detail in the artwork or a light pass derived from it, not a drawn symbol.
3. **Login as a mourning portrait.** Reveal the generated portrait and collage with a restrained crossfade. Keep the sign-in controls on the open negative-space side, matching the right-aligned clock.
4. **Rose-petal workspace handoff.** Use one or two dark petal-like generated masks to frame the workspace change. Avoid scattering many moving particles over the desktop.
5. **Notification as a keepsake.** Let a photographic card settle into the drawer with a shallow drop and gentle shadow. Keep the notification text stationary after it lands.
6. **Screenshot capture.** Signal a successful capture with a quick flash inspired by a silver-gelatin print, then show the usual unobtrusive confirmation.
7. **Calendar as a lunar card.** Move between months like sliding one photographic card over another. Keep dates aligned to a fixed grid.
8. **Power panel as a cabinet drawer.** Pull the action panel upward by a short distance with a dark velvet surface and muted metallic rim.
9. **Launcher focus.** Use a faint oxblood highlight around the active result. Bring the preview artwork into focus with a brief opacity change, without moving results.
10. **Wallpaper changes.** Use a darkroom-style dissolve. Let warm highlights emerge gradually, avoiding high-contrast flashes across black and scarlet art.
11. **Waybar state.** Use a fixed oxblood active marker. Let changes crossfade to the new workspace or status symbol.
12. **Lock failure feedback.** Use a quick, calm red wash confined to the input field, then return immediately to the normal state. Keep failure text readable.
13. **Reduced-motion expression.** Replace petal masks and cabinet depth with short fades and clear input-field color feedback.

### Generated asset direction

Generate layered analog photo-collage artwork with consistent angel identity, rose placement, eclipse lighting, cabinet proportions, grain, and deep red palette. Generate alternate atmospheric crops from the same scene for menus and notification backdrops. Avoid textual tarot labels or generated lettering in the UI art.

## Theme 4 — Overgrowth · Moonlit Pixel Abbey

**Visual language.** Pixel-art abbey, block masonry, forest, water, moss, amber lanterns, square-edged controls, JetBrains Mono. The lock image contains a centered, pixel-defined wooden floodgate within a mossy stone frame.

### Motion concepts

1. **Pixel gate lifts open.** Animate the actual two wooden leaves around their hinges, preserving their block edges. Keep the stone arch and lanterns still, and reveal the desktop through the gap. Use integer-scaled pixels where practical to avoid blur.
2. **Water ripple at unlock.** Add a short generated/reflected ripple underneath the gate as it opens. Keep it local to the water and stop it with the transition.
3. **Login lanterns.** Let existing amber lanterns brighten slightly as the form becomes visible. Do not make them flicker continuously.
4. **Workspace as adjoining ruins.** Change workspaces with a fast side-to-side parallax between blocky foreground masonry and distant forest. Keep the actual application windows settled.
5. **Overview as a pixel map.** Use ten identical pixel-framed workspace tiles. A selection can step to the chosen tile with a quick, grid-snapped highlight.
6. **Craft launcher.** Enter the two-by-two craft choices with a brief pixel-snapped expansion. Keep icon art generated or from the theme's existing custom icons.
7. **Notification as a signboard.** Let a square wooden signboard appear at the edge and settle into position. Keep the text on a stable high-contrast inner surface.
8. **Calendar grid.** Keep all date cells snapped to the same pixel grid. Month changes can shift the whole grid by one small step with no staggered digits.
9. **Power controls.** Use a block-built lift or sliding hatch to expose the actions. Use the same control locations every time.
10. **Volume and brightness.** Step the existing bar fills in discrete increments. Add a short color response at each level change, with no elastic bounce.
11. **Wallpaper changes.** Prefer a wave moving across the scene in broad pixel bands. Keep the original pixel scale and palette without smoothing.
12. **Ambient idle.** Optional isolated lantern glow and small water shimmer, only while the desktop is idle. Pause under windows, screenshots, low-power state, or reduced motion.
13. **File manager theme.** If future theme-specific file-manager chrome gains motion, keep it pixel-snapped and use the same moss and amber accents as the desktop.

### Generated asset direction

Use image generation with an explicit polished pixel-art brief, controlled cluster size, limited palette, and block-based architectural structure. Generate matching closed and open gate artwork with identical tiles and lantern placement. Preserve pixel edges at display scale; avoid smooth 3D treatment.

## Theme 5 — Icarus · Falling Marble

**Visual language.** Monochrome winged figure, dark stone, sculpted feathers, charcoal grain, FreeSerif typography, restrained steel highlights. The lock art focuses on a marble relief that spans the central seam.

### Motion concepts

1. **Wing and figure part horizontally.** Keep the current horizontal split for the figure and wing relief. The seam opens with a subtle pause, then reveals the live desktop over the shared theme transition.
2. **Feather-light login appearance.** Let the generated monochrome lock plate emerge from black through a soft exposure lift. Keep the wing's brightest feathers away from the clock and field.
3. **Workspace as descent.** Move distant background layers downward by a small amount as the next workspace appears, suggesting descent while keeping the application content still.
4. **Overview as a triptych.** Arrange ten workspace previews in the existing rectangular grid with monochrome frames. Use one low-motion highlight to mark the active desktop.
5. **Rest action.** Let the Rest control enter with a soft fade and settle. Avoid spinning or falling imagery that could imply a destructive or ambiguous action.
6. **Notification as an archival photograph.** Use a generated grayscale photographic card with a quiet border. Fade it in with minimal displacement.
7. **Calendar shadow.** Shift between months with a short shadow crossfade, keeping the numbers fixed to their cells.
8. **Screenshot confirmation.** Use a small luminance pulse at the selected area, then fade it out. Avoid a full-screen flash.
9. **Power menu.** Let controls appear in a narrow monochrome panel with an upward fade. Maintain clear contrast and stable selection.
10. **Launcher focus.** Use a thin pale edge and a restrained focus lift. Keep results still.
11. **Wallpaper change.** Use a smooth monochrome dissolve, keeping the transition free of hue shifts.
12. **Waybar state.** Treat the bar as a thin steel engraving. Fade the active marker to its new place without moving the labels.
13. **Reduced motion.** Keep the same monochrome exposure fade with no parallax or large spatial movement.

### Generated asset direction

Generate black-and-white marble studies with consistent figure pose, feather anatomy, carved cloth, stone grain, and light direction. Keep open space in the upper-left and bottom-center UI areas. Create alternate menu crops from the same generated image rather than adding graphic drawings.

## Cross-theme systems worth planning

### Lock, greeter, and authentication

- Use one clear transition contract for boot, successful unlock, relock, failed authentication, and interruption.
- Match generated asset identity between SDDM, Hyprlock, and the reveal. Keep credential handling and PAM behavior outside the animation layer.
- Design the artwork around safe zones for clock, date, password field, keyboard focus, and failure feedback.
- Let the live desktop show through only when the door or split reaches a deliberate opening threshold.
- Test ultrawide, portrait, scaled, and multi-monitor layouts with wallpaper crop behavior documented for each.

### Workspaces and windows

- Give each workspace a restrained identity through the active theme's material and motion direction.
- Use stable window previews. Animate the overview container, not every thumbnail independently.
- Make drag transitions follow the grabbed tab/window, with clear drop affordances and minimal motion after release.
- Keep workspace switching quick and avoid transforming readable content.

### Pop-ups and status

- Let pop-ups enter from their actual anchor: top bar, right-side notification area, centered power controls, or selected workspace.
- Match panel opacity and artwork contrast to the user's current theme.
- Use one motion rule for opening and closing each component.
- Make audio, brightness, network, battery, and workspace feedback update immediately and remain readable.
- Avoid repeating motion for ongoing status changes or passive notifications.

### Wallpaper and appearance changes

- Treat a theme switch as a coordinated palette, wallpaper, control, and font change.
- Keep high-contrast transitions from flashing. Respect reduced motion and screenshot capture.
- Consider a short confirmation card identifying the chosen profile, then remove it without requiring a click.
- If a custom wallpaper is assigned to a profile, preserve that profile's motion identity while adapting crop and contrast.

### Build and review order

1. **Lock/reveal.** This is rare, expressive, and already has dedicated generated art. Finalize hinge masks and the two horizontal variants.
2. **Workspace switch and overview.** Ensure the transition never hides the focused window or alters the captured preview.
3. **Waybar and panels.** Keep daily controls concise and fast. Review hover, keyboard focus, scroll adjustments, open, close, and hidden-bar geometry.
4. **Notifications, calendar, power, and launcher.** Apply each theme's material with the same interaction contract.
5. **Wallpaper changes and optional ambience.** Add only after screenshot stability, reduced motion, low-power behavior, and CPU usage are clear.

For every implemented idea, review the actual rendered animation at normal speed, inspect its opening and closing frames, test interruption, and verify the current theme, reduced motion, screen scaling, and screenshot behavior. The durations in this brief are starting ranges; retain the already requested 0.69-second unlock duration unless a later decision explicitly changes it.

## Expanded scene concepts

These concepts push beyond standard fade, slide, and scale motions. Each one uses the existing scene as a source for generated companion imagery, careful masking, or a compositor effect. Treat them as art direction and interaction studies, then select the ideas that remain clear during real desktop use.

## Vesper — additional creative directions

14. **The held breath.** For the rare unlock moment, hold the touching fingertips perfectly still for a brief beat. Let only the charcoal field soften, then separate both halves. The pause should feel deliberate without adding time to common shortcuts.
15. **Silver exposure sweep.** A narrow light passes over the etching once as the lock screen becomes visible. The hand image stays fixed. Keep the sweep broad, dim, and short enough that it reads as reflected light rather than a scanning effect.
16. **Smoke-darkened print edges.** During wallpaper changes, ease in the incoming image at the center while the edges remain dark for a few frames. Avoid a vignette that persists after the transition.
17. **Folio spread.** In the workspace overview, the ten previews can briefly align into a contact sheet, then separate into their regular grid. Selection follows the cursor or keyboard focus without thumbnail movement.
18. **Focus like an engraved plate.** On keyboard focus, fade a fine rectangular contour into place around a control. Use existing image texture or generated etched borders, not a hand-drawn ornament.
19. **A quiet lock confirmation.** When locking begins, lower the wallpaper exposure while the hands return to their closed position. The password UI appears only after the selected lock plate is fully stable.
20. **The archive tab.** New notifications can enter with a slight shift in paper tone, like a fresh sheet placed over an archive card. Keep one notification still while the user reads it.
21. **Silver dust as a one-time cue.** A few tiny generated flecks may appear around the opening seam at unlock. They should travel only a short distance and disappear before the live desktop is fully visible.
22. **Paired desktop frames.** For screenshots or recording, optionally show a tiny static label for the selected profile after a wallpaper switch. Let it use Cinzel and silver ink, then dismiss on its own.
23. **Material vocabulary.** Keep metal edges crisp, charcoal fields soft, and the engraved image still. Use motion to reveal changes in light and framing, rather than making the hands themselves feel rubbery.

## Infernum — additional creative directions

15. **The moonlit threshold.** As the gate opens, the visible desktop gains brightness from the exact central gap outwards. Keep the moon and castle silhouette static so the movement reads as a real opening in the scene.
16. **Window lights answer selection.** In the ten-workspace overview, let each active tile's windows brighten softly from bottom to top. Use a single quick pass on selection, with no ongoing flicker.
17. **Cloud curtain.** For an optional login reveal, a generated cloud layer crosses the sky behind the fixed moon, exposing the castle as it passes. Generate cloud and castle as aligned assets from the same composition.
18. **Glass reflections.** A focused button may receive one brief violet reflection, like moonlight on a lancet window. Keep the control silhouette and text fully opaque.
19. **Stone depth on panels.** A pop-up can reveal a very low-contrast generated stone texture from the lower edge. The texture remains static once shown.
20. **A descending spire.** On workspace change, let a narrow distant spire silhouette drift down by a few pixels while the actual application layer changes. Avoid shifting the foreground castle door.
21. **Constellation as wayfinding.** Optional workspace numbers can sit inside generated window glows. The active workspace appears as one stable lit opening, with no animated star field.
22. **Echoing portcullis.** Opening the power panel could lower a narrow architectural edge first, then reveal the controls immediately behind it. The controls themselves remain still.
23. **Ambient weather states.** If weather display is enabled, use a generated night-sky mood tile and a subdued cloud change. Do not add animated weather when the widget has no current data.
24. **Doorway relock.** When relocking, reverse the doorway motion with a gentle deceleration so the gate meets cleanly at its center seam. The desktop should remain visible until the doors have covered the usable area.
25. **Moonlight accessibility state.** For high contrast, increase the dim purple panel backing rather than brightening the entire scene. Keep clock and date readable over cloud texture.

## Sanguine — additional creative directions

14. **Portrait and cabinet parallax.** During the rare login reveal, move the distant eclipse and foreground cabinet by slightly different amounts. Keep the angel profile still and let its gaze lead toward the sign-in surface.
15. **A latch before the swing.** At unlock, the two center handles separate by a hair before the cabinet leaves move. Use a generated door-state pair for believable hardware continuity.
16. **Developing print.** Reveal the desktop through a subtle photographic exposure change while the doors open. Avoid noisy film grain that could distract from text or cursor detail.
17. **Wax-seal confirmation.** For a successful screenshot or completed theme change, show a small generated wax seal motif as a static badge. Keep it temporary and place it away from the focal art and active controls.
18. **Keepsake stack.** Let a notification drawer look like three or four aligned archival cards. Only the top card moves on entry. Avoid individually flying cards.
19. **Eclipse calendar.** Use a generated moon shadow as a small static month marker. A month change can shift the shadow once while the date grid crossfades in place.
20. **A rose-garnet focus cue.** Focus transitions deepen from muted rose to garnet over a narrow outline. Avoid pulsing red, which reads as an alarm.
21. **Velvet power drawer.** Reveal the power panel from a dark velvet fold. Keep the actual Restart and Shut down controls at stable positions.
22. **Darkroom wallpaper swap.** Let the incoming wallpaper resolve from one or two larger photographic areas. No strobe, full-screen white flash, or blinking exposure.
23. **Still life selection.** The active workspace tile may receive a slightly warmer highlight that catches the rose, moon, or cabinet detail in its generated preview.
24. **A single drifting petal.** A generated petal may cross the background once during a theme change, then stop. Never animate it on idle or hover.
25. **Angel as an anchor.** Keep the stone angel fixed during transitions. Its stillness makes the cabinet's opening and the collage's layered movement feel intentional.
26. **Mourning portrait shutdown.** The shutdown panel may settle into a closed photographic case after the user chooses the action, while retaining a clear cancel interval before the system command runs.

## Overgrowth — additional creative directions

14. **Hinges made of pixels.** Let the gate's copper hinge plates stay pinned to the stone while the wooden leaves swing. Keep the image texture aligned to whole pixels throughout the turn.
15. **Lantern path.** On workspace selection, briefly light a path of two or three existing lanterns toward the chosen preview, then leave the selected tile highlighted.
16. **Water reflection reveal.** As the gate opens, reveal its reflection in the water from the center out. Generate the reflected layer from the same scene so its structure stays matched.
17. **Pixel rain at login.** A rare login moment can introduce a few blocky raindrops against the distant forest. Keep the UI and center floodgate dry and readable.
18. **Map room overview.** Show the 10 desktops as a pixel map with consistent tile sizes. A keyboard selection steps through a crisp highlight with no free-floating movement.
19. **Crafting completion.** When a user launches a Craft tile, briefly build its frame in discrete block-sized stages. Keep this under a quarter-second and never delay app launch.
20. **Firefly cursor companion.** An optional low-contrast generated firefly glow can follow the pointer only over empty desktop space. Disable it over windows, text selection, screenshot capture, and reduced motion.
21. **Lantern temperature.** A night or battery-saving state could shift lantern light from warm amber to a softer olive. Do not flicker or change brightness repeatedly.
22. **Block-built notification queue.** New notices can stack by shifting the whole stack one cell at a time. Preserve the current notice's position while it is being read.
23. **Water-level wallpaper transition.** A broad horizontal wave can uncover the next wallpaper as if water changes level. Keep the effect pixel-snapped and make it short.
24. **Moss as a reveal edge.** A panel may have a generated mossy edge texture at its entrance. Keep the texture fixed after the panel arrives.
25. **Pixel weather.** Weather symbols can be small generated pixel scenes within their own widget area. Do not alter the system wallpaper to indicate weather.
26. **Night creatures, selectively.** A tiny generated firefly or moth can appear only in a dedicated welcome or lock moment. It should not wander behind normal work or repeat on every notification.

## Icarus — additional creative directions

14. **Wing feather release.** A few generated feathers may separate from the wing at unlock, but stay behind the live desktop layer and fade quickly. Preserve the main marble relief as a coherent image.
15. **Gravity settles.** On workspace change, allow the incoming background frame to settle down by a few pixels. Keep application windows steady and avoid making the text feel as if it is falling.
16. **Marble exposure.** The login plate may emerge through a soft silver exposure, with the wing highlights appearing last. Keep the password field over a deep black safe zone.
17. **Stone dust, not sparks.** A very sparse cloud of generated marble dust can emerge from the center seam during the first unlock. Fade it before it reaches the clock or password region.
18. **Triptych preview.** The overview grid can borrow the composition of a photographic contact sheet, with subtle pale borders and one active print. Keep all ten tiles equal and rectangular.
19. **Feather-shaped quiet badge.** If a mute state needs extra acknowledgement, show a static generated feather silhouette beside the icon. Use a normal icon for everyday state changes.
20. **Shadow calendar.** Month navigation can move a soft gray shadow beneath the month title while the day cells crossfade. Numbers stay in place.
21. **Archived notification.** Let notices arrive like a monochrome photograph sliding into a dark mount by a few pixels. Add no paper wobble.
22. **Steel highlight.** A selected power action can catch a thin white edge and a short highlight pass. Keep text at full opacity.
23. **Falling figure remains still.** Use changes in light and depth around the sculpture rather than animating the figure's limbs or fabric. This preserves the generated image's sculptural quality.
24. **A clear landing frame.** After any transition, let the normal desktop settle with no residual vignette, blur, feathers, or transformed windows.
25. **Contrast by shadow.** If the pale wing sits behind a panel, deepen the panel surface slightly before making the text brighter.
26. **Generated monochrome studies.** Create matching crops for the lock screen, overview surface, and notification edge from one image generation family. Keep figure identity and feather lighting consistent.

## Shared premium motion details

- **Use material-specific response.** Stone should ease with weight. Paper should settle without bounce. Glass can catch one restrained reflection. Pixel art should step at exact increments. Fabric should fold only where the actual artwork supports a fold.
- **Give entrance and exit a shared origin.** A panel closes toward the same edge or anchor it used to open. The pointer, focus, and active selection remain attached to the underlying control.
- **Separate the layers deliberately.** Lock-screen surrounds, gates, moon or eclipse, foreground elements, and UI surfaces should be generated from a single consistent art direction. If derived layers are needed, ask image generation for aligned plates with matching camera, lighting, and crop.
- **Let focus arrive before detail.** Show the major shape first, then finish the contrast and border. Keep labels and controls static during the transition.
- **Use depth sparingly.** A shallow scale or perspective cue can make one deliberate transition feel physical. Do not give every menu a camera move.
- **Keep audio optional and restrained.** If the user enables interface sounds, use short original generated textures matched to each material, such as a soft paper slide, muted latch, low stone movement, water ripple, or feather hush. Provide a global mute, avoid system sounds on repeated keys, and never play sound at login without an opt-in.
- **Make waiting visible when it matters.** A long scan, connection attempt, or screenshot write should show a stable progress state. Animate only the progress indicator; do not repeatedly shake the panel.
- **Define a still frame for capture.** Support a screenshot freeze that stops ambient effects and completes or pauses transitions without changing the underlying wallpaper. Resume only after the capture action completes.
- **Stagger only meaningful layers.** For rare cinematic moments, give scene, door, and desktop distinct phases. For frequent UI, reveal the component as one unit.
- **Keep failure motion quiet.** Authentication failure, network loss, low battery, and missing devices need a fast, local cue and readable status text.

## Optional art and asset package

A coherent premium expansion could generate the following companion artwork for each theme.

1. **Closed lock plate.** Full-resolution wallpaper composition with deliberate clock and password safe zones.
2. **Open-door underplate.** Same camera and lighting with doors open and the interior dark enough for the live desktop to show through.
3. **Background plate.** The same scene without the doors, for clean hinge masking and relock transitions.
4. **Foreground details.** Door handles, hinges, foliage, candlelight, feather edges, or lantern glows as isolated generated layers when they need independent motion.
5. **Popup crop family.** Wide and tall generated background crops for overview, network, calendar, notification, launcher, and power surfaces.
6. **Small feedback textures.** Generated but static metallic, stone, vellum, moss, or charcoal materials sized for tiny borders and selection highlights.
7. **Preview stills.** One closed frame, one mid-transition frame, and one fully revealed frame at landscape and portrait sizes for each profile.

All generated plates should share camera angle, lighting direction, material, color grade, and subject placement. Keep every layer aligned to a fixed canvas so there is no visible drift when it is composited.

## New concept selection filter

Before implementation, score each idea on four questions.

- **Does the theme image clearly support the idea?**
- **Does it make the state change easier to understand?**
- **Can it finish quickly enough for the frequency of that action?**
- **Can it be done with generated assets and clean compositing without hand-drawn stand-ins?**

Prioritize concepts with a strong scene connection and an immediate functional cue. Keep high-theatre effects for unlock and login; keep the rest of the desktop calm enough for daily work.
