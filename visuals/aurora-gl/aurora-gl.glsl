// @name Aurora GL
// @author Glasshouse
// @description The built-in Aurora, rewritten as a shader. Same picture, drawn by the graphics card.

// One soft blob of light: bright in the middle, gone at the edge (the 2D version's radial gradient).
float blob(vec2 p, vec2 c, float r) {
  float d = length(p - c) / r;
  return d < 0.5 ? mix(0.42, 0.14, d / 0.5) : mix(0.14, 0.0, clamp((d - 0.5) / 0.5, 0.0, 1.0));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 R = iResolution.xy;
  vec2 p = vec2(fragCoord.x, R.y - fragCoord.y);   // y down, as in the 2D scenes
  float m = max(R.x, R.y), T = iTime;
  vec3 col = iPalette[0] * 0.05;                   // the dark base every scene sits on
  float lift = 1.0 + iPunch * 0.4;
  for (int i = 0; i < 5; i++) {
    float ph = float(i) * 1.7;
    vec2 c = vec2(R.x * (0.5 + 0.44 * sin(T * 0.23 + ph) * cos(T * 0.11 + ph * 2.0)),
                  R.y * (0.5 + 0.42 * cos(T * 0.19 + ph * 1.3)));
    float lvl = (i % 2 == 1) ? iBass : iMid;
    float r = m * (0.3 + 0.08 * sin(T * 0.3 + ph) + lvl * 0.16 + iPunch * 0.09);
    col += iPalette[i % 4] * min(1.0, blob(p, c, r) * lift);   // added together, like 'lighter'
  }
  fragColor = vec4(col, 1.0);
}
