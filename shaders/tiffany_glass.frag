#version 460 core
#include <flutter/runtime_effect.glsl>

// -----------------------------------------------------------------------------
// Tiffany Favrile Iridescent Stained-Glass Window Shader (MIT - shiori_ui)
//
// Uniform float slot indices (set via FragmentShader.setFloat):
//   0..1   uSize          (vec2)  Logical widget size in pixels (width, height)
//   2      uTime          (float) Slow iridescent phase shimmer in seconds
//   3..4   uPointer       (vec2)  Normalized 0..1 hover position for caustic glow
//   5      uHover         (float) 0..1 hover intensity
//   6..9   uPrimaryColor  (vec4)  Primary glass tint (e.g. forest / peacock teal)
//   10..13 uAccentColor   (vec4)  Secondary glass tint (e.g. wisteria violet)
//   14..17 uGoldColor     (vec4)  Gilded brass lead came (#C9A227)
//   18     uAlpha         (float) Overall glass opacity (0..1)
// -----------------------------------------------------------------------------

precision highp float;

uniform vec2 uSize;
uniform float uTime;
uniform vec2 uPointer;
uniform float uHover;
uniform vec4 uPrimaryColor;
uniform vec4 uAccentColor;
uniform vec4 uGoldColor;
uniform float uAlpha;

out vec4 fragColor;

// --- Deterministic hash & value noise helpers ---

vec2 hash22(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.xx + p3.yz) * p3.zy);
}

float hash21(vec2 p) {
  vec3 p3 = fract(vec3(p.xyx) * 0.1031);
  p3 += dot(p3, p3.yzx + 33.33);
  return fract((p3.x + p3.y) * p3.z);
}

float valueNoise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);

  float a = hash21(i);
  float b = hash21(i + vec2(1.0, 0.0));
  float c = hash21(i + vec2(0.0, 1.0));
  float d = hash21(i + vec2(1.0, 1.0));

  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.5;
  mat2 rot = mat2(0.80, -0.60, 0.60, 0.80);
  for (int i = 0; i < 4; i++) {
    value += amplitude * valueNoise(p);
    p = rot * p * 2.03 + vec2(17.1, 31.7);
    amplitude *= 0.5;
  }
  return value;
}

// --- Botanical domain warp ---

vec2 botanicalWarp(vec2 p) {
  float w1 = sin(p.y * 1.45 + cos(p.x * 0.95) * 0.75) * 0.22;
  float w2 = cos(p.x * 1.25 - sin(p.y * 1.10) * 0.65) * 0.19;
  vec2 organic = vec2(w1, w2);
  float swirl = sin(p.x * 0.65 + p.y * 0.85) * 0.10;
  return p + organic + vec2(swirl, -swirl * 0.7);
}

// --- Voronoi with true perpendicular border distance (F2 - F1 edge metric) ---
// Returns: x = cell F1 distance, y = edge distance (0 on came), zw = cell ID.

vec4 tiffanyVoronoi(vec2 x) {
  vec2 n = floor(x);
  vec2 f = fract(x);

  vec2 mg = vec2(0.0);
  vec2 mr = vec2(0.0);
  vec2 cellId = n;
  float md = 8.0;

  for (int j = -1; j <= 1; j++) {
    for (int i = -1; i <= 1; i++) {
      vec2 g = vec2(float(i), float(j));
      vec2 rnd = hash22(n + g);
      // Organic slightly elongated jitter reminiscent of leaded glass panes.
      vec2 o = 0.16 + 0.68 * rnd;
      vec2 r = g + o - f;
      float d = dot(r, r);
      if (d < md) {
        md = d;
        mr = r;
        mg = g;
        cellId = n + g;
      }
    }
  }

  float edgeDist = 8.0;
  for (int j = -1; j <= 1; j++) {
    for (int i = -1; i <= 1; i++) {
      vec2 g = mg + vec2(float(i), float(j));
      vec2 rnd = hash22(n + g);
      vec2 o = 0.16 + 0.68 * rnd;
      vec2 r = g + o - f;
      if (dot(mr - r, mr - r) > 0.00001) {
        float dist = dot(0.5 * (mr + r), normalize(r - mr));
        edgeDist = min(edgeDist, dist);
      }
    }
  }

  return vec4(sqrt(max(md, 0.0)), max(edgeDist, 0.0), cellId);
}

// --- Subtle antique seed bubbles embedded in hand-blown Favrile glass ---

float seedBubbles(vec2 p, vec2 cellSeed) {
  vec2 q = p * 8.5 + cellSeed * 19.3;
  vec2 id = floor(q);
  vec2 lv = fract(q) - 0.5;
  float spawn = hash21(id + cellSeed * 7.1);
  if (spawn < 0.72) {
    return 0.0;
  }
  vec2 offset = (hash22(id + 3.7) - 0.5) * 0.45;
  float r = 0.05 + 0.07 * fract(spawn * 13.37);
  float d = length(lv - offset);
  float rimT = (d - r) / 0.032;
  float rim = exp(-rimT * rimT);
  float spec = smoothstep(r * 0.6, 0.0, length(lv - offset + vec2(r * 0.35, r * 0.35)));
  return rim * 0.24 + spec * 0.38;
}

// --- Thin-film Favrile spectral interference palette ---

vec3 iridescenceShift(float phase, vec3 cA, vec3 cB, vec3 cGold) {
  float t1 = 0.5 + 0.5 * sin(phase * 6.2831853);
  float t2 = 0.5 + 0.5 * sin(phase * 6.2831853 + 2.0943951);
  float t3 = 0.5 + 0.5 * sin(phase * 6.2831853 + 4.1887902);
  vec3 warmAmber = mix(cGold, vec3(0.98, 0.80, 0.42), 0.45);
  return normalize(max(cA * (0.45 + 0.55 * t1) + cB * (0.35 + 0.65 * t2) + warmAmber * (0.30 + 0.55 * t3), vec3(0.001))) *
      mix(length(cA), length(warmAmber), 0.45);
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = fragCoord / safeSize;
  float minDim = max(min(safeSize.x, safeSize.y), 1.0);

  // Aspect-correct coordinates scaled for graceful multi-pane proportions.
  float paneScale = clamp(minDim / 150.0, 0.85, 2.2) * 2.55;
  vec2 p = ((fragCoord - 0.5 * safeSize) / minDim) * paneScale;
  vec2 warped = botanicalWarp(p);

  vec4 vor = tiffanyVoronoi(warped);
  float f1 = vor.x;
  float edgeDist = vor.y;
  vec2 cellId = vor.zw;

  float cellHash = hash21(cellId + vec2(11.3, 27.9));
  vec2 cellVec = hash22(cellId + vec2(4.1, 8.7));

  // Opalescent slag-glass marbling & combed drapery ripples inside each pane.
  vec2 marbleCoord = warped * (1.8 + cellHash * 1.1) + cellVec * 12.0;
  float flow = fbm(marbleCoord + vec2(uTime * 0.035, -uTime * 0.025));
  float ripple = 0.5 + 0.5 * sin(
      (marbleCoord.x * (0.7 + cellVec.x) + marbleCoord.y * (0.6 + cellVec.y)) * 3.8 +
      flow * 4.2 +
      uTime * 0.22
  );
  float mottle = mix(flow, ripple, 0.38);

  // Select harmonious pane base blending primary, accent, and warm amber honey.
  vec3 warmAmber = mix(uGoldColor.rgb, vec3(0.95, 0.72, 0.30), 0.52);
  vec3 paneBase;
  if (cellHash < 0.44) {
    paneBase = mix(uPrimaryColor.rgb, uAccentColor.rgb, smoothstep(0.25, 0.85, mottle) * 0.55);
  } else if (cellHash < 0.78) {
    paneBase = mix(uAccentColor.rgb, uPrimaryColor.rgb, smoothstep(0.20, 0.80, mottle) * 0.60);
  } else {
    paneBase = mix(warmAmber, uPrimaryColor.rgb, smoothstep(0.18, 0.82, mottle) * 0.62);
  }

  // Slight per-pane tonal depth and luminous dome center.
  float domeLight = 1.0 - smoothstep(0.05, 0.92, f1);
  float tintShift = mix(0.76, 1.16, cellVec.x);
  vec3 glassColor = paneBase * tintShift * (0.78 + 0.36 * domeLight);

  // Thin-film Favrile iridescence drifting slowly with uTime.
  float filmPhase = mottle * 0.65 +
      uv.x * 0.42 -
      uv.y * 0.36 +
      cellHash * 1.15 +
      uTime * 0.065;
  vec3 film = iridescenceShift(filmPhase, uPrimaryColor.rgb, uAccentColor.rgb, uGoldColor.rgb);
  float filmStrength = (0.22 + 0.28 * pow(max(ripple, 0.0001), 1.5)) * (0.65 + 0.35 * sin(uTime * 0.4 + cellHash * 6.2831));
  glassColor = mix(glassColor, film + paneBase * 0.28, clamp(filmStrength, 0.0, 0.52));

  // Antique internal seed bubbles & delicate bevel highlight near the came.
  float bubbles = seedBubbles(warped, cellVec);
  glassColor += mix(warmAmber, vec3(1.0, 0.97, 0.88), 0.6) * bubbles * 0.22;

  float bevelBand = smoothstep(0.042, 0.11, edgeDist) * (1.0 - smoothstep(0.11, 0.23, edgeDist));
  float lightBias = 0.55 + 0.45 * sin((uv.x + (1.0 - uv.y)) * 3.14159 + cellHash * 6.2831);
  glassColor += mix(vec3(1.0, 0.95, 0.84), warmAmber, 0.35) * bevelBand * lightBias * 0.18;

  // Ambient cathedral backlight glow (subtle diagonal shimmer).
  float sweepPos = (dot(uv, vec2(0.75, 0.65)) - fract(uTime * 0.055) * 1.9 + 0.45) / 0.26;
  float ambientSheen = exp(-sweepPos * sweepPos) * 0.16;
  glassColor += mix(warmAmber, vec3(1.0, 0.97, 0.90), 0.55) * ambientSheen * (0.6 + 0.4 * domeLight);

  // Pointer-following caustic glow on hover.
  float hover = clamp(uHover, 0.0, 1.0);
  if (hover > 0.001) {
    vec2 aspect = vec2(safeSize.x / minDim, safeSize.y / minDim);
    vec2 ptrDelta = (uv - clamp(uPointer, vec2(0.0), vec2(1.0))) * aspect;
    float ptrDist = length(ptrDelta);
    float causticNoise = fbm(warped * 4.2 - vec2(uTime * 0.18, -uTime * 0.14));
    float causticWave = 0.5 + 0.5 * sin(ptrDist * 14.0 - uTime * 1.6 + causticNoise * 5.0);
    float ptrFalloff = exp(-ptrDist * ptrDist * 5.8);
    float causticGlow = ptrFalloff * (0.58 + 0.42 * (causticWave * causticWave)) * hover;
    vec3 causticTint = mix(warmAmber, vec3(1.0, 0.96, 0.84), 0.52);
    glassColor += causticTint * causticGlow * 0.62;
  }

  // Dark patina solder groove right next to the gilded brass lead came.
  float cameWidth = 0.036;
  float patinaWidth = 0.068;
  float cameMask = 1.0 - smoothstep(cameWidth * 0.62, cameWidth, edgeDist);
  float patinaMask = (1.0 - smoothstep(cameWidth, patinaWidth, edgeDist)) * (1.0 - cameMask);

  glassColor *= (1.0 - patinaMask * 0.42);

  // Raised gilded brass lead came with metallic ridge specular sheen.
  float ridge = 1.0 - clamp(edgeDist / cameWidth, 0.0, 1.0);
  float cameHighlight = pow(max(ridge, 0.0001), 1.65);
  float brassSweep = 0.62 + 0.38 * sin(p.x * 3.0 - p.y * 2.2 + uTime * 0.55);
  float ptrRidgeBoost = 0.0;
  if (hover > 0.001) {
    vec2 aspect = vec2(safeSize.x / minDim, safeSize.y / minDim);
    float pd = length((uv - clamp(uPointer, vec2(0.0), vec2(1.0))) * aspect);
    ptrRidgeBoost = exp(-pd * pd * 6.5) * hover * 0.55;
  }
  vec3 brassDark = uGoldColor.rgb * 0.36;
  vec3 brassBright = mix(uGoldColor.rgb * 1.28, vec3(1.0, 0.95, 0.72), 0.45);
  vec3 cameColor = mix(brassDark, uGoldColor.rgb, cameHighlight) +
      brassBright * cameHighlight * (brassSweep * 0.45 + ptrRidgeBoost);

  vec3 finalColor = mix(glassColor, cameColor, cameMask);

  // Softly preserve alpha across glass panes while keeping lead came rich.
  float glassAlpha = clamp(uAlpha, 0.0, 1.0);
  float finalAlpha = clamp(mix(glassAlpha, max(glassAlpha, 0.92), cameMask * glassAlpha), 0.0, 1.0);

  fragColor = vec4(clamp(finalColor, 0.0, 1.0) * finalAlpha, finalAlpha);
}
