<!---
This file is used to generate your project datasheet.
-->

## How it works

The design draws animated generative art on a VGA monitor at 640x480, 60 Hz, with no frame buffer.
`vga_sync` counts pixels and lines and produces HSYNC and VSYNC. For every pixel, `art_engine`
computes a colour directly from the pixel position (x, y), its distance from the screen centre,
and a frame counter `t` that advances once per frame. This gives eight patterns:

| ui[2:0] | Pattern |
|---|---|
| 0 | XOR field `(x ^ y) + t` |
| 1 | Diagonal rainbow `x + y + 2t` |
| 2 | Scrolling checkerboard |
| 3 | Diamond rings expanding from the centre |
| 4 | Sierpinski triangles `(x & (y + t)) == 0` |
| 5 | Interference `(x ^ t) + (y ^ ~t)` |
| 6 | Zigzag wave |
| 7 | TV static (LFSR) |

The 8-bit result is mapped to RGB222 through one of four palettes (ui[4:3]: direct, fire, ice, mono).
All outputs are registered, so the monitor sees clean edges.

## How to test

Connect a TinyVGA Pmod to the output pins and a VGA monitor to the Pmod. Set the clock to 25.175 MHz
and release reset. Use the input switches to change the art:

- ui[2:0]: pattern
- ui[4:3]: palette
- ui[5]: freeze the animation
- ui[6]: mirror (kaleidoscope around the centre)
- ui[7]: fast animation

## External hardware

[TinyVGA Pmod](https://github.com/mole99/tiny-vga) and a VGA monitor.

![Pattern preview](preview.png)
