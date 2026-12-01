// @name Chrome Blobs
// @author Glasshouse
// @description Liquid-metal blobs that merge and split, each one swelling with its own part of the spectrum.

// 3D ray marching: every pixel sends a ray into a scene of melting spheres and bounces it off
// their mirror surface. Hundreds of distance checks per pixel, which only a GPU can do live.

vec3 cen[6];
float rad[6];

float smin(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }

float map(vec3 p) {
  float d = 1e9;
  for (int i = 0; i < 6; i++) d = smin(d, length(p - cen[i]) - rad[i], 0.65);
  return d;
}
vec3 normalAt(vec3 p) {
  vec2 e = vec2(0.002, 0.0);
  return normalize(vec3(map(p + e.xyy) - map(p - e.xyy), map(p + e.yxy) - map(p - e.yxy), map(p + e.yyx) - map(p - e.yyx)));
}
// what the metal reflects: a studio made of the palette, with two bright lights
vec3 env(vec3 r) {
  float y = r.y * 0.5 + 0.5;
  vec3 c = mix(iPalette[3] * 0.3, iPalette[0] * 0.1, smoothstep(0.0, 0.45, y));   // a colored floor below
  c = mix(c, iPalette[1] * 0.8, smoothstep(0.45, 1.0, y));
  c += iPalette[2] * pow(max(0.0, dot(r, normalize(vec3(0.6, 0.5, -0.6)))), 20.0) * 2.5;
  c += iPalette[3] * pow(max(0.0, dot(r, normalize(vec3(-0.7, 0.1, -0.4)))), 10.0) * 1.3;
  c += vec3(1.0) * smoothstep(0.03, 0.0, abs(r.y - 0.05)) * 0.35;   // a horizon line
  return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  float t = iTime * 0.55;
  for (int i = 0; i < 6; i++) {
    float fi = float(i);
    cen[i] = vec3(sin(t * 0.7 + fi * 1.9) * 1.4, cos(t * 0.9 + fi * 2.7) * 0.9, sin(t * 0.5 + fi * 1.3) * 0.8);
    float lvl = texture(iChannel0, vec2(0.04 + fi * 0.09, 0.25)).r;
    rad[i] = 0.42 + lvl * 0.38 + iPunch * 0.07;
  }
  vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  vec3 ro = vec3(0.0, 0.0, -4.6 + iSBass * 0.5);
  vec3 rd = normalize(vec3(uv, 1.5));
  float d = 0.0, dist = 0.0;
  bool hit = false;
  for (int i = 0; i < 80; i++) {
    dist = map(ro + rd * d);
    if (dist < 0.001) { hit = true; break; }
    d += dist;
    if (d > 12.0) break;
  }
  vec3 col = iPalette[0] * 0.05 + iPalette[1] * 0.07 * (1.0 - length(uv));
  if (hit) {
    vec3 p = ro + rd * d, n = normalAt(p), r = reflect(rd, n);
    float fre = pow(1.0 - max(0.0, dot(-rd, n)), 3.0);
    col = env(r) * (0.55 + 0.45 * fre) + fre * iPalette[2] * 0.25;
    col *= 1.0 + iBeat * 0.3;
  } else {
    col += iPalette[3] * 0.04 / (0.05 + dist);  // faint glow around the edges
  }
  col = 1.0 - exp(-col * 1.4);   // soft highlights instead of clipping
  fragColor = vec4(col, 1.0);
}
