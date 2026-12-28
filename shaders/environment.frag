#include <flutter/runtime_effect.glsl>
precision highp float;

// Positions and amplitudes in original artwork pixels, independent of DPR.
uniform vec2 sourceSize;
uniform float time;
uniform float wind;
uniform float current;
uniform float sunlight;
uniform float detail;
uniform float gap;
uniform float bank;
uniform float sea;
uniform float opacity;
uniform float panel;
uniform sampler2D painting;
uniform sampler2D motion;
uniform sampler2D clearing;
out vec4 fragColor;

void main() {
  vec2 p = FlutterFragCoord().xy;
  float width = sourceSize.x + gap;
  float edge = min(p.x, width - p.x);
  float span = sourceSize.x * .5;
  float join = gap > 0.0 ? smoothstep(bank, span, edge) : 0.0;
  vec2 src = vec2(p.x > width * .5 ? sourceSize.x - edge : p.x, p.y);
  vec2 uv = src / sourceSize;
  vec4 m = texture(motion, clamp(uv, 0.0, 1.0));
  // PNG data is premultiplied by Flutter. RG is a signed lateral and
  // downward velocity, B is radiance and inverse alpha is free foliage.
  vec3 data = m.rgb / max(.48, m.a);
  vec2 flow = vec2((data.r - 128.0/255.0) * 2.05, data.g);
  flow = mix(flow, vec2(.65, .19) * sea, join);
  float canopy = (1.0 - m.a) * 2.0 * (1.0 - join);
  float glow = data.b * (1.0 - join);
  float t = time * current;
  float gust = sin(time * 1.63 - p.x * .024 + p.y * .009);
  float breeze = gust + .32 * sin(p.y * .058 - p.x * .04 + time * 2.61);
  vec2 delta = canopy * wind * vec2(1.75 * breeze, .39 * gust);

  // The travelling wave follows the painted current. Shorter capillary
  // waves break up the reflection while the bank stays pinned.
  float wet = min(1.0, abs(flow.x) + flow.y);
  float wave = sin(p.y * .33 + p.x * .041 - t * (2.1 + 3.9 * flow.y));
  float crest = sin(p.x * .136 + p.y * .48 - 3.22 * t);
  delta -= flow * (1.12 + .48 * wave + .35 * crest) * wave;
  delta.y += wet * (.54 * crest + .32 * wave) * detail;
  delta.x += wet * .33 * sin(p.y * .22 + 1.6 * t);
  float fade = 1.0 - panel * smoothstep(.83, .86, uv.y);
  delta *= fade;
  vec2 sampleUV = clamp((src + delta) / sourceSize, .5/sourceSize, 1.0-.5/sourceSize);
  vec4 color = texture(painting, sampleUV);
  if (join > 0.0) {
    vec2 center = vec2(p.x - width * .5, p.y - sourceSize.y * .5);
    vec2 extUV = .5 + (center + delta) / sourceSize.y;
    color = mix(color, texture(clearing, clamp(extUV, 0.0, 1.0)), join);
  }

  float cloud = sin(p.x * .009 + p.y * .006 - time * .29);
  float light = sunlight * (.021 * cloud + .009 * gust) * detail;
  light += glow * (.12 * sin(time * 2.63 + p.x * .02) + .05 * gust);
  light += wet * (.049 * wave + .034 * crest);
  // Preserve the artwork's original hue, premultiplication and alpha.
  color.rgb = min(vec3(color.a), color.rgb * (1.0 + fade * light));
  fragColor = color * opacity;
}
