# Built-in visuals

These four ship inside Glasshouse, so they can't be imported (their names are taken). Their source
is here to learn from and to copy as a starting point:

- `nebula.glsl`: swirling layered noise.
- `chrome-blobs.glsl`: ray-marched liquid metal.
- `cover-rays.glsl`: light rays from the album cover, about 60 cover lookups per pixel.
- `cover-ripple.glsl`: the cover as rippling water, with a spectrum ring and soft edges.

The copies inside the app are the ones it uses (`ytm-visualizer/builtin-shaders.js` in the
Glasshouse repo); keep the two in step when changing one.
