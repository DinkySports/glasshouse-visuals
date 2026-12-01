// @name Cover Rays
// @author Glasshouse
// @description Light pours out of the album cover in rays that take its colors and pulse with the spectrum.
// @center
// @round

// Each pixel looks back toward the cover in 56 steps and adds up the light it meets: a
// "god rays" blur that takes about 60 cover lookups per pixel, every frame.

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }

vec3 emit(vec2 p) {
  vec2 d = p - iFocus.xy;
  float R = iFocus.z * 0.82;          // a little bigger than the round cover drawn on top
  float r = length(d);
  if (r > R) return vec3(0.0);
  vec2 uv = d / (2.0 * R) + 0.5;
  vec3 c = iHasCover > 0.5 ? texture(iChannel1, uv).rgb : mix(iPalette[0], iPalette[1], uv.y);
  return c * c * 2.2 + iPalette[2] * smoothstep(R * 0.85, R, r) * 0.8;  // bright parts shine most
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 toC = iFocus.xy - fragCoord;
  float ang = atan(-toC.y, -toC.x);
  float a = abs(ang) / 3.14159;
  float lvl = texture(iChannel0, vec2(0.04 + a * 0.55, 0.25)).r;
  const int N = 56;
  vec2 stepv = toC / float(N);
  vec2 p = fragCoord + stepv * hash(fragCoord + fract(iClock));  // jitter hides banding
  vec3 acc = vec3(0.0);
  float decay = 1.0;
  for (int i = 0; i < N; i++) {
    acc += emit(p) * decay;
    decay *= 0.962;
    p += stepv;
  }
  acc /= float(N);
  vec3 col = iPalette[0] * 0.05;
  col += acc * (1.3 + lvl * 4.0 + iPunch * 1.5);
  col += iPalette[1] * 0.05 * exp(-length(toC) / (iFocus.z * 4.0));
  col = 1.0 - exp(-col * 1.6);
  fragColor = vec4(col, 1.0);
}
