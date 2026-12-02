#[compute]
#version 450

layout(local_size_x = 32, local_size_y = 32, local_size_z = 1) in;

layout(set = 0, binding = 0, rgba16f) readonly restrict uniform image2D base_image;
layout(set = 0, binding = 1, rgba16f) readonly restrict uniform image2D ws_image;
layout(set = 0, binding = 2, rgba16f) writeonly restrict uniform image2D output_image;

// utils
vec3 rgb2hsv(vec3 c) {
    vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));

    float d = q.x - min(q.w, q.y);
    float e = 1.0e-10;
    return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

// hsv saturation blend
vec3 blend(vec3 Cb, vec3 Cs) {
  vec3 backdrop_hsv = rgb2hsv(Cb);
  return hsv2rgb(vec3(backdrop_hsv.x, rgb2hsv(Cs).y, backdrop_hsv.z));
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