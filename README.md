# Glasshouse community visuals

Visuals for Glasshouse, the music visualizer for YouTube Music, Spotify and Android. Each
visual is a small GPU shader that reacts to the music: bass, beats, the spectrum, the album cover
and its colours.

Shaders can only work out colours from those inputs. They can't read the page, your music account
or the internet, so it's safe to add one that someone else wrote.

## Adding a visual to Glasshouse

1. Open the visual's folder below and download its `.glsl` file.
2. In Glasshouse, open **Options → Community → Add a visual file** and pick it.

It then shows up under **Visuals → Community**. Use **Share** there to pass it on.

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
