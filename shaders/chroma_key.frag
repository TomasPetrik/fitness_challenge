#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uKeyR;
uniform float uKeyG;
uniform float uKeyB;
uniform float uTolerance;
uniform float uIntensity;

uniform sampler2D uTexture;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  vec4 color = texture(uTexture, uv);
  vec3 key = vec3(uKeyR, uKeyG, uKeyB);
  float dist = distance(color.rgb, key);
  float feather = max(uTolerance * 0.25, 0.04);
  float keep = smoothstep(uTolerance, uTolerance + feather, dist);
  float amount = clamp(uIntensity, 0.0, 1.0);
  float alpha = mix(color.a, keep * color.a, amount);
  float spill = max(color.g - max(color.r, color.b), 0.0);
  vec3 rgb = vec3(color.r, max(color.g - spill * amount, 0.0), color.b);
  fragColor = vec4(rgb * alpha, alpha);
}
