#[compute]
#version 450

layout(local_size_x = 32, local_size_y = 32, local_size_z = 1) in;

layout(set = 0, binding = 0, rgba16f) readonly restrict uniform image2D base_image;
layout(set = 0, binding = 1, rgba16f) readonly restrict uniform image2D ws_image;
layout(set = 0, binding = 2, rgba16f) writeonly restrict uniform image2D output_image;

// overlay blend
vec3 blend(vec3 Cb, vec3 Cs) {
  if (all(lessThanEqual(Cb, vec3(0.5)))) {
    return Cs * (2 * Cb);
  } else {
    return 1 - ((1 - Cs) * (1 - (2 * Cb - 1)));
  }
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