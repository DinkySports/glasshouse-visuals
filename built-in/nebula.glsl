// @name Nebula
// @author Glasshouse
// @description Drifting clouds of colored gas that swell with the bass and flash on the beat.

// Layered noise: cheap on the graphics card, far too slow to do pixel by pixel in 2D.
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
  float v = 0.0, a = 0.5;
  mat2 rot = mat2(0.8, 0.6, -0.6, 0.8);
  for (int i = 0; i < 5; i++) { v += a * noise(p); p = rot * p * 2.02; a *= 0.5; }
  return v;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float T = iTime * 0.25;
  uv *= 1.6 - iSBass * 0.35 - iPunch * 0.08;          // the bass pulls you in
  // warp the noise by itself for the swirling gas look
  vec2 q = vec2(fbm(uv + T), fbm(uv + vec2(5.2, 1.3) - T * 0.7));
  vec2 r = vec2(fbm(uv + 3.0 * q + vec2(1.7, 9.2) + T * 0.4), fbm(uv + 3.0 * q + vec2(8.3, 2.8)));
  float f = fbm(uv + 2.5 * r);

  vec3 col = mix(iPalette[0] * 0.08, iPalette[1], smoothstep(0.2, 0.9, f));
  col = mix(col, iPalette[2], smoothstep(0.4, 1.0, length(q)) * 0.7);
  col = mix(col, iPalette[3], smoothstep(0.6, 1.2, r.x) * (0.4 + iSTreble * 0.6));
  col *= 0.35 + f * f * (1.3 + iSEnergy * 0.8);

  // a few stars that twinkle with the high end
  vec2 g = fragCoord / 3.0;
  float s = step(0.997, hash(floor(g))) * (0.4 + iTreble);
  col += s * 0.8;

  col += iPalette[1] * iBeat * 0.12;                    // flash on the beat
  col *= 1.0 - 0.45 * dot(uv * 0.6, uv * 0.6);          // darker edges
  fragColor = vec4(col, 1.0);
}
