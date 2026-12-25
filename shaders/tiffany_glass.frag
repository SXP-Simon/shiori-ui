#version 460 core
#include <flutter/runtime_effect.glsl>

// -----------------------------------------------------------------------------
// Subtle Etched Architectural Dichroic Glass Shader (MIT - shiori_ui)
//
// Uniform float slot indices (set via FragmentShader.setFloat):
//   0..1   uSize          (vec2)  Logical widget size in pixels (width, height)
//   2      uTime          (float) Slow dichroic phase shimmer in seconds
//   3..4   uPointer       (vec2)  Normalized 0..1 hover position for caustic sheen
//   5      uHover         (float) 0..1 hover intensity
//   6..9   uPrimaryColor  (vec4)  Primary architectural glass tint
//   10..13 uAccentColor   (vec4)  Secondary harmonic dichroic tint
//   14..17 uGoldColor     (vec4)  Subtle hairline specular warmth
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

// --- Deterministic hash & smooth value noise helpers ---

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

float softFbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.54;
  mat2 rot = mat2(0.80, -0.60, 0.60, 0.80);
  for (int i = 0; i < 3; i++) {
    value += amplitude * valueNoise(p);
    p = rot * p * 2.03 + vec2(17.1, 31.7);
    amplitude *= 0.46;
  }
  return value;
}

// --- Gentle architectural glass plane warp ---

vec2 glassWarp(vec2 p) {
  float w1 = sin(p.y * 1.15 + cos(p.x * 0.82) * 0.55) * 0.08;
  float w2 = cos(p.x * 1.04 - sin(p.y * 0.88) * 0.50) * 0.07;
  return p + vec2(w1, w2);
}

// --- Voronoi with true perpendicular edge distance (F2 - F1 bisect metric) ---
// Returns: x = cell F1 distance, y = edge distance (0 on etched seam), zw = cell ID.

vec4 etchedVoronoi(vec2 x) {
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
      vec2 o = 0.20 + 0.60 * rnd;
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
      vec2 o = 0.20 + 0.60 * rnd;
      vec2 r = g + o - f;
      if (dot(mr - r, mr - r) > 0.00001) {
        float dist = dot(0.5 * (mr + r), normalize(r - mr));
        edgeDist = min(edgeDist, dist);
      }
    }
  }

  return vec4(sqrt(max(md, 0.0)), max(edgeDist, 0.0), cellId);
}

// --- Whisper-soft dichroic thin-film reflection tint ---

vec3 dichroicSpectrum(float phase) {
  float a = phase * 6.2831853;
  vec3 coolSky = vec3(0.84, 0.93, 1.0);
  vec3 softRose = vec3(0.98, 0.89, 0.95);
  vec3 paleMint = vec3(0.85, 0.97, 0.93);

  float wSky = 0.5 + 0.5 * sin(a);
  float wRose = 0.5 + 0.5 * sin(a + 2.0943951);
  float wMint = 0.5 + 0.5 * sin(a + 4.1887902);
  return (coolSky * wSky + softRose * wRose + paleMint * wMint) /
      max(wSky + wRose + wMint, 0.001);
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = fragCoord / safeSize;
  float minDim = max(min(safeSize.x, safeSize.y), 1.0);

  // Infer dark vs light theme from ShioriColorScheme accent luminance while
  // supporting explicit deep jewel overrides and keeping pure pearl colors light.
  float pLuma = dot(uPrimaryColor.rgb, vec3(0.299, 0.587, 0.114));
  float aLuma = dot(uAccentColor.rgb, vec3(0.299, 0.587, 0.114));
  float gLuma = dot(uGoldColor.rgb, vec3(0.299, 0.587, 0.114));
  float avgLuma = (pLuma + aLuma) * 0.5;
  float pSat = max(uPrimaryColor.r, max(uPrimaryColor.g, uPrimaryColor.b)) -
      min(uPrimaryColor.r, min(uPrimaryColor.g, uPrimaryColor.b));
  float isDarkTheme = max(
      smoothstep(0.49, 0.57, avgLuma) *
          smoothstep(0.66, 0.72, gLuma) *
          smoothstep(0.12, 0.28, pSat),
      1.0 - smoothstep(0.10, 0.20, avgLuma)
  );

  // Calm architectural frosted base surface:
  //   Dark  -> deep slate obsidian tinted 0.18 with uPrimaryColor
  //   Light -> clean pearl-white tinted 0.10 with uPrimaryColor
  vec3 darkSurface = vec3(0.055, 0.068, 0.088);
  vec3 lightSurface = vec3(0.968, 0.978, 0.988);
  vec3 baseGlass = mix(
      mix(lightSurface, uPrimaryColor.rgb, 0.10),
      mix(darkSurface, uPrimaryColor.rgb, 0.18),
      isDarkTheme
  );

  // Larger, serene architectural facet scale.
  float paneScale = clamp(minDim / 185.0, 0.78, 1.85) * 2.15;
  float px = paneScale / minDim;
  vec2 p = ((fragCoord - 0.5 * safeSize) / minDim) * paneScale;
  vec2 warped = glassWarp(p);

  vec4 vor = etchedVoronoi(warped);
  float f1 = vor.x;
  float edgeDist = vor.y;
  vec2 cellId = vor.zw;

  float cellHash = hash21(cellId + vec2(11.3, 27.9));
  vec2 cellVec = hash22(cellId + vec2(4.1, 8.7));

  // Calm internal frosted glass sheen drifting imperceptibly with uTime.
  vec2 sheenCoord = warped * (1.25 + cellHash * 0.45) + cellVec * 6.5;
  float flow = softFbm(sheenCoord + vec2(uTime * 0.025, -uTime * 0.018));

  // Harmonized facet tint candidates kept tightly anchored to baseGlass (<= 12% shift).
  vec3 accentHarmonic = mix(baseGlass, uAccentColor.rgb, mix(0.05, 0.09, isDarkTheme));
  vec3 goldHarmonic = mix(
      baseGlass,
      mix(uGoldColor.rgb, vec3(0.97, 0.975, 0.99), 0.72),
      mix(0.04, 0.07, isDarkTheme)
  );

  vec3 paneTarget = mix(baseGlass, accentHarmonic, smoothstep(0.28, 0.85, flow) * 0.65);
  if (cellHash > 0.68) {
    paneTarget = mix(paneTarget, goldHarmonic, 0.48);
  }

  // Subtle architectural plane tilt and restrained frosted dome luminance.
  float domeLight = 1.0 - smoothstep(0.08, 0.96, f1);
  float facetShift = mix(0.96, 1.04, cellVec.x);
  vec3 glassColor = mix(baseGlass, paneTarget * facetShift, 0.78);
  glassColor *= (0.975 + 0.045 * domeLight);

  // Quiet dichroic thin-film nuance blended delicately so typography remains crisp.
  float filmPhase = flow * 0.45 +
      uv.x * 0.34 -
      uv.y * 0.26 +
      cellHash * 0.65 +
      uTime * 0.04;
  vec3 dichroic = dichroicSpectrum(filmPhase);
  float dichroicMix = (0.028 + 0.028 * flow) * (0.85 + 0.15 * domeLight);
  glassColor = mix(glassColor, dichroic, dichroicMix * mix(0.75, 0.45, isDarkTheme));

  // Gentle static top-left architectural sky reflection for physical glass depth.
  float topSheen = (1.0 - smoothstep(0.0, 0.78, uv.x * 0.35 + uv.y * 0.65)) * 0.04;
  glassColor += vec3(0.97, 0.985, 1.0) * topSheen;

  // Enforce strict harmony within 12% of the calm frosted base surface.
  float maxDelta = mix(0.075, 0.055, isDarkTheme);
  glassColor = baseGlass + clamp(glassColor - baseGlass, vec3(-maxDelta), vec3(maxDelta));

  // Whisper-thin optical edge catch just beside each etched facet seam.
  float edgeGlow = (1.0 - smoothstep(px * 0.55, px * 2.6, edgeDist)) * 0.032;
  glassColor += mix(vec3(1.0), dichroic, 0.25) * edgeGlow;

  // One silky, understated pointer-following caustic sheen.
  float hover = clamp(uHover, 0.0, 1.0);
  float ptrRidgeBoost = 0.0;
  if (hover > 0.001) {
    vec2 aspect = vec2(safeSize.x / minDim, safeSize.y / minDim);
    vec2 ptrDelta = (uv - clamp(uPointer, vec2(0.0), vec2(1.0))) * aspect;
    float ptrDist = length(ptrDelta);
    float ptrFalloff = exp(-ptrDist * ptrDist * 4.4);
    vec3 causticTint = mix(
        vec3(0.99, 0.995, 1.0),
        dichroicSpectrum(ptrDist * 0.85 + uTime * 0.08),
        0.32
    );
    float causticAmp = mix(0.11, 0.16, isDarkTheme);
    glassColor += causticTint * (ptrFalloff * hover * causticAmp);
    ptrRidgeBoost = exp(-ptrDist * ptrDist * 6.5) * hover;
  }

  // Razor-fine ~0.6px translucent specular hairline seam (~16% opacity).
  float seamHalf = max(px * 0.12, 0.0005);
  float seamFeather = max(px * 0.48, 0.0018);
  float seamMask = 1.0 - smoothstep(seamHalf, seamFeather, edgeDist);

  vec3 seamLight = vec3(1.0, 0.996, 0.992);
  vec3 seamDark = mix(vec3(0.92, 0.96, 1.0), uGoldColor.rgb, 0.18);
  vec3 seamTint = mix(seamLight, seamDark, isDarkTheme);
  float seamOpacity = clamp(0.16 + ptrRidgeBoost * 0.18, 0.0, 0.36);

  vec3 finalColor = mix(glassColor, seamTint, seamMask * seamOpacity);

  // Subtle triangular-PDF anti-banding dither.
  float ditherA = hash21(fragCoord + vec2(0.5));
  float ditherB = hash21(fragCoord + vec2(19.7, 3.1));
  finalColor += vec3((ditherA + ditherB - 1.0) * 0.0036);

  // Maintain uniform frosted glass translucency without opaque seam boosting.
  float finalAlpha = clamp(uAlpha, 0.0, 1.0);
  fragColor = vec4(clamp(finalColor, 0.0, 1.0) * finalAlpha, finalAlpha);
}
