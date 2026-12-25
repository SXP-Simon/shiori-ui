#version 460 core
#include <flutter/runtime_effect.glsl>

// -----------------------------------------------------------------------------
// Gilded Cotton-Rag Parchment & Nocturnal Conservatory Shader (MIT - shiori_ui)
//
// Uniform float slot indices (set via FragmentShader.setFloat):
//   0..1   uSize               (vec2)  Logical surface size in pixels
//   2..5   uBaseColor          (vec4)  Parchment (#F5F0E1) or night (#111612)
//   6..9   uBloomPrimary       (vec4)  Wisteria radial bloom (bottom-left)
//   10..13 uBloomGold          (vec4)  Gold radial bloom (top-right)
//   14     uGrainIntensity     (float) Subtle cotton fiber strength (e.g. 0.035)
//   15     uVignetteIntensity  (float) Edge warmth vignette strength (e.g. 0.14)
// -----------------------------------------------------------------------------

precision highp float;

uniform vec2 uSize;
uniform vec4 uBaseColor;
uniform vec4 uBloomPrimary;
uniform vec4 uBloomGold;
uniform float uGrainIntensity;
uniform float uVignetteIntensity;

out vec4 fragColor;

// --- Hash & smooth value noise ---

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
  float sum = 0.0;
  float amp = 0.52;
  mat2 rot = mat2(0.86, -0.50, 0.50, 0.86);
  for (int i = 0; i < 3; i++) {
    sum += amp * valueNoise(p);
    p = rot * p * 2.07 + vec2(9.2, 13.7);
    amp *= 0.48;
  }
  return sum;
}

// --- Subtle sweeping Art Nouveau vine watermark etched into paper ---

float vineWatermark(vec2 uv) {
  float curveA = abs(uv.y - (0.72 - 0.16 * sin(uv.x * 5.2 + 0.45) - 0.22 * uv.x));
  float curveB = abs(uv.y - (0.28 + 0.14 * sin(uv.x * 4.4 - 0.6) + 0.16 * uv.x));
  float cA = curveA / 0.0085;
  float cB = curveB / 0.0075;
  float tendrilA = exp(-cA * cA);
  float tendrilB = exp(-cB * cB);

  // Soft ornamental rosette rings near opposite corners.
  vec2 cBL = uv - vec2(0.10, 0.90);
  vec2 cTR = uv - vec2(0.90, 0.10);
  float rBL = length(cBL);
  float rTR = length(cTR);
  float kBL = (rBL - 0.24) / 0.006;
  float kTR = (rTR - 0.26) / 0.006;
  float ringBL = exp(-kBL * kBL) * 0.55;
  float ringTR = exp(-kTR * kTR) * 0.55;

  return clamp((tendrilA + tendrilB) * 0.5 + ringBL + ringTR, 0.0, 1.0);
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = fragCoord / safeSize;

  float baseLuma = dot(uBaseColor.rgb, vec3(0.299, 0.587, 0.114));
  float isLight = smoothstep(0.32, 0.58, baseLuma);

  vec3 color = uBaseColor.rgb;

  // Dual StyleKit diagonal floral radial blooms (bottom-left wisteria, top-right gold).
  float aspectRatio = safeSize.x / safeSize.y;
  vec2 aspectVec = vec2(max(aspectRatio, 0.6), max(1.0 / aspectRatio, 0.6));

  vec2 dPrimary = (uv - vec2(0.06, 0.94)) / vec2(0.78, 0.72) * mix(vec2(1.0), aspectVec, 0.22);
  vec2 dGold = (uv - vec2(0.94, 0.06)) / vec2(0.80, 0.74) * mix(vec2(1.0), aspectVec, 0.22);

  float bloomPrimaryMask = exp(-dot(dPrimary, dPrimary) * 2.15);
  float bloomGoldMask = exp(-dot(dGold, dGold) * 2.25);

  float pStrength = bloomPrimaryMask * clamp(uBloomPrimary.a, 0.0, 1.0);
  float gStrength = bloomGoldMask * clamp(uBloomGold.a, 0.0, 1.0);

  color = mix(color, uBloomPrimary.rgb, clamp(pStrength * 0.78, 0.0, 0.78));
  color = mix(color, uBloomGold.rgb, clamp(gStrength * 0.72, 0.0, 0.72));

  // Broad organic cotton-rag clouding for handmade sheet depth.
  float ragCloud = softFbm(fragCoord * 0.012 + vec2(3.1, 7.4)) - 0.5;
  // Fine paper fibers (slightly horizontally elongated).
  float fineGrain = valueNoise(fragCoord * vec2(0.55, 0.85)) - 0.5;
  float tooth = valueNoise(fragCoord * 1.45 + vec2(21.3, 14.9)) - 0.5;
  // Delicate horizontal laid-paper wire watermark lines.
  float laidRipple = valueNoise(vec2(fragCoord.x * 0.018, fragCoord.y * 0.008));
  float laidLines = sin((fragCoord.y + laidRipple * 2.2) * 0.42) * 0.5;
  // Occasional vertical chain lines spaced across the sheet.
  float chainT = (fract(fragCoord.x / 68.0) - 0.5) * 22.0;
  float chainLines = exp(-chainT * chainT) * 0.35;

  float combinedGrain = ragCloud * 0.55 + fineGrain * 0.45 + tooth * 0.32 +
      laidLines * 0.16 + chainLines * 0.10;
  float grainAmp = clamp(uGrainIntensity, 0.0, 0.25);
  vec3 grainTint = mix(vec3(0.90, 0.86, 0.70), vec3(0.82, 0.74, 0.56), isLight);
  color += (combinedGrain * grainAmp) * mix(vec3(1.0), grainTint, 0.55);

  // Faint botanical vine watermark luminance.
  float wm = vineWatermark(uv);
  vec3 wmLight = mix(color * 1.12, vec3(0.99, 0.97, 0.92), 0.35);
  vec3 wmDark = mix(color, uBloomGold.rgb, 0.35);
  color = mix(color, mix(wmDark, wmLight, isLight), wm * mix(0.055, 0.18, isLight));

  // Gentle edge warmth vignette.
  vec2 centered = uv * 2.0 - 1.0;
  float radial = dot(centered * vec2(0.96, 1.02), centered * vec2(0.96, 1.02));
  float vigMask = smoothstep(0.32, 1.85, radial);
  float vigAmp = clamp(uVignetteIntensity, 0.0, 0.65);

  vec3 warmSepiaEdge = uBaseColor.rgb * vec3(0.80, 0.73, 0.61);
  vec3 darkConservatoryEdge = uBaseColor.rgb * vec3(0.45, 0.50, 0.46);
  vec3 edgeColor = mix(darkConservatoryEdge, warmSepiaEdge, isLight);
  color = mix(color, edgeColor, vigMask * vigAmp);

  float alpha = clamp(uBaseColor.a, 0.0, 1.0);
  fragColor = vec4(clamp(color, 0.0, 1.0) * alpha, alpha);
}
