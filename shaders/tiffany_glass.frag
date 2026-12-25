#version 460 core
#include <flutter/runtime_effect.glsl>

// -----------------------------------------------------------------------------
// Modern Iridescent Crystal & Prism Glass Shader (MIT - shiori_ui)
//
// Uniform float slot indices (set via FragmentShader.setFloat):
//   0..1   uSize          (vec2)  Logical widget size in pixels (width, height)
//   2      uTime          (float) Slow iridescent phase shimmer in seconds
//   3..4   uPointer       (vec2)  Normalized 0..1 hover position for caustic glow
//   5      uHover         (float) 0..1 hover intensity
//   6..9   uPrimaryColor  (vec4)  Primary crystal prism tint
//   10..13 uAccentColor   (vec4)  Secondary opalescent tint
//   14..17 uGoldColor     (vec4)  Champagne-pearl hairline seam accent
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

// --- Fluid prism domain warp ---

vec2 prismWarp(vec2 p) {
  float w1 = sin(p.y * 1.28 + cos(p.x * 0.88) * 0.65) * 0.14;
  float w2 = cos(p.x * 1.12 - sin(p.y * 0.96) * 0.58) * 0.12;
  float swirl = sin(p.x * 0.58 + p.y * 0.76) * 0.065;
  return p + vec2(w1 + swirl, w2 - swirl * 0.72);
}

// --- Voronoi with true perpendicular edge distance (F2 - F1 bisect metric) ---
// Returns: x = cell F1 distance, y = edge distance (0 on crystal seam), zw = cell ID.

vec4 crystalVoronoi(vec2 x) {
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
      vec2 o = 0.18 + 0.64 * rnd;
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
      vec2 o = 0.18 + 0.64 * rnd;
      vec2 r = g + o - f;
      if (dot(mr - r, mr - r) > 0.00001) {
        float dist = dot(0.5 * (mr + r), normalize(r - mr));
        edgeDist = min(edgeDist, dist);
      }
    }
  }

  return vec4(sqrt(max(md, 0.0)), max(edgeDist, 0.0), cellId);
}

// --- Crisp delicate crystal seed sparkles & micro-pearls ---

float crystalSparkles(vec2 p, vec2 cellSeed, float time) {
  vec2 q = p * 9.5 + cellSeed * 19.3;
  vec2 id = floor(q);
  vec2 lv = fract(q) - 0.5;
  float spawn = hash21(id + cellSeed * 7.1);
  if (spawn < 0.78) {
    return 0.0;
  }
  vec2 offset = (hash22(id + 3.7) - 0.5) * 0.44;
  vec2 delta = lv - offset;
  float d = length(delta);

  float twinklePhase = hash21(id + 13.9) * 6.2831853;
  float twinkle = 0.55 + 0.45 * sin(time * 1.15 + twinklePhase);

  // Soft pinpoint micro-pearl core.
  float r = 0.032 + 0.042 * fract(spawn * 17.31);
  float core = smoothstep(r * 1.45, 0.0, d);
  float coreGlow = core * core;

  // Ultra-fine cross star glint on the brightest ~25% of seeds.
  float starMask = smoothstep(0.92, 0.99, spawn);
  float starH = exp(-abs(delta.y) * 58.0) * exp(-abs(delta.x) * 14.0);
  float starV = exp(-abs(delta.x) * 58.0) * exp(-abs(delta.y) * 14.0);
  float glint = (starH + starV) * starMask * 0.55;

  // Faint opalescent micro-bubble halo.
  float rimT = (d - r * 1.35) / 0.022;
  float rim = exp(-rimT * rimT) * 0.14;

  return (coreGlow * 0.75 + glint + rim) * twinkle;
}

// --- Opalescent pearl / sky / rose / mint thin-film iridescence ---

vec3 opalescentSpectrum(float phase) {
  float a = phase * 6.2831853;
  vec3 pearlSky = vec3(0.76, 0.92, 1.0);
  vec3 pearlRose = vec3(1.0, 0.82, 0.92);
  vec3 pearlMint = vec3(0.77, 0.97, 0.91);
  vec3 pearlChampagne = vec3(1.0, 0.95, 0.86);

  float wSky = 0.5 + 0.5 * sin(a);
  float wRose = 0.5 + 0.5 * sin(a + 2.0943951);
  float wMint = 0.5 + 0.5 * sin(a + 4.1887902);
  vec3 tri = (pearlSky * wSky + pearlRose * wRose + pearlMint * wMint) /
      max(wSky + wRose + wMint, 0.001);
  return mix(tri, pearlChampagne, 0.18 + 0.14 * sin(a * 0.5 + 1.1));
}

// --- Gentle luminance lift so deep tints still glow like backlit crystal ---

vec3 clarifyCrystalTint(vec3 c, float liftAmt) {
  float luma = dot(c, vec3(0.299, 0.587, 0.114));
  vec3 opalescentWhite = vec3(0.96, 0.98, 1.0);
  float lift = liftAmt * (0.32 + 0.68 * (1.0 - clamp(luma, 0.0, 1.0)));
  return mix(c, opalescentWhite, clamp(lift, 0.0, 0.62));
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = fragCoord / safeSize;
  float minDim = max(min(safeSize.x, safeSize.y), 1.0);

  // Aspect-correct coordinates for clean luminous faceted proportions.
  float paneScale = clamp(minDim / 155.0, 0.85, 2.2) * 2.50;
  float px = paneScale / minDim;
  vec2 p = ((fragCoord - 0.5 * safeSize) / minDim) * paneScale;
  vec2 warped = prismWarp(p);

  vec4 vor = crystalVoronoi(warped);
  float f1 = vor.x;
  float edgeDist = vor.y;
  vec2 cellId = vor.zw;

  float cellHash = hash21(cellId + vec2(11.3, 27.9));
  vec2 cellVec = hash22(cellId + vec2(4.1, 8.7));

  // Silky opalescent internal glass sheen drifting gently with uTime.
  vec2 sheenCoord = warped * (1.45 + cellHash * 0.85) + cellVec * 10.5;
  float flow = fbm(sheenCoord + vec2(uTime * 0.032, -uTime * 0.022));
  float ripple = 0.5 + 0.5 * sin(
      (sheenCoord.x * (0.65 + cellVec.x * 0.7) + sheenCoord.y * (0.55 + cellVec.y * 0.7)) * 3.1 +
      flow * 3.4 +
      uTime * 0.24
  );
  float mottle = mix(flow, ripple, 0.42);

  // Clarified prism palette blending primary, accent, and luminous champagne pearl.
  vec3 primaryClear = clarifyCrystalTint(uPrimaryColor.rgb, 0.28);
  vec3 accentClear = clarifyCrystalTint(uAccentColor.rgb, 0.30);
  vec3 champagnePearl = mix(uGoldColor.rgb, vec3(0.99, 0.96, 0.91), 0.62);

  vec3 paneBase;
  if (cellHash < 0.42) {
    paneBase = mix(primaryClear, accentClear, smoothstep(0.22, 0.86, mottle) * 0.52);
  } else if (cellHash < 0.76) {
    paneBase = mix(accentClear, primaryClear, smoothstep(0.20, 0.82, mottle) * 0.50);
  } else {
    paneBase = mix(champagnePearl, mix(primaryClear, accentClear, 0.42), smoothstep(0.18, 0.84, mottle) * 0.48);
  }

  // Luminous translucent dome interior (bright and crisp — no dark slag drop-off).
  float domeLight = 1.0 - smoothstep(0.06, 0.96, f1);
  float facetShift = mix(0.91, 1.09, cellVec.x);
  vec3 glassColor = paneBase * facetShift * (0.91 + 0.17 * domeLight);

  // Pearlescent sky / rose / mint thin-film iridescence blended harmoniously.
  float filmPhase = mottle * 0.58 +
      uv.x * 0.46 -
      uv.y * 0.34 +
      cellHash * 1.12 +
      uTime * 0.062;
  vec3 opalFilm = opalescentSpectrum(filmPhase);
  vec3 filmBlend = mix(opalFilm, mix(primaryClear, accentClear, 0.5), 0.18);
  float rippleCurve = ripple * sqrt(max(ripple, 0.0));
  float filmStrength = (0.28 + 0.24 * rippleCurve) * (0.76 + 0.24 * sin(uTime * 0.42 + cellHash * 6.2831853));
  glassColor = mix(glassColor, mix(filmBlend, glassColor, 0.22), clamp(filmStrength, 0.0, 0.58));

  // Crisp subtle crystal seed sparkles inside each facet.
  float sparkles = crystalSparkles(warped, cellVec, uTime);
  glassColor += mix(vec3(1.0, 0.99, 0.98), opalFilm, 0.32) * sparkles * 0.30;

  // Smooth optical beveled edges catching directional prism light (no dark patina).
  float bPx = clamp(px, 0.008, 0.024);
  float bevelInner = bPx * 1.0;
  float bevelPeak = bPx * 4.2;
  float bevelOuter = bPx * 11.0;
  float bevelBand = smoothstep(bevelInner, bevelPeak, edgeDist) *
      (1.0 - smoothstep(bevelPeak, bevelOuter, edgeDist));
  float bevelRim = 1.0 - smoothstep(bPx * 0.70, bPx * 3.5, edgeDist);
  float lightBias = 0.52 + 0.48 * sin((uv.x + (1.0 - uv.y)) * 3.1415926 + cellHash * 6.2831853);
  vec3 bevelTint = mix(vec3(1.0, 0.99, 0.97), opalescentSpectrum(filmPhase + 0.24), 0.42);
  glassColor += bevelTint * (bevelBand * lightBias * 0.17 + bevelRim * 0.14);

  // Subtle ambient diagonal prism light sweep with gentle chromatic sheen.
  float sweepCoord = dot(uv, vec2(0.76, 0.65)) - fract(uTime * 0.052) * 1.9 + 0.45;
  float sweepT = sweepCoord / 0.25;
  float ambientSheen = exp(-sweepT * sweepT) * 0.18;
  vec3 sweepTint = mix(vec3(1.0, 0.99, 0.97), opalescentSpectrum(sweepCoord * 0.9 + 0.15), 0.45);
  glassColor += sweepTint * ambientSheen * (0.65 + 0.35 * domeLight);

  // Silky pointer-following radial caustic glow with soft prismatic dispersion.
  float hover = clamp(uHover, 0.0, 1.0);
  float ptrRidgeBoost = 0.0;
  if (hover > 0.001) {
    vec2 aspect = vec2(safeSize.x / minDim, safeSize.y / minDim);
    vec2 ptrDelta = (uv - clamp(uPointer, vec2(0.0), vec2(1.0))) * aspect;
    float ptrDist = length(ptrDelta);
    float causticFlow = fbm(warped * 3.2 - vec2(uTime * 0.16, -uTime * 0.12));
    float causticRing = 0.5 + 0.5 * sin(ptrDist * 10.5 - uTime * 1.35 + causticFlow * 3.1);
    float ptrFalloff = exp(-ptrDist * ptrDist * 5.2);
    float causticHalo = ptrFalloff * (0.66 + 0.34 * causticRing * causticRing) * hover;
    vec3 causticTint = mix(
        vec3(1.0, 0.99, 0.98),
        opalescentSpectrum(ptrDist * 1.35 + uTime * 0.12),
        0.40
    );
    glassColor += causticTint * causticHalo * 0.56;
    ptrRidgeBoost = exp(-ptrDist * ptrDist * 6.8) * hover * 0.62;
  }

  // Ultra-fine translucent champagne-pearl / crystal seams (~0.8–1.2px total width).
  float seamHalf = clamp(px * 0.42, 0.0022, 0.036);
  float seamFeather = clamp(px * 0.90, 0.0046, 0.062);
  float seamMask = 1.0 - smoothstep(seamHalf * 0.35, seamFeather, edgeDist);

  float ridge = 1.0 - clamp(edgeDist / max(seamFeather, 0.0001), 0.0, 1.0);
  float seamHighlight = ridge * sqrt(max(ridge, 0.0));
  float pearlSweep = 0.62 + 0.38 * sin(p.x * 2.8 - p.y * 2.1 + uTime * 0.52);

  vec3 seamBase = mix(champagnePearl, mix(vec3(0.99, 0.98, 0.97), opalFilm, 0.25), 0.46);
  vec3 seamSpec = mix(vec3(1.0, 0.995, 0.98), champagnePearl, 0.22);
  vec3 seamColor = mix(glassColor * 0.98 + seamBase * 0.16, seamBase, 0.64) +
      seamSpec * seamHighlight * (0.28 * pearlSweep + ptrRidgeBoost * 0.55);

  vec3 finalColor = mix(glassColor, seamColor, seamMask);

  // Subtle anti-banding dither for silky opalescent gradients.
  finalColor += vec3((hash21(fragCoord + vec2(0.5)) - 0.5) * 0.0035);

  // Preserve glass translucency while letting champagne-pearl hairlines shimmer clearly.
  float glassAlpha = clamp(uAlpha, 0.0, 1.0);
  float seamAlphaBoost = min(glassAlpha + 0.20, 0.92);
  float finalAlpha = clamp(
      mix(glassAlpha, max(glassAlpha, seamAlphaBoost), seamMask * smoothstep(0.0, 0.08, glassAlpha)),
      0.0,
      1.0
  );

  fragColor = vec4(clamp(finalColor, 0.0, 1.0) * finalAlpha, finalAlpha);
}
