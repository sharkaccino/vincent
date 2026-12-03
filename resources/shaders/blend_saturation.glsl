#[compute]
#version 450

layout(local_size_x = 32, local_size_y = 32, local_size_z = 1) in;

layout(set = 0, binding = 0, rgba16f) readonly restrict uniform image2D base_image;
layout(set = 0, binding = 1, rgba16f) readonly restrict uniform image2D ws_image;
layout(set = 0, binding = 2, rgba16f) writeonly restrict uniform image2D output_image;

// utils
float getSaturation(vec3 C) {
  return max(C.r, max(C.g, C.b)) - min(C.r, min(C.g, C.b));
}

float getLightness(vec3 C) {
  return (0.299 * C.r) + (0.587 * C.g) + (0.114 * C.b);
}

vec3 setSaturation(vec3 C, float sat) {
  int _min = 0;
  int _mid = 1;
  int _max = 2;
  float rgb[3] = float[3](C.r, C.g, C.b);

  if (rgb[_mid] < rgb[_min]) {
    int tmp = _min;
    _min = _mid;
    _mid = tmp;
  }

  if (rgb[_max] < rgb[_mid]) {
    int tmp = _mid;
    _mid = _max;
    _max = tmp;
  }

  if (rgb[_mid] < rgb[_min]) {
    int tmp = _min;
    _min = _mid;
    _mid = tmp;
  }

  if ((rgb[_max] - rgb[_min]) > 0) {
    rgb[_mid] = ((rgb[_mid] - rgb[_min]) * sat) / (rgb[_max] - rgb[_min]);
    rgb[_max] = sat;
    rgb[_min] = 0.0;

    return vec3(rgb[0], rgb[1], rgb[2]);
  } else {
    return vec3(0);
  }
}

vec3 applyToneMap(vec3 C) {
  float r = C.r;
  float g = C.g;
  float b = C.b;

  float l = getLightness(C);
  float n = min(r, min(g, b));
  float x = max(r, max(g, b));

  if (n < 0) {
    if (l < 0) {
      r = 0;
      g = 0;
      b = 0;
    } else {
      float stretch = l - n;

      if (stretch < 0) {
        r = 0;
        g = 0;
        b = 0;
      } else {
        float iln = 1 / stretch;
        r = l + ((r - l) * l) * iln;
        g = l + ((g - l) * l) * iln;
        b = l + ((b - l) * l) * iln;
      }
    }
  }

  if (x > 1) {
    if (l > 1) {
      r = 1;
      g = 1;
      b = 1;
    } else {
      float stretch = x - l;

      if (stretch < 0) {
        r = 1;
        g = 1;
        b = 1;
      } else {
        float il = 1 - l;
        float ixl = 1 / stretch;

        r = l + ((r - l) * il) * ixl;
        g = l + ((g - l) * il) * ixl;
        b = l + ((b - l) * il) * ixl;
      }
    }
  }

  return vec3(r,g,b);
}

vec3 setLightness(vec3 C, float light) {
  float r = C.r;
  float g = C.g;
  float b = C.b;
  float current_lum = getLightness(C);

  r += (light - current_lum);
  g += (light - current_lum);
  b += (light - current_lum);

  return max(applyToneMap(vec3(r,g,b)), vec3(0));
}

// saturation blend (based on krita's HSY implementation)
vec3 blend(vec3 Cb, vec3 Cs) {
  float sat = getSaturation(Cs);
  float lum = getLightness(Cb);
  return setLightness(setSaturation(Cb, sat), lum);
}

void main() {
  ivec2 uv = ivec2(gl_GlobalInvocationID.xy);
  vec4 dst_px = imageLoad(base_image, uv);
  vec4 src_px = imageLoad(ws_image, uv);

  vec3 Cs = src_px.rgb;
  vec3 Cb = dst_px.rgb;
  float as = src_px.a;
  float ab = dst_px.a;

  // source-over composite
  float Fa = 1;
  float Fb = 1 - as;

  // apply blend
  Cs = (1 - ab) * Cs + ab * clamp(blend(Cb, Cs), vec3(0), vec3(1));

  // apply composite
  vec3 Co = clamp(as * Fa * Cs + ab * Fb * Cb, vec3(0), vec3(1));
  float ao = clamp(as * 1 + ab * (1 - as), 0, 1);
  Co /= ao;

  vec4 output_color = vec4(Co, ao);

  imageStore(output_image, uv, output_color);
}