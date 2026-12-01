// @name Synth Terrain
// @author Glasshouse
// @description Racing over a neon landscape under a striped sun; the mountains rise with the music, bass in the middle and treble far out.

// A ray marched height field: each pixel walks its ray over the ground until it hits a mountain.

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float spec(float x) { return texture(iChannel0, vec2(0.03 + clamp(x, 0.0, 1.0) * 0.6, 0.25)).r; }

float height(vec2 q) {
  float side = abs(q.x);
  float valley = smoothstep(1.2, 5.0, side);        // a flat road down the middle
  float n = noise(q * 0.32) * 0.65 + noise(q * 0.85) * 0.25 + noise(q * 2.1) * 0.1;
  return valley * (n * 2.4 + spec(side / 14.0) * 2.6 * valley);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float speed = iTime * 4.0;
  vec3 ro = vec3(0.0, 1.15 + iSBass * 0.25, speed);
  vec3 rd = normalize(vec3(uv.x, uv.y - 0.12, 1.3));

  // sky and sun
  vec3 sky = mix(iPalette[2] * 0.55, iPalette[0] * 0.08, smoothstep(-0.05, 0.45, uv.y));
  vec2 sp = uv - vec2(0.0, 0.17);
  float sunR = 0.26 + iPunch * 0.015;
  float sun = smoothstep(sunR + 0.004, sunR - 0.004, length(sp));
  float stripes = step(0.0, sp.y) + step(0.35, fract(sp.y * 22.0 - iTime * 0.6)) * (1.0 - step(0.0, sp.y));
  vec3 sunCol = mix(iPalette[3], iPalette[2], smoothstep(-0.25, 0.25, sp.y));
  sky = mix(sky, sunCol * 1.4, sun * stripes);
  sky += sunCol * 0.18 * exp(-length(sp) * 3.0);

  float t = 0.2;
  bool hit = false;
  vec3 p;
  for (int i = 0; i < 110; i++) {
    p = ro + rd * t;
    float h = p.y - height(p.xz);
    if (h < 0.003 * t) { hit = true; break; }
    t += max(0.015, h * 0.35);
    if (t > 60.0) break;
  }
  vec3 col = sky;
  if (hit) {
    vec2 e = vec2(0.03, 0.0);
    vec3 n = normalize(vec3(height(p.xz - e.xy) - height(p.xz + e.xy), 2.0 * e.x, height(p.xz - e.yx) - height(p.xz + e.yx)));
    vec2 gq = p.xz * 0.6;
    vec2 dl = (0.5 - abs(fract(gq) - 0.5)) / max(fwidth(gq), vec2(1e-4));   // pixels to the nearest line
    float line = (1.0 - clamp(min(dl.x, dl.y) / 1.3, 0.0, 1.0)) * exp(-t * 0.035);
    vec3 ground = iPalette[0] * 0.04 + iPalette[3] * 0.12 * max(0.0, n.y) * smoothstep(0.0, 3.0, p.y);
    ground += mix(iPalette[1], iPalette[2], smoothstep(0.0, 3.0, p.y)) * line * (0.9 + iBeat * 0.8);
    col = mix(ground, sky, smoothstep(10.0, 58.0, t));
  }
  col = 1.0 - exp(-col * 1.5);
  fragColor = vec4(col, 1.0);
}
