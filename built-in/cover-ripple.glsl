// @name Cover Ripple
// @author Glasshouse
// @description The album cover as a pool of water: every beat drops a ripple, and the spectrum rings around it.
// @center
// @ownsCover

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 c = iFocus.xy;                       // where the layout puts the cover
  float R = iFocus.z * 1.05;
  vec2 d = fragCoord - c;
  float dist = length(d), ang = atan(d.y, d.x);
  float px = max(fwidth(dist), 1e-3);       // one pixel, for soft edges at any size

  // background: the cover's colors, stretched and dim
  vec3 col = iPalette[0] * 0.06;
  col += iPalette[1] * 0.18 * exp(-dist / (R * 3.0)) * (0.6 + iSEnergy);

  // spectrum ring: iChannel0 row 0 is the spectrum, low notes on the left
  float a = abs(ang) / 3.14159;             // mirrored so the ring has no seam
  float slot = a * 48.0;
  float slotMid = (floor(slot) + 0.5) / 48.0; // one level per bar, so its top is flat
  float level = texture(iChannel0, vec2(0.04 + slotMid * 0.6, 0.25)).r;
  float ring = R * (1.08 + iPunch * 0.04);
  float top = ring + level * R * 0.55 + 2.0 * px;
  float bar = smoothstep(ring - px, ring + px, dist) * (1.0 - smoothstep(top - px, top + px, dist));
  // gaps between the bars, softened by how wide a slot is on screen here
  float f = fract(slot), fw = max(fwidth(slot), 1e-3);
  float slots = smoothstep(0.3 - fw, 0.3 + fw, f) * (1.0 - smoothstep(0.95 - fw, 0.95 + fw, f));
  col = mix(col, mix(iPalette[2], iPalette[3], a), bar * slots * 0.9);

  // the cover, rippling: waves travel outward, faster and taller on the beat
  if (dist < R + px) {
    float wave = sin(dist / R * 26.0 - iTime * 5.0) * (0.006 + iBeat * 0.03 + iSBass * 0.01);
    vec2 uv = d / (2.0 * R) + 0.5 + normalize(d + 0.0001) * wave;
    vec3 art = iHasCover > 0.5 ? texture(iChannel1, uv).rgb : mix(iPalette[0], iPalette[1], uv.y);
    float shine = 0.5 + 0.5 * sin(dist / R * 26.0 - iTime * 5.0);
    art += shine * (0.03 + iBeat * 0.08);
    col = mix(col, art, 1.0 - smoothstep(R - px, R + px, dist));
  }
  fragColor = vec4(col, 1.0);
}
