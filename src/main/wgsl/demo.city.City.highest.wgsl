// 0557e70bebcabda4
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 5>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> high: array<f32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

fn tc_fmax(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) & bitcast<u32>(b)); }
  return select(b, a, a > b);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn City_highest(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var from_: i32 = bitcast<i32>(tc_args[3][0]);
  var to: i32 = bitcast<i32>(tc_args[3][1]);
  var wide: i32 = bitcast<i32>(tc_args[3][2]);
  var blocks: i32 = bitcast<i32>(tc_args[3][3]);
  var size: i32 = bitcast<i32>(tc_args[4][0]);
  var id: i32;
  var v0: i32;
  var world: i32;
  var one: i32;
  var base: i32;
  var v15: i32;
  var x: i32;
  var v16: i32;
  var y: i32;
  var v17: i32;
  var j: i32;
  var most: f32;
  var cy: i32;
  var v23: i32;
  var i: i32;
  var most_1: f32;
  var cx: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // City.java:153
  v0 = blocks * blocks;  // City.java:154
  world = id / v0;  // City.java:154
  if (!(id >= ((3i * blocks) * blocks))) {
    if (!(((tc_f2i(view[38u]) >> (u32(world) & 31u)) & 1i) != 1i)) {
      one = id % v0;  // City.java:156
      base = from_ + ((world * wide) * wide);  // City.java:157
      v15 = one % blocks;  // City.java:158
      x = v15 * size;  // City.java:158
      v16 = one / blocks;  // City.java:159
      y = v16 * size;  // City.java:159
      v17 = wide - 1i;  // City.java:163
      j = -1i;
      most = 0.0f;
      loop {
        if (j > size) {
          break;
        } else {
          cy = max(0i, min(v17, y + j));  // City.java:164
          v23 = base + (cy * wide);  // City.java:165
          i = -1i;
          most_1 = most;
          loop {
            if (i > size) {
              break;
            } else {
              cx = max(0i, min(v17, x + i));  // City.java:163
              most_1 = tc_fmax(most_1, high[u32((v23 + cx))]);  // City.java:165
              i = i + 1i;  // City.java:162
            }
          }
          j = j + 1i;  // City.java:161
          most = most_1;
        }
      }
      high[u32((to + id))] = most;  // City.java:168
    }
  }
}
