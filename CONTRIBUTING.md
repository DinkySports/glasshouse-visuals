# Making a Glasshouse visual

A visual is a **GLSL fragment shader**: a small program the graphics card runs once for every pixel,
every frame. If you've used [Shadertoy](https://www.shadertoy.com), it's the same idea.

The quickest way to start: copy one of the visuals in [`visuals/`](visuals) or [`built-in/`](built-in),
change it, and paste it into Glasshouse with **Options → Community → Paste a visual**. Mistakes show
up straight away with line numbers. Pasting the same name again replaces the old version.

## Writing one

The simplest file is a `.glsl` with a name at the top:

```glsl
// @name My First Visual
// @author you
// @description Pulses with the bass.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = fragCoord / iResolution.xy;
  vec3 col = mix(iPalette[0], iPalette[1], uv.y) * (0.3 + iBass);
  fragColor = vec4(col, 1.0);
}
```

Settings go in `// @key value` comment lines:

| Setting | Meaning |
|---|---|
| `@name` | **Required.** Up to 32 characters. It can't match a built-in visual's name. |
| `@author`, `@description` | Shown in the Options list. |
| `@center` | The visual is built around the album cover (use `iFocus`). |
| `@ownsCover` | Your shader draws the cover itself (from `iChannel1`), so Glasshouse doesn't draw it on top. |
| `@round` | When the cover is drawn on top, make it round instead of square. |
| `@coverScale 0.6` | When the cover is drawn on top, its size relative to normal. |

The same thing as JSON (`.glasshouse.json`, which is what **Share** produces):

```json
{
  "format": "glasshouse-visual",
  "version": 1,
  "name": "My First Visual",
  "author": "you",
  "center": true,
  "shader": "void mainImage(out vec4 fragColor, in vec2 fragCoord) { ... }"
}
```

### Inputs

These are already declared for you, so don't declare them again. Don't add a `#version` line
either. The language is GLSL ES 3.00 (WebGL 2), so use `texture()`, not `texture2D()`.

| Input | Type | What it is |
|---|---|---|
| `iResolution` | `vec3` | Drawing size in pixels. |
| `iTime` | `float` | Music time: runs faster when the music is busy. Best for motion. |
| `iClock` | `float` | Plain seconds. |
| `iBass` `iMid` `iTreble` `iEnergy` | `float` | 0 to 1, follow the music closely. |
| `iSBass` `iSMid` `iSTreble` `iSEnergy` | `float` | Slow, smoothed versions, for motion that should flow. |
| `iBeat` | `float` | Jumps to 1 on each beat, then fades. |
| `iPunch` | `float` | Like `iBeat`, with the sharp edges smoothed off. |
| `iPalette[4]` | `vec3` | The colour set: album colours or the palette picked in Options (0 to 1). |
| `iChannel0` | `sampler2D` | Audio, 512 × 2. Sample `y = 0.25` for the spectrum (low to high, left to right) and `y = 0.75` for the waveform. Same layout as Shadertoy's audio input. |
| `iChannel1` | `sampler2D` | The album cover; `uv (0,0)` is its bottom left. |
| `iHasCover` | `float` | 1 when there is a cover, 0 when there isn't. |
| `iFocus` | `vec3` | Where the layout puts the cover: `x`, `y` (pixels, origin bottom left) and radius. |
| `iIntensity` | `float` | The "How strongly visuals react" setting (0.5 to 1.6). It's already applied to the levels; it's here in case you want it for something else. |

### Porting from Shadertoy

- Keep `mainImage`.
- Swap Shadertoy's `iChannel0` music input for Glasshouse's `iChannel0`; the layout is the same.
- Swap `iMouse`, `iFrame`, extra buffers and other channels for something else. They aren't available yet.
- Check the shader's licence before sharing a port, and credit the original author in `@author` or `@description`.

### Keeping it smooth

The shader runs once per pixel, every frame. Glasshouse draws at a lower resolution and scales up
when a device struggles, but a lighter shader still looks sharper. Keep loops short (under about
64 steps), and remember that phones have much weaker graphics cards than PCs.

### Soft edges

Hard cut-offs such as `step()` or `if (d < r)` look jagged. Blend across one pixel instead:

```glsl
float px = fwidth(dist);                                   // the size of one pixel in these units
float inside = 1.0 - smoothstep(r - px, r + px, dist);     // smooth edge at radius r
```

## Submitting a visual

1. Fork this repo and add a folder `visuals/<name>/`, using your visual's name in lowercase with
   dashes. For "Neon Tunnel" that's `visuals/neon-tunnel/`.
2. Put two files in it:
   - your visual, `<name>.glsl` (or `<name>.glasshouse.json`)
   - `preview.png` or `preview.gif`: a screenshot or short clip of it running (under 3 MB)
3. Fill in `// @name`, `// @author` and `// @description`.
4. Open a pull request and complete the checklist.

An automatic check runs on every pull request. It confirms the file reads, the name isn't already
taken (by another visual or one built into the app), and the shader compiles exactly as Glasshouse
will compile it. To run it yourself first (needs Node and `glslang-tools`):

```bash
node tools/check.mjs
```

### Rules

- **Only submit your own work**, or code whose license lets you share it under this repo's
  [MIT License](LICENSE). Many Shadertoy shaders are "all rights reserved" by default, so check
  before porting one, and credit the original author in `@description`.
- Keep it to one visual per pull request.
- No flashing faster than about three times a second across the whole screen; some people are
  sensitive to it. Beat flashes on part of the picture are fine.
- Keep it smooth on an average laptop: under about 64 loop steps per pixel is a good guide.
