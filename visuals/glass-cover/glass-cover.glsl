// @name Glass Cover
// @author Glasshouse
// @description A wobbling glass ball floats over a frosted copy of the cover, bending it with rainbow edges.
// @center
// @ownsCover

// Ray traced refraction: red, green and blue bend by different amounts through the glass,
// and the frosted background takes 16 blurred cover lookups per pixel.

vec2 backUv(vec2 p) {
  vec2 uv = (p - iFocus.xy) / (iFocus.z * 2.8) + 0.5;
  return abs(mod(uv + 1.0, 2.0) - 1.0);   // mirrored, so the edges never streak
}
vec3 cover(vec2 uv) { return iHasCover > 0.5 ? texture(iChannel1, uv).rgb : mix(iPalette[0], iPalette[1], uv.y); }

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 d = fragCoord - iFocus.xy;
  float Rs = iFocus.z * (1.05 + iPunch * 0.04);
  float r = length(d);
  float px = max(fwidth(r), 1e-3);

  // frosted background: the cover, blurred with a disk of 16 samples
  vec2 buv = backUv(fragCoord);
  vec3 bg = vec3(0.0);
  for (int i = 0; i < 16; i++) {
    float fi = float(i), ang = fi * 2.39996, rad = sqrt((fi + 0.5) / 16.0) * 0.035;
    bg += cover(buv + vec2(cos(ang), sin(ang)) * rad);
  }
  bg = bg / 16.0 * 0.45;
  bg += iPalette[1] * 0.08 * exp(-r / (Rs * 2.5));
  vec3 col = bg;

  // the glass ball
  if (r < Rs + px) {
    float z = sqrt(max(0.0, Rs * Rs - r * r));
    float ang = atan(d.y, d.x);
    float wob = (sin(ang * 5.0 + iTime * 2.0) * 0.5 + sin(ang * 3.0 - iTime * 1.3) * 0.5) * (0.05 + iSBass * 0.12 + iBeat * 0.08);
    vec3 n = normalize(vec3(d * (1.0 + wob * (1.0 - z / Rs)), z));
    vec3 rd = vec3(0.0, 0.0, -1.0);
    vec3 refr;
    vec3 inside;
    refr = refract(rd, n, 1.0 / 1.49); inside.r = cover(backUv(fragCoord + refr.xy / max(0.3, -refr.z) * Rs * 0.38)).r;
    refr = refract(rd, n, 1.0 / 1.52); inside.g = cover(backUv(fragCoord + refr.xy / max(0.3, -refr.z) * Rs * 0.38)).g;
    refr = refract(rd, n, 1.0 / 1.55); inside.b = cover(backUv(fragCoord + refr.xy / max(0.3, -refr.z) * Rs * 0.38)).b;
    float fre = pow(1.0 - n.z, 3.0);
    vec3 refl = reflect(rd, n);
    vec3 env = mix(iPalette[0] * 0.2, iPalette[2], smoothstep(-0.2, 1.0, refl.y));
    env += pow(max(0.0, dot(refl, normalize(vec3(-0.5, 0.6, 0.6)))), 40.0) * 2.0;   // a highlight
    vec3 glass = inside * (1.0 - fre * 0.6) + env * fre;
    glass += iPalette[3] * iBeat * 0.08;
    col = mix(col, glass, 1.0 - smoothstep(Rs - px, Rs + px, r));
  }
  col = 1.0 - exp(-col * 1.8);
  fragColor = vec4(col, 1.0);
}
