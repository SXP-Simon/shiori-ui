#version 460 core
#include <flutter/runtime_effect.glsl>

// -----------------------------------------------------------------------------
// Serene Architectural Stage Spotlight Canvas Shader (MIT - shiori_ui)
//
// Uniform float slot indices (set via FragmentShader.setFloat):
//   0..1   uSize               (vec2)  Logical surface size in pixels
//   2..5   uBaseColor          (vec4)  Pristine porcelain (light) or obsidian slate (dark)
//   6..9   uBloomPrimary       (vec4)  Unified top-center stage spotlight tint
//   10..13 uBloomGold          (vec4)  Ultra-faint top-center secondary harmonic mist
//   14     uGrainIntensity     (float) Silk micro-grain strength (scaled 0.18x)
//   15     uVignetteIntensity  (float) Edge depth strength (light 0.04x, dark 0.22x)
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

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 safeSize = max(uSize, vec2(1.0));
  vec2 uv = fragCoord / safeSize;

  float baseLuma = dot(uBaseColor.rgb, vec3(0.299, 0.587, 0.114));
  float isLight = smoothstep(0.32, 0.58, baseLuma);

  vec3 color = uBaseColor.rgb;

  // Unified top-center architectural stage spotlight with wide smooth elliptical falloff.
  vec2 spotDelta = (uv - vec2(0.50, -0.06)) / vec2(0.85, 0.55);
  float spotR2 = dot(spotDelta, spotDelta);
  float spotWide = exp(-spotR2 * 1.90);
  float spotCore = exp(-spotR2 * 5.20);
  float spotField = clamp(spotWide * 0.82 + spotCore * 0.18, 0.0, 1.0);

  // Ultra-faint concentric harmonic mist near top-center (zero chromatic conflict).
  vec2 mistDelta = (uv - vec2(0.50, -0.05)) / vec2(0.68, 0.44);
  float mistField = exp(-dot(mistDelta, mistDelta) * 2.10);

  float pAlpha = clamp(uBloomPrimary.a, 0.0, 1.0);
  float gAlpha = clamp(uBloomGold.a, 0.0, 1.0);

  // Whisper intensity caps: max 0.14 primary in dark, max 0.05 primary in light;
  // secondary harmonic mist strictly capped at 0.02-0.03.
  float pDarkStrength = clamp(pAlpha * 1.25, 0.0, 0.14);
  float pLightStrength = clamp(pAlpha * 0.625, 0.0, 0.05);
  float gDarkStrength = clamp(gAlpha * 0.28, 0.0, 0.03);
  float gLightStrength = clamp(gAlpha * 0.28, 0.0, 0.02);

  // Light mode: pristine porcelain with a barely perceptible top-center veil.
  vec3 primaryLightTint = mix(uBloomPrimary.rgb, vec3(0.985, 0.990, 0.998), 0.35);
  vec3 goldLightTint = mix(
      mix(uBloomGold.rgb, primaryLightTint, 0.45),
      vec3(0.990, 0.992, 0.998),
      0.42
  );
  vec3 lightCanvas = mix(color, primaryLightTint, spotField * pLightStrength);
  lightCanvas = mix(lightCanvas, goldLightTint, mistField * gLightStrength);

  // Dark mode: cohesive Linear/Raycast gallery glow via clean soft screen blend.
  vec3 primaryDarkTint = mix(uBloomPrimary.rgb, vec3(0.92, 0.96, 1.0), 0.10);
  vec3 goldDarkTint = mix(uBloomGold.rgb, primaryDarkTint, 0.45);
  vec3 darkEmission =
      primaryDarkTint * (spotField * pDarkStrength) +
      goldDarkTint * (mistField * gDarkStrength);
  vec3 darkCanvas = vec3(1.0) -
      (vec3(1.0) - color) * (vec3(1.0) - clamp(darkEmission, 0.0, 0.17));

  color = mix(darkCanvas, lightCanvas, isLight);

  // Near-invisible silk micro-grain (uGrainIntensity * 0.18).
  float silkFlow = valueNoise(uv * 3.0 + vec2(3.7, 7.2)) - 0.5;
  float satinFine = valueNoise(fragCoord * 0.65 + vec2(11.4, 5.8)) - 0.5;
  float satinMicro = valueNoise(fragCoord * 1.35 + vec2(27.1, 19.3)) - 0.5;
  float combinedSilk = silkFlow * 0.22 + satinFine * 0.44 + satinMicro * 0.34;
  float silkAmp = clamp(uGrainIntensity, 0.0, 0.25) * 0.18;
  vec3 silkTint = mix(vec3(0.86, 0.91, 1.0), vec3(0.96, 0.98, 1.0), isLight);
  color += (combinedSilk * silkAmp) * silkTint;

  // Crisp corners in light mode (0.04x); gentle architectural edge depth in dark mode (0.22x).
  vec2 centered = uv * 2.0 - 1.0;
  float radial = dot(centered * vec2(0.92, 0.98), centered * vec2(0.92, 0.98));
  float vigMask = smoothstep(0.45, 2.05, radial);
  float vigAmp = clamp(uVignetteIntensity, 0.0, 0.65);
  float vigScale = mix(0.22, 0.04, isLight);

  vec3 lightEdge = uBaseColor.rgb * vec3(0.94, 0.955, 0.975);
  vec3 darkEdge = uBaseColor.rgb * vec3(0.76, 0.80, 0.88);
  vec3 edgeColor = mix(darkEdge, lightEdge, isLight);
  color = mix(color, edgeColor, clamp(vigMask * vigAmp * vigScale, 0.0, 0.18));

  // Whisper-quiet triangular-PDF anti-banding dither for silky 8-bit gradients.
  float ditherA = hash21(fragCoord + vec2(0.5));
  float ditherB = hash21(fragCoord + vec2(17.3, 9.7));
  color += vec3((ditherA + ditherB - 1.0) * 0.0040);

  float alpha = clamp(uBaseColor.a, 0.0, 1.0);
  fragColor = vec4(clamp(color, 0.0, 1.0) * alpha, alpha);
}
