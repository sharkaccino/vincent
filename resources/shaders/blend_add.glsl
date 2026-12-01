#[compute]
#version 450

layout(local_size_x = 32, local_size_y = 32, local_size_z = 1) in;

layout(set = 0, binding = 0, rgba16f) readonly restrict uniform image2D base_image;
layout(set = 0, binding = 1, rgba16f) readonly restrict uniform image2D ws_image;
layout(set = 0, binding = 2, rgba16f) writeonly restrict uniform image2D output_image;

void main() {
  ivec2 uv = ivec2(gl_GlobalInvocationID.xy);
  vec4 basepx = imageLoad(base_image, uv);
  vec4 wspx = imageLoad(ws_image, uv);

  vec4 output_color = basepx;

  if (output_color.a == 0) {
    output_color = wspx;
  } else {
    output_color.rgb = wspx.rgb * wspx.a + output_color.rgb * output_color.a * (1.0 - wspx.a);
    output_color.a = wspx.a + output_color.a * (1.0 - wspx.a);
    output_color.rgb /= output_color.a;
  }

  imageStore(output_image, uv, output_color);
}