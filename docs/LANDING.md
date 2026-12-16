# Reusing the landing page

The hero, the drifting boxes and the moving footer can be lifted into any other landing. It's plain HTML, CSS and one script with no dependencies. Every piece is optional: the script skips what it can't find on the page.

## What to copy
| File | What it gives you |
|---|---|
| `web/scene.js` | Scroll and pointer motion, the drifting shapes, the footer shader |
| `web/landing.css` | Nav pill, hero, sections, tiles, questions, footer |
| `web/tokens.css` | Colours, type and spacing. Swap this one for the new app's own |
| `web/index.html` | The markup, and the two shapes as SVG symbols |

## The pieces
- **Drifting shapes.** An empty `<div class="sky">` plus two SVG symbols with the ids `bx` and `bxl`. Redraw those two symbols as the new app's object. Count, size, speed and opacity per layer are in `depths` at the top of `scene.js`.
- **Background.** `<div class="backdrop"><div class="ground">` with any wide image inside. It scrolls slower than the page. The dotted trip on top is drawn by `app.js` and belongs to Cartons, so leave it out.
- **Footer.** `<footer class="big">` with an empty `<canvas>` first. The three `vec3` colours in the shader are the palette, as 0 to 1 values. Delete the `flute` lines to lose the cardboard ridges. The gradient on `.big` shows when WebGL is missing, so match it to the same colours.
- **Nav pill.** `.localnav`, the same shape Joshua Tree uses.

## Keep
- Reduced motion turns off all of it. Test with the system setting on.
- The footer only draws while it is on screen.
- Text sits on the paper veil (`.backdrop::after`), never straight on the artwork.
