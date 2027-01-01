# Design guidelines

Every page of the web UI follows these guidelines for look and motion.
Each page's layout is designed for its use case, when the page comes up.
This file lives here until the guidelines move to the [design](https://gitea.thecluster.io/design) org.

## Influences

| Source | What Safir takes |
| --- | --- |
| [bloody-mary](https://bloody-mary.lakebed.app/) | The overall feel: a strict palette on black, large art behind text, crisp motion, a pixel font paired with a sans |
| Plexamp | Calm, minimal and consistent screens, with soft static and gradients |
| [radeon-neon](https://gitea.thecluster.io/design/radeon-neon) | Neutral greys, one accent color, and frosted glass |
| Google Pixel | Springs that carry an element from one place to the next, matched with haptics |

## Guidelines

### Color

- Safir is dark only, on black.
- Sapphire is the one accent: electric `#2f6bff`, with gem `#0f52ba` for the dim parts of the art.
- Text and surfaces are white and neutral greys.
- Red means an error and amber means a warning.
  Neither has another use.
- Cover art never changes the palette.
  Only the cover itself is in full color.
- Colors live in Safir as W3C design tokens, in radeon-neon's format, so they can move to the `design` org later.

### Art

- The art is dithered pixels that tear into offset slices and blocks, like a corrupted video frame.
- It is made from the library: covers and artist images, drawn in sapphire.
- It always moves.
  At rest it drifts slowly under soft static.
- It tears only when something happens: a page change, a scan, loading or an error.
- Text over the art is always readable.

### Type

- A pixel font sets the logo, page titles and navigation.
- A clean sans sets everything people read, track lists included.

### Surfaces and layout

- Content sits straight on black, without cards or panels.
- Frosted glass marks what floats above the page, such as menus and dialogs.
- Navigation is a bar along the bottom on every screen size.
- The space above that bar is reserved for a mini player.
  The player is designed once Safir plays music.
- For now, artists and albums appear as a grid of covers, and tracks as plain rows.
  A page's use case can change this.

### Motion and haptics

- Movement is springy but crisp, with a small overshoot.
- Text, color and fades never bounce.
- Between pages, the element you tapped glides to its new place.
  The art behind it breaks into pixels and reassembles as the next page's art.
- On phones that allow it, a light vibration marks something snapping into place, such as a toggle or the end of a drag.
  A setting turns it off.
- With reduced motion on, the art holds still and pages fade.

## Checklist for a new page

- It uses only the palette's tokens, and sapphire is the only accent.
- Its art comes from the library, and is calm while nothing happens.
- Its text is readable over the art, with at least 4.5:1 contrast for small text.
- Glass appears only on floating elements.
- What you tap to get there moves into the page.
- It works on a phone and a desktop, and with reduced motion on.

## Out of scope

- The layout of any page.
- A music player.
- A light theme.

## Ideas for later

Options set aside for now, kept for when the design gets tweaked.

- **Art style**: glowing scanlines and wireframes like a hologram, streams of hex and binary glyphs, or a neon skyline in sapphire.
- **Art subject**: fixed Safir objects such as a cut sapphire, a disc and a drive, alone or on home, empty and loading pages only.
  Or abstract shapes.
- **Color from covers**: the cover tints the background gradient, or colors the whole page as Plexamp does.
- **Where the art moves**: glitch only in moments, or constantly on the home page alone.
- **Idle motion**: a small random tear every few seconds, or a continuous glitch.
- **Type**: the pixel font for the logo only, or monospace everywhere.
- **Surfaces**: frosted panels everywhere, or flat dark grey cards.
- **Extra colors**: a second neon such as cyan or magenta in the tears, or no red and amber at all.
- **Bounce**: full Pixel, with a big overshoot and stretchy shapes, or glides with no overshoot.
- **Page changes**: only the art changes, or the whole page tears and resolves as the next one.
- **Haptics**: a tick on every tap, or none.
- **Navigation**: a slim sidebar on desktop, or a bar at the top.
- **Sapphire**: gem `#0f52ba` with white text only, ice `#4d8dff`, or violet `#3d3dff`.
- **Library**: text lists with small covers, or one large cover at a time to swipe through.
- **Player**: design the full player early, or leave playback out of the design.
- **Colors' home**: a theme repository in the `design` org, or plain CSS in Safir.
