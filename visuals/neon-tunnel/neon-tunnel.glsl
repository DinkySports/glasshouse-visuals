// @name Neon Tunnel
// @author Glasshouse
// @description Flying down a winding tunnel of neon rings; each ring lights up with a different note.

// Ray marched with glowing fog: each pixel gathers light from every ring it passes.

vec2 path(float z) { return vec2(sin(z * 0.13) * 1.6, cos(z * 0.097) * 1.2); }

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float z0 = iTime * 5.0;
  vec3 ro = vec3(path(z0), z0);
  vec3 ta = vec3(path(z0 + 3.0), z0 + 3.0);
  vec3 f = normalize(ta - ro), r = normalize(cross(vec3(0.0, 1.0, 0.0), f)), u = cross(f, r);
  float roll = sin(iTime * 0.17) * 0.5;
  uv = mat2(cos(roll), -sin(roll), sin(roll), cos(roll)) * uv;
  vec3 rd = normalize(f * 1.1 + uv.x * r + uv.y * u);

  vec3 glow = vec3(0.0);
  float t = 0.05, wall = 1.0;
  vec3 p = ro;
  for (int i = 0; i < 90; i++) {
    p = ro + rd * t;
    vec2 q = p.xy - path(p.z);
    float rr = length(q);
    wall = 2.0 - rr;
    float idx = floor(p.z / 2.0);
    float lz = (fract(p.z / 2.0) - 0.5) * 2.0;
    float ringD = length(vec2(rr - 1.82, lz * 0.9));
    float lvl = texture(iChannel0, vec2(0.03 + fract(idx * 0.173) * 0.6, 0.25)).r;
    vec3 c = iPalette[int(mod(idx, 4.0))];
    float stp = clamp(wall * 0.7, 0.03, 0.35);
    glow += c * (0.25 + lvl * 3.0 + iBeat * 0.6) * exp(-ringD * 9.0) * stp * exp(-t * 0.05);
    if (wall < 0.005 || t > 45.0) break;
    t += stp;
  }
  // the tunnel wall: dark panels with fine seams
  vec2 q = p.xy - path(p.z);
  float a = atan(q.y, q.x) / 6.2832 * 24.0;
  vec2 grid = abs(fract(vec2(a, p.z * 2.0)) - 0.5);
  float seam = smoothstep(0.47, 0.5, max(grid.x, grid.y));
  vec3 wallCol = mix(iPalette[0] * 0.05, iPalette[1] * 0.1, seam) * exp(-t * 0.08);
  vec3 col = wallCol + glow * 0.9;
  col += iPalette[2] * iPunch * 0.06;
  col = 1.0 - exp(-col * 1.5);
  fragColor = vec4(col, 1.0);
}
