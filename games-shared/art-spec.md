# Block Shift — Art Specification

Both engines must match this visual spec for fair comparison.

## Color Palette

| Element | Color | Hex |
|---|---|---|
| Background | Dark charcoal | #2D3436 |
| Grid lines | Subtle gray | #636E72 |
| Grid cells | Dark gray | #353B48 |
| Block A | Coral red | #FF6B6B |
| Block B | Teal | #4ECDC4 |
| Block C | Sky blue | #45B7D1 |
| Block D | Sage green | #96CEB4 |
| Block E | Warm yellow | #FFEAA7 |
| Block F | Lavender | #A29BFE |
| Target outline | White, 50% opacity | #FFFFFF80 |
| HUD text | White | #FFFFFF |
| HUD secondary | Light gray | #B2BEC3 |

## Block Style
- Rounded rectangles (corner radius: 8pt at standard size)
- Fill with block color
- Subtle inner shadow for depth
- Size: fills grid cell with 4pt padding on each side

## Grid Style
- Square cells
- 1pt grid lines
- Grid centered in screen with equal margins
- Minimum margin: 16pt from screen edges

## Typography
- HUD: System font, semibold, 16pt
- Level number: System font, bold, 20pt
- Timer: System font (monospaced variant), medium, 18pt
- Buttons: System font, semibold, 16pt

## Animation Timing
- Block slide: 0.2s ease-in-out
- Win particle burst: 0.5s
- Scene transition: 0.3s cross-fade
