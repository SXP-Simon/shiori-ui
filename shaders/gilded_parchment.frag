#version 460 core
#include <flutter/runtime_effect.glsl>

// -----------------------------------------------------------------------------
// Modern Airy Aurora Silk Canvas & Midnight Bioluminescent Shader (MIT - shiori_ui)
//
// Uniform float slot indices (set via FragmentShader.setFloat):
//   0..1   uSize               (vec2)  Logical surface size in pixels
//   2..5   uBaseColor          (vec4)  Snow alabaster (light) or midnight slate (dark)
//   6..9   uBloomPrimary       (vec4)  Primary aurora light orb (bottom-left)
//   10..13 uBloomGold          (vec4)  Secondary aurora light orb (top-right)
//   14     uGrainIntensity     (float) Silk shimmer micro-grain strength (scaled 0.35x)
//   15     uVignetteIntensity  (float) Edge depth strength (light 0.13x, dark 0.42x)
// -----------------------------------------------------------------------------

precision highp float;

uniform vec2 uSize;
uniform vec4 uBaseColor;
uniform vec4 uBloomPrimary;
uniform vec4 uBloomGold;
uniform float uGrainIntensity;
uniform float uVignetteIntensity;

out vec4 fragColor;

// --- Deterministic hash & smooth value noise ---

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
    p = rot * p * 2.04 + vec2(9.2, 13.7);
    amp *= 0.48;
  }
  return sum;
}

// --- Soft diffused pastel lifting for light alabaster aurora orbs ---

vec3 liftPastel(vec3 c, float amount) {
  float luma = dot(c, vec3(0.299, 0.587, 0.114));
  vec3 pearl = vec3(0.985, 0.990, 1.0);
  float lift = amount * (0.45 + 0.55 * (1.0 - clamp(luma, 0.0, 1.0)));
  return mix(c, pearl, clamp(lift, 0.0, 0.68));
}

// --- Soft silk aurora veil contour sweeping subtly across the canvas ---

float auroraRibbon(vec2 uv, float drift) {
  float curveA = abs(uv.y - (0.74 - 0.14 * sin(uv.x * 4.1 + 0.5 + drift) - 0.28 * uv.x));
  float curveB = abs(uv.y - (0.28 + 0.12 * sin(uv.x * 3.6 - 0.7 - drift) + 0.22 * uv.x));
  float sA = curveA / 0.18;
  float sB = curveB / 0.21;
  float veilA = exp(-sA * sA);
  float veilB = exp(-sB * sB);
  return clamp((veilA + veilB) * 0.5, 0.0, 1.0);
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = fragCoord / safeSize;

  float baseLuma = dot(uBaseColor.rgb, vec3(0.299, 0.587, 0.114));
  float isLight = smoothstep(0.32, 0.58, baseLuma);

  vec3 color = uBaseColor.rgb;

  // Aspect-balanced coordinates with ultra-soft organic domain drift.
  float aspectRatio = safeSize.x / safeSize.y;
  vec2 aspectVec = vec2(max(aspectRatio, 0.72), max(1.0 / aspectRatio, 0.72));
  float cloudFlow = softFbm(uv * 2.4 + vec2(2.7, 6.1)) - 0.5;
  vec2 flowOffset = vec2(cloudFlow * 0.065, -cloudFlow * 0.055);

  // Dual diffused aurora light orbs: primary (bottom-left) & gold/accent (top-right).
  vec2 pMain = ((uv + flowOffset) - vec2(0.08, 0.90)) / vec2(0.76, 0.70) *
      mix(vec2(1.0), aspectVec, 0.26);
  vec2 pLobe = ((uv - flowOffset * 0.6) - vec2(0.28, 0.78)) / vec2(0.58, 0.52) *
      mix(vec2(1.0), aspectVec, 0.22);
  float orbPrimary = clamp(
      exp(-dot(pMain, pMain) * 1.65) * 0.88 +
      exp(-dot(pLobe, pLobe) * 2.25) * 0.28,
      0.0,
      1.0
  );

  vec2 gMain = ((uv - flowOffset) - vec2(0.92, 0.10)) / vec2(0.78, 0.72) *
      mix(vec2(1.0), aspectVec, 0.26);
  vec2 gLobe = ((uv + flowOffset * 0.6) - vec2(0.72, 0.24)) / vec2(0.58, 0.52) *
      mix(vec2(1.0), aspectVec, 0.22);
  float orbGold = clamp(
      exp(-dot(gMain, gMain) * 1.70) * 0.86 +
      exp(-dot(gLobe, gLobe) * 2.30) * 0.28,
      0.0,
      1.0
  );

  // Whisper-soft opalescent silk bridge between the two aurora orbs.
  vec2 mCenter = ((uv + flowOffset * 0.5) - vec2(0.50, 0.46)) / vec2(0.82, 0.66);
  float orbMist = exp(-dot(mCenter, mCenter) * 1.85);
  float ribbon = auroraRibbon(uv, cloudFlow * 0.85);

  float pAlpha = clamp(uBloomPrimary.a, 0.0, 1.0);
  float gAlpha = clamp(uBloomGold.a, 0.0, 1.0);

  // Light mode: luminous pastel aurora orbs over crisp snow alabaster.
  vec3 primaryLightTint = liftPastel(uBloomPrimary.rgb, 0.36);
  vec3 goldLightTint = liftPastel(uBloomGold.rgb, 0.38);
  vec3 bridgeLightTint = mix(
      mix(primaryLightTint, goldLightTint, 0.5),
      vec3(0.91, 0.96, 1.0),
      0.48
  );

  vec3 lightAurora = color;
  lightAurora = mix(lightAurora, primaryLightTint, clamp(orbPrimary * pAlpha * 1.15, 0.0, 0.42));
  lightAurora = mix(lightAurora, goldLightTint, clamp(orbGold * gAlpha * 1.08, 0.0, 0.40));
  lightAurora = mix(
      lightAurora,
      bridgeLightTint,
      clamp((orbMist * 0.45 + ribbon * 0.35) * (pAlpha + gAlpha) * 0.16, 0.0, 0.085)
  );
  // Subtle crisp sunlit silk highlight near upper-left center to keep canvas airy.
  vec2 airOrigin = (uv - vec2(0.32, 0.20)) / vec2(0.85, 0.68);
  float airGlow = exp(-dot(airOrigin, airOrigin) * 2.1);
  lightAurora = mix(lightAurora, vec3(1.0), airGlow * 0.16);

  // Dark mode: sleek midnight slate with cool soft bioluminescent aurora washes.
  vec3 primaryDarkTint = mix(uBloomPrimary.rgb * 1.16, vec3(0.68, 0.82, 1.0), 0.16);
  vec3 goldDarkTint = mix(uBloomGold.rgb * 1.12, vec3(0.76, 0.90, 0.98), 0.18);
  vec3 bridgeDarkTint = mix(
      mix(primaryDarkTint, goldDarkTint, 0.48),
      vec3(0.56, 0.78, 0.96),
      0.34
  );

  vec3 darkGlow =
      primaryDarkTint * (orbPrimary * pAlpha * 1.02) +
      goldDarkTint * (orbGold * gAlpha * 0.94) +
      bridgeDarkTint * ((orbMist * 0.35 + ribbon * 0.40) * (pAlpha + gAlpha) * 0.18);
  // Soft screen blend prevents muddy/brownish banding on dark slate grounds.
  vec3 darkAurora = color + clamp(darkGlow, 0.0, 0.55) * (vec3(1.0) - color * 0.85);

  color = mix(darkAurora, lightAurora, isLight);

  // Ultra-delicate silk shimmer (replaces heavy laid-paper wire & chain lines).
  float silkFlow = softFbm(uv * 3.1 + vec2(3.7, 7.2)) - 0.5;
  float satinFine = valueNoise(fragCoord * 0.62 + vec2(11.4, 5.8)) - 0.5;
  float satinMicro = valueNoise(fragCoord * 1.38 + vec2(27.1, 19.3)) - 0.5;
  float silkSheen = sin((uv.x * 1.12 - uv.y * 0.82) * 6.2831853 + silkFlow * 2.4) * 0.5;

  float combinedSilk = silkFlow * 0.22 + satinFine * 0.38 + satinMicro * 0.26 + silkSheen * 0.14;
  float silkAmp = clamp(uGrainIntensity, 0.0, 0.25) * 0.35;
  vec3 silkTint = mix(vec3(0.84, 0.90, 1.0), vec3(0.95, 0.97, 1.0), isLight);
  color += (combinedSilk * silkAmp) * silkTint;

  // Ultra-gentle ambient edge depth:
  //   Light mode scales vignette down to 0.13x so edges stay bright, clean, and fresh.
  //   Dark mode keeps cool midnight depth with zero warm/brownish cast.
  vec2 centered = uv * 2.0 - 1.0;
  float radial = dot(centered * vec2(0.94, 1.0), centered * vec2(0.94, 1.0));
  float vigMask = smoothstep(0.38, 1.95, radial);
  float vigAmp = clamp(uVignetteIntensity, 0.0, 0.65);
  float vigScale = mix(0.42, 0.13, isLight);

  vec3 lightEdge = uBaseColor.rgb * vec3(0.92, 0.94, 0.97);
  vec3 darkEdge = uBaseColor.rgb * vec3(0.72, 0.77, 0.86);
  vec3 edgeColor = mix(darkEdge, lightEdge, isLight);
  color = mix(color, edgeColor, clamp(vigMask * vigAmp * vigScale, 0.0, 0.28));

  // Whisper-quiet anti-banding dither for silky 8-bit gradients.
  float dither = (hash21(fragCoord + vec2(0.5)) - 0.5) * 0.0042;
  color += vec3(dither);

  float alpha = clamp(uBaseColor.a, 0.0, 1.0);
  fragColor = vec4(clamp(color, 0.0, 1.0) * alpha, alpha);
}
