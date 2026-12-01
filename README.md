# Glasshouse community visuals

Visuals for Glasshouse, the music visualizer for YouTube Music, Spotify and Android. Each
visual is a small GPU shader that reacts to the music: bass, beats, the spectrum, the album cover
and its colours.

Shaders can only work out colours from those inputs. They can't read the page, your music account
or the internet, so it's safe to add one that someone else wrote.

## Adding a visual to Glasshouse

**From inside the app (easiest):** open **Options → Community → Browse the gallery** and tap **Add**
on any visual. Everything listed below is there, with its preview. When the author updates a visual,
its button changes to **Update**. This works in the Chrome extension (YouTube Music and Spotify) and
in the Android app.

**By hand:** open the visual's folder below, download its `.glsl` file, then in Glasshouse use
**Options → Community → Add a visual file** and pick it.

Either way it then shows up under **Visuals → Community**. Use **Share** there to pass it on.

## Sharing your own

Made something? Submit it with a pull request; [CONTRIBUTING.md](CONTRIBUTING.md#submitting-a-visual)
walks you through it. Once it's checked and merged, it appears in everyone's in-app gallery within a
few minutes.

## Gallery

| | |
|---|---|
| [![Aurora GL](visuals/aurora-gl/preview.png)](visuals/aurora-gl) **[Aurora GL](visuals/aurora-gl)**: the built-in Aurora, rewritten as a shader. | [![Glass Cover](visuals/glass-cover/preview.png)](visuals/glass-cover) **[Glass Cover](visuals/glass-cover)**: a wobbling glass ball bending the album cover, with rainbow edges. |
| [![Neon Tunnel](visuals/neon-tunnel/preview.png)](visuals/neon-tunnel) **[Neon Tunnel](visuals/neon-tunnel)**: flying down a winding tunnel of neon rings, each lit by a different note. | [![Synth Terrain](visuals/synth-terrain/preview.png)](visuals/synth-terrain) **[Synth Terrain](visuals/synth-terrain)**: racing over a neon landscape whose mountains rise with the music. |

The full list, for apps and scripts, is in [`index.json`](index.json).

**Ships with Glasshouse:** Nebula, Chrome Blobs, Cover Rays and Cover Ripple are already built into
the app. Their source is in [`built-in/`](built-in) to learn from.

## Making your own

See [CONTRIBUTING.md](CONTRIBUTING.md). It covers the inputs a shader gets, porting from Shadertoy,
and how to submit yours.

## License

Visuals are shared under the [MIT License](LICENSE). Each one stays credited to the author named in
its `@author` line.
